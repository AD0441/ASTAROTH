import Foundation
import Testing
import AstarothCore
import AstarothAnalysis
import AstarothStorage

struct PassageCorpusTests {
    func document(_ text: [String]) throws -> DocumentSnapshot {
        var d = try snapshot("a")
        d.parsed.segments = text.enumerated().map { index, value in Segment(value, .current, Location("word/document.xml", "/p[\(index+1)]")) }
        return d
    }
    @Test func joinsOverlappingGramsWithPunctuationAndReference() throws {
        let a = try document(["Guía: revisión de documentos, con fuentes originales."])
        let b = try document(["Antes. Guía: revisión de documentos, con fuentes originales. Después."])
        let ref = try document(["Guía revisión de documentos"])
        let report = try PassageEngine.run(a,b,reference: ref)
        let p = try #require(report.passages.first)
        #expect(p.words == 7)
        #expect(p.left.text == "Guía: revisión de documentos, con fuentes originales")
        #expect(p.left.location.tokenStart == 0 && p.right.location.tokenStart == 1)
        #expect(p.referenceGrams == 2)
        #expect(p.left.runs.contains { $0.inReference })
        #expect(p.left.runs.contains { !$0.inReference })
        #expect(p.referenceLocations.isEmpty == false)
    }
    @Test func cannotJoinAcrossParagraphsOrNonAdjacentCounterparts() throws {
        let a = try document(["uno dos tres cuatro", "cinco seis siete"])
        let b = try document(["uno dos tres", "dos tres cuatro", "cinco seis siete"])
        let report = try PassageEngine.run(a,b)
        #expect(report.passages.allSatisfy { $0.words == 3 })
        #expect(report.passages.count == 3)
    }
    @Test func referenceMarkingDoesNotChangeJaccardAndAllMarkedIsNotFullExclusion() throws {
        let a = try document(["uno dos tres cuatro cinco seis"]), b = try document(["uno dos tres cuatro cinco seis"])
        let ref = try document(["uno dos tres", "cuatro cinco seis"])
        let before = try ComparisonEngine.run(a,b,reference: ref)
        let report = try PassageEngine.run(a,b,reference: ref)
        #expect(report.passages.first?.referenceGrams == 2)
        #expect(report.passages.first?.allGramsInReference == false)
        #expect(try ComparisonEngine.run(a,b,reference: ref) == before)
    }
    @Test func completePassageIsIndependentOfTwoHundredFindingLimit() throws {
        let words = (0..<350).map { "palabra\($0)" }.joined(separator: " ")
        let a = try document([words]), b = try document([words])
        #expect(try ComparisonEngine.run(a,b).findings.filter { $0.dimension == "Texto" }.count == 200)
        let result = try PassageEngine.run(a,b)
        #expect(result.passages.first?.words == 350)
        #expect(result.partial == false)
    }
    @Test func repeatedPositionsAreBoundedAndDeterministic() throws {
        let a = try document([Array(repeating: "igual", count: 100).joined(separator: " ")])
        let x = try PassageEngine.run(a,a), y = try PassageEngine.run(a,a)
        #expect(x == y)
        #expect(x.partial)
        #expect(x.candidatePairs <= 250000)
    }
    @Test func corpusMetricsMatchPairEngineWithUnicodeAndReference() throws {
        let names = ["a","b","unicode","unicode-decomposed","short","empty"]
        let docs = try names.map { try snapshot($0) }, ref = try snapshot("reference",role: .reference)
        let corpus = try CorpusEngine.run(docs,reference: ref)
        #expect(corpus.pairs.count == 15)
        for pair in corpus.pairs {
            let a = try #require(docs.first { $0.id == pair.leftID }), b = try #require(docs.first { $0.id == pair.rightID })
            let expected = try ComparisonEngine.run(a,b,reference: ref)
            #expect(pair.raw == expected.raw)
            #expect(pair.adjusted == expected.adjusted)
        }
        #expect(corpus.pairs.first { $0.leftID == docs[4].id && $0.rightID == docs[5].id }?.raw?.score == nil)
    }
    @Test func frequencyCountsDocumentsRatherThanOccurrences() throws {
        let a = try document(["uno dos tres", "uno dos tres"]), b = try document(["uno dos tres"]), c = try document(["otro texto diferente"])
        let result = try CorpusEngine.run([a,b,c])
        #expect(result.frequencies.first { $0.text == "uno dos tres" }?.documents == 2)
    }
    @Test func opensLegacySchemaOneExample() throws {
        var p = Project(); p.schema = 1
        p.documents = try [snapshot("a"),snapshot("b")]
        p.comparison = try ComparisonEngine.run(p.documents[0],p.documents[1])
        let data = try ProjectStore.encoded(p)
        let reopened = try ProjectStore.decoded(data)
        #expect(reopened.schema == 1 && reopened.comparison == p.comparison)
    }
    @Test func verifiesNewPairCorpusAndManualHistory() throws {
        var p = Project(); p.documents = try [snapshot("a"),snapshot("b"),snapshot("independent")]
        let a=p.documents[0], b=p.documents[1], comparison=try ComparisonEngine.run(a,b)
        p.activePair = PairAnalysis(leftID:a.id,rightID:b.id,comparison:comparison,passages:try PassageEngine.run(a,b))
        p.corpus = try CorpusEngine.run(p.documents)
        let context=ReviewContext(leftID:a.id,rightID:b.id,leftHash:a.sha256,rightHash:b.sha256,referenceHash:nil,targetID:comparison.findings[0].id,title:"Hallazgo sintético")
        let first=ReviewEvent(context:context,previousID:nil,status:.pending,note:"Contrastar",bookmarked:true,author:"Revisor sintético")
        let second=ReviewEvent(context:context,previousID:first.id,status:.reviewed,note:"Comprobado",bookmarked:true,author:"Revisor sintético")
        p.reviewEvents=[first,second]
        #expect(try ProjectStore.decoded(ProjectStore.encoded(p)) == p)
        p.corpus?.pairs[0].raw?.shared = 999
        #expect(throws:AstarothError.integrity) { try ProjectStore.decoded(ProjectStore.encoded(p)) }
    }
}
