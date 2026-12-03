import Foundation
import Testing
import AstarothCore
import AstarothParsers
import AstarothAnalysis
import AstarothStorage
struct VisualComparisonTests {
    @Test(arguments:["scaled","jpeg","cropped"])
    func findsControlledTransformations(_ variant:String) throws {
        let a=try snapshot("visual-base"),b=try snapshot("visual-"+variant)
        let x=try VisualIndexBuilder.run(a),y=try VisualIndexBuilder.run(b)
        let report=try VisualComparisonEngine.run(x,y)
        let match=try #require(report.matches.first)
        #expect(!match.exactBytes)
        #expect(try #require(match.distance)<=10)
        if variant=="cropped" { #expect(match.region != .full) }
        #expect(Hashing.sha256(a.bytes)==a.sha256 && Hashing.sha256(b.bytes)==b.sha256)
    }
    @Test func differentImageDoesNotMatchTheseControls() throws {
        let a=try VisualIndexBuilder.run(snapshot("visual-base")),b=try VisualIndexBuilder.run(snapshot("visual-different"))
        #expect(try VisualComparisonEngine.run(a,b).matches.isEmpty)
    }
    @Test func flatAndInvalidAreUnavailableNotZeroSimilarity() throws {
        let a=try VisualIndexBuilder.run(snapshot("visual-base"))
        for name in ["visual-flat","visual-invalid"] {
            let b=try VisualIndexBuilder.run(snapshot(name)),c=try VisualComparisonEngine.run(a,b)
            #expect(b.images.first?.issue != nil)
            #expect(c.partial && c.matches.isEmpty)
        }
    }
    @Test func sameBytesKeepExactIdentityEvenWithoutVisualDetail() throws {
        let a=try VisualIndexBuilder.run(snapshot("visual-flat")),c=try VisualComparisonEngine.run(a,a)
        #expect(c.matches.first?.exactBytes == true && c.matches.first?.distance == nil)
    }
    @Test func visualResultRoundTripsAndRejectsTampering() throws {
        let a=try snapshot("visual-base"),b=try snapshot("visual-cropped")
        var p=Project();p.documents=[a,b]
        var pair=PairAnalysis(leftID:a.id,rightID:b.id,comparison:try ComparisonEngine.run(a,b),passages:try PassageEngine.run(a,b))
        pair.visual=try VisualComparisonEngine.run(VisualIndexBuilder.run(a),VisualIndexBuilder.run(b));p.activePair=pair
        #expect(try ProjectStore.decoded(ProjectStore.encoded(p)) == p)
        p.activePair?.visual?.matches[0].distance=63
        #expect(throws:AstarothError.integrity) { try ProjectStore.decoded(ProjectStore.encoded(p)) }
    }
    @Test func capsInputsAndRetainedMatches() throws {
        var a=try VisualIndexBuilder.run(snapshot("visual-flat"))
        let record=try #require(a.images.first)
        a.images=(0..<32).map { index in
            var copy=record;copy.resource.part="word/media/image\(index).png";return copy
        }
        a.totalResources=32
        let result=try VisualComparisonEngine.run(a,a)
        #expect(result.matches.count==256 && result.omittedMatches==768 && result.partial)
        a.images.append(record)
        #expect(throws:AstarothError.limit("32 recursos por lado")) { try VisualComparisonEngine.run(a,a) }
    }
    @Test func missingRelatedImageKeepsValidResourcesAndPartialCoverage() throws {
        let a=try VisualIndexBuilder.run(snapshot("visual-missing"))
        #expect(a.images.count==1 && a.images[0].issue == nil)
        #expect(!a.extractionIssues.isEmpty)
        let result=try VisualComparisonEngine.run(a,a)
        #expect(result.partial && result.matches.first?.exactBytes == true)
    }
    @Test func hyperlinkDoesNotReduceEmbeddedImageCoverage() throws {
        let document=try snapshot("visual-hyperlink"),a=try VisualIndexBuilder.run(document)
        #expect(!document.parsed.issues.isEmpty && a.extractionIssues.isEmpty)
        #expect(a.images.count==1 && a.images[0].issue == nil)
        #expect(try !VisualComparisonEngine.run(a,a).partial)
    }
    @Test func cancelledIndexDoesNotReturnPartialResult() async throws {
        let a=try snapshot("visual-base")
        let task=Task { withUnsafeCurrentTask { $0?.cancel() };return try await VisualIndexBuilder.build(a) }
        do { _=try await task.value;Issue.record("Debe cancelar") } catch is CancellationError {}
    }
}
