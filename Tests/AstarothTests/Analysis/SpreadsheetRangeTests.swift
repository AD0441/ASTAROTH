import Foundation
import Testing
import AstarothCore
import AstarothAnalysis
import AstarothStorage

struct SpreadsheetRangeTests {
    private func selection(_ document:DocumentSnapshot,_ range:String)->SpreadsheetSelection {
        SpreadsheetSelection(sheetPart:document.parsed.workbook!.sheets[0].part,range:range)
    }
    @Test func alignsExplicitOffsetsAndKeepsBothSources() throws {
        let a=try spreadsheetSnapshot("base"),b=try spreadsheetSnapshot("shifted")
        let report=try SpreadsheetRangeEngine.run(a,b,leftSelection:selection(a,"a1:c3"),rightSelection:selection(b,"A4:C6"))
        #expect(report.rows==3 && report.columns==3 && report.cells.count==9)
        #expect(report.leftSelection.range=="A1:C3")
        let formula=try #require(report.cells.first {$0.leftAddress=="C1"})
        #expect(formula.rightAddress=="C4" && formula.value == .equal && formula.formula == .different && formula.pattern == .equal)
        #expect(formula.leftSource?.path.contains("Datos!C1")==true && formula.rightSource?.path.contains("Datos!C4")==true)
    }
    @Test(arguments:["A0","XFE1","A01","A1:B21","A1:U2","C2:A1","A1:","A1:B2:C3","ß1","$A$1"])
    func rejectsInvalidOrOversizedRanges(_ text:String) {
        #expect(throws:AstarothError.self) {try CellRange(text)}
    }
    @Test func fullExcelBoundsDoNotMaterializeWholeSheets() throws {
        let range=try CellRange("XFC1048575:XFD1048576")
        #expect(range.rows==2 && range.columns==2 && range.end.notation=="XFD1048576")
        let a=try spreadsheetSnapshot("base")
        let report=try SpreadsheetRangeEngine.run(a,a,leftSelection:selection(a,range.notation),rightSelection:selection(a,range.notation))
        #expect(report.cells.count==4 && report.cells.allSatisfy {$0.value == .bothEmpty && $0.leftSource==nil && $0.rightSource==nil})
    }
    @Test func mismatchedSizesMissingSheetsAndDeadlineFail() throws {
        let a=try spreadsheetSnapshot("base")
        #expect(throws:AstarothError.self) {try SpreadsheetRangeEngine.run(a,a,leftSelection:selection(a,"A1:B2"),rightSelection:selection(a,"A1"))}
        #expect(throws:AstarothError.self) {try SpreadsheetRangeEngine.run(a,a,leftSelection:SpreadsheetSelection(sheetPart:"missing",range:"A1"),rightSelection:selection(a,"A1"))}
        var limits=Limits();limits.seconds=0
        #expect(throws:AstarothError.self) {try SpreadsheetRangeEngine.run(a,a,leftSelection:selection(a,"A1"),rightSelection:selection(a,"A1"),limits:limits)}
    }
    @Test func valuesRemainTypedAndMissingCachesAreNotEqualToBlank() throws {
        var a=try spreadsheetSnapshot("base"),b=a
        let i=try #require(a.parsed.workbook?.sheets[0].cells.firstIndex {$0.address=="A1"})
        a.parsed.workbook?.sheets[0].cells[i].kind="s"
        let typed=try SpreadsheetRangeEngine.run(a,b,leftSelection:selection(a,"A1"),rightSelection:selection(b,"A1"))
        #expect(typed.cells[0].value == .different)
        a.parsed.workbook?.sheets[0].cells[i].kind="n";a.parsed.workbook?.sheets[0].cells[i].value=nil;a.parsed.workbook?.sheets[0].cells[i].rawValue=nil;a.parsed.workbook?.sheets[0].cells[i].formula="2+9"
        let noCache=try SpreadsheetRangeEngine.run(a,b,leftSelection:selection(a,"A1"),rightSelection:selection(b,"Z10"))
        #expect(noCache.cells[0].value == .unavailable && noCache.cells[0].formula == .different)
    }
    @Test func unsupportedFormulasRemainUnavailableAndBlankIsNotAZero() throws {
        var a=try spreadsheetSnapshot("base")
        let i=try #require(a.parsed.workbook?.sheets[0].cells.firstIndex {$0.address=="C1"})
        a.parsed.workbook?.sheets[0].cells[i].formulaKind="shared"
        let shared=try SpreadsheetRangeEngine.run(a,a,leftSelection:selection(a,"C1"),rightSelection:selection(a,"C1"))
        #expect(shared.cells[0].formula == .unavailable && shared.cells[0].pattern == .unavailable)
        let blank=try SpreadsheetRangeEngine.run(a,a,leftSelection:selection(a,"Z10"),rightSelection:selection(a,"A1"))
        #expect(blank.cells[0].value == .different && blank.cells[0].formula == .notApplicable)
    }
    @Test func preservesExplicitEmptyCellsAndRejectsDuplicateProgrammaticModels() throws {
        var a=try spreadsheetSnapshot("base")
        let empty=SpreadsheetCell(address:"D1",kind:"n",rawValue:nil,value:nil,formula:nil,formulaKind:nil,styleIndex:nil,hidden:false,source:Location("xl/worksheets/sheet1.xml","Datos!D1"))
        a.parsed.workbook?.sheets[0].cells.append(empty)
        let result=try SpreadsheetRangeEngine.run(a,a,leftSelection:selection(a,"D1"),rightSelection:selection(a,"Z1"))
        #expect(result.cells[0].value == .bothEmpty && result.cells[0].leftSource != nil && result.cells[0].rightSource==nil)
        a.parsed.workbook?.sheets[0].cells.append(empty)
        #expect(throws:AstarothError.self) {try SpreadsheetRangeEngine.run(a,a,leftSelection:selection(a,"D1"),rightSelection:selection(a,"D1"))}
    }
    @Test func presentEmptyTextCachesAreReadableAndMissingCachesAreNot() throws {
        let a=try spreadsheetSnapshot("cache-empty")
        var b=try spreadsheetSnapshot("cache-empty")
        let i=try #require(a.parsed.workbook?.sheets[0].cells.firstIndex {$0.address=="C1"})
        #expect(a.parsed.workbook?.sheets[0].cells[i].value=="")
        let empty=try SpreadsheetRangeEngine.run(a,b,leftSelection:selection(a,"C1"),rightSelection:selection(b,"C1"))
        #expect(empty.cells[0].value == .equal)
        b=try spreadsheetSnapshot("cache-text")
        let different=try SpreadsheetRangeEngine.run(a,b,leftSelection:selection(a,"C1"),rightSelection:selection(b,"C1"))
        #expect(different.cells[0].value == .different)
        b=try spreadsheetSnapshot("cache-missing")
        #expect(b.parsed.workbook?.sheets[0].cells[i].value==nil)
        let missing=try SpreadsheetRangeEngine.run(a,b,leftSelection:selection(a,"C1"),rightSelection:selection(b,"C1"))
        #expect(missing.cells[0].value == .unavailable)
        let absent=try SpreadsheetRangeEngine.run(a,a,leftSelection:selection(a,"C1"),rightSelection:selection(a,"Z1"))
        #expect(absent.cells[0].value == .different)
    }
    @Test func selectedSourcesKeepSheetIdentityWhenAddressesRepeat() async throws {
        let a=try spreadsheetSnapshot("base"),sheets=try #require(a.parsed.workbook?.sheets)
        let x=try await SpreadsheetRangeEngine.selectedCells(a,selection:SpreadsheetSelection(sheetPart:sheets[0].part,range:"A1"))
        let y=try await SpreadsheetRangeEngine.selectedCells(a,selection:SpreadsheetSelection(sheetPart:sheets[1].part,range:"A1"))
        #expect(x["A1"]?.value=="11" && y["A1"]?.value=="1")
        #expect(x["A1"]?.source.part != y["A1"]?.source.part)
    }
    @Test func rangeRoundTripAndTamperAreVerifiedAgainstOriginals() throws {
        let a=try spreadsheetSnapshot("base"),b=try spreadsheetSnapshot("shifted")
        var project=Project();project.schema=3;project.documents=[a,b]
        project.activePair=PairAnalysis(leftID:a.id,rightID:b.id,comparison:try ComparisonEngine.run(a,b),passages:try PassageEngine.run(a,b))
        project.activePair?.rangeComparison=try SpreadsheetRangeEngine.run(a,b,leftSelection:selection(a,"A1:C3"),rightSelection:selection(b,"A4:C6"))
        #expect(try ProjectStore.decoded(ProjectStore.encoded(project))==project)
        project.activePair?.rangeComparison?.cells[0].value = .different
        #expect(throws:AstarothError.integrity) {try ProjectStore.decoded(ProjectStore.encoded(project))}
    }
}
