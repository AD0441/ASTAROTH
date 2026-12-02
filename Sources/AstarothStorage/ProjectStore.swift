import Foundation
import AstarothCore
import AstarothParsers
import AstarothAnalysis

public enum ProjectStore {
    public static func encoded(_ project: Project) throws -> Data {
        let encoder = JSONEncoder(); encoder.outputFormatting = [.sortedKeys]
        return try encoder.encode(project)
    }
    public static func decoded(_ data: Data) throws -> Project {
        guard data.count <= 160 * 1024 * 1024 else { throw AstarothError.limit("proyecto de 160 MiB") }
        let project = try JSONDecoder().decode(Project.self, from: data)
        guard project.schema == 1, project.configuration == AnalysisConfiguration() else { throw AstarothError.schema }
        guard project.documents.count <= 3, project.documents.filter({ $0.role == .subject }).count <= 2,
              project.documents.filter({ $0.role == .reference }).count <= 1,
              Set(project.documents.map(\.id)).count == project.documents.count else { throw AstarothError.integrity }
        for document in project.documents {
            try Task.checkCancellation()
            guard document.sha256 == Hashing.sha256(document.bytes), document.parsed == (try DOCXParser.parse(document.bytes)) else { throw AstarothError.integrity }
        }
        if let comparison = project.comparison {
            let subjects = project.documents.filter { $0.role == .subject }
            guard subjects.count == 2 else { throw AstarothError.integrity }
            let expected = try ComparisonEngine.run(subjects[0], subjects[1], reference: project.documents.first { $0.role == .reference }, configuration: project.configuration)
            guard comparison == expected else { throw AstarothError.integrity }
        }
        return project
    }
    @concurrent public static func save(_ project: Project, to url: URL) async throws {
        let data = try encoded(project)
        guard data.count <= 160 * 1024 * 1024 else { throw AstarothError.limit("proyecto de 160 MiB") }
        try Task.checkCancellation()
        let scope = url.startAccessingSecurityScopedResource()
        defer { if scope { url.stopAccessingSecurityScopedResource() } }
        try data.write(to: url, options: .atomic)
    }
    @concurrent public static func open(_ url: URL) async throws -> Project {
        let scope = url.startAccessingSecurityScopedResource()
        defer { if scope { url.stopAccessingSecurityScopedResource() } }
        var limits = Limits(); limits.archiveBytes = 160 * 1024 * 1024
        let (data, _) = try StableAcquisition.read(url, limits: limits)
        return try decoded(data)
    }
}
