import SwiftUI
import AstarothCore
import AstarothAnalysis

struct ComparisonFileHeader: View {
    let workspace: Workspace
    private var swapProtected: Bool { workspace.project.activePair?.rangeComparison != nil || workspace.visualReport != nil }
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                fileMenu(side: "A", document: workspace.leftDocument)
                Button {
                    workspace.choosePair(left: workspace.rightDocument?.id, right: workspace.leftDocument?.id)
                } label: { Image(systemName: "arrow.left.arrow.right") }
                    .accessibilityLabel("Intercambiar documentos A y B").help(swapProtected ? "Intercambio desactivado para conservar el rango Excel o informe visual de este par." : "Intercambiar documentos A y B")
                    .disabled(!workspace.canCompare || swapProtected)
                fileMenu(side: "B", document: workspace.rightDocument)
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) { reference; Spacer(minLength: 0); coverage }
                VStack(alignment: .leading, spacing: 6) { reference; coverage }
            }
        }
    }
    private var reference: some View {
        HStack(spacing: 6) {
            Text("Referencia común:").foregroundStyle(.secondary)
            if let reference = workspace.reference {
                Button(reference.name) {
                    workspace.selectedDocument = reference.id; workspace.section = .documents
                }.buttonStyle(.link).lineLimit(1).truncationMode(.middle).help(reference.name)
            } else {
                Button("Añadir referencia…") { workspace.chooseDocuments(role: .reference) }.buttonStyle(.link).disabled(workspace.busy != nil)
            }
            HelpButton(topic: .reference)
        }.font(.caption)
    }
    @ViewBuilder private var coverage: some View {
        if workspace.passages?.partial == true || workspace.comparison?.spreadsheet?.partial == true {
            Label("Cobertura parcial", systemImage: "info.circle").font(.caption)
                .padding(.horizontal, 8).padding(.vertical, 4)
                .background(Color(nsColor: .controlBackgroundColor), in: Capsule())
        }
    }
    private func fileMenu(side: String, document: DocumentSnapshot?) -> some View {
        Menu {
            ForEach(workspace.subjects.filter { candidate in
                side == "A" || (candidate.id != workspace.leftDocument?.id && workspace.leftDocument?.canCompare(to: candidate) == true)
            }) { candidate in
                Button(candidate.name) {
                    workspace.choosePair(left: side == "A" ? candidate.id : workspace.leftDocument?.id,
                                         right: side == "B" ? candidate.id : workspace.rightDocument?.id)
                }.disabled(swapProtected && side == "A" && candidate.id == workspace.rightDocument?.id)
            }
            if let document {
                Divider()
                Button("Inspeccionar archivo") { workspace.selectedDocument = document.id; workspace.section = .documents }
            }
        } label: {
            HStack(spacing: 10) {
                DocumentFormatIcon(format: document?.format ?? "DOCX")
                VStack(alignment: .leading, spacing: 3) {
                    Text(side + " · " + (document?.name ?? "Seleccionar documento")).fontWeight(.semibold).lineLimit(1).truncationMode(.middle)
                    Text(document.map { $0.format + " · " + ByteCountFormatter.string(fromByteCount: Int64($0.bytes.count), countStyle: .file) } ?? "Sin archivo")
                        .font(.caption).foregroundStyle(.secondary)
                }.frame(maxWidth: .infinity, alignment: .leading)
            }.padding(11).contentShape(Rectangle())
        }.menuStyle(.button).buttonStyle(.plain).menuIndicator(.visible).reviewPanel()
            .accessibilityLabel("Documento " + side + ": " + (document?.name ?? "Sin archivo"))
            .help(document?.name ?? "Seleccionar documento").disabled(workspace.busy != nil)
    }
}

