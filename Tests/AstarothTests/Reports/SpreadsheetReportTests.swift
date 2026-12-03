import Foundation
import PDFKit
import Testing
import AstarothCore
import AstarothAnalysis
import AstarothReports

struct SpreadsheetReportTests {
    @Test func exportsExcelMethodsSourcesAndGlobalSummaryWithoutWordPercentages() throws {
        let a=try spreadsheetSnapshot("base"),b=try spreadsheetSnapshot("shifted")
        var p=Project();p.schema=3;p.documents=[a,b]
        p.activePair=PairAnalysis(leftID:a.id,rightID:b.id,comparison:try ComparisonEngine.run(a,b),passages:try PassageEngine.run(a,b))
        p.corpus=try CorpusEngine.run(p.documents)
        let pdf=try #require(PDFDocument(data:ReviewPDF.data(p))),text=try #require(pdf.string)
        #expect(text.contains("Resumen global") && text.contains("Fórmulas exactas Excel") && text.contains("Patrones A1 Excel"))
        #expect(text.contains("Datos!C1") && text.contains("Datos!C4"))
        #expect(!text.contains("Texto bruto:") && !text.contains("Pasajes consecutivos A/B"))
        let csv=String(decoding:try ReportExporter.csv(p),as:UTF8.self)
        #expect(csv.contains("excel_formulas") && csv.contains("xlsx-compare-1"))
        let json=try #require(JSONSerialization.jsonObject(with:ReportExporter.json(p)) as? [String:Any])
        #expect(json["schema"] as? Int==3)
        let pair=try #require(json["activePair"] as? [String:Any]),comparison=try #require(pair["comparison"] as? [String:Any])
        #expect(comparison["spreadsheet"] != nil)
    }
}
