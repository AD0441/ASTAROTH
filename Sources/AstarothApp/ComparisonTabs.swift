import SwiftUI
import AstarothCore
import AstarothAnalysis

struct ComparisonView: View {
    @Bindable var workspace: Workspace
    @State private var readingMode = "Coincidencias"
    @State private var hideReference = false
    @State private var previewSide = "A"
    private var visiblePassages: [MatchedPassage] {
        (workspace.passages?.passages ?? []).filter { !hideReference || !$0.allGramsInReference }
    }
    private var selectedPassage: MatchedPassage? {
        visiblePassages.first { $0.id == workspace.selectedPassageID } ?? visiblePassages.first
    }
    var body: some View {
        if let comparison = workspace.comparison, let left = workspace.leftDocument, let right = workspace.rightDocument {
            GeometryReader { geometry in
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 8) {
                    ReviewPageHeader(title: "Comparación de documentos", subtitle: comparison.spreadsheet == nil ? "Texto compartido y fuentes verificables" : "Valores, fórmulas y fuentes verificables", topic: .dimension(workspace.comparisonTab)) { EmptyView() }
                    ComparisonFileHeader(workspace: workspace)
                }.padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 12)
                if workspace.comparisonTab == .text {
                    let hasInspector = geometry.size.width >= 960 && geometry.size.height >= 640 && readingMode == "Coincidencias" && selectedPassage != nil
                    HStack(alignment: .top, spacing: 14) {
                        VStack(alignment: .leading, spacing: 10) {
                            ComparisonMetricStrip(workspace: workspace, compact: geometry.size.height < 640)
                            analysisPicker(left: left, right: right)
                            PassageComparisonView(workspace: workspace, hideReference: $hideReference, mode: $readingMode, previewSide: $previewSide, includePreview: !hasInspector)
                                .frame(minHeight: 0, maxHeight: .infinity)
                        }.frame(minWidth: 0, maxWidth: .infinity)
                        if hasInspector, let selectedPassage {
                            PassagePreview(workspace: workspace, passage: selectedPassage, side: $previewSide)
                                .frame(width: min(360, geometry.size.width * 0.31)).reviewPanel()
                        }
                    }.padding(.horizontal, 20).padding(.bottom, 16)
                } else {
                VStack(alignment: .leading, spacing: 10) {
                    ComparisonMetricStrip(workspace: workspace, compact: geometry.size.height < 640)
                    analysisPicker(left: left, right: right)
                    if workspace.comparisonTab != .text { Text(workspace.comparisonTab.scope).font(.caption).foregroundStyle(.secondary) }
                }.padding(20)
                Divider()
                Group {
                    switch workspace.comparisonTab {
                    case .spreadsheet: SpreadsheetComparisonView(workspace:workspace)
                    case .overview: ComparisonOverview(workspace: workspace, comparison: comparison)
                    case .text: EmptyView()
                    case .structure: StructureComparison(workspace: workspace, left: left, right: right)
                    case .metadata: MetadataComparison(workspace: workspace, left: left, right: right)
                    case .identifiers: IdentifierComparison(workspace: workspace, left: left, right: right)
                    case .resources: ResourceComparison(workspace: workspace, left: left, right: right)
                    case .editing: EditingComparison(workspace: workspace, left: left, right: right)
                    }
                }.frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            }
        } else {
            ContentUnavailableView {
                Label("Prepara una comparación", systemImage: "rectangle.split.2x1")
            } description: { Text("Necesitas dos DOCX/PDF o dos XLSX. La referencia común es opcional.") }
            actions: { Button("Ir a Proyecto") { workspace.section = .project } }
        }
    }
    private func analysisPicker(left: DocumentSnapshot, right: DocumentSnapshot) -> some View {
        let dimensions = ReviewProjection.dimensions(for: left.parsed.pdf != nil ? left.parsed : right.parsed.pdf != nil ? right.parsed : left.parsed)
        return ViewThatFits(in: .horizontal) {
            Picker("Análisis", selection: $workspace.comparisonTab) {
                ForEach(dimensions) { Text($0 == .text ? "Coincidencias" : $0.title).tag($0) }
            }.pickerStyle(.segmented).labelsHidden().fixedSize(horizontal: true, vertical: false)
            Picker("Análisis", selection: $workspace.comparisonTab) {
                ForEach(dimensions) { Text($0 == .text ? "Coincidencias" : $0.title).tag($0) }
            }.pickerStyle(.menu).frame(maxWidth: 300)
        }
    }
}
struct ComparisonOverview: View {
    let workspace: Workspace
    let comparison: Comparison
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                ReviewNotice(text: "Identidad, cobertura y métodos del par activo. Los archivos y la referencia se seleccionan en la cabecera.")
                HStack { LabeledContent("Identidad binaria", value: comparison.binaryEqual ? "Mismos bytes adquiridos" : "Archivos binariamente distintos"); HelpButton(topic: .identity) }
                Divider()
                if let metrics=comparison.spreadsheet { SpreadsheetMetricsView(metrics:metrics,workspace:workspace) }
                else { TextCoverageView(workspace:workspace,compact:false);Text("Similitud textual").font(.title2).fontWeight(.semibold);TextMetricChart(comparison:comparison) }
                Divider()
                DimensionCoverageTable(workspace: workspace)
                ProjectIssues(documents: workspace.project.documents, errors: workspace.project.errors)
                Divider()
                ForEach(comparison.limitations, id: \.self) { Text($0).font(.callout).foregroundStyle(.secondary) }
            }.padding(24).frame(maxWidth: 1040, alignment: .leading).frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
