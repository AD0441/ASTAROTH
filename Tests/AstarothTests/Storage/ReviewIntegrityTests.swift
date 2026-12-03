import Foundation
import Testing
import AstarothCore
import AstarothAnalysis
import AstarothStorage

struct ReviewIntegrityTests {
    @Test func opensActualVersionOneProjectWithoutNewFields() throws {
        let url=try #require(Bundle.module.url(forResource:"legacy-project-v1",withExtension:"json",subdirectory:"Fixtures"))
        let p=try ProjectStore.decoded(Data(contentsOf:url))
        #expect(p.schema == 1)
        #expect(p.activePair == nil && p.corpus == nil && p.reviewEvents == nil)
        #expect(p.comparison?.raw.shared == 100)
    }
    @Test func rejectsAlteredPassageEvenIfJaccardIsIntact() throws {
        var p=Project();p.documents=try [snapshot("a"),snapshot("b")]
        let a=p.documents[0],b=p.documents[1]
        p.activePair=PairAnalysis(leftID:a.id,rightID:b.id,comparison:try ComparisonEngine.run(a,b),passages:try PassageEngine.run(a,b))
        p.activePair?.passages.passages[0].words=800
        #expect(throws:AstarothError.integrity) { try ProjectStore.decoded(ProjectStore.encoded(p)) }
    }
    @Test func cannotAttachHistoryToAnotherEvidence() throws {
        var p=Project();p.documents=try [snapshot("a"),snapshot("b")]
        let a=p.documents[0],b=p.documents[1]
        let c=ReviewContext(leftID:a.id,rightID:b.id,leftHash:a.sha256,rightHash:b.sha256,referenceHash:nil,targetID:"first",title:"Control")
        let first=ReviewEvent(context:c,previousID:nil,status:.reviewed,note:"Nota",bookmarked:false,author:"Revisor sintético")
        var other=c;other.targetID="other"
        p.reviewEvents=[first,ReviewEvent(context:other,previousID:first.id,status:.reviewed,note:"Otra",bookmarked:false,author:"Revisor sintético")]
        #expect(throws:AstarothError.integrity) { try ProjectStore.decoded(ProjectStore.encoded(p)) }
    }
    @Test func corpusErrorIsNotZero() throws {
        let good=try snapshot("a"),other=try snapshot("b")
        var oversized=try snapshot("independent")
        oversized.parsed.segments=[Segment(Array(repeating:"palabra",count:100001).joined(separator:" "),.current,Location("word/document.xml","/p"))]
        let c=try CorpusEngine.run([good,other,oversized])
        #expect(c.pairs.count == 3)
        #expect(c.pairs.filter { $0.issue != nil && $0.raw == nil }.count == 2)
        #expect(c.pairs.filter { $0.raw?.score != nil }.count == 1)
    }
    @Test func corpusCancellationIsPropagated() async throws {
        let docs=try [snapshot("a"),snapshot("b")]
        let task=Task { withUnsafeCurrentTask { $0?.cancel() }; return try await CorpusEngine.analyze(docs) }
        do { _=try await task.value; Issue.record("Debió cancelar") } catch is CancellationError {}
    }
}
