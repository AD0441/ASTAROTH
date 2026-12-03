import SwiftUI
import Charts
import AstarothCore
import AstarothAnalysis

struct ProjectDashboard: View {
    @Bindable var workspace: Workspace
    var body: some View {
        if workspace.comparison == nil { ProjectView(workspace: workspace) }
        else {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 7) {
                            HStack { Text("Resumen del proyecto").font(.largeTitle).fontWeight(.semibold); HelpButton(topic: .overview) }
                            Text("De la coincidencia a su fuente.").font(.title3).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button("Guardar…", action: workspace.save).disabled(workspace.busy != nil)
                    }
                    TextField("Nombre del proyecto", text: Binding(get: { workspace.project.name }, set: { value in workspace.rename(value) }))
                        .textFieldStyle(.roundedBorder).frame(maxWidth: 490).disabled(workspace.busy != nil)
                    if let time = workspace.project.lastRunAt { Text("Última comparación: \(time.formatted(date: .abbreviated, time: .shortened))").font(.caption).foregroundStyle(.secondary) }
                    DocumentPairSummary(workspace: workspace)
                    Divider()
                    if let comparison = workspace.comparison {
                        HStack { Text("Similitud textual y referencia").font(.title2).fontWeight(.semibold); HelpButton(topic: .text) }
                        TextMetricChart(comparison: comparison)
                        HStack {
                            Button("Revisar texto") { workspace.review(.text) }.buttonStyle(.borderedProminent)
                            Button("Todas las evidencias") { workspace.evidenceDimension = "Todas"; workspace.section = .evidence }
                        }
                    }
                    Divider()
                    HStack { Text("Análisis disponibles").font(.title2).fontWeight(.semibold); HelpButton(topic: .coverage) }
                    DimensionCoverageTable(workspace: workspace)
                    Text("Los recuentos son hallazgos registrados, no una medida de fuerza probatoria. Cada dimensión conserva su propio método y cobertura.").font(.caption).foregroundStyle(.secondary)
                    ProjectIssues(documents: workspace.project.documents, errors: workspace.project.errors)
                    Divider()
                    HStack {
                        Text("Simplicidad con impacto. Concéntrate en lo que vale la pena.").font(.caption).foregroundStyle(.secondary)
                        Spacer()
                        Menu("Exportar") { Button("Informe PDF…") { workspace.export("pdf") }; Button("Evidencias JSON…") { workspace.export("json") }; Button("Resumen CSV…") { workspace.export("csv") } }.disabled(workspace.busy != nil)
                    }
                }.padding(28).frame(maxWidth: 1040, alignment: .leading).frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}
