import AppKit
import Observation
import UniformTypeIdentifiers
import AstarothCore
import AstarothParsers
import AstarothAnalysis
import AstarothStorage
import AstarothReports

enum WorkspaceSection: String, CaseIterable, Identifiable {
    case project = "Proyecto", documents = "Documentos", comparison = "Comparación", evidence = "Evidencias"
    var id: Self { self }
    var icon: String { switch self { case .project: "folder"; case .documents: "doc.on.doc"; case .comparison: "rectangle.split.2x1"; case .evidence: "list.bullet.rectangle" } }
}
struct SourceSelection: Identifiable {
    let document: DocumentSnapshot
    let location: Location
    var id: String { document.id.uuidString + location.label }
}
@Observable final class Workspace {
    var project = Project()
    var section: WorkspaceSection? = .project
    var selectedDocument: UUID?
    var sourceSelection: SourceSelection?
    var comparisonTab: ReviewDimension = .overview
    var selectedFindingID: String?
    var evidenceDimension = "Todas"
    var busy: String?
    var progress: Double?
    var closing = false
    var dirty = false
    var message = "Todo se procesa en este Mac."
    var errorMessage: String?
    @ObservationIgnored private var operation: Task<Void, Never>?
    var subjects: [DocumentSnapshot] { project.documents.filter { $0.role == .subject } }
    var reference: DocumentSnapshot? { project.documents.first { $0.role == .reference } }
    var canCompare: Bool { subjects.count == 2 && busy == nil }
    func rename(_ name: String) { project.name = String(name.prefix(200)); dirty = true }
    private func perform(_ title: String, _ body: @escaping @MainActor () async throws -> Void) {
        guard busy == nil else { return }
        busy = title; progress = nil
        operation = Task {
            defer { busy = nil; operation = nil; progress = nil }
            do { try await body() }
            catch is CancellationError { message = "Operación cancelada. Se conservó el estado anterior." }
            catch {
                let text = error.localizedDescription
                errorMessage = text; message = "La operación no terminó."
                project.errors.append(text); dirty = true
            }
        }
    }
    func cancel() { operation?.cancel(); busy = "Cancelando…" }
    func approveClosing() async -> Bool {
        guard closing == false else { return false }
        closing = true
        defer { closing = false }
        if busy != nil {
            let alert = NSAlert(); alert.messageText = "Hay una operación en curso"
            alert.informativeText = "Puedes seguir trabajando o cancelarla antes de cerrar."
            alert.addButton(withTitle: "Continuar trabajando"); alert.addButton(withTitle: "Cancelar operación y cerrar")
            guard alert.runModal() == .alertSecondButtonReturn else { return false }
            operation?.cancel(); await operation?.value
        }
        guard dirty else { return true }
        let alert = NSAlert(); alert.messageText = "¿Guardar los cambios antes de cerrar?"
        alert.informativeText = "El proyecto conserva las copias adquiridas, la comparación y sus evidencias."
        alert.addButton(withTitle: "Guardar…"); alert.addButton(withTitle: "Descartar"); alert.addButton(withTitle: "Cancelar")
        switch alert.runModal() {
        case .alertSecondButtonReturn: return true
        case .alertFirstButtonReturn:
            let panel = NSSavePanel(); panel.nameFieldStringValue = project.name + ".astaroth"
            panel.allowedContentTypes = [.init(exportedAs: "cl.sebastianpasten.astaroth.project", conformingTo: .json)]
            guard panel.runModal() == .OK, let url = panel.url else { return false }
            busy = "Guardando antes de cerrar…"; progress = nil
            defer { busy = nil }
            do { try await ProjectStore.save(project, to: url); dirty = false; return true }
            catch { errorMessage = error.localizedDescription; return false }
        default: return false
        }
    }
    func clearClosedProject() {
        project = Project(); selectedDocument = nil; sourceSelection = nil; dirty = false; section = .project
        message = "Proyecto nuevo."
    }
    private func mayReplaceProject() -> Bool {
        guard dirty else { return true }
        let alert = NSAlert(); alert.messageText = "¿Descartar cambios sin guardar?"
        alert.informativeText = "Guarda el proyecto para conservar documentos, resultados y evidencias."
        alert.addButton(withTitle: "Cancelar"); alert.addButton(withTitle: "Descartar cambios")
        return alert.runModal() == .alertSecondButtonReturn
    }
    func newProject() {
        guard busy == nil, mayReplaceProject() else { return }
        project = Project(); selectedDocument = nil; section = .project; dirty = false; message = "Proyecto nuevo. Incorpora dos DOCX para comenzar."
    }
    func chooseDocuments(role: DocumentRole) {
        guard busy == nil else { return }
        let panel = NSOpenPanel(); panel.allowedContentTypes = [UTType(filenameExtension: "docx") ?? .data]
        panel.allowsMultipleSelection = role == .subject; panel.canChooseDirectories = false
        panel.message = role == .reference ? "Selecciona una plantilla o documento base DOCX." : "Selecciona hasta dos documentos DOCX para comparar."
        panel.prompt = "Incorporar"
        if panel.runModal() == .OK { importDocuments(panel.urls, role: role) }
    }
    func importDocuments(_ urls: [URL], role: DocumentRole) {
        guard busy == nil, urls.isEmpty == false else { return }
        guard (role == .subject && subjects.count + urls.count <= 2) || (role == .reference && reference == nil && urls.count == 1) else {
            errorMessage = "El MVP admite dos documentos y una referencia. Quita un documento antes de incorporar otro."; return
        }
        perform("Adquiriendo documentos…") { [self] in
            var acquired: [DocumentSnapshot] = []; progress = 0
            for (index, url) in urls.enumerated() {
                busy = "Inspeccionando documento \(index + 1) de \(urls.count)…"
                let snapshot = try await DocumentImporter.acquire(url, role: role)
                try Task.checkCancellation(); acquired.append(snapshot); progress = Double(index + 1) / Double(urls.count)
            }
            try Task.checkCancellation()
            project.documents.append(contentsOf: acquired); project.comparison = nil; project.lastRunAt = nil; selectedFindingID = nil; evidenceDimension = "Todas"
            selectedDocument = acquired.first?.id; section = .documents; dirty = true
            message = "Adquisición terminada. Originales conservados en solo lectura."
        }
    }
    func remove(_ id: UUID) {
        guard busy == nil else { return }
        project.documents.removeAll { $0.id == id }; project.comparison = nil; project.lastRunAt = nil; selectedFindingID = nil; evidenceDimension = "Todas"
        if selectedDocument == id { selectedDocument = project.documents.first?.id }
        dirty = true; message = "Documento quitado del proyecto."
    }
    func compare() {
        guard canCompare else { return }
        let left = subjects[0], right = subjects[1], reference = reference, configuration = project.configuration
        perform("Comparando representaciones…") { [self] in
            let result = try await ComparisonEngine.compare(left, right, reference: reference, configuration: configuration)
            try Task.checkCancellation()
            project.comparison = result; project.lastRunAt = Date(); dirty = true; selectedFindingID = nil; comparisonTab = .overview; section = .comparison
            message = "Comparación terminada. Revisa cobertura y fuentes de cada hallazgo."
        }
    }
    func save() {
        guard busy == nil else { return }
        let panel = NSSavePanel(); panel.nameFieldStringValue = project.name + ".astaroth"
        panel.allowedContentTypes = [.init(exportedAs: "cl.sebastianpasten.astaroth.project", conformingTo: .json)]
        panel.message = "El proyecto contiene copias completas de los documentos y sus evidencias."
        guard panel.runModal() == .OK, let url = panel.url else { return }
        let snapshot = project
        perform("Guardando proyecto…") { [self] in
            try await ProjectStore.save(snapshot, to: url)
            // Atomic replacement is the commit point. A late cancellation must not claim it was undone.
            dirty = false; message = "Proyecto guardado con sus copias adquiridas."
        }
    }
    func open() {
        guard busy == nil else { return }
        let panel = NSOpenPanel(); panel.allowedContentTypes = [.init(exportedAs: "cl.sebastianpasten.astaroth.project", conformingTo: .json), .json]
        panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url else { return }
        openURL(url)
    }
    func openURL(_ url: URL) {
        guard busy == nil else { errorMessage = "Espera a que termine la operación actual antes de abrir otro archivo."; return }
        if url.pathExtension.lowercased() == "docx" { importDocuments([url], role: .subject); return }
        guard ["astaroth", "json"].contains(url.pathExtension.lowercased()) else { errorMessage = AstarothError.unsupported.localizedDescription; return }
        guard mayReplaceProject() else { return }
        perform("Verificando proyecto…") { [self] in
            let restored = try await ProjectStore.open(url)
            try Task.checkCancellation(); project = restored; dirty = false; selectedFindingID = nil; comparisonTab = .overview; evidenceDimension = "Todas"
            selectedDocument = project.documents.first?.id; section = .project; message = "Proyecto reabierto e integridad verificada."
        }
    }
    func export(_ format: String) {
        guard busy == nil, project.comparison != nil else { return }
        let panel = NSSavePanel(); panel.allowedContentTypes = [format == "csv" ? .commaSeparatedText : .json]
        panel.nameFieldStringValue = project.name + "." + format
        panel.message = "La exportación puede contener nombres, texto y metadatos sensibles."
        guard panel.runModal() == .OK, let url = panel.url else { return }
        let snapshot = project
        perform("Exportando evidencias…") { [self] in
            try await ReportExporter.write(snapshot, to: url, format: format)
            message = "Exportación \(format.uppercased()) guardada."
        }
    }
    func review(_ dimension: ReviewDimension, finding: Finding? = nil) {
        comparisonTab = dimension
        if let finding { selectedFindingID = finding.id }
        else if project.comparison?.findings.contains(where: { $0.id == selectedFindingID && dimension.includes($0) }) != true {
            let candidates = project.comparison?.findings.filter(dimension.includes) ?? []
            selectedFindingID = (dimension == .text ? candidates.first { $0.dimension == "Texto" } : nil)?.id ?? candidates.first?.id
        }
        section = .comparison
    }
    func showEvidence(_ finding: Finding) {
        selectedFindingID = finding.id; evidenceDimension = finding.dimension; section = .evidence
    }
    func showSource(_ source: SourceEvidence, at location: Location) {
        let document: DocumentSnapshot? = switch source.side {
        case "A": subjects.first
        case "B": subjects.dropFirst().first
        default: reference
        }
        if let document, document.sha256 == source.sha256 { sourceSelection = SourceSelection(document: document, location: location) }
    }
}
