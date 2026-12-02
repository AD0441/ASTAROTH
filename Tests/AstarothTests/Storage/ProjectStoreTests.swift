import Foundation
import Testing
import AstarothCore
import AstarothAnalysis
import AstarothStorage

struct ProjectStoreTests {
    func project() throws -> Project {
        var p = Project(name: "Proyecto sintético")
        p.documents = try [snapshot("a"), snapshot("b"), snapshot("reference", role: .reference)]
        p.comparison = try ComparisonEngine.run(p.documents[0], p.documents[1], reference: p.documents[2])
        return p
    }
    @Test func roundTripVerifiesBytesAndResults() async throws {
        let p = try project(), url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".astaroth")
        defer { try? FileManager.default.removeItem(at: url) }
        try await ProjectStore.save(p, to: url)
        let reopened = try await ProjectStore.open(url)
        #expect(reopened == p)
    }
    @Test func rejectsTamperedBytes() throws {
        var p = try project(); p.documents[0].bytes.append(0)
        #expect(throws: AstarothError.integrity) { try ProjectStore.decoded(ProjectStore.encoded(p)) }
    }
    @Test func rejectsTamperedResults() throws {
        var p = try project(); p.comparison?.raw.shared = 42
        #expect(throws: AstarothError.integrity) { try ProjectStore.decoded(ProjectStore.encoded(p)) }
    }
    @Test func rejectsFutureSchema() throws {
        var p = try project(); p.schema = 900
        #expect(throws: AstarothError.schema) { try ProjectStore.decoded(ProjectStore.encoded(p)) }
    }
    @Test func cancelledSaveKeepsPreviousFile() async throws {
        let p = try project(), url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".astaroth")
        defer { try? FileManager.default.removeItem(at: url) }
        let original = Data("previous".utf8); try original.write(to: url)
        let task = Task {
            withUnsafeCurrentTask { $0?.cancel() }
            try await ProjectStore.save(p, to: url)
        }
        do { try await task.value; Issue.record("Debió cancelar") } catch is CancellationError { }
        #expect(try Data(contentsOf: url) == original)
    }
}
