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
