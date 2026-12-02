import SwiftUI
import AstarothCore

struct ComparisonView: View {
    let workspace: Workspace
    var body: some View {
        if let comparison = workspace.project.comparison {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Text("Comparación de documentos").font(.largeTitle).fontWeight(.semibold)
                    VStack(alignment: .leading, spacing: 8) {
                        LabeledContent("Documento A", value: workspace.subjects.first?.name ?? "")
                        LabeledContent("Documento B", value: workspace.subjects.dropFirst().first?.name ?? "")
                        LabeledContent("Identidad binaria", value: comparison.binaryEqual ? "Mismos bytes adquiridos" : "Archivos binariamente distintos")
                    }
                    Divider()
                    Text("Similitud textual").font(.title2).fontWeight(.semibold)
                    Text("Jaccard de conjuntos de secuencias de 3 palabras, dentro de cada párrafo del cuerpo actual. No mide autoría ni significado.")
                        .foregroundStyle(.secondary)
                    MetricRow(title: "Resultado bruto", metric: comparison.raw)
                    if let adjusted = comparison.adjusted {
                        Divider()
                        MetricRow(title: "Ajustado por referencia", metric: adjusted)
                        Text("Referencia: \(workspace.reference?.name ?? "") · Excluidos \(adjusted.excludedLeft) 3-gramas de A y \(adjusted.excludedRight) de B.").font(.callout).foregroundStyle(.secondary)
                    } else {
                        Text("Sin referencia. Puedes incorporar una plantilla desde Proyecto y volver a comparar.").font(.callout).foregroundStyle(.secondary)
                    }
                    Text("Una unión vacía se muestra como no disponible, también cuando el texto es demasiado corto o toda la coincidencia queda cubierta por la referencia.").font(.caption).foregroundStyle(.secondary)
                    Divider()
                    Text("Evidencias para revisar").font(.title2).fontWeight(.semibold)
                    LabeledContent("Hallazgos registrados", value: comparison.findings.count.formatted())
                    Text("Texto, diferencias, estructura, metadatos, identificadores y recursos según disponibilidad. Cada hallazgo conserva fuentes, método, cobertura y límites.").foregroundStyle(.secondary)
                    Button("Revisar evidencias") { workspace.section = .evidence }.buttonStyle(.borderedProminent)
                    Divider()
                    ForEach(comparison.limitations, id: \.self) { Text($0).font(.callout).foregroundStyle(.secondary) }
                }.padding(28).frame(maxWidth: 850, alignment: .leading).frame(maxWidth: .infinity, alignment: .leading)
            }
        } else {
            ContentUnavailableView {
                Label("Prepara una comparación", systemImage: "rectangle.split.2x1")
            } description: { Text("Necesitas dos DOCX. La referencia común es opcional.") }
            actions: { Button("Ir a Proyecto") { workspace.section = .project } }
        }
    }
}
struct MetricRow: View {
    let title: String
    let metric: TextMetric
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(title).font(.headline); Spacer()
                Text(metric.score.map { $0.formatted(.percent.precision(.fractionLength(1))) } ?? "No disponible").font(.title2).monospacedDigit()
            }
            LabeledContent("3-gramas compartidos / unión", value: "\(metric.shared) / \(metric.union)").monospacedDigit()
            Text("Conjuntos únicos: A \(metric.left) · B \(metric.right)").font(.caption).foregroundStyle(.secondary)
        }
    }
}
struct EvidenceView: View {
    let workspace: Workspace
    @State private var selected: String?
    @State private var query = ""
    @State private var dimension = "Todas"
    private var findings: [Finding] {
        (workspace.project.comparison?.findings ?? []).filter { (dimension == "Todas" || $0.dimension == dimension) && (query.isEmpty || $0.description.localizedCaseInsensitiveContains(query) || $0.dimension.localizedCaseInsensitiveContains(query)) }
    }
    private var dimensions: [String] { ["Todas"] + Set(workspace.project.comparison?.findings.map(\.dimension) ?? []).sorted() }
    var body: some View {
        if workspace.project.comparison == nil {
            ContentUnavailableView("Aún no hay evidencias", systemImage: "list.bullet.rectangle", description: Text("Compara dos documentos para generar hallazgos revisables."))
        } else {
            VStack(spacing: 0) {
                HStack {
                    Picker("Dimensión", selection: $dimension) { ForEach(dimensions, id: \.self) { Text($0).tag($0) } }.frame(maxWidth: 310)
                    TextField("Buscar hallazgos", text: $query).textFieldStyle(.roundedBorder)
                    Text("\(findings.count)").monospacedDigit().foregroundStyle(.secondary).accessibilityLabel("\(findings.count) hallazgos visibles")
                }.padding(16)
                Divider()
                HSplitView {
                    List(findings, selection: $selected) { finding in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(finding.dimension).font(.caption).foregroundStyle(.secondary)
                            Text(finding.description).lineLimit(3)
                        }.padding(.vertical, 5).tag(finding.id)
                    }.frame(minWidth: 240, idealWidth: 300, maxWidth: 370)
                    if let finding = findings.first(where: { $0.id == selected }) ?? findings.first {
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
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(finding.description).font(.title2).fontWeight(.semibold).textSelection(.enabled)
                Text(finding.dimension).foregroundStyle(.secondary)
                Text("Hecho observado").font(.headline)
                Text(finding.rule).font(.callout)
                Divider()
                ForEach(finding.sources, id: \.side) { source in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(source.side).font(.headline)
                        Text(source.value).textSelection(.enabled)
                        Text("SHA-256 " + source.sha256).font(.system(.caption, design: .monospaced)).textSelection(.enabled)
                        ForEach(source.locations, id: \.self) { location in
                            Button { workspace.showSource(source, at: location) } label: {
                                Label(location.part + (location.tokenStart.map { " · token \($0 + 1)" } ?? ""), systemImage: "doc.text.magnifyingglass")
                            }.buttonStyle(.link).help(location.label)
                        }
                    }
                }
                Divider()
                Text("Método y cobertura").font(.headline)
                Text(finding.method).textSelection(.enabled)
                LabeledContent("Resultado / denominador", value: "\(finding.numerator) / \(finding.denominator)")
                Text(finding.coverage).font(.callout).foregroundStyle(.secondary)
                Text("Límites y alternativas").font(.headline)
                Text(finding.limitations).font(.callout).foregroundStyle(.secondary)
                Text("Evidencia " + finding.id).font(.system(.caption2, design: .monospaced)).foregroundStyle(.secondary).textSelection(.enabled)
            }.padding(24).frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
