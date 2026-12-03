import Foundation
import Testing
import AstarothCore
import AstarothAnalysis
import AstarothParsers
struct GlobalReviewTests {
    @Test func distinguishesMixedPendingAndCalculatedPairs() throws {
        var project=Project();let a=try snapshot("a"),b=try snapshot("b"),x=try spreadsheetSnapshot("base"),y=try spreadsheetSnapshot("shifted")
        project.documents=[a,b,x,y]
        var summary=GlobalReview.build(project)
        #expect(summary.rows.count==6 && summary.comparable==2 && summary.pending==2 && summary.calculated==0)
        project.corpus=try CorpusEngine.run(project.documents)
        summary=GlobalReview.build(project)
        #expect(summary.calculated==2 && summary.pending==0 && summary.rows.filter { !$0.comparable }.count==4)
        #expect(ReviewMetric.values.metric(summary.rows.first { $0.format=="DOCX" }!,adjusted:false) == nil)
    }
    @Test func countsLatestCurrentContextsRatherThanJournalEventsOrReviewedPairs() throws {
        var p=Project();let a=try snapshot("a"),b=try snapshot("b");p.documents=[a,b]
        let context=ReviewContext(leftID:a.id,rightID:b.id,leftHash:a.sha256,rightHash:b.sha256,referenceHash:nil,targetID:"control",title:"Control")
        let first=ReviewEvent(context:context,previousID:nil,status:.contrast,note:"Primera",bookmarked:true,author:"Revisor")
        p.reviewEvents=[first,ReviewEvent(context:context,previousID:first.id,status:.reviewed,note:"Última",bookmarked:false,author:"Revisor")]
        let current=GlobalReview.build(p)
        #expect(current.currentAnnotations==1 && current.contrast==0 && current.bookmarks==0)
        #expect(current.rows[0].annotations==1 && current.rows[0].state=="Pendiente")
        p.documents.removeLast()
        let retired=GlobalReview.build(p)
        #expect(retired.currentAnnotations==0 && retired.historicalAnnotations==1)
    }
    @Test func globalDetailsRetainActiveVisualAndPassageEvidence() throws {
        var p=Project();let a=try snapshot("visual-base"),b=try snapshot("visual-cropped");p.documents=[a,b]
        var pair=PairAnalysis(leftID:a.id,rightID:b.id,comparison:try ComparisonEngine.run(a,b),passages:try PassageEngine.run(a,b))
        pair.visual=try VisualComparisonEngine.run(VisualIndexBuilder.run(a),VisualIndexBuilder.run(b));p.activePair=pair
        let row=GlobalReview.build(p).rows[0]
        #expect(row.visualCandidates==1 && row.visualExact==0 && row.passages==pair.passages.passages.count)
    }
    @Test func reverseActivePairKeepsDisplayedDenominatorsCorrect() throws {
        var p=Project();let a=try spreadsheetSnapshot("base"),b=try spreadsheetSnapshot("reference");p.documents=[a,b]
        p.activePair=PairAnalysis(leftID:b.id,rightID:a.id,comparison:try ComparisonEngine.run(b,a),passages:try PassageEngine.run(b,a))
        let row=GlobalReview.build(p).rows[0],original=try #require(p.activePair?.comparison.spreadsheet)
        #expect(row.spreadsheet?.values.left==original.values.right && row.spreadsheet?.values.right==original.values.left)
    }
}
