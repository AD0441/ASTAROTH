import Foundation

public struct CellAddress: Codable, Equatable, Hashable, Sendable {
    public let row:Int
    public let column:Int
    public init?(row:Int,column:Int) {
        guard (1...1048576).contains(row),(1...16384).contains(column) else {return nil}
        self.row=row;self.column=column
    }
    public var notation:String {
        var value=column,letters=""
        while value>0 {let remainder=(value-1)%26;letters=String(UnicodeScalar(65+remainder)!)+letters;value=(value-1)/26}
        return letters+String(row)
    }
    public init?(_ address:String) {
        let bytes=Array(address.utf8)
        var column=0,index=0
        while index<bytes.count,bytes[index]>=65,bytes[index]<=90 {
            column=column*26+Int(bytes[index]-64);index += 1
            guard column<=16384 else { return nil }
        }
        guard index>0,index<bytes.count,bytes[index]>=49,bytes[index]<=57 else { return nil }
        var row=0
        for byte in bytes[index...] {
            guard byte>=48,byte<=57 else { return nil };row=row*10+Int(byte-48)
            guard row<=1048576 else { return nil }
        }
        self.row=row;self.column=column
    }
}
public struct SpreadsheetCell: Codable, Equatable, Identifiable, Sendable {
    public var address:String
    public var kind:String
    public var rawValue:String?
    public var value:String?
    public var formula:String?
    public var formulaKind:String?
    public var formulaAttributes:[String:String]
    public var styleIndex:Int?
    public var hidden:Bool
    public var valueSource:Location?
    public var source:Location
    public var id:String { address }
    public init(address:String,kind:String,rawValue:String?,value:String?,formula:String?,formulaKind:String?,formulaAttributes:[String:String]=[:],styleIndex:Int?,hidden:Bool,source:Location) {
        self.address=address;self.kind=kind;self.rawValue=rawValue;self.value=value;self.formula=formula;self.formulaKind=formulaKind;self.formulaAttributes=formulaAttributes;self.styleIndex=styleIndex;self.hidden=hidden;self.source=source
    }
    public var isFormula:Bool { formula != nil }
    public var supportsFormula:Bool { isFormula && (formulaKind == nil || formulaKind == "normal") && formula?.isEmpty == false }
}
public struct SpreadsheetSheet: Codable, Equatable, Identifiable, Sendable {
    public var name:String,part:String,state:String
    public var dimension:String?
    public var mergedRanges:[String]
    public var cells:[SpreadsheetCell]
    public var id:String { part }
    public init(name:String,part:String,state:String,dimension:String?,mergedRanges:[String],cells:[SpreadsheetCell]) {
        self.name=name;self.part=part;self.state=state;self.dimension=dimension;self.mergedRanges=mergedRanges;self.cells=cells
    }
}
public struct SpreadsheetBook: Codable, Equatable, Sendable {
    public var version="xlsx-1"
    public var incompleteValues=false
    public var date1904:Bool
    public var sheets:[SpreadsheetSheet]
    public var styles:[String]
    public var definedNames:[String]
    public init(date1904:Bool,sheets:[SpreadsheetSheet],styles:[String],definedNames:[String]) { self.date1904=date1904;self.sheets=sheets;self.styles=styles;self.definedNames=definedNames }
    public var cellsCount:Int { sheets.reduce(0) { $0+$1.cells.count } }
}
public struct SpreadsheetMetrics: Codable, Equatable, Sendable {
    public var values:TextMetric
    public var formulas:TextMetric
    public var shifted:TextMetric
    public var adjustedValues:TextMetric?
    public var adjustedFormulas:TextMetric?
    public var adjustedShifted:TextMetric?
    public var unsupportedFormulasLeft:Int
    public var unsupportedFormulasRight:Int
    public var partial:Bool
    public init(values:TextMetric,formulas:TextMetric,shifted:TextMetric,adjustedValues:TextMetric?,adjustedFormulas:TextMetric?,adjustedShifted:TextMetric?,unsupportedFormulasLeft:Int,unsupportedFormulasRight:Int,partial:Bool) {
        self.values=values;self.formulas=formulas;self.shifted=shifted;self.adjustedValues=adjustedValues;self.adjustedFormulas=adjustedFormulas;self.adjustedShifted=adjustedShifted;self.unsupportedFormulasLeft=unsupportedFormulasLeft;self.unsupportedFormulasRight=unsupportedFormulasRight;self.partial=partial
    }
}
