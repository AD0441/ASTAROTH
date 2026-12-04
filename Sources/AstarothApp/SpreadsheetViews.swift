import SwiftUI
import AstarothCore
import AstarothAnalysis

struct SpreadsheetMetricsView:View {
    let metrics:SpreadsheetMetrics
    let workspace:Workspace
    private var adjusted:Bool {workspace.reviewAdjusted && metrics.adjustedValues != nil}
    var body:some View {
        VStack(alignment:.leading,spacing:12) {
            HStack { Text("Coincidencias Excel").font(.title2).fontWeight(.semibold);HelpButton(topic:.spreadsheet);Spacer();Toggle("Ajustar por referencia",isOn:Binding(get:{adjusted},set:{workspace.reviewAdjusted=$0})).disabled(metrics.adjustedValues == nil) }
            Grid(alignment:.leading,horizontalSpacing:20,verticalSpacing:8) {
                GridRow { Text("Método");Text("Coincidencia de grupos");Text("Compartidos / unión");Text("Excluidos A / B") }.font(.caption)
                row("Valores guardados",adjusted ? metrics.adjustedValues:metrics.values)
                row("Fórmulas exactas",adjusted ? metrics.adjustedFormulas:metrics.formulas)
                row("Patrones de referencias locales",adjusted ? metrics.adjustedShifted:metrics.shifted)
            }
            Text("Valores incluyen cachés que pueden estar desactualizadas. No se recalcula. Los patrones A1 conservan anclajes y desplazamientos; no prueban equivalencia matemática.").font(.caption)
            Text("Fuera del método de patrones locales: A \(metrics.unsupportedFormulasLeft), B \(metrics.unsupportedFormulasRight) fórmulas. \(metrics.partial ? "Cobertura parcial: revisa las incidencias del libro.":"Sin incidencias dentro del alcance declarado.")").font(.caption)
        }.foregroundStyle(.primary)
    }
    private func row(_ name:String,_ value:TextMetric?)->some View {
        GridRow {
            Text(name)
            Text(value?.score.map {$0.formatted(.percent.precision(.fractionLength(1)))} ?? "N/D").monospacedDigit()
            Text(value.map {"\($0.shared) / \($0.union)"} ?? "No disponible").monospacedDigit()
            Text(value.map {"\($0.excludedLeft) / \($0.excludedRight)"} ?? "—").monospacedDigit()
        }
    }
}
struct SpreadsheetComparisonView:View {
    @Bindable var workspace:Workspace
    private var findings:[Finding] { workspace.comparison?.findings.filter { ReviewDimension.spreadsheet.includes($0) } ?? [] }
    private var selection:Binding<String?> { Binding(get:{findings.first { $0.id==workspace.selectedFindingID }?.id ?? findings.first?.id},set:{value in if workspace.commitReviewDraft() {workspace.selectedFindingID=value;workspace.reviewDraft=nil} }) }
    var body:some View {
        VStack(alignment:.leading,spacing:0) {
            Picker("Revisión Excel",selection:$workspace.rangeMode) {Text("Evidencias").tag(false);Text("Comparar rangos").tag(true)}.pickerStyle(.segmented).fixedSize().padding(.vertical,8)
            if workspace.rangeMode {SpreadsheetRangeView(workspace:workspace)}
            else {evidence}
        }
    }
    private var evidence:some View {
        VStack(alignment:.leading,spacing:8) {
            if let metrics=workspace.comparison?.spreadsheet {
                DisclosureGroup("Coincidencias de valores, fórmulas y patrones") {SpreadsheetMetricsView(metrics:metrics,workspace:workspace)}.padding(.horizontal,20).padding(.vertical,6)
            }
            if findings.isEmpty { ContentUnavailableView("Sin coincidencias Excel retenidas",systemImage:"tablecells",description:Text("Revisa los valores y fórmulas originales en Documentos. N/D y cero tienen significados distintos.")) }
            else {
                HSplitView {
                    List(findings,selection:selection) { finding in
                        VStack(alignment:.leading,spacing:5) {
                            Text(finding.dimension).font(.caption)
                            Text(finding.sources.first?.occurrences?.first?.value ?? finding.sources.first?.value ?? finding.description).lineLimit(3)
                        }.tag(finding.id).padding(.vertical,5)
                    }.frame(minWidth:170,idealWidth:215,maxWidth:280)
                    if let finding=findings.first(where:{$0.id==workspace.selectedFindingID}) ?? findings.first { FindingDetail(finding:finding,workspace:workspace).frame(minWidth:350) }
                }
            }
        }.foregroundStyle(.primary)
    }
}
struct SpreadsheetCellsView:View {
    let document:DocumentSnapshot
    let showSource:(Location)->Void
    @State private var sheetID=""
    @State private var query=""
    @State private var shown:[SpreadsheetCell]=[]
    @State private var total=0
    private var sheets:[SpreadsheetSheet] { document.parsed.workbook?.sheets ?? [] }
    private var sheet:SpreadsheetSheet? { sheets.first { $0.part==sheetID } ?? sheets.first }
    var body:some View {
        VStack(alignment:.leading,spacing:12) {
            HStack {
                Picker("Hoja",selection:$sheetID) { ForEach(sheets) { Text($0.name+" · "+$0.state).tag($0.part) } }
                HelpButton(topic:.spreadsheet)
            }
            TextField("Buscar dirección, valor o fórmula",text:$query).textFieldStyle(.roundedBorder)
            Text("Valores originales y cachés sin recalcular. Sistema de fechas \(document.parsed.workbook?.date1904 == true ? "1904":"1900"); números conservados sin convertirlos en fechas.").font(.caption)
            Table(shown) {
                TableColumn("Celda",value:\.address).width(min:60,ideal:75)
                TableColumn("Valor guardado") { Text(String(($0.value ?? "Sin valor legible").prefix(2000))).lineLimit(3).textSelection(.enabled) }
                TableColumn("Fórmula original") { Text(String(($0.formula ?? "Sin fórmula").prefix(2000))).lineLimit(3).textSelection(.enabled) }
                TableColumn("Detalle") { cell in Text(SpreadsheetCellLabel.detail(cell)).font(.caption).help(SpreadsheetCellLabel.detail(cell)) }
                TableColumn("") { cell in Button("Origen") { showSource(cell.source) } }.width(65)
            }.frame(height:380)
            Text("\(shown.count) de \(total) celdas coincidentes visibles; hasta 1000 filas y 2000 caracteres por campo. El proyecto conserva lo extraído y el origen permite leer el XML.").font(.caption)
            if let sheet { Text("Dimensión declarada: \(sheet.dimension ?? "no registrada") · \(sheet.mergedRanges.count) rangos combinados.").font(.caption)
                DisclosureGroup("Rangos y nombres definidos") {
                    ForEach(sheet.mergedRanges,id:\.self) { Text($0).font(.system(.caption,design:.monospaced)) }
                    ForEach(document.parsed.workbook?.definedNames ?? [],id:\.self) { Text($0).font(.system(.caption,design:.monospaced)) }
                }
            }
        }.foregroundStyle(.primary).onAppear { if sheetID.isEmpty {sheetID=sheets.first?.part ?? ""} }
            .task(id:(sheet?.part ?? "")+"|"+query) {
                do { let result=try await SpreadsheetSearch.cells(sheet?.cells ?? [],query:query);try Task.checkCancellation();shown=result.shown;total=result.total } catch is CancellationError {} catch {}
            }
    }
}
