import Foundation
import Testing
import AstarothCore
import AstarothAnalysis

struct ComparisonTests {
    @Test func knownJaccardAndReferenceExclusion() throws {
        let result = try ComparisonEngine.run(snapshot("a"), snapshot("b"), reference: snapshot("reference", role: .reference))
        #expect(result.raw.shared == 1)
        #expect(result.raw.union == 3)
        #expect(result.raw.score == 1.0 / 3.0)
        let adjusted = try #require(result.adjusted)
        #expect(adjusted.shared == 0)
        #expect(adjusted.union == 2)
        #expect(adjusted.excludedLeft == 1 && adjusted.excludedRight == 1)
        #expect(adjusted.score == 0)
        let finding = try #require(result.findings.first { $0.dimension == "Texto" })
        #expect(finding.sources.count == 3)
        #expect(finding.sources.first?.locations.first?.tokenStart == 0)
        #expect(finding.sources.first?.locations.first?.part == "word/document.xml")
    }
    @Test func binaryAndTextIdentityAreDifferent() throws {
        let a = try snapshot("a"), b = try snapshot("equivalent-prefix")
        let c = try ComparisonEngine.run(a, b)
        #expect(c.binaryEqual == false)
        #expect(c.raw.score == 1)
        #expect(try ComparisonEngine.run(a, a).binaryEqual)
    }
    @Test func independentDocumentsHaveZeroSharedTrigrams() throws {
        let c = try ComparisonEngine.run(snapshot("a"), snapshot("independent"))
        #expect(c.raw.shared == 0)
        #expect(c.raw.score == 0)
    }
    @Test(arguments: ["empty", "short"])
    func emptyUnionIsUnavailable(_ name: String) throws {
        let c = try ComparisonEngine.run(snapshot(name), snapshot(name))
        #expect(c.raw.score == nil)
        #expect(c.raw.union == 0)
    }
    @Test func removingWholeReferenceCannotBecomePerfectMatch() throws {
        let a = try snapshot("a")
        let c = try ComparisonEngine.run(a, a, reference: a)
        #expect(c.raw.score == 1)
        #expect(c.adjusted?.score == nil)
    }
    @Test func unicodeNormalizationIsCanonical() throws {
        #expect(ComparisonEngine.normalizedTokens("ÁRBOL cafe\u{301} nin\u{303}o") == ["árbol", "café", "niño"])
        #expect(try ComparisonEngine.run(snapshot("unicode"), snapshot("unicode-decomposed")).raw.score == 1)
    }
    @Test func deterministicResultsExcludeAcquisitionIdentifiers() throws {
        let a = try snapshot("a"), b = try snapshot("b")
        var reacquired = a; reacquired.id = UUID(); reacquired.acquiredAt = Date()
        #expect(try ComparisonEngine.run(a, b) == ComparisonEngine.run(reacquired, b))
    }
    @Test func exactResourcesAndIdentifiersHaveSources() throws {
        let a = try snapshot("rich")
        let c = try ComparisonEngine.run(a, a)
        #expect(c.findings.contains { $0.dimension == "Recursos" && $0.sources.allSatisfy { $0.sha256 == a.sha256 && $0.locations.isEmpty == false } })
        #expect(c.findings.contains { $0.dimension == "Identificadores" })
        #expect(c.findings.contains { $0.dimension == "Rastros de edición" })
    }
    @Test func textDifferencesAreLocatable() throws {
        let c = try ComparisonEngine.run(snapshot("a"), snapshot("b"))
        #expect(c.findings.filter { $0.dimension == "Diferencias textuales" }.count == 2)
        #expect(c.findings.filter { $0.dimension == "Diferencias textuales" }.allSatisfy { $0.sources.first?.locations.first?.path.contains("}p[1]") == true })
    }
}
