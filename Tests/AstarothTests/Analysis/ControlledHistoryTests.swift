import Foundation
import Testing
import AstarothCore
import AstarothAnalysis
import AstarothParsers

struct ControlledHistoryTests {
    @Test func sharedTemplateIsExplainedWithoutErasingIdentifiers() throws {
        let a=try snapshot("control-base"), b=try snapshot("control-independent"), ref=try snapshot("control-reference",role:.reference)
        let result=try ComparisonEngine.run(a,b,reference:ref)
        #expect(result.raw.shared > 0)
        #expect(result.adjusted?.shared == 0)
        #expect(result.findings.contains { $0.dimension == "Identificadores" })
        #expect(try PassageEngine.run(a,b,reference:ref).passages.allSatisfy(\.allGramsInReference))
    }
    @Test func copiedParagraphIsLocatedAfterAnExtraParagraph() throws {
        let a=try snapshot("control-base"), b=try snapshot("control-copy"), ref=try snapshot("control-reference",role:.reference)
        let p=try #require(PassageEngine.run(a,b,reference:ref).passages.first { !$0.allGramsInReference })
        #expect(p.left.text == "El análisis local conserva los datos originales del documento")
        #expect(p.right.text == p.left.text)
        #expect(p.left.location.path != p.right.location.path)
    }
    @Test func acceptedViewDoesNotImplyNoEditing() throws {
        let retained=try snapshot("control-retained"), accepted=try snapshot("control-accepted"), rejected=try snapshot("control-rejected")
        let current: (DocumentSnapshot)->String = { $0.parsed.segments.filter { $0.kind == .current }.map(\.text).joined() }
        #expect(current(retained) == current(accepted))
        #expect(current(rejected).contains("suprimido"))
        #expect(retained.parsed.segments.contains { $0.kind == .deleted })
        #expect(accepted.parsed.segments.contains { $0.kind == .deleted } == false)
        #expect(retained.sha256 != accepted.sha256)
    }
    @Test(arguments:["control-clean","control-format","control-repacked"])
    func transformationsPreserveCurrentTextNotBinaryIdentity(_ name:String) throws {
        let a=try snapshot("control-base"), b=try snapshot(name)
        let c=try ComparisonEngine.run(a,b)
        #expect(c.raw.score == 1)
        #expect(c.binaryEqual == false)
        if name == "control-clean" { #expect(b.parsed.properties.contains { $0.key.contains("creator") && $0.state == .available } == false) }
        if name == "control-repacked" { #expect(a.parsed == b.parsed) }
    }
    @Test func rasterPreviewIsBoundedAndDoesNotAlterBytes() async throws {
        let d=try snapshot("control-image"), resource=try #require(d.parsed.resources.first), hash=d.sha256
        let image=try await ThumbnailService.shared.load(d,resource:resource)
        #expect(image.width == 32 && image.height == 16)
        #expect(image.png.count < 1024*1024)
        #expect(Hashing.sha256(d.bytes) == hash)
    }
    @Test func invalidRasterProducesFailure() async throws {
        let d=try snapshot("control-image-invalid"), resource=try #require(d.parsed.resources.first)
        await #expect(throws:(any Error).self) { try await ThumbnailService.shared.load(d,resource:resource) }
    }
}
