import Foundation
import Testing
import AstarothCore
import AstarothAnalysis
import AstarothReports

struct ReportTests {
    @Test(arguments: ["=1+1", "+SUM(A1)", "-2+3", "@formula", "  =1", "\ttext", "\rtext", "\ntext"])
    func neutralizesCSVFormulas(_ value: String) { #expect(ReportExporter.csvCell(value).hasPrefix("\"'")) }
    @Test func escapesCSV() { #expect(ReportExporter.csvCell("a,\"b\"\n") == "\"a,\"\"b\"\"\n\"") }
    @Test func exportsExactlyTheDisplayedMetricsAndFindings() throws {
        var p = Project(name: "=PROYECTO()")
        p.documents = try [snapshot("a"), snapshot("b")]
        let comparison = try ComparisonEngine.run(p.documents[0], p.documents[1]); p.comparison = comparison
        let data = try ReportExporter.json(p)
        let object = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        let c = try #require(object["comparison"] as? [String: Any])
        let raw = try #require(c["raw"] as? [String: Any])
        #expect(raw["shared"] as? Int == 1)
        #expect(raw["union"] as? Int == 3)
        #expect((c["findings"] as? [[String: Any]])?.count == comparison.findings.count)
        #expect(object["bytes"] == nil)
        let csv = String(decoding: try ReportExporter.csv(p), as: UTF8.self)
        #expect(csv.contains("\"'=PROYECTO()\""))
        #expect(csv.contains("0.3333333333333333"))
    }
}

struct CorpusReportTests {
    @Test func exportsEveryPairAndManualEventsWithoutEmbeddingOriginalBytes() throws {
        var p=Project(name:"=CORPUS()")
        p.documents=try [snapshot("a"),snapshot("b"),snapshot("independent")]
        p.corpus=try CorpusEngine.run(p.documents)
        let a=p.documents[0],b=p.documents[1]
        let context=ReviewContext(leftID:a.id,rightID:b.id,leftHash:a.sha256,rightHash:b.sha256,referenceHash:nil,targetID:"control",title:"Nota manual")
        p.reviewEvents=[ReviewEvent(context:context,previousID:nil,status:.reviewed,note:"=NOTA()",bookmarked:true,author:"Revisor sintético")]
        let csv=String(decoding:try ReportExporter.csv(p),as:UTF8.self)
        #expect(csv.components(separatedBy:"\r\n").filter { !$0.isEmpty }.count == 4)
        #expect(csv.contains("\"'=CORPUS()\""))
        let report=try #require(JSONSerialization.jsonObject(with:ReportExporter.json(p)) as? [String:Any])
        let corpus=try #require(report["corpus"] as? [String:Any])
        #expect((corpus["pairs"] as? [[String:Any]])?.count == 3)
        #expect((report["reviewEvents"] as? [[String:Any]])?.count == 1)
        #expect((report["sources"] as? [[String:Any]])?.first?["bytes"] is Int)
    }
}