struct ComparisonMetricStrip: View {
    let workspace: Workspace
    var compact = false
    private var adjusted: Bool { workspace.reviewAdjusted && workspace.comparison?.adjusted != nil }
    var body: some View {
        if let comparison = workspace.comparison, comparison.spreadsheet == nil {
            if compact {
                DisclosureGroup {
                    VStack(alignment: .leading, spacing: 12) { wordCoverage; groupMetric(comparison) }
                } label: {
                    HStack(spacing: 12) {
                        Text(adjusted ? "Texto ajustado" : "Texto bruto").fontWeight(.medium)
                        if let report = workspace.textCoverage {
                            Text("A " + percent(adjusted ? report.left.adjustedScore : report.left.score) + " · B " + percent(adjusted ? report.right.adjustedScore : report.right.score)).monospacedDigit()
                        }
                        Spacer(minLength: 8)
                        Text("Grupos " + percent(adjusted ? comparison.adjusted?.score : comparison.raw.score)).monospacedDigit()
                    }.font(.caption)
                }.padding(12).reviewPanel()
            } else {
                HStack(spacing: 20) { wordCoverage; Divider().frame(height: 60); groupMetric(comparison) }
                    .padding(14).reviewPanel()
            }
        }
    }
    private func percent(_ value: Double?) -> String { value.map { $0.formatted(.percent.precision(.fractionLength(1))) } ?? "N/D" }
    private var wordCoverage: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack { Text("Texto compartido").font(.headline); HelpButton(topic: .wordCoverage) }
            if let report = workspace.textCoverage {
                coverageRow("A", report.left); coverageRow("B", report.right)
            } else { Text("Sin calcular").font(.caption).foregroundStyle(.secondary) }
        }.frame(minWidth: 220, maxWidth: .infinity, alignment: .leading)
    }
    private func coverageRow(_ label: String, _ coverage: WordCoverage) -> some View {
        let score = adjusted ? coverage.adjustedScore : coverage.score
        let base = adjusted ? coverage.adjustedDenominator : coverage.words
        let shared = adjusted ? coverage.sharedOutsideReference : coverage.sharedWords
        let reason = coverage.unavailableReason ?? (adjusted ? coverage.adjustedUnavailableReason : nil)
        return HStack(spacing: 9) {
            Text(label).font(.caption).fontWeight(.medium)
            Text(percent(score)).font(.callout).monospacedDigit().frame(width: 56, alignment: .trailing)
            if let score {
                GeometryReader { geometry in
                    Capsule().fill(Color.primary.opacity(0.08))
                        .overlay(alignment: .leading) {
                            Capsule().fill(.tint).frame(width: geometry.size.width * min(1, max(0, score)))
                        }
                }.frame(height: 6).accessibilityElement()
                    .accessibilityLabel("Texto compartido de " + label)
                    .accessibilityValue("\(shared ?? 0) de \(base ?? 0) palabras")
            } else { Text(reason == nil ? "Sin base comparable" : "No disponible").font(.caption).foregroundStyle(.secondary) }
        }.help(reason ?? "\(shared ?? 0) / \(base ?? 0) palabras. Esta base es distinta de la similitud por grupos.")
    }
    private func groupMetric(_ comparison: Comparison) -> some View {
        let metric = adjusted ? comparison.adjusted : comparison.raw
        return VStack(alignment: .leading, spacing: 6) {
            HStack { Text("Similitud por grupos").font(.headline); HelpButton(topic: .text) }
            HStack(alignment: .firstTextBaseline, spacing: 14) {
                Text(metric?.score.map { $0.formatted(.percent.precision(.fractionLength(1))) } ?? "N/D")
                    .font(.system(size: 25, weight: .semibold)).monospacedDigit()
                if let metric {
                    Text(metric.unavailableReason == nil ? "\(metric.shared) / \(metric.union) grupos" : "No disponible")
                        .font(.caption).foregroundStyle(.secondary).help(metric.unavailableReason ?? "Grupos compartidos / unión")
                }
            }
            HStack(spacing: 12) {
                Text("\(workspace.passages?.passages.count ?? 0) pasajes").font(.caption)
                Toggle("Ajustar por referencia", isOn: Binding(get: { adjusted }, set: { workspace.reviewAdjusted = $0 }))
                    .font(.caption).disabled(comparison.adjusted == nil)
            }
        }.frame(minWidth: 245, maxWidth: .infinity, alignment: .leading)
    }
}
