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
        guard [1, 2].contains(project.schema), project.configuration == AnalysisConfiguration() else { throw AstarothError.schema }
        let subjectsLimit = project.schema == 1 ? 2 : CorpusBudget.subjects
        guard project.documents.count <= subjectsLimit+1, project.documents.filter({ $0.role == .subject }).count <= subjectsLimit,
              project.documents.filter({ $0.role == .reference }).count <= 1,
              Set(project.documents.map(\.id)).count == project.documents.count,
              project.documents.reduce(0, { $0+$1.bytes.count }) <= (project.documents.count <= 3 ? 96 * 1024 * 1024 : CorpusBudget.acquiredBytes) else { throw AstarothError.integrity }
        if project.schema == 1, project.activePair != nil || project.corpus != nil || project.reviewEvents != nil { throw AstarothError.integrity }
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
        if let pair = project.activePair {
            guard let left = project.documents.first(where: { $0.id == pair.leftID && $0.role == .subject }),
                  let right = project.documents.first(where: { $0.id == pair.rightID && $0.role == .subject }), left.id != right.id else { throw AstarothError.integrity }
            let reference = project.documents.first { $0.role == .reference }
            guard pair.comparison == (try ComparisonEngine.run(left, right, reference: reference, configuration: project.configuration)),
                  pair.passages == (try PassageEngine.run(left, right, reference: reference)) else { throw AstarothError.integrity }
        }
        if let corpus = project.corpus {
            guard corpus == (try CorpusEngine.run(project.documents.filter { $0.role == .subject }, reference: project.documents.first { $0.role == .reference })) else { throw AstarothError.integrity }
        }
        var history: [UUID: ReviewEvent] = [:]
        guard (project.reviewEvents?.count ?? 0) <= CorpusBudget.reviewEvents else { throw AstarothError.limit("2000 anotaciones") }
        for event in project.reviewEvents ?? [] {
            guard history[event.id] == nil, event.context.leftID != event.context.rightID,
                  event.note.count <= 4000, event.author.count <= 120, !event.author.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                  event.context.title.count <= 1000, event.context.targetID.count <= 128,
                  event.context.leftHash.count == 64, event.context.rightHash.count == 64 else { throw AstarothError.integrity }
            if let previousID = event.previousID { guard let prior = history[previousID], prior.context.key == event.context.key else { throw AstarothError.integrity } }
            for (id, hash) in [(event.context.leftID,event.context.leftHash),(event.context.rightID,event.context.rightHash)] {
                if let document = project.documents.first(where: { $0.id == id }), document.sha256 != hash { throw AstarothError.integrity }
            }
            history[event.id] = event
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
