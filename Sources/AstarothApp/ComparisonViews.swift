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
            VStack(spacing: 0) {
                HStack {
                    Picker("Dimensión", selection: $workspace.evidenceDimension) { ForEach(dimensions, id: \.self) { Text($0).tag($0) } }.frame(maxWidth: 310)
                    TextField("Buscar hallazgos", text: $query).textFieldStyle(.roundedBorder)
                    Text("\(findings.count)").monospacedDigit().foregroundStyle(.secondary).accessibilityLabel("\(findings.count) hallazgos visibles")
                }.padding(16)
                Divider()
                HSplitView {
                    List(findings, selection: $workspace.selectedFindingID) { finding in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(finding.dimension).font(.caption).foregroundStyle(.secondary)
                            Text(finding.description).lineLimit(3)
                        }.padding(.vertical, 5).tag(finding.id)
                    }.frame(minWidth: 240, idealWidth: 300, maxWidth: 370)
                    if let finding = findings.first(where: { $0.id == workspace.selectedFindingID }) ?? findings.first {
                        FindingDetail(finding: finding, workspace: workspace).frame(minWidth: 350)
                    } else {
                        ContentUnavailableView("Sin resultados", systemImage: "magnifyingglass", description: Text("Prueba otra búsqueda o dimensión."))
                    }
                }
            }
        }
    }
}
struct FindingDetail: View {
    let finding: Finding
    let workspace: Workspace
    private func document(for source:SourceEvidence)->DocumentSnapshot? {
        let doc=source.side=="A" ? workspace.leftDocument:source.side=="B" ? workspace.rightDocument:workspace.reference
        return doc?.sha256==source.sha256 ? doc:nil
    }
    private func locationCaption(_ location:Location)->String {
        if location.path.contains("!"),let range=location.path.range(of:" · /{",options:.backwards) { return String(location.path[..<range.lowerBound])+" · "+location.part }
        return location.part+(location.tokenStart.map {" · token \($0+1)"} ?? "")
    }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(finding.description).font(.title2).fontWeight(.semibold).textSelection(.enabled)
                HStack { Text(finding.dimension).foregroundStyle(.secondary); HelpButton(topic: .finding(finding.dimension)) }
                Text("Hecho observado").font(.headline)
                Text(finding.rule).font(.callout)
                Divider()
                ForEach(finding.sources, id: \.side) { source in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(source.side+(document(for:source).map {" · "+$0.name} ?? "")).font(.headline)
                        Text(source.value).textSelection(.enabled)
                        Text("SHA-256 " + source.sha256).font(.system(.caption, design: .monospaced)).textSelection(.enabled)
                        if let occurrences=source.occurrences {
                            ForEach(occurrences) { occurrence in
                                VStack(alignment:.leading,spacing:5) {
                                    Text(locationCaption(occurrence.location)).font(.caption).fontWeight(.medium)
                                    Text(occurrence.value).textSelection(.enabled)
                                    Button("Abrir esta celda") { workspace.showSource(source,at:occurrence.location) }.buttonStyle(.link)
                                }.foregroundStyle(.primary)
                            }
                        }
                        ForEach(source.locations.filter { location in source.occurrences?.contains { $0.location==location } != true }, id: \.self) { location in
                            Button { workspace.showSource(source, at: location) } label: {
                                Label(locationCaption(location), systemImage: "doc.text.magnifyingglass")
                            }.buttonStyle(.link).help(location.label)
                        }
                    }
                }
                Divider()
                HStack { Text("Método y cobertura").font(.headline); HelpButton(topic: .coverage) }
                Text(finding.method).textSelection(.enabled)
                LabeledContent("Resultado / denominador", value: "\(finding.numerator) / \(finding.denominator)")
                Text(finding.coverage).font(.callout).foregroundStyle(.secondary)
                Text("Límites y alternativas").font(.headline)
                Text(finding.limitations).font(.callout).foregroundStyle(.secondary)
                if let context=workspace.makeReviewContext(finding.id,title:finding.description) { Divider(); AnnotationEditor(workspace:workspace,context:context) }
                Text("Evidencia " + finding.id).font(.system(.caption2, design: .monospaced)).foregroundStyle(.secondary).textSelection(.enabled)
            }.padding(24).frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
