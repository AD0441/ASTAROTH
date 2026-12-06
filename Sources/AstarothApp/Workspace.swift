import AppKit
import Observation
import UniformTypeIdentifiers
import AstarothCore
import AstarothParsers
import AstarothAnalysis
import AstarothStorage
import AstarothReports

enum WorkspaceSection: String, CaseIterable, Identifiable {
    case project = "Proyecto", documents = "Documentos", comparison = "Comparación", evidence = "Evidencias", notebook = "Cuaderno", matrix = "Matriz"
    var id: Self { self }
    var icon: String { switch self { case .project: "folder"; case .documents: "doc.on.doc"; case .comparison: "rectangle.split.2x1"; case .evidence: "list.bullet.rectangle"; case .notebook: "book.closed"; case .matrix: "square.grid.3x3" } }
}
struct SourceSelection: Identifiable {
    let document: DocumentSnapshot
    let location: Location
    var id: String { document.id.uuidString + location.label }
}
struct ReviewDraft {
    var context: ReviewContext
    var status: ReviewStatus
    var note: String
    var bookmarked: Bool
    var author: String
    var modified = false
}
@Observable final class Workspace {
    var project = Project()
    var reviewMetric:ReviewMetric = .text
    var reviewFormat="Todos"
    var reviewAdjusted=false
    var rangeMode=false
    var compatibleReviewReference:Bool {reference.map {reviewMetric == .text ? $0.parsed.isTextDocument:!$0.parsed.isTextDocument} ?? false}
    var effectiveReviewAdjustment:Bool {reviewAdjusted && compatibleReviewReference}
    func selectReviewMetric(_ value:ReviewMetric) {reviewMetric=value;reviewFormat=value == .text ? "Texto":"XLSX"}
    func selectReviewFormat(_ value:String) {
        reviewFormat=value
        if ["Texto","DOCX","PDF"].contains(value) {reviewMetric = .text}
        if value=="XLSX",reviewMetric == .text {reviewMetric = .values}
    }
    var textCoverage:TextCoverageReport? {comparison == nil ? nil:project.activePair?.textCoverage}
    var rangeReport:SpreadsheetRangeReport? {comparison == nil ? nil:project.activePair?.rangeComparison}
    var section: WorkspaceSection? = .project
    var selectedDocument: UUID?
    var sourceSelection: SourceSelection?
    var comparisonTab: ReviewDimension = .overview
    var selectedFindingID: String?
    var evidenceDimension = "Todas"
    var leftSelection: UUID?
    var rightSelection: UUID?
    var selectedPassageID: String?
    var visualMode = false
    var selectedVisualID: String?
    var legacyPassages: PassageReport?
    @ObservationIgnored private var reviewCapacity=ProjectStore.notebookBytes
    var reviewDraft: ReviewDraft?
    @ObservationIgnored private var corpusRunToken: UUID?
    var busy: String?
    var progress: Double?
    var closing = false
    var dirty = false
    var message = "Todo se procesa en este Mac."
    var errorMessage: String?
    @ObservationIgnored private var operation: Task<Void, Never>?
    var subjects: [DocumentSnapshot] { project.documents.filter { $0.role == .subject } }
    var reference: DocumentSnapshot? { project.documents.first { $0.role == .reference } }
    var leftDocument: DocumentSnapshot? { subjects.first { $0.id == leftSelection } ?? subjects.first }
    var rightDocument: DocumentSnapshot? { subjects.first { $0.id == rightSelection && $0.id != leftDocument?.id } ?? subjects.first { $0.id != leftDocument?.id } }
    var comparison: Comparison? {
        if let pair = project.activePair, pair.leftID == leftDocument?.id, pair.rightID == rightDocument?.id { return pair.comparison }
        return subjects.count == 2 && leftDocument?.id == subjects.first?.id ? project.comparison : nil
    }
    var passages: PassageReport? { project.activePair?.passages ?? legacyPassages }
    var visualReport: VisualReport? {
        guard comparison != nil, let pair=project.activePair, pair.leftID == leftDocument?.id, pair.rightID == rightDocument?.id else { return nil }
        return pair.visual
    }
    var canCompare: Bool { leftDocument != nil && rightDocument != nil && leftDocument.flatMap {a in rightDocument.map {a.canCompare(to:$0)}} == true && busy == nil }
    var hasExport: Bool { comparison != nil || project.corpus != nil || !(project.reviewEvents ?? []).isEmpty }
    func rename(_ name: String) { let value = String(name.prefix(200)); if project.name != value { project.name = value; dirty = true } }
    private func resetReviewSelection() {
        rangeMode=false
        let preferred=project.documents.first(where:{$0.id==project.activePair?.leftID}) ?? subjects.first
        reviewMetric=preferred?.parsed.workbook == nil ? .text:.values
        reviewFormat=reviewMetric == .text ? "Texto":"XLSX"
        reviewDraft = nil; visualMode=false; selectedVisualID=nil; selectedFindingID = nil; selectedPassageID = nil; legacyPassages = nil; evidenceDimension = "Todas"
        leftSelection = project.activePair?.leftID ?? subjects.first?.id
        rightSelection = project.activePair?.rightID ?? subjects.dropFirst().first?.id
    }
    private func invalidateAnalysis() {
        project.schema = project.storageSchema; project.comparison = nil; project.activePair = nil; project.corpus = nil; project.lastRunAt = nil
        legacyPassages = nil; selectedFindingID = nil; selectedPassageID = nil
    }
    func choosePair(left: UUID?, right: UUID?) {
        guard busy == nil, commitReviewDraft() else { return }
        guard let a=subjects.first(where: { $0.id == left }) else { return }
        let b=subjects.first { $0.id == right && $0.id != a.id && a.canCompare(to:$0) } ?? subjects.first { $0.id != a.id && a.canCompare(to:$0) }
        if let b { compare(a,b) } else { errorMessage="Incorpora otro archivo "+a.format+" para comparar este documento." }
    }
    func openPair(_ left: UUID, _ right: UUID) {
        guard let i = subjects.firstIndex(where: { $0.id == left }), let j = subjects.firstIndex(where: { $0.id == right }), i != j else { return }
        choosePair(left:subjects[min(i,j)].id,right:subjects[max(i,j)].id)
    }
    func openReviewedPair(_ context: ReviewContext) {
        guard busy == nil, context.isAvailable(in:project.documents), commitReviewDraft(),
              let left=subjects.first(where: { $0.id == context.leftID }),
              let right=subjects.first(where: { $0.id == context.rightID }) else { return }
        compare(left,right,target:context)
    }
    func makeReviewContext(_ id: String, title: String) -> ReviewContext? {
        guard let a=leftDocument, let b=rightDocument, comparison != nil else { return nil }
        return ReviewContext(leftID:a.id,rightID:b.id,leftHash:a.sha256,rightHash:b.sha256,referenceHash:reference?.sha256,targetID:id,title:String(title.prefix(1000)))
    }
    func latestReview(_ context: ReviewContext) -> ReviewEvent? { project.reviewEvents?.last { $0.context.key == context.key } }
    func prepareReview(_ context: ReviewContext) {
        guard reviewDraft?.context.key != context.key, commitReviewDraft() else { return }
        let prior=latestReview(context)
        let author=String((UserDefaults.standard.string(forKey:"reviewerName") ?? "Revisor local").prefix(120))
        reviewDraft=ReviewDraft(context:context,status:prior?.status ?? .pending,note:prior?.note ?? "",bookmarked:prior?.bookmarked ?? false,author:prior?.author ?? author)
    }
    func editReview(contextKey: String, note: String? = nil, status: ReviewStatus? = nil, bookmarked: Bool? = nil, author: String? = nil) {
        guard reviewDraft?.context.key == contextKey, busy == nil else { return }
        if let note { reviewDraft?.note=String(note.prefix(4000)) }
        if let status { reviewDraft?.status=status }
        if let bookmarked { reviewDraft?.bookmarked=bookmarked }
        if let author { reviewDraft?.author=String(author.prefix(120)) }
        reviewDraft?.modified=true; dirty=true
    }
    func discardReviewDraft() {
        reviewDraft=nil
        message="Borrador descartado. Se conservan las anotaciones guardadas."
    }
    @discardableResult func commitReviewDraft() -> Bool {
        guard let draft=reviewDraft, draft.modified else { return true }
        let previous=latestReview(draft.context)
        let author=String(draft.author.trimmingCharacters(in:.whitespacesAndNewlines).prefix(120))
        if let previous, previous.note == draft.note && previous.status == draft.status && previous.bookmarked == draft.bookmarked && previous.author == (author.isEmpty ? "Revisor local" : author) { reviewDraft?.modified=false; return true }
        guard (project.reviewEvents?.count ?? 0) < CorpusBudget.reviewEvents else { errorMessage="El cuaderno alcanzó 2000 registros. Exporta o conserva este proyecto antes de continuar."; return false }
        let event=ReviewEvent(context:draft.context,previousID:previous?.id,status:draft.status,note:draft.note,bookmarked:draft.bookmarked,author:author.isEmpty ? "Revisor local" : author)
        let events=(project.reviewEvents ?? [])+[event]
        do { try ProjectStore.checkNotebook(events,limit:reviewCapacity) } catch { errorMessage=error.localizedDescription; return false }
        project.schema=project.storageSchema; project.reviewEvents=events; reviewDraft?.modified=false; dirty=true
        return true
    }
    func analyzeCorpus() {
        guard busy == nil, subjects.count >= 2, commitReviewDraft() else { return }
        let docs=subjects, ref=reference, token=UUID(); corpusRunToken=token
        perform("Calculando matriz…") { [self] in
            defer { corpusRunToken=nil }
            progress=0
            let result=try await CorpusEngine.analyze(docs,reference:ref) { [weak self] done,total in
                Task { @MainActor in
                    guard let self, self.corpusRunToken == token, self.busy != nil else { return }
                    self.progress=Double(done)/Double(max(1,total))
                }
            }
            var candidate=project; candidate.schema=candidate.storageSchema; candidate.corpus=result; candidate.lastRunAt=Date()
            try await ProjectStore.ensureFits(candidate)
            try Task.checkCancellation(); project=candidate; dirty=true; section = .matrix
            message="Matriz calculada: \(result.pairs.count) pares. Las frecuencias no se descuentan automáticamente."
        }
    }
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
                // Failed operations leave the acquired project and its review state intact.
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
        if !commitReviewDraft() {
            let alert=NSAlert(); alert.messageText="El borrador no se puede guardar"
            alert.informativeText="Puedes volver al editor o descartar solo el borrador. Las anotaciones ya guardadas se conservan."
            alert.addButton(withTitle:"Volver al editor"); alert.addButton(withTitle:"Descartar borrador y continuar")
            guard alert.runModal() == .alertSecondButtonReturn else { return false }
            errorMessage=nil; discardReviewDraft()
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
        project = Project(); reviewCapacity=ProjectStore.notebookBytes; resetReviewSelection(); selectedDocument = nil; sourceSelection = nil; dirty = false; section = .project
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
        project = Project(); reviewCapacity=ProjectStore.notebookBytes; resetReviewSelection(); selectedDocument = nil; section = .project; dirty = false; message = "Proyecto nuevo. Incorpora DOCX, PDF o XLSX para comenzar."
    }
    func chooseDocuments(role: DocumentRole) {
        guard busy == nil else { return }
        let panel = NSOpenPanel(); panel.allowedContentTypes = ["docx","xlsx","pdf"].compactMap { UTType(filenameExtension:$0) }
        panel.allowsMultipleSelection = role == .subject; panel.canChooseDirectories = false
        panel.message = role == .reference ? "Selecciona una plantilla o documento base DOCX, PDF o XLSX." : "Selecciona hasta 40 documentos DOCX, PDF o XLSX para el corpus."
        panel.prompt = "Incorporar"
        if panel.runModal() == .OK { importDocuments(panel.urls, role: role) }
    }
    func importDocuments(_ urls: [URL], role: DocumentRole) {
        guard busy == nil, urls.isEmpty == false else { return }
        guard (role == .subject && subjects.count + urls.count <= CorpusBudget.subjects) || (role == .reference && reference == nil && urls.count == 1) else {
            errorMessage = "El corpus admite 40 documentos y una referencia. Quita un documento antes de incorporar otro."; return
        }
        guard commitReviewDraft() else { return }
        perform("Adquiriendo documentos…") { [self] in
            var acquired: [DocumentSnapshot] = []; progress = 0
            for (index, url) in urls.enumerated() {
                busy = "Inspeccionando documento \(index + 1) de \(urls.count)…"
                let snapshot = try await DocumentImporter.acquire(url, role: role)
                try Task.checkCancellation()
                guard project.documents.reduce(0, { $0+$1.bytes.count }) + acquired.reduce(0, { $0+$1.bytes.count }) + snapshot.bytes.count <= CorpusBudget.acquiredBytes else { throw AstarothError.limit("64 MiB adquiridos en el corpus") }
                acquired.append(snapshot); progress = Double(index + 1) / Double(urls.count)
            }
            try Task.checkCancellation()
            var candidate=project; candidate.documents.append(contentsOf:acquired);candidate.schema=candidate.storageSchema
            candidate.comparison=nil; candidate.activePair=nil; candidate.corpus=nil; candidate.lastRunAt=nil
            try await ProjectStore.ensureFits(candidate)
            try Task.checkCancellation(); project=candidate; resetReviewSelection()
            selectedDocument = acquired.first?.id; section = .documents; dirty = true
            message = "Adquisición terminada. Originales conservados en solo lectura."
        }
    }
    func remove(_ id: UUID) {
        guard busy == nil else { return }
        guard commitReviewDraft() else { return }
        project.documents.removeAll { $0.id == id }; invalidateAnalysis(); resetReviewSelection()
        if selectedDocument == id { selectedDocument = project.documents.first?.id }
        dirty = true; message = "Documento quitado del proyecto."
    }
    func compare() {
        guard canCompare, let left=leftDocument, let right=rightDocument, commitReviewDraft() else { return }
        compare(left,right)
    }
    private func compare(_ left: DocumentSnapshot, _ right: DocumentSnapshot, target: ReviewContext? = nil) {
        let reference=reference, configuration=project.configuration
        let existingRange=project.activePair.flatMap {$0.leftID==left.id && $0.rightID==right.id ? $0.rangeComparison:nil}
        let existingVisual=project.activePair.flatMap { $0.leftID == left.id && $0.rightID == right.id ? $0.visual : nil }
        perform("Comparando representaciones…") { [self] in
            let result=try await ComparisonEngine.compare(left,right,reference:reference,configuration:configuration)
            let fragments=try await PassageEngine.analyze(left,right,reference:reference)
            let coverage=try await TextCoverageEngine.analyze(left,right,reference:reference)
            var visual=existingVisual
            if visual == nil, target?.targetID.hasPrefix("visual:") == true {
                let a=try await VisualIndexBuilder.build(left),b=try await VisualIndexBuilder.build(right)
                visual=try await VisualComparisonEngine.compare(a,b)
            }
            try Task.checkCancellation()
            var candidate=project; candidate.schema=candidate.storageSchema
            candidate.activePair=PairAnalysis(leftID:left.id,rightID:right.id,comparison:result,passages:fragments)
            candidate.activePair?.visual=visual
            candidate.activePair?.textCoverage=coverage
            candidate.activePair?.rangeComparison=existingRange
            candidate.comparison=nil; candidate.lastRunAt=Date()
            try await ProjectStore.ensureFits(candidate)
            try Task.checkCancellation(); project=candidate; leftSelection=left.id; rightSelection=right.id
            rangeMode=false
            legacyPassages=nil; visualMode=false; selectedVisualID=nil; dirty=true; selectedFindingID=nil; selectedPassageID=nil; reviewDraft=nil; comparisonTab = left.parsed.workbook == nil ? .text:.spreadsheet; section = .comparison
            if let target {
                if target.targetID.hasPrefix("visual:"), visual != nil {
                    visualMode=true;comparisonTab = .resources
                    let id=String(target.targetID.dropFirst(7))
                    selectedVisualID=id
                }
                else if fragments.passages.contains(where: { $0.id == target.targetID }) { selectedPassageID=target.targetID }
                else if let finding=result.findings.first(where: { $0.id == target.targetID }) {
                    selectedFindingID=finding.id; evidenceDimension=finding.dimension; section = .evidence
                }
            }
            message="Comparación terminada. Pasajes y referencia disponibles para revisión."
        }
    }
    func analyzeVisual() {
        guard canCompare, let left=leftDocument,let right=rightDocument,commitReviewDraft() else { return }
        let reference=reference,configuration=project.configuration
        let existing=project.activePair.flatMap { $0.leftID == left.id && $0.rightID == right.id ? $0 : nil }
        perform("Buscando versiones de imágenes…") { [self] in
            var pair:PairAnalysis
            if let existing { pair=existing }
            else {
                let comparison=try await ComparisonEngine.compare(left,right,reference:reference,configuration:configuration)
                let passages=try await PassageEngine.analyze(left,right,reference:reference)
                pair=PairAnalysis(leftID:left.id,rightID:right.id,comparison:comparison,passages:passages)
            }
            let a=try await VisualIndexBuilder.build(left),b=try await VisualIndexBuilder.build(right)
            pair.visual=try await VisualComparisonEngine.compare(a,b)
            var candidate=project;candidate.schema=candidate.storageSchema;candidate.activePair=pair;candidate.comparison=nil;candidate.lastRunAt=Date()
            try await ProjectStore.ensureFits(candidate)
            try Task.checkCancellation();project=candidate;dirty=true;leftSelection=left.id;rightSelection=right.id
            visualMode=true;selectedVisualID=pair.visual?.matches.first?.id;reviewDraft=nil;comparisonTab = .resources;section = .comparison
            message="Revisión visual terminada. Confirma cada candidato con sus fuentes."
        }
    }
    func save() {
        guard busy == nil, commitReviewDraft() else { return }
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
        if ["docx","xlsx","pdf"].contains(url.pathExtension.lowercased()) { importDocuments([url], role: .subject); return }
        guard ["astaroth", "json"].contains(url.pathExtension.lowercased()) else { errorMessage = AstarothError.unsupported.localizedDescription; return }
        guard mayReplaceProject() else { return }
        perform("Verificando proyecto…") { [self] in
            let restored = try await ProjectStore.open(url)
            let restoredCapacity=try await ProjectStore.reviewCapacity(restored)
            var restoredPassages: PassageReport?
            let docs=restored.documents.filter { $0.role == .subject }
            if restored.activePair == nil, restored.comparison != nil, docs.count == 2 {
                restoredPassages=try await PassageEngine.analyze(docs[0],docs[1],reference:restored.documents.first { $0.role == .reference })
            }
            try Task.checkCancellation(); project=restored; reviewCapacity=restoredCapacity; resetReviewSelection(); legacyPassages=restoredPassages; dirty=false; comparisonTab = .overview
            selectedDocument = project.documents.first?.id; section = .project; message = "Proyecto reabierto e integridad verificada."
        }
    }
    func export(_ format: String) {
        guard busy == nil, hasExport, commitReviewDraft() else { return }
        let panel = NSSavePanel(); panel.allowedContentTypes = [format == "pdf" ? .pdf : (format == "csv" ? .commaSeparatedText : .json)]
        panel.nameFieldStringValue = project.name + "." + format
        panel.message = "La exportación puede contener nombres, texto y metadatos sensibles."
        guard panel.runModal() == .OK, let url = panel.url else { return }
        let snapshot = project
        perform("Exportando evidencias…") { [self] in
            try await ReportExporter.write(snapshot, to: url, format: format)
            message = "Exportación \(format.uppercased()) guardada."
        }
    }
    func compareRanges(leftSelection:SpreadsheetSelection,rightSelection:SpreadsheetSelection) {
        guard busy == nil,commitReviewDraft(),let left=leftDocument,let right=rightDocument,comparison != nil else {return}
        perform("Comparando rangos elegidos…") { [self] in
            let result=try await SpreadsheetRangeEngine.analyze(left,right,leftSelection:leftSelection,rightSelection:rightSelection)
            var candidate=project
            guard candidate.activePair?.leftID==left.id,candidate.activePair?.rightID==right.id else {throw AstarothError.integrity}
            candidate.activePair?.rangeComparison=result;candidate.lastRunAt=Date()
            try await ProjectStore.ensureFits(candidate);try Task.checkCancellation()
            project=candidate;dirty=true;rangeMode=true;comparisonTab = .spreadsheet;section = .comparison
            message="Rangos comparados: \(result.rows) filas × \(result.columns) columnas. Alineación elegida por el revisor."
        }
    }
    func showActiveEvidence(_ dimension:ReviewDimension,visual:Bool=false) {
        guard busy == nil,commitReviewDraft(),let pair=project.activePair else {return}
        leftSelection=pair.leftID;rightSelection=pair.rightID
        review(dimension);visualMode=visual
    }
    func review(_ dimension: ReviewDimension, finding: Finding? = nil) {
        comparisonTab = dimension
        if finding != nil {rangeMode=false}
        if let finding { selectedFindingID = finding.id }
        else if comparison?.findings.contains(where: { $0.id == selectedFindingID && dimension.includes($0) }) != true {
            let candidates = comparison?.findings.filter(dimension.includes) ?? []
            selectedFindingID = (dimension == .text ? candidates.first { $0.dimension == "Texto" } : nil)?.id ?? candidates.first?.id
        }
        section = .comparison
    }
    func showEvidence(_ finding: Finding) {
        selectedFindingID = finding.id; evidenceDimension = finding.dimension; section = .evidence
    }
    func showSource(_ source: SourceEvidence, at location: Location) {
        let document: DocumentSnapshot? = switch source.side {
        case "A": leftDocument
        case "B": rightDocument
        default: reference
        }
        if let document, document.sha256 == source.sha256 { sourceSelection = SourceSelection(document: document, location: location) }
    }
}