struct FragmentComparison: View {
    @Bindable var workspace: Workspace
    let dimension: ReviewDimension
    private var findings: [Finding] { workspace.comparison?.findings.filter(dimension.includes) ?? [] }
    private var selection: Finding? { findings.first { $0.id == workspace.selectedFindingID } ?? findings.first }
    var body: some View {
        if findings.isEmpty {
            ContentUnavailableView("Sin hallazgos registrados en esta dimensión", systemImage: dimension.icon, description: Text("Consulta la cobertura. Esto no establece ausencia de reutilización o cambios."))
        } else {
            HSplitView {
                List(findings, selection: $workspace.selectedFindingID) { finding in
                    VStack(alignment: .leading, spacing: 5) {
                        Text(finding.dimension).font(.caption).foregroundStyle(.secondary)
                        Text(finding.description).lineLimit(4)
                    }.padding(.vertical, 5).tag(finding.id)
                }.frame(minWidth: 180, idealWidth: 225, maxWidth: 300)
                if let finding = selection {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 18) {
                            HStack {
                                Text(finding.description).font(.headline).textSelection(.enabled)
                                HelpButton(topic: .finding(finding.dimension))
                                Spacer(); Button("Ficha de evidencia") { workspace.showEvidence(finding) }
                            }
                            ViewThatFits(in: .horizontal) {
                                HStack(alignment: .top, spacing: 18) { fragment("A", finding); Divider(); fragment("B", finding) }.frame(minWidth: 520)
                                VStack(alignment: .leading, spacing: 20) { fragment("A", finding); Divider(); fragment("B", finding) }
                            }
                            if finding.sources.contains(where: { $0.side == "Referencia" }) {
                                DisclosureGroup("La referencia contiene esta coincidencia · excluida del ajuste textual") { fragment("Referencia", finding) }
                            }
                            Divider()
                            Text("Cobertura").font(.headline); Text(finding.coverage).font(.callout).foregroundStyle(.secondary)
                            Text(finding.limitations).font(.caption).foregroundStyle(.secondary)
                        }.padding(20).frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
        }
    }
    private func fragment(_ side: String, _ finding: Finding) -> some View {
        let doc = side == "A" ? workspace.leftDocument : side == "B" ? workspace.rightDocument : workspace.reference
        let source = finding.sources.first { $0.side == side }
        return FragmentPane(side: side, document: doc, source: source, workspace: workspace).id(finding.id + side)
    }
}
struct FragmentPane: View {
    let side: String
    let document: DocumentSnapshot?
    let source: SourceEvidence?
    let workspace: Workspace
    @State private var excerpt: SourceExcerpt?
    @State private var problem: String?
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(side).font(.headline)
            if let document { Text(document.name).font(.callout).foregroundStyle(.secondary).lineLimit(2) }
            if let source {
                if let location = source.locations.first {
                    if let start = location.tokenStart { Text("Rango señalado: tokens \(start + 1)…\(start + (location.tokenCount ?? 1))").font(.caption).foregroundStyle(.secondary) }
                    if let match = excerpt?.match { Text(match).fontWeight(.semibold).textSelection(.enabled).padding(10).background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 6)) }
                    Text(excerpt?.text ?? problem ?? "Cargando fragmento…").textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading)
                    if excerpt?.abbreviated == true { Text("Contexto abreviado alrededor del rango; el original permanece intacto.").font(.caption).foregroundStyle(.secondary) }
                    Button("Abrir origen") { workspace.showSource(source, at: location) }.buttonStyle(.link)
                    Text(location.part).font(.caption).foregroundStyle(.secondary)
                }
            } else {
                Text("Este hallazgo no señala un fragmento en este documento. No se ha inferido una alineación con otro párrafo.").font(.callout).foregroundStyle(.secondary)
            }
        }.frame(maxWidth: .infinity, alignment: .leading)
            .task {
                guard let document, let source else { return }
                let location = source.locations.first
                let text = location.flatMap { ReviewProjection.segment(at: $0, document: document.parsed)?.text } ?? source.value
                do {
                    let value = try await SourceContext.load(text, tokenStart: location?.tokenStart, tokenCount: location?.tokenCount)
                    try Task.checkCancellation(); excerpt = value
                } catch is CancellationError { } catch { problem = error.localizedDescription }
            }
    }
}
