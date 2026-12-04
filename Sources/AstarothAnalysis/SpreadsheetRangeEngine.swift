import Foundation
import AstarothCore

public struct CellRange:Equatable,Sendable {
    public let start:CellAddress,end:CellAddress
    public var rows:Int {end.row-start.row+1}
    public var columns:Int {end.column-start.column+1}
    public var notation:String {start.notation+":"+end.notation}
    public init(_ text:String) throws {
        let trimmed=text.trimmingCharacters(in:.whitespacesAndNewlines)
        guard trimmed.utf8.count<=64,trimmed.utf8.allSatisfy({(48...57).contains($0)||(65...90).contains($0)||(97...122).contains($0)||$0==58}) else {throw AstarothError.invalid("usa un rango A1, por ejemplo A1:C10")}
        let parts=trimmed.uppercased().split(separator:":",omittingEmptySubsequences:false)
        guard (1...2).contains(parts.count),let first=parts.first,let last=parts.last,let a=CellAddress(String(first)),let b=CellAddress(String(last)),a.row<=b.row,a.column<=b.column else {throw AstarothError.invalid("rango A1 no válido; usa inicio y fin en orden")}
        guard b.row-a.row<20,b.column-a.column<20 else {throw AstarothError.limit("rangos de hasta 20 filas y 20 columnas (400 posiciones)")}
        start=a;end=b
    }
}
public enum SpreadsheetRangeEngine {
    public static let explanation="xlsx-range-1. Alineación por posición relativa de dos rangos del mismo tamaño elegidos por el revisor, hasta 20×20 posiciones. Valores guardados tipados exactos, fórmulas normales exactas y firmas locales A1 soportadas, sin ejecutar cálculos ni fechas. Una caché puede estar desactualizada. La ausencia de celda, un valor no legible y una fórmula no soportada se distinguen de una coincidencia. No implica correspondencia de hojas, equivalencia matemática ni autoría. No ajusta rangos por referencia."
    @concurrent public static func analyze(_ left:DocumentSnapshot,_ right:DocumentSnapshot,leftSelection:SpreadsheetSelection,rightSelection:SpreadsheetSelection,limits:Limits=Limits()) async throws -> SpreadsheetRangeReport {
        try run(left,right,leftSelection:leftSelection,rightSelection:rightSelection,limits:limits)
    }
    public static func run(_ left:DocumentSnapshot,_ right:DocumentSnapshot,leftSelection:SpreadsheetSelection,rightSelection:SpreadsheetSelection,limits:Limits=Limits()) throws -> SpreadsheetRangeReport {
        let deadline=ContinuousClock.now.advanced(by:.seconds(limits.seconds))
        func check() throws {try Task.checkCancellation();guard ContinuousClock.now<deadline else {throw AstarothError.limit("tiempo de comparación de rangos")}}
        try check()
        let a=try CellRange(leftSelection.range),b=try CellRange(rightSelection.range)
        guard a.rows==b.rows,a.columns==b.columns else {throw AstarothError.invalid("elige rangos del mismo número de filas y columnas")}
        guard let x=left.parsed.workbook?.sheets.first(where:{$0.part==leftSelection.sheetPart}),let y=right.parsed.workbook?.sheets.first(where:{$0.part==rightSelection.sheetPart}) else {throw AstarothError.invalid("selecciona una hoja XLSX válida en cada lado")}
        func index(_ sheet:SpreadsheetSheet) throws -> [String:SpreadsheetCell] {
            guard sheet.cells.count<=100000 else {throw AstarothError.limit("100000 celdas por hoja")}
            var result:[String:SpreadsheetCell]=[:]
            for cell in sheet.cells {try check();guard result.updateValue(cell,forKey:cell.address)==nil else {throw AstarothError.invalid("direcciones de celda repetidas")}}
            return result
        }
        let xs=try index(x),ys=try index(y)
        var cells:[RangeCellMatch]=[]
        for row in 0..<a.rows {
            for column in 0..<a.columns {
                try check()
                // Validated range bounds make these addresses representable.
                let ax=CellAddress(row:a.start.row+row,column:a.start.column+column)!.notation
                let bx=CellAddress(row:b.start.row+row,column:b.start.column+column)!.notation
                let ac=xs[ax],bc=ys[bx]
                cells.append(RangeCellMatch(leftAddress:ax,rightAddress:bx,leftSource:ac?.source,rightSource:bc?.source,value:values(ac,bc),formula:formulas(ac,bc),pattern:patterns(ac,bc)))
            }
        }
        try check()
        return SpreadsheetRangeReport(leftHash:left.sha256,rightHash:right.sha256,leftSelection:SpreadsheetSelection(sheetPart:x.part,range:a.notation),rightSelection:SpreadsheetSelection(sheetPart:y.part,range:b.notation),rows:a.rows,columns:a.columns,cells:cells)
    }
    @concurrent public static func selectedCells(_ document:DocumentSnapshot,selection:SpreadsheetSelection) async throws -> [String:SpreadsheetCell] {try cells(document,selection:selection)}
    public static func cells(_ document:DocumentSnapshot,selection:SpreadsheetSelection) throws -> [String:SpreadsheetCell] {
        let range=try CellRange(selection.range)
        guard let sheet=document.parsed.workbook?.sheets.first(where:{$0.part==selection.sheetPart}),sheet.cells.count<=100000 else {throw AstarothError.invalid("hoja de rango no disponible")}
        var wanted=Set<String>(),result:[String:SpreadsheetCell]=[:]
        for row in range.start.row...range.end.row {for column in range.start.column...range.end.column {wanted.insert(CellAddress(row:row,column:column)!.notation)}}
        for (i,cell) in sheet.cells.enumerated() {
            if i.isMultiple(of:1024) {try Task.checkCancellation()}
            if wanted.contains(cell.address) {guard result.updateValue(cell,forKey:cell.address)==nil else {throw AstarothError.integrity}}
        }
        try Task.checkCancellation();return result
    }
    private static func blank(_ cell:SpreadsheetCell?)->Bool {
        guard let cell else {return true}
        if cell.isFormula {return false}
        return cell.kind=="n" && cell.value==nil && cell.rawValue==nil
    }
    private static func values(_ a:SpreadsheetCell?,_ b:SpreadsheetCell?)->RangeMatch {
        func key(_ cell:SpreadsheetCell)->String? {
            if let existing=SpreadsheetEngine.savedValueKey(cell) {return existing}
            // A present empty string is a known text value, including formula caches.
            // Keep xlsx-compare-1 unchanged; range comparisons include this scalar.
            if cell.value=="",["s","inlineStr","str"].contains(cell.kind) {return "s|0:"}
            return nil
        }
        let x=a.flatMap(key),y=b.flatMap(key)
        if x==nil && !blank(a) || y==nil && !blank(b) {return .unavailable}
        if x==nil && y==nil {return .bothEmpty}
        return x==y ? .equal:.different
    }
    private static func formulas(_ a:SpreadsheetCell?,_ b:SpreadsheetCell?)->RangeMatch {
        guard a?.isFormula==true || b?.isFormula==true else {return .notApplicable}
        if a?.isFormula==true && a?.supportsFormula != true || b?.isFormula==true && b?.supportsFormula != true {return .unavailable}
        return a?.formula==b?.formula ? .equal:.different
    }
    private static func patterns(_ a:SpreadsheetCell?,_ b:SpreadsheetCell?)->RangeMatch {
        guard let a,let b,a.isFormula,b.isFormula else {return .notApplicable}
        guard a.supportsFormula,b.supportsFormula,let x=FormulaSignature.local(a.formula!,at:a.address),let y=FormulaSignature.local(b.formula!,at:b.address) else {return .unavailable}
        return x==y ? .equal:.different
    }
}
