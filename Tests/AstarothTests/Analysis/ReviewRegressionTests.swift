import Foundation
import Testing
import AstarothCore
import AstarothAnalysis
import AstarothStorage
import AstarothReports

struct ReviewRegressionTests {
    private func document(_ texts: [String]) throws -> DocumentSnapshot {
        var value=try snapshot("a")
        value.parsed.segments=texts.enumerated().map { Segment($0.element,.current,Location("word/document.xml","/p[\($0.offset+1)]")) }
        return value
    }
    @Test func normalizationBeforeSplittingMatchesHistoricalMetric() throws {
        let a=try document(["alpha \u{2ADC} beta gamma"]), b=try document(["alpha beta gamma"])
        let expected=try ComparisonEngine.run(a,b).raw
        let corpus=try CorpusEngine.run([a,b])
        #expect(expected.shared == 0 && expected.union == 3)
        #expect(corpus.pairs[0].raw == expected)
        let passages=try PassageEngine.run(a,b)
        #expect(passages.partial && passages.passages.isEmpty)
    }
    @Test func referenceGroupsMayBeInSeparateParagraphs() throws {
        let a=try document(["uno dos tres cuatro"]), ref=try document(["uno dos tres","dos tres cuatro"])
        let passage=try #require(PassageEngine.run(a,a,reference:ref).passages.first)
        #expect(passage.allGramsInReference)
        #expect(passage.referenceLocations.count == 2)
        #expect(!ref.parsed.segments.contains { $0.text == passage.left.text })
    }
    @Test func cappedRepeatedPositionsStillExtendRetainedSeedCompletely() throws {
        let text=(Array(repeating:"igual",count:100)+["final","único","completo"]).joined(separator:" ")
        let a=try document([text]), result=try PassageEngine.run(a,a)
        #expect(result.partial)
        #expect(result.passages.contains { $0.words == 103 && $0.left.text == text && $0.right.text == text })
    }
    @Test func nativeReaderDataRetainsLongPassage() throws {
        let text=(0..<2200).map { "palabra\($0)" }.joined(separator:" ")
        let a=try document([text]), result=try PassageEngine.run(a,a)
        let passage=try #require(result.passages.first)
        #expect(passage.left.text.count > 12000)
        #expect(passage.left.text == text && passage.words == 2200)
    }
    @Test func compactSchemaReconstructsParsedSourceRatherThanPersistingIt() throws {
        var p=Project();p.documents=try [snapshot("a"),snapshot("b")]
        let data=try ProjectStore.encoded(p)
        let json=try #require(JSONSerialization.jsonObject(with:data) as? [String:Any])
        let stored=try #require(json["documents"] as? [[String:Any]])
        #expect(stored.allSatisfy { $0["parsed"] == nil })
        #expect(try ProjectStore.decoded(data) == p)
        p.documents[0].parsed.segments=[]
        // Original bytes are authoritative, even if a caller has stale derived text.
        #expect(try ProjectStore.decoded(ProjectStore.encoded(p)).documents[0].parsed == snapshot("a").parsed)
    }
    @Test func historyRejectsSecondRootAndFork() throws {
        var p=Project();p.documents=try [snapshot("a"),snapshot("b")]
        let a=p.documents[0], b=p.documents[1]
        let c=ReviewContext(leftID:a.id,rightID:b.id,leftHash:a.sha256,rightHash:b.sha256,referenceHash:nil,targetID:"x",title:"Control")
        let root=ReviewEvent(context:c,previousID:nil,status:.pending,note:"Uno",bookmarked:false,author:"Control")
        let child=ReviewEvent(context:c,previousID:root.id,status:.reviewed,note:"Dos",bookmarked:false,author:"Control")
        p.reviewEvents=[root,child]
        #expect(try ProjectStore.decoded(ProjectStore.encoded(p)) == p)
        for predecessor in [nil,root.id] {
            p.reviewEvents=[root,child,ReviewEvent(context:c,previousID:predecessor,status:.contrast,note:"Rama",bookmarked:false,author:"Control")]
            #expect(throws:AstarothError.integrity) { try ProjectStore.decoded(ProjectStore.encoded(p)) }
        }
    }
    @Test func reverseNotesCountInPairAndChangedReferenceIsHistorical() throws {
        var p=Project();p.documents=try [snapshot("a"),snapshot("b")];p.corpus=try CorpusEngine.run(p.documents)
        let a=p.documents[0],b=p.documents[1]
        let c=ReviewContext(leftID:b.id,rightID:a.id,leftHash:b.sha256,rightHash:a.sha256,referenceHash:nil,targetID:"reverse",title:"B frente a A")
        p.reviewEvents=[ReviewEvent(context:c,previousID:nil,status:.reviewed,note:"Revisión invertida",bookmarked:false,author:"Control")]
        #expect(c.isAvailable(in:p.documents))
        let csv=String(decoding:try ReportExporter.csv(p),as:UTF8.self)
        #expect(csv.components(separatedBy:"\r\n")[1].components(separatedBy:",")[15] == "\"1\"")
        p.documents.append(try snapshot("reference",role:.reference))
        #expect(!c.isAvailable(in:p.documents))
        #expect(String(decoding:try ReportExporter.csv(p),as:UTF8.self).components(separatedBy:"\r\n")[1].components(separatedBy:",")[15] == "\"0\"")
    }
    @Test func refusesOversizedRetainedModelsBeforePublishingCorpus() async throws {
        var p=Project()
        for _ in 0..<4 { p.documents.append(try document([String(repeating:"x",count:33*1024*1024)])) }
        #expect(p.documents.reduce(0) { $0+$1.bytes.count } < CorpusBudget.acquiredBytes)
        do { try await ProjectStore.ensureFits(p); Issue.record("Debe rechazar el modelo extraído antes de publicarlo") }
        catch { #expect(error as? AstarothError == .limit("128 MiB de modelos extraídos del corpus")) }
    }
    @Test func failedIndexHasExplicitDenominatorAndUnknownExclusions() throws {
        let a=try snapshot("a"), b=try document([Array(repeating:"palabra",count:100001).joined(separator:" ")])
        var p=Project();p.documents=[a,b];p.corpus=try CorpusEngine.run([a,b])
        #expect(p.corpus?.indexedDocumentIDs == [a.id])
        let row=String(decoding:try ReportExporter.csv(p),as:UTF8.self).components(separatedBy:"\r\n")[1]
        let cells=row.components(separatedBy:",")
        #expect(cells[10] == "\"\"" && cells[11] == "\"\"")
    }
}
