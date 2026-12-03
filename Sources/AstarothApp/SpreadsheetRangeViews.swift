import SwiftUI
import AstarothCore
import AstarothAnalysis

enum SpreadsheetCellLabel {
    static func detail(_ cell:SpreadsheetCell)->String {
        let kind=switch cell.kind {case "n":"Número";case "s","str","inlineStr":"Texto";case "b":"Booleano";case "e":"Error guardado";case "d":"Fecha guardada";default:"Tipo no interpretado"}
        return kind+" · estilo \(cell.styleIndex.map(String.init) ?? "base")"+(cell.hidden ? " · oculta":"")+(cell.isFormula && !cell.supportsFormula ? " · fórmula no soportada":"")
    }
}
struct SpreadsheetRangeView:View {
    @Bindable var workspace:Workspace
    @State private var sheetA=""
    @State private var sheetB=""
    @State private var rangeA="A1:C3"
    @State private var rangeB="A1:C3"
    @State private var selectedID:String?
    @State private var sourceState:RangeSourceLoadState = .idle
    @State private var retry=UUID()
    private var report:SpreadsheetRangeReport? {workspace.rangeReport}
    private var inputsChanged:Bool {
        guard let report else {return false}
        return sheetA != report.leftSelection.sheetPart || sheetB != report.rightSelection.sheetPart || (try? CellRange(rangeA).notation) != report.leftSelection.range || (try? CellRange(rangeB).notation) != report.rightSelection.range
    }
    private var sourceKey:RangeSourceKey? {
        guard let report,let left=workspace.leftDocument,let right=workspace.rightDocument else {return nil}
        return RangeSourceKey(leftID:left.id,rightID:right.id,leftHash:report.leftHash,rightHash:report.rightHash,left:report.leftSelection,right:report.rightSelection)
    }
    var body:some View {
        ScrollView {
            VStack(alignment:.leading,spacing:12) {
                HStack {Text("Comparación de rangos").font(.title2).fontWeight(.semibold);HelpButton(topic:.ranges);Spacer()}
                ViewThatFits(in:.horizontal) {
                    HStack(alignment:.top,spacing:20) {input("A",workspace.leftDocument,sheet:$sheetA,range:$rangeA);input("B",workspace.rightDocument,sheet:$sheetB,range:$rangeB)}
                    VStack(alignment:.leading,spacing:12) {input("A",workspace.leftDocument,sheet:$sheetA,range:$rangeA);input("B",workspace.rightDocument,sheet:$sheetB,range:$rangeB)}
                }
                HStack {
                    Button("Comparar rangos") {workspace.compareRanges(leftSelection:SpreadsheetSelection(sheetPart:sheetA,range:rangeA),rightSelection:SpreadsheetSelection(sheetPart:sheetB,range:rangeB))}.buttonStyle(.borderedProminent).disabled(workspace.busy != nil || sheetA.isEmpty || sheetB.isEmpty)
                    Text("Mismo tamaño · hasta 20 × 20 · sin recalcular").font(.caption)
                }
                if inputsChanged {Label("Controles modificados: pulsa Comparar rangos para actualizar el resultado guardado.",systemImage:"info.circle").font(.callout)}
                if let report,let left=workspace.leftDocument,let right=workspace.rightDocument {
                    if let data=sourceState.sources(for:sourceKey) {rangeResult(report,left,right,data)}
                    else if let error=sourceState.error(for:sourceKey) {
                        ContentUnavailableView {Label("Fuentes del rango no disponibles",systemImage:"exclamationmark.triangle")} description:{Text(error)} actions:{Button("Reintentar") {retry=UUID()}}
                    } else {ProgressView("Cargando fuentes del rango…").frame(maxWidth:.infinity,minHeight:200)}
                } else {
                    ContentUnavailableView("Elige las posiciones a comparar",systemImage:"tablecells",description:Text("Por ejemplo A1:C3 y A4:C6 para alinear un bloque desplazado tres filas. Las celdas vacías no se cuentan como valores coincidentes."))
                }
            }.padding(20)
        }.task(id:(workspace.leftDocument?.id.uuidString ?? "")+(workspace.rightDocument?.id.uuidString ?? "")) {loadInputs()}
            .task(id:RangeLoadRequest(key:sourceKey,retry:retry)) {
                guard let key=sourceKey,let report,let left=workspace.leftDocument,let right=workspace.rightDocument else {sourceState = .idle;return}
                sourceState = .loading(key)
                do {
                    let a=try await SpreadsheetRangeEngine.selectedCells(left,selection:report.leftSelection)
                    let b=try await SpreadsheetRangeEngine.selectedCells(right,selection:report.rightSelection)
                    try Task.checkCancellation()
                    if sourceKey==key {sourceState = .loaded(LoadedRangeSources(key:key,left:a,right:b))}
                } catch is CancellationError {} catch {
                    if sourceKey==key {sourceState = .failed(key,error.localizedDescription)}
                }
            }
            .onAppear {if workspace.reviewMetric == .text {workspace.selectReviewMetric(.values)}}
    }
    private func loadInputs() {
        sheetA=report?.leftSelection.sheetPart ?? workspace.leftDocument?.parsed.workbook?.sheets.first?.part ?? ""
        sheetB=report?.rightSelection.sheetPart ?? workspace.rightDocument?.parsed.workbook?.sheets.first?.part ?? ""
        rangeA=report?.leftSelection.range ?? "A1:C3";rangeB=report?.rightSelection.range ?? "A1:C3";selectedID=nil
    }
    private func input(_ side:String,_ document:DocumentSnapshot?,sheet:Binding<String>,range:Binding<String>)->some View {
        VStack(alignment:.leading,spacing:6) {
            Text(side+" · "+(document?.name ?? "Documento")).font(.headline).lineLimit(2)
            Picker("Hoja "+side,selection:sheet) {ForEach(document?.parsed.workbook?.sheets ?? []) {Text($0.name+" · "+$0.state).tag($0.part)}}
            TextField("Rango "+side+" (A1:C3)",text:range).textFieldStyle(.roundedBorder).accessibilityLabel("Rango "+side)
        }.frame(minWidth:250,maxWidth:.infinity,alignment:.leading).disabled(workspace.busy != nil)
    }
    private func match(_ cell:RangeCellMatch)->RangeMatch {switch workspace.reviewMetric {case .text,.values:cell.value;case .formulas:cell.formula;case .shifted:cell.pattern}}
    private func rangeResult(_ report:SpreadsheetRangeReport,_ left:DocumentSnapshot,_ right:DocumentSnapshot,_ data:LoadedRangeSources)->some View {
        let counts=Dictionary(grouping:report.cells,by:match)
        return VStack(alignment:.leading,spacing:12) {
            Picker("Mostrar en la cuadrícula",selection:Binding(get:{workspace.reviewMetric},set:{workspace.selectReviewMetric($0)})) {Text("Valores guardados").tag(ReviewMetric.values);Text("Fórmulas exactas").tag(ReviewMetric.formulas);Text("Patrones locales").tag(ReviewMetric.shifted)}.frame(maxWidth:360)
            Text("Iguales: \(counts[.equal]?.count ?? 0) · diferentes: \(counts[.different]?.count ?? 0) · sin valores: \(counts[.bothEmpty]?.count ?? 0) · no aplica: \(counts[.notApplicable]?.count ?? 0) · no legible: \(counts[.unavailable]?.count ?? 0)").font(.caption)
            Text("Resultado guardado: A \(report.leftSelection.range) ↔ B \(report.rightSelection.range). Alineación elegida por el revisor; sin ajuste por referencia.").font(.caption)
            ViewThatFits(in:.horizontal) {
                HStack(alignment:.top,spacing:20) {grid("A",left,report.leftSelection,report,data.left,true);grid("B",right,report.rightSelection,report,data.right,false)}
                VStack(alignment:.leading,spacing:16) {grid("A",left,report.leftSelection,report,data.left,true);grid("B",right,report.rightSelection,report,data.right,false)}
            }
            if let selected=report.cells.first(where:{$0.id==selectedID}) ?? report.cells.first {
                Divider()
                ViewThatFits(in:.horizontal) {
                    HStack(alignment:.top,spacing:20) {inspector("A",left,data.left[selected.leftAddress],selected.leftAddress);inspector("B",right,data.right[selected.rightAddress],selected.rightAddress)}
                    VStack(alignment:.leading,spacing:16) {inspector("A",left,data.left[selected.leftAddress],selected.leftAddress);inspector("B",right,data.right[selected.rightAddress],selected.rightAddress)}
                }
            }
        }
    }
    private func grid(_ side:String,_ document:DocumentSnapshot,_ selection:SpreadsheetSelection,_ report:SpreadsheetRangeReport,_ cells:[String:SpreadsheetCell],_ isLeft:Bool)->some View {
        VStack(alignment:.leading,spacing:6) {
            Text(side+" · "+(document.parsed.workbook?.sheets.first {$0.part==selection.sheetPart}?.name ?? "Hoja")+" · "+selection.range).font(.headline)
            ScrollView([.horizontal,.vertical]) {
                Grid(horizontalSpacing:1,verticalSpacing:1) {
                    ForEach(0..<report.rows,id:\.self) {row in
                        GridRow {
                            ForEach(0..<report.columns,id:\.self) {column in
                                let item=report.cells[row*report.columns+column]
                                let address=isLeft ? item.leftAddress:item.rightAddress
                                RangeGridCell(address:address,cell:cells[address],status:match(item),selected:selectedID==item.id,formula:workspace.reviewMetric != .values) {selectedID=item.id}
                            }
                        }
                    }
                }
            }.frame(height:CGFloat(min(350,report.rows*70+12))).background(Color(nsColor:.textBackgroundColor))
        }.frame(minWidth:280,idealWidth:380,maxWidth:.infinity,alignment:.leading)
    }
    private func inspector(_ side:String,_ document:DocumentSnapshot,_ cell:SpreadsheetCell?,_ address:String)->some View {
        VStack(alignment:.leading,spacing:8) {
            Text(side+" · "+document.name+" · "+address).font(.headline)
            if let cell {
                Text(SpreadsheetCellLabel.detail(cell)).font(.caption)
                Text("Valor guardado").font(.subheadline).fontWeight(.medium)
                if cell.value=="" {Text("Cadena de texto vacía guardada (0 caracteres)").font(.callout)}
                else {PagedEvidenceText(value:cell.value ?? "Sin valor legible guardado")}
                Text("Fórmula original").font(.subheadline).fontWeight(.medium);PagedEvidenceText(value:cell.formula ?? "Sin fórmula")
                Button("Abrir origen "+side) {workspace.sourceSelection=SourceSelection(document:document,location:cell.source)}.buttonStyle(.link)
            } else {Text("Sin celda guardada en esta posición.").font(.callout)}
        }.frame(minWidth:250,idealWidth:300,maxWidth:.infinity,alignment:.leading)
    }
}
private struct RangeGridCell:View {
    let address:String
    let cell:SpreadsheetCell?
    let status:RangeMatch
    let selected:Bool
    let formula:Bool
    let action:()->Void
    private var display:String {
        guard let cell else {return "Sin celda"}
        if formula {return cell.formula ?? "Sin fórmula"}
        return cell.value=="" ? "Texto vacío guardado":cell.value ?? "Sin valor legible"
    }
    private var symbol:String {switch status {case .equal:"equal.circle";case .different:"arrow.left.arrow.right";case .unavailable:"questionmark.circle";case .notApplicable:"minus.circle";case .bothEmpty:"square.dashed"}}
    private var fill:Color {status == .equal ? Color.accentColor.opacity(0.1):Color(nsColor:.controlBackgroundColor)}
    private var border:Color {selected ? Color.accentColor:Color(nsColor:.separatorColor)}
    private var borderWidth:CGFloat {selected ? 2:0.5}
    private var description:String {address+", "+status.rawValue+", "+String(display.prefix(2000))}
    private var content:some View {
        VStack(alignment:.leading,spacing:4) {
            HStack {Text(address).fontWeight(.medium);Spacer();Image(systemName:symbol)}.font(.caption)
            Text(String(display.prefix(120))).font(.callout).lineLimit(2).frame(maxWidth:.infinity,alignment:.leading)
        }.padding(7).frame(width:114,height:68).foregroundStyle(.primary).background(fill)
            .overlay {Rectangle().stroke(border,lineWidth:borderWidth)}
    }
    var body:some View {Button(action:action) {content}.buttonStyle(.plain).help(description).accessibilityLabel(description)}
}
