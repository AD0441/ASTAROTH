import Testing
import AstarothCore
import AstarothAnalysis

struct ReviewProjectionTests {
    @Test func dimensionsUseExistingEvidenceWithoutChangingMetrics() throws {
        let result = try ComparisonEngine.run(snapshot("a"), snapshot("b"), reference: snapshot("reference"))
        let textual = result.findings.filter(ReviewDimension.text.includes)
        #expect(textual.contains { $0.dimension == "Texto" })
        #expect(textual.contains { $0.dimension == "Diferencias textuales" })
        #expect(textual.contains { $0.dimension == "Metadatos" } == false)
        #expect(result.raw.shared == 1 && result.raw.union == 3)
        #expect(result.adjusted?.shared == 0 && result.adjusted?.union == 2)
        #expect(ReviewProjection.dimensions(for:try snapshot("a").parsed).count == 7)
    }
    @Test func metadataUnionRetainsMissingAndOriginalValues() throws {
        var a = try snapshot("a").parsed, b = try snapshot("b").parsed
        a.properties.append(Property("custom:solo-A", "=original", .available, Location("custom.xml", "/property[1]")))
        let rows = ReviewProjection.metadata(left: a, right: b)
        let row = try #require(rows.first { $0.key == "custom:solo-A" })
        #expect(row.left.first?.original == "=original")
        #expect(row.right.isEmpty)
        #expect(Set(rows.map(\.id)).count == rows.count)
        #expect(rows.contains { $0.title == "Autor registrado" })
    }
    @Test func identifierOccurrencesAreGroupedByKindAndOriginalValue() throws {
        var a = try snapshot("a").parsed
        let b = a
        let item = try #require(a.identifiers.first)
        a.identifiers.append(Identifier(item.kind, item.value, Location("word/settings.xml", "/rsid[2]")))
        let rows = ReviewProjection.identifiers(left: a, right: b)
        let row = try #require(rows.first { $0.kind == item.kind && $0.value == item.value })
        #expect(row.left.count == 2)
        #expect(row.right.count == 1)
        #expect(Set(rows.map(\.id)).count == rows.count)
    }
    @Test func resourcesUseExactHashWithoutInferringVisualEquivalence() throws {
        let a = try snapshot("rich").parsed
        var b = a
        let original = try #require(a.resources.first)
        b.resources = [Resource("word/media/renamed.bin", original.bytes, original.sha256)]
        let rows = ReviewProjection.resources(left: a, right: b)
        #expect(rows.count == 1)
        #expect(rows.first?.left.first?.part == original.part)
        #expect(rows.first?.right.first?.part == "word/media/renamed.bin")
    }
    @Test func unreadableIsNotMisreportedAsAbsent() throws {
        var doc = try snapshot("a").parsed
        doc.identifiers = []
        doc.coverage.removeAll { $0.key == "settings" }
        doc.coverage.append(Property("settings", nil, .unreadable, Location("settings.xml", "/")))
        let c = ReviewProjection.coverage(.identifiers, document: doc)
        #expect(c.state == .unreadable)
        #expect(c.partial)
        #expect(c.count == 0)
        doc.issues.append("Un recurso relacionado no está presente.")
        #expect(ReviewProjection.coverage(.resources, document: doc).state == .unreadable)
    }
    @Test func segmentLookupPrefersExactParagraphOverNestedInsertion() throws {
        let doc = try snapshot("rich").parsed
        let current = try #require(doc.segments.first { $0.kind == .current && $0.text == "actual insertado" })
        #expect(ReviewProjection.segment(at: current.source, document: doc)?.text == "actual insertado")
        let insertion = try #require(doc.segments.first { $0.kind == .inserted })
        #expect(ReviewProjection.segment(at: insertion.source, document: doc)?.kind == .inserted)
    }
}
