import SwiftUI
import AstarothCore
import AstarothAnalysis

struct EvidenceView: View {
    @Bindable var workspace: Workspace
    @State private var query = ""
    private var findings: [Finding] {
        (workspace.comparison?.findings ?? []).filter { (workspace.evidenceDimension == "Todas" || $0.dimension == workspace.evidenceDimension) && (query.isEmpty || $0.description.localizedCaseInsensitiveContains(query) || $0.dimension.localizedCaseInsensitiveContains(query)) }
    }
    private var dimensions: [String] { ["Todas"] + Set(workspace.comparison?.findings.map(\.dimension) ?? []).sorted() }
    var body: some View {
        if workspace.comparison == nil {
            ContentUnavailableView("Aún no hay evidencias", systemImage: "list.bullet.rectangle", description: Text("Compara dos documentos para generar hallazgos revisables."))
        } else {
            VStack(spacing: 14) {
                ReviewPageHeader(title: "Evidencias", subtitle: "Hallazgos y ubicaciones verificables del par activo", topic: .evidence) { EmptyView() }
                HStack {
                    Picker("Dimensión", selection: $workspace.evidenceDimension) { ForEach(dimensions, id: \.self) { Text($0).tag($0) } }.frame(maxWidth: 310)
                    TextField("Buscar hallazgos", text: $query).textFieldStyle(.roundedBorder)
                    Text("\(findings.count)").monospacedDigit().foregroundStyle(.secondary).accessibilityLabel("\(findings.count) hallazgos visibles")
                }

                HSplitView {
                    List(findings, selection: $workspace.selectedFindingID) { finding in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(finding.dimension).font(.caption).foregroundStyle(.secondary)
                            Text(finding.description).lineLimit(3)
                        }.padding(.vertical, 5).tag(finding.id)
                    }.listStyle(.inset).frame(minWidth: 190, idealWidth: 255, maxWidth: 320)
                    if let finding = findings.first(where: { $0.id == workspace.selectedFindingID }) ?? findings.first {
                        FindingDetail(finding: finding, workspace: workspace).frame(minWidth: 330)
                    } else {
                        ContentUnavailableView("Sin resultados", systemImage: "magnifyingglass", description: Text("Prueba otra búsqueda o dimensión."))
                    }
                }.reviewPanel()
            }.padding(20)
        }
    }
}
struct FindingDetail:View {
    let finding:Finding
    let workspace:Workspace
    private var title:String {finding.dimension=="Referencias Excel" ? "Mismo patrón de fórmula":finding.description}
    var body:some View {
        ScrollView {
            VStack(alignment:.leading,spacing:16) {
                HStack(alignment:.top) {Text(title).font(.title2).fontWeight(.semibold).textSelection(.enabled);HelpButton(topic:.finding(finding.dimension))}
                Text(finding.rule).font(.caption)
                EvidenceSourcePanels(sources:finding.sources,workspace:workspace)
                if let context=workspace.makeReviewContext(finding.id,title:finding.description) {Divider();AnnotationEditor(workspace:workspace,context:context)}
                DisclosureGroup("Método, cobertura y límites") {
                    VStack(alignment:.leading,spacing:8) {
                        Text(finding.method).textSelection(.enabled)
                        Text("Resultado / denominador: \(finding.numerator) / \(finding.denominator)")
                        Text(finding.coverage);Text(finding.limitations)
                        Text("Evidencia "+finding.id).font(.system(.caption,design:.monospaced)).textSelection(.enabled)
                    }.font(.callout).padding(.vertical,8)
                }
            }.padding(20).frame(maxWidth:.infinity,alignment:.leading)
        }
    }
}
