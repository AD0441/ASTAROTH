import SwiftUI
import AstarothCore

struct WorkspaceView: View {
    @Bindable var workspace: Workspace
    @Environment(\.colorScheme) private var colorScheme
    private var accent: Color { colorScheme == .dark ? Color(red: 0.51, green: 0.71, blue: 0.77) : Color(red: 0.137, green: 0.29, blue: 0.376) }
    var body: some View {
        GeometryReader { geometry in
        NavigationSplitView {
            VStack(spacing: 0) {
                BrandHeader()
                Divider()
                List(WorkspaceSection.allCases, selection: $workspace.section) { section in
                    Label(LocalizedStringKey(section.rawValue), systemImage: section.icon).tag(section)
                }.listStyle(.sidebar).font(.system(size: 13)).environment(\.defaultMinListRowHeight, 38)
                BrandFooter()
            }.frame(minHeight: 0, maxHeight: .infinity, alignment: .top)
                .navigationSplitViewColumnWidth(min: 190, ideal: 205, max: 245)
        } detail: {
            GeometryReader { detailGeometry in
            VStack(spacing: 0) {
                Group {
                    switch workspace.section ?? .project {
                    case .project: ProjectDashboard(workspace: workspace)
                    case .documents: DocumentsView(workspace: workspace)
                    case .comparison: ComparisonView(workspace: workspace)
                    case .evidence: EvidenceView(workspace: workspace)
                    case .notebook: NotebookView(workspace: workspace)
                    case .matrix: MatrixView(workspace: workspace)
                    }
                }.frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity, alignment: .topLeading).clipped()
                Divider()
                HStack(spacing: 10) {
                    if let busy = workspace.busy {
                        if let progress = workspace.progress {
                            ProgressView(value: progress).frame(width: 90).accessibilityLabel("Progreso por archivos")
                        } else { ProgressView().controlSize(.small).accessibilityLabel("Operación en curso") }
                        Text(busy).lineLimit(1)
                        Spacer()
                        if workspace.closing == false { Button("Cancelar", action: workspace.cancel).keyboardShortcut(.cancelAction) }
                    } else {
                        Image(systemName: workspace.errorMessage == nil ? "checkmark.circle.fill" : "info.circle").foregroundStyle(.tint).accessibilityHidden(true)
                        Text(workspace.message).lineLimit(2)
                        Spacer()
                        if workspace.reviewDraft?.modified == true { Button("Descartar borrador",action:workspace.discardReviewDraft) }
                        if workspace.dirty { Text("Sin guardar").foregroundStyle(.secondary) }
                        Button { workspace.export("pdf") } label: { Label("Exportar informe", systemImage: "square.and.arrow.down") }.buttonStyle(.borderedProminent).disabled(!workspace.hasExport || workspace.busy != nil)
                    }
                }.font(.caption).padding(.horizontal, 20).padding(.vertical, 10)
                    .background(Color(nsColor: .controlBackgroundColor))
            }.frame(width: detailGeometry.size.width, height: detailGeometry.size.height, alignment: .topLeading)
                .background(ReviewStyle.canvas)
                .navigationTitle(workspace.project.name)
                .toolbar {
                    ToolbarItemGroup {
                        Button { workspace.chooseDocuments(role: .subject) } label: { Label("Incorporar archivos", systemImage: "doc.badge.plus") }
                            .disabled(workspace.busy != nil || workspace.subjects.count >= CorpusBudget.subjects).help("Incorporar hasta 40 documentos (⌘I)")
                        Button(action: workspace.compare) { Label("Comparar", systemImage: "rectangle.split.2x1") }
                            .disabled(workspace.canCompare == false).help("Comparar los documentos (⌘R)")
                        Menu {
                            Button("Guardar proyecto…", action: workspace.save)
                            Divider()
                            Button("Informe PDF…") { workspace.export("pdf") }.disabled(!workspace.hasExport)
                            Button("Exportar evidencias JSON…") { workspace.export("json") }.disabled(!workspace.hasExport)
                            Button("Exportar resumen CSV…") { workspace.export("csv") }.disabled(workspace.comparison == nil && workspace.project.corpus == nil)
                        } label: { Label("Guardar y exportar", systemImage: "square.and.arrow.up") }.disabled(workspace.busy != nil)
                    }
                }
            }
        }
        .frame(width: geometry.size.width, height: geometry.size.height, alignment: .topLeading)
        .tint(accent)
        .alert("No se completó la operación", isPresented: Binding(get: { workspace.errorMessage != nil }, set: { if $0 == false { workspace.errorMessage = nil } })) {
            Button("Entendido", role: .cancel) { workspace.errorMessage = nil }
        } message: { Text(workspace.errorMessage ?? "") }
        .sheet(item: $workspace.sourceSelection) { selection in SourceView(selection: selection) }
        }
    }
}
struct BrandHeader: View {
    var body: some View {
        HStack(spacing: 10) {
            AstarothMark().stroke(style: StrokeStyle(lineWidth: 1.2, lineCap: .round, lineJoin: .round)).frame(width: 30, height: 30)
            Text("ASTAROTH").font(.system(size: 15, weight: .bold))
            Spacer(minLength: 0)
        }.foregroundStyle(.tint).padding(.horizontal, 18).padding(.vertical, 18).accessibilityElement(children: .combine)
    }
}
struct BrandFooter: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text("Creado por Sebastián Pastén F.").font(.system(size: 10)).foregroundStyle(.secondary)
            if let url = URL(string: "https://ko-fi.com/C0C51WQ1T0") { Link("Apoyar en Ko-fi", destination: url).font(.caption) }
        }.frame(maxWidth: .infinity, alignment: .leading).padding(16)
    }
}
struct ProjectView: View {
    @Bindable var workspace: Workspace
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                ReviewPageHeader(title: "Un proyecto, todas sus fuentes", subtitle: "Incorpora DOCX, PDF o XLSX para revisar lo que comparten desde sus originales.", topic: .overview) {
                    Button("Abrir proyecto…", action: workspace.open).disabled(workspace.busy != nil)
                }
                TextField("Nombre del proyecto", text: Binding(get: { workspace.project.name }, set: { value in workspace.rename(value) }))
                    .textFieldStyle(.roundedBorder).frame(maxWidth: 490).disabled(workspace.busy != nil)
                Divider()
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Label("Documentos para comparar", systemImage: "doc.on.doc").font(.headline)
                        Spacer(); Text("\(workspace.subjects.count) de 40").monospacedDigit().foregroundStyle(.secondary)
                    }
                    if workspace.subjects.isEmpty { Text("Selecciona los documentos que quieres revisar.").foregroundStyle(.secondary) }
                    ForEach(workspace.subjects) { document in ProjectDocumentRow(document: document, workspace: workspace) }
                    Button("Incorporar documentos…") { workspace.chooseDocuments(role: .subject) }
                        .disabled(workspace.subjects.count >= CorpusBudget.subjects || workspace.busy != nil)
                }
                Divider()
                VStack(alignment: .leading, spacing: 12) {
                    HStack { Label("Referencia común", systemImage: "doc.text.magnifyingglass").font(.headline); HelpButton(topic: .reference) }
                    if let reference = workspace.reference { ProjectDocumentRow(document: reference, workspace: workspace) }
                    else {
                        Text("Opcional. Usa la plantilla, guía o instrumento que compartan los trabajos. El ajuste descuenta solo coincidencias textuales de 3 palabras.")
                            .foregroundStyle(.secondary).frame(maxWidth: 660, alignment: .leading)
                        Button("Incorporar referencia…") { workspace.chooseDocuments(role: .reference) }.disabled(workspace.busy != nil)
                    }
                }
                if workspace.subjects.count >= 2 { PairSelectors(workspace: workspace) }
                HStack {
                    Button("Calcular matriz", action: workspace.analyzeCorpus).disabled(workspace.subjects.count < 2 || workspace.busy != nil)
                    Button("Comparar documentos", action: workspace.compare).buttonStyle(.borderedProminent).disabled(workspace.canCompare == false)
                    Button("Abrir proyecto…", action: workspace.open).disabled(workspace.busy != nil)
                }
                Divider()
                Label("Las coincidencias orientan la revisión humana. No establecen copia, autoría ni infracción académica.", systemImage: "info.circle")
                    .font(.callout).foregroundStyle(.secondary).frame(maxWidth: 680, alignment: .leading)
                if workspace.project.errors.isEmpty == false {
                    DisclosureGroup("Problemas registrados (\(workspace.project.errors.count))") {
                        ForEach(Array(Set(workspace.project.errors)).sorted(), id: \.self) { error in Text(error).font(.callout).textSelection(.enabled) }
                    }
                }
                ReviewNotice(text: "Procesamiento local · originales conservados · sin servicios externos")
            }.padding(28).frame(maxWidth: 880, alignment: .leading).frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
struct ProjectDocumentRow: View {
    let document: DocumentSnapshot
    let workspace: Workspace
    var body: some View {
        HStack {
            DocumentFormatIcon(format: document.format)
            VStack(alignment: .leading, spacing: 3) {
                Text(document.name).lineLimit(1)
                Text("\(document.format) · \(document.bytes.count.formatted()) bytes · \(document.parsed.issues.isEmpty ? "Inspeccionado" : "Cobertura parcial")").font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Button("Inspeccionar") { workspace.selectedDocument = document.id; workspace.section = .documents }
            Button(role: .destructive) { workspace.remove(document.id) } label: { Image(systemName: "minus.circle") }
                .buttonStyle(.borderless).help("Quitar del proyecto").accessibilityLabel("Quitar \(document.name)")
                .disabled(workspace.busy != nil)
        }
    }
}
