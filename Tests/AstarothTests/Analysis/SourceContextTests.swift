import Testing
import AstarothAnalysis

struct SourceContextTests {
    @Test func opensSelectedRangeBeyondInitialPreview() throws {
        let text = (0..<20000).map { "palabra\($0)" }.joined(separator: " ")
        let result = try SourceContext.excerpt(text, tokenStart: 19000, tokenCount: 3)
        #expect(result.match == "palabra19000 palabra19001 palabra19002")
        #expect(result.text.contains("palabra19000"))
        #expect(result.text.contains("palabra0 ") == false)
        #expect(result.abbreviated)
    }
    @Test func originalPunctuationAndDecomposedUnicodeArePreserved() throws {
        let result = try SourceContext.excerpt("cafe\u{301}, niño: árbol.", tokenStart: 0, tokenCount: 3)
        #expect(result.match == "cafe\u{301}, niño: árbol")
    }
}
