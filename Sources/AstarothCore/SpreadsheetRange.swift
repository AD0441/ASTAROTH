import Foundation

public struct SpreadsheetSelection: Codable, Equatable, Hashable, Sendable {
    public var sheetPart:String
    public var range:String
    public init(sheetPart:String,range:String) {self.sheetPart=sheetPart;self.range=range}
}
public enum RangeMatch:String,Codable,CaseIterable,Sendable {
    case equal="Igual",different="Diferente",unavailable="No legible",notApplicable="No aplica",bothEmpty="Sin valores"
}
public struct RangeCellMatch:Codable,Equatable,Identifiable,Sendable {
    public var leftAddress:String,rightAddress:String
    public var leftSource:Location?,rightSource:Location?
    public var value:RangeMatch,formula:RangeMatch,pattern:RangeMatch
    public var id:String {leftAddress+"|"+rightAddress}
    public init(leftAddress:String,rightAddress:String,leftSource:Location?,rightSource:Location?,value:RangeMatch,formula:RangeMatch,pattern:RangeMatch) {
        self.leftAddress=leftAddress;self.rightAddress=rightAddress;self.leftSource=leftSource;self.rightSource=rightSource;self.value=value;self.formula=formula;self.pattern=pattern
    }
}
public struct SpreadsheetRangeReport:Codable,Equatable,Sendable {
    public var method="xlsx-range-1"
    public var leftHash:String,rightHash:String
    public var leftSelection:SpreadsheetSelection,rightSelection:SpreadsheetSelection
    public var rows:Int,columns:Int
    public var cells:[RangeCellMatch]
    public init(leftHash:String,rightHash:String,leftSelection:SpreadsheetSelection,rightSelection:SpreadsheetSelection,rows:Int,columns:Int,cells:[RangeCellMatch]) {
        self.leftHash=leftHash;self.rightHash=rightHash;self.leftSelection=leftSelection;self.rightSelection=rightSelection;self.rows=rows;self.columns=columns;self.cells=cells
    }
}