struct DocumentPairSummary: View {
    let workspace: Workspace
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if workspace.subjects.count > 2 {
                PairSelectors(workspace: workspace)
                Button("Abrir matriz del corpus") { workspace.section = .matrix }
            }
            ForEach([workspace.leftDocument,workspace.rightDocument,workspace.reference].compactMap { $0 }) { document in
                HStack {
                    HStack(spacing: 6) { Text(document.role == .reference ? "Referencia" : workspace.leftDocument?.id == document.id ? "Documento A" : "Documento B").fontWeight(.medium); if document.role == .reference { HelpButton(topic: .reference) } }.frame(width: 130, alignment: .leading)
                    Text(document.name).lineLimit(2).textSelection(.enabled)
                    Spacer()
                    Text("\(document.bytes.count.formatted()) bytes").font(.caption).monospacedDigit().foregroundStyle(.secondary)
                    Button("Inspeccionar") { workspace.selectedDocument = document.id; workspace.section = .documents }
                }
            }
            if workspace.reference == nil {
                HStack {
                    Text("Sin referencia común").foregroundStyle(.secondary)
                    Button("Añadir referencia…") { workspace.chooseDocuments(role: .reference) }.disabled(workspace.busy != nil)
                }
            }
        }
    }
}
struct MetricChartDatum: Identifiable {
    let id: String
    let metric: TextMetric
}
struct TextMetricChart: View {
    let comparison: Comparison
    @Environment(\.colorScheme) private var scheme
    private var rows: [MetricChartDatum] {
        [MetricChartDatum(id: "Bruto", metric: comparison.raw)] + (comparison.adjusted.map { [MetricChartDatum(id: "Ajustado", metric: $0)] } ?? [])
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if rows.contains(where: { $0.metric.score != nil }) {
                Chart(rows) { row in
                    if let score = row.metric.score {
                        BarMark(x: .value("Jaccard", score), y: .value("Resultado", row.id), height: .fixed(18))
                            .foregroundStyle(scheme == .dark ? Color(red: 0.51, green: 0.71, blue: 0.77) : Color(red: 0.137, green: 0.29, blue: 0.376))
                            .accessibilityLabel(Text(row.id))
                            .accessibilityValue(Text("\(score.formatted(.percent.precision(.fractionLength(1)))), \(row.metric.shared) de \(row.metric.union) 3-gramas"))
                    }
                }
                .chartXScale(domain: 0.0...1.0)
                .chartYScale(domain: rows.map(\.id))
                .chartXAxis {
                    AxisMarks(values: [0.0, 0.25, 0.5, 0.75, 1.0]) { value in
                        AxisGridLine(); AxisTick()
                        AxisValueLabel { if let number = value.as(Double.self) { Text(number, format: .percent) } }
                    }
                }
                .frame(height: rows.count == 2 ? 120 : 88)
            }
            Grid(alignment: .leading, horizontalSpacing: 24, verticalSpacing: 9) {
                GridRow { Text("Resultado"); Text("Jaccard"); Text("Compartidos / unión") }.font(.caption).foregroundStyle(.secondary)
                ForEach(rows) { row in
                    GridRow {
                        Text(row.id).fontWeight(.medium)
                        Text(row.metric.score.map { $0.formatted(.percent.precision(.fractionLength(1))) } ?? "No disponible").monospacedDigit()
                        Text("\(row.metric.shared) / \(row.metric.union)").monospacedDigit()
                    }.accessibilityElement(children: .combine)
                }
            }
            Group {
                let a = comparison.raw.left == 0 ? nil : Double(comparison.raw.shared)/Double(comparison.raw.left)
                let b = comparison.raw.right == 0 ? nil : Double(comparison.raw.shared)/Double(comparison.raw.right)
                Text("Grupos de A presentes en B: " + (a.map { $0.formatted(.percent.precision(.fractionLength(1))) } ?? "No disponible"))
                Text("Grupos de B presentes en A: " + (b.map { $0.formatted(.percent.precision(.fractionLength(1))) } ?? "No disponible"))
                Text("Proporciones de grupos únicos de tres palabras; no porcentaje de palabras ni de autoría.").font(.caption).foregroundStyle(.secondary)
            }.font(.callout)
            if let adjusted = comparison.adjusted {
                Text("Referencia aplicada: se excluyeron \(adjusted.excludedLeft) 3-gramas de A y \(adjusted.excludedRight) de B.").font(.callout).foregroundStyle(.secondary)
            }
            Text("Jaccard de conjuntos de 3 palabras dentro de párrafos del cuerpo actual. Unión vacía: no disponible. La referencia ajusta solo texto; no identifica autoría ni significado.").font(.caption).foregroundStyle(.secondary)
        }
    }
}
struct DimensionCoverageTable: View {
    let workspace: Workspace
    private let dimensions = ReviewDimension.allCases.filter { $0 != .overview }
    var body: some View {
        Grid(alignment: .leading, horizontalSpacing: 18, verticalSpacing: 14) {
            GridRow { Text("Dimensión"); Text("Documento A"); Text("Documento B"); Text("Hallazgos"); Text("") }.font(.caption).foregroundStyle(.secondary)
            ForEach(dimensions) { dimension in
                GridRow {
                    HStack(spacing: 7) { Label(dimension.title, systemImage: dimension.icon); HelpButton(topic: .dimension(dimension)) }
                    CoverageCell(coverage: workspace.leftDocument.map { ReviewProjection.coverage(dimension, document: $0.parsed) })
                    CoverageCell(coverage: workspace.rightDocument.map { ReviewProjection.coverage(dimension, document: $0.parsed) })
                    Text((workspace.comparison?.findings.filter(dimension.includes).count ?? 0).formatted()).monospacedDigit()
                    Button("Revisar") { workspace.review(dimension) }.accessibilityLabel("Revisar \(dimension.title)")
                }
            }
        }
    }
}
struct CoverageCell: View {
    let coverage: ReviewCoverage?
    var body: some View {
        if let coverage {
            VStack(alignment: .leading, spacing: 3) {
                Text(coverage.state.title).font(.callout)
                Text("\(coverage.count) elementos\(coverage.partial ? " · parcial" : "")").font(.caption).foregroundStyle(.secondary)
            }.accessibilityElement(children: .combine)
        } else { Text("Sin documento").foregroundStyle(.secondary) }
    }
}
struct ProjectIssues: View {
    let documents: [DocumentSnapshot]
    let errors: [String]
    var body: some View {
        if documents.contains(where: { $0.parsed.issues.isEmpty == false }) || errors.isEmpty == false {
            VStack(alignment: .leading, spacing: 10) {
                Divider(); Label("Cobertura y problemas de lectura", systemImage: "info.circle").font(.headline)
                ForEach(documents) { document in
                    ForEach(Array(Set(document.parsed.issues)).sorted(), id: \.self) { issue in
                        Text(document.name + ": " + issue).font(.callout).foregroundStyle(.secondary)
                    }
                }
                ForEach(Array(Set(errors)).sorted(), id: \.self) { Text($0).font(.callout).foregroundStyle(.secondary) }
            }
        }
    }
}
