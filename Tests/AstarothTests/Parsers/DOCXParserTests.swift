import Foundation
import Testing
import AstarothCore
@testable import AstarothParsers

struct DOCXParserTests {
    @Test func oversizedNamespaceCannotAmplifyProvenanceMemory() throws {
        let xml = Data(("<root xmlns=\"" + String(repeating: "x", count: 2048) + "\"/>").utf8)
        #expect(throws: AstarothError.limit("nombre XML")) { try SafeXML.parse(xml, limits: Limits(), deadline: .now.advanced(by: .seconds(2))) }
    }
    @Test func currentTextAndOriginalHash() throws {
        let doc = try snapshot("a")
        #expect(doc.parsed.segments.filter { $0.kind == .current }.map(\.text) == ["uno dos tres cuatro"])
        #expect(doc.sha256 == Hashing.sha256(try fixture("a")))
        #expect(doc.parsed.properties.contains { $0.key.contains("creator") && $0.original == "Autor sintético" })
        #expect(doc.parsed.properties.contains { $0.key.hasSuffix("}modified") && $0.state == .absent })
        #expect(doc.parsed.coverage.contains { $0.key == "comments" && $0.state == .absent })
        #expect(doc.parsed.coverage.contains { $0.key == "PDF" && $0.state == .unsupported })
    }
    @Test func namespacePrefixDoesNotChangeMeaning() throws {
        let a = try snapshot("a").parsed, b = try snapshot("equivalent-prefix").parsed
        #expect(a == b)
    }
    @Test func resolvesMainPartByRelationship() throws {
        let parsed = try snapshot("relocated").parsed
        #expect(parsed.mainPart == "custom/main.xml")
        #expect(parsed.segments.first?.source.part == "custom/main.xml")
    }
    @Test func revisionsAndHiddenTextAreSeparate() throws {
        let parsed = try snapshot("rich").parsed
        #expect(parsed.segments.contains { $0.kind == .deleted && $0.text == "borrado antiguo" })
        #expect(parsed.segments.contains { $0.kind == .hidden && $0.text == "oculto intencional" })
        #expect(parsed.segments.contains { $0.kind == .inserted && $0.text == "insertado" })
        #expect(parsed.segments.contains { $0.kind == .current && $0.text == "actual insertado" })
        #expect(parsed.segments.contains { $0.kind == .header && $0.text == "encabezado sintético" })
        #expect(parsed.segments.contains { $0.kind == .footer && $0.text == "pie sintético" })
        #expect(parsed.segments.contains { $0.kind == .comment && $0.text == "comentario sintético" })
        #expect(parsed.structure.map(\.kind) == ["p", "tbl", "tr", "tc", "p", "p"])
        #expect(parsed.identifiers.contains { $0.kind == "rsid" && $0.value == "77665544" })
        #expect(parsed.resources.count == 1)
        #expect(parsed.issues.contains { $0.contains("externas") })
    }
    @Test(arguments: ["traversal", "absolute", "symlink", "duplicate", "encrypted", "xxe", "xxe-utf16", "malformed", "crc", "truncated"])
    func rejectsUnsafeOrDamaged(_ name: String) throws {
        let data = try fixture(name)
        do { _ = try DOCXParser.parse(data); Issue.record("Debió rechazar \(name)") }
        catch is AstarothError { }
        catch { Issue.record("Error sin clasificar: \(error)") }
    }
    @Test(arguments: ["deep", "bomb"])
    func rejectsLimits(_ name: String) throws {
        do { _ = try DOCXParser.parse(fixture(name)); Issue.record("Debió limitar \(name)") }
        catch AstarothError.limit { }
        catch { Issue.record("Error de límite inesperado: \(error)") }
    }
    @Test func customLimitsAreEnforced() throws {
        let data = try fixture("a")
        var limits = Limits(); limits.entries = 1
        #expect(throws: AstarothError.limit("número de entradas ZIP")) { try DOCXParser.parse(data, limits: limits) }
        limits = Limits(); limits.xmlBytes = 10
        #expect(throws: AstarothError.limit("XML")) { try DOCXParser.parse(data, limits: limits) }
    }
    @Test func optionalMissingAndDamagedHaveDistinctStates() throws {
        let missing = try snapshot("missing-optional").parsed
        let broken = try snapshot("broken-optional").parsed
        #expect(missing.coverage.contains { $0.key == "comments" && $0.state == .unreadable })
        #expect(broken.coverage.contains { $0.key == "comments" && $0.state == .error })
    }
    @Test func detectsMutationDuringAcquisition() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".docx")
        defer { try? FileManager.default.removeItem(at: url) }
        try fixture("a").write(to: url)
        var mutated = false
        #expect(throws: AstarothError.changedSource) {
            try StableAcquisition.read(url) { _ in
                guard mutated == false else { return }; mutated = true
                let writer = try FileHandle(forWritingTo: url); defer { try? writer.close() }
                try writer.seekToEnd(); try writer.write(contentsOf: Data([0]))
            }
        }
    }
    @Test func originalRemainsIntact() async throws {
        let url = try fixtureURL("a"), before = try fixture("a")
        let acquired = try await DocumentImporter.acquire(url, role: .subject)
        #expect(acquired.bytes == before)
        #expect(try Data(contentsOf: url) == before)
    }
    @Test func cancellationStopsBeforeParsing() async throws {
        let task = Task {
            withUnsafeCurrentTask { $0?.cancel() }
            return try DOCXParser.parse(fixture("rich"))
        }
        do { _ = try await task.value; Issue.record("Debió cancelar") }
        catch is CancellationError { }
    }
}
