import Foundation
import AstarothCore

public enum ReportExporter {
    public static func json(_ project: Project) throws -> Data {
        guard let comparison = project.comparison else { throw AstarothError.invalid("compara dos documentos antes de exportar") }
        struct Source: Codable {
            var id: UUID; var name: String; var role: DocumentRole; var sha256: String; var bytes: Int; var acquiredAt: Date; var fileModifiedAt: Date?; var parsed: ParsedDocument
        }
        struct Report: Codable { var schema = 1; var project: String; var sources: [Source]; var runAt: Date?; var comparison: Comparison; var errors: [String] }
        let sources = project.documents.map { Source(id: $0.id, name: $0.name, role: $0.role, sha256: $0.sha256, bytes: $0.bytes.count, acquiredAt: $0.acquiredAt, fileModifiedAt: $0.fileModifiedAt, parsed: $0.parsed) }
        let encoder = JSONEncoder(); encoder.outputFormatting = [.prettyPrinted, .sortedKeys]; encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(Report(project: project.name, sources: sources, runAt: project.lastRunAt, comparison: comparison, errors: project.errors))
    }
    public static func csvCell(_ value: String) -> String {
        let leading = value.trimmingCharacters(in: .whitespacesAndNewlines)
        let dangerous = leading.first.map { "=+-@".contains($0) } ?? false
        let safe = dangerous || value.first == "\t" || value.first == "\r" || value.first == "\n" ? "'" + value : value
        return "\"" + safe.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }
    public static func csv(_ project: Project) throws -> Data {
        guard let c = project.comparison else { throw AstarothError.invalid("no hay comparación") }
        let subjects = project.documents.filter { $0.role == .subject }
        let header: [String] = ["proyecto", "documento_A", "documento_B", "hash_A", "hash_B", "identidad_binaria", "3gramas_comunes", "3gramas_union", "jaccard_bruto", "jaccard_ajustado", "excluidos_A", "excluidos_B", "metodo", "limites"]
        let rawScore = c.raw.score.map { String($0) } ?? "no disponible"
        let adjustedScore = c.adjusted?.score.map { String($0) } ?? "no disponible"
        let row: [String] = [
            project.name, subjects.first?.name ?? "", subjects.dropFirst().first?.name ?? "",
            c.leftHash, c.rightHash, String(c.binaryEqual), String(c.raw.shared), String(c.raw.union),
            rawScore, adjustedScore, String(c.adjusted?.excludedLeft ?? 0), String(c.adjusted?.excludedRight ?? 0),
            c.configuration.version, c.limitations.joined(separator: " ")
        ]
        let rows = [header, row]
        return Data((rows.map { $0.map(csvCell).joined(separator: ",") }.joined(separator: "\r\n") + "\r\n").utf8)
    }
    @concurrent public static func write(_ project: Project, to url: URL, format: String) async throws {
        let data = try format == "csv" ? csv(project) : json(project)
        try Task.checkCancellation()
        let scope = url.startAccessingSecurityScopedResource()
        defer { if scope { url.stopAccessingSecurityScopedResource() } }
        try data.write(to: url, options: .atomic)
    }
}
