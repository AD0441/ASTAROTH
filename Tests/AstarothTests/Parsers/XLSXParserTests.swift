import Foundation
import Testing
import AstarothCore
import AstarothParsers

func spreadsheetSnapshot(_ name:String,role:DocumentRole = .subject) throws -> DocumentSnapshot {
    let url=try #require(Bundle.module.url(forResource:"xlsx-"+name,withExtension:"xlsx",subdirectory:"Fixtures"))
    let bytes=try Data(contentsOf:url),parsed=try DocumentParser.parse(bytes)
    return DocumentSnapshot(name:url.lastPathComponent,role:role,bytes:bytes,acquiredAt:Date(timeIntervalSince1970:0),fileModifiedAt:nil,parsed:parsed)
}
struct XLSXParserTests {
    @Test func keepsFormulaCacheRawValuesAndSheetLocationsSeparate() throws {
        let document=try spreadsheetSnapshot("base"),book=try #require(document.parsed.workbook)
        #expect(document.format=="XLSX" && document.parsed.parserVersion=="xlsx-1")
        #expect(book.date1904 && book.sheets.count==2 && book.sheets[1].state=="veryHidden")
        let cells=book.sheets[0].cells
        let formula=try #require(cells.first { $0.address=="C1" })
        #expect(formula.formula=="A1+B1" && formula.value=="40" && formula.rawValue=="40")
        #expect(formula.source.part=="xl/worksheets/sheet1.xml" && formula.source.path.contains("Datos!C1"))
        #expect(cells.first { $0.address=="A2" }?.value=="Respuesta sintética de control")
        #expect(cells.first { $0.address=="A2" }?.hidden == true)
        #expect(cells.first { $0.address=="B1" }?.hidden == true)
        #expect(cells.first { $0.address=="A3" }?.value=="45000")
        #expect(book.styles.count==2 && book.definedNames.count==1 && book.sheets[0].mergedRanges==["E1:F1"])
        #expect(document.parsed.segments.isEmpty && !document.parsed.properties.isEmpty)
    }
    @Test(arguments:[("escapes","A_x0042_ de control"),("unicode","😀 de control"),("uppercase","_X0041_ de control")])
    func spreadsheetEscapesAreDecodedOnceAndKeepSharedStringSource(_ name:String,_ expected:String) throws {
        let cell=try #require(spreadsheetSnapshot(name).parsed.workbook?.sheets[0].cells.first { $0.address=="A2" })
        #expect(cell.value==expected)
        #expect(cell.valueSource?.part=="xl/sharedStrings.xml")
    }
    @Test func largeDimensionDoesNotMaterializeEmptyCells() throws {
        let book=try #require(spreadsheetSnapshot("dimension").parsed.workbook)
        #expect(book.cellsCount==9)
    }
    @Test func sharedFormulaAndBadSharedStringAreExplicit() throws {
        let parsed=try spreadsheetSnapshot("edge").parsed,book=try #require(parsed.workbook)
        #expect(parsed.issues.count>=2)
        let follower=try #require(book.sheets[0].cells.first { $0.address=="A10" })
        #expect(follower.isFormula && !follower.supportsFormula && follower.formula=="")
        #expect(book.sheets[0].cells.first { $0.address=="B10" }?.value == nil)
    }
    @Test(arguments:["duplicate","invalid-address","dtd","unsafe","surrogate"])
    func refusesInvalidWorkbook(_ variant:String) {
        #expect(throws:(any Error).self) { try spreadsheetSnapshot(variant) }
    }
    @Test func externalLinkIsRecordedWithoutOpeningIt() throws {
        #expect(try spreadsheetSnapshot("external").parsed.issues.contains { $0.contains("externas") })
    }
    @Test func cancelsBeforePublishingWorkbook() async throws {
        let data=try spreadsheetSnapshot("base").bytes
        let task=Task { withUnsafeCurrentTask { $0?.cancel() };return try DocumentParser.parse(data) }
        do { _=try await task.value;Issue.record("Debe cancelar") } catch is CancellationError {}
    }
}
