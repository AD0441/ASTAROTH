import Foundation
import PDFKit
import Testing
import AstarothCore
import AstarothAnalysis
import AstarothReports

struct ReviewWorkspaceReportTests {
    private func wordProject() throws -> Project {
        let a=try snapshot("control-base"),b=try snapshot("control-independent")
        var project=Project();project.documents=[a,b]
        project.corpus=try CorpusEngine.run([a,b])
        project.activePair=PairAnalysis(leftID:b.id,rightID:a.id,comparison:try ComparisonEngine.run(b,a),passages:try PassageEngine.run(b,a))
        project.activePair?.textCoverage=try TextCoverageEngine.run(b,a)
        return project
    }
    @Test func coverageIsExportedWithItsOwnBasesAndDirectedSources() throws {
        let project=try wordProject(),coverage=try #require(project.activePair?.textCoverage)
        let csv=String(decoding:try ReportExporter.csv(project),as:UTF8.self)
        let lines=csv.components(separatedBy:"\r\n")
        let headers=lines[0].dropFirst().dropLast().components(separatedBy:"\",\"")
        let values=lines[1].dropFirst().dropLast().components(separatedBy:"\",\"")
        #expect(headers.count==values.count)
        let map=Dictionary(uniqueKeysWithValues:zip(headers,values))
        #expect(map["cobertura_palabras_metodo"]=="word-coverage-1")
        #expect(map["palabras_base_A"]==String(coverage.right.words))
        #expect(map["palabras_base_B"]==String(coverage.left.words))
        let global=GlobalReview.build(project),row=try #require(global.rows.first)
        #expect(row.active && row.textCoverage?.left==coverage.right && row.textCoverage?.right==coverage.left)
        let text=try #require(try PDFDocument(data:ReviewPDF.data(project))?.string)
        #expect(text.contains("Cobertura de palabras por documento") && text.contains("word-coverage-1"))
        let json=String(decoding:try ReportExporter.json(project),as:UTF8.self)
        #expect(json.contains("textCoverage") && json.contains("wordsInGroups"))
    }
    @Test func rangeCellsAndOriginalFormulasAppearInExports() throws {
        let a=try spreadsheetSnapshot("base"),b=try spreadsheetSnapshot("shifted")
        var project=Project();project.schema=3;project.documents=[a,b]
        project.activePair=PairAnalysis(leftID:a.id,rightID:b.id,comparison:try ComparisonEngine.run(a,b),passages:try PassageEngine.run(a,b))
        let sa=SpreadsheetSelection(sheetPart:a.parsed.workbook!.sheets[0].part,range:"A1:C3"),sb=SpreadsheetSelection(sheetPart:b.parsed.workbook!.sheets[0].part,range:"A4:C6")
        project.activePair?.rangeComparison=try SpreadsheetRangeEngine.run(a,b,leftSelection:sa,rightSelection:sb)
        let text=try #require(try PDFDocument(data:ReviewPDF.data(project))?.string)
        #expect(text.contains("Rangos Excel alineados") && text.contains("A1:C3") && text.contains("A4:C6"))
        #expect(text.contains("A1+B1") && text.contains("A4+B4") && text.contains("xlsx-range-1"))
        let csv=String(decoding:try ReportExporter.csv(project),as:UTF8.self)
        #expect(csv.contains("rango_posiciones") && csv.contains("xlsx-range-1") && csv.contains("A4:C6"))
        let json=String(decoding:try ReportExporter.json(project),as:UTF8.self)
        #expect(json.contains("rangeComparison") && json.contains("rightSource"))
    }
    @Test func oldResultsDoNotAcquireInventedWordCoverage() throws {
        let a=try snapshot("a"),b=try snapshot("b")
        var project=Project();project.documents=[a,b];project.comparison=try ComparisonEngine.run(a,b)
        let text=try #require(try PDFDocument(data:ReviewPDF.data(project))?.string)
        #expect(!text.contains("Cobertura de palabras por documento") && !text.contains("Rangos Excel alineados"))
    }
}
