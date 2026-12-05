import Foundation
import AstarothCore
import AstarothParsers
import AstarothAnalysis

public enum ProjectStore {
    private struct StoredDocument: Codable {
        var id: UUID; var name: String; var role: DocumentRole; var bytes: Data
        var sha256: String; var acquiredAt: Date; var fileModifiedAt: Date?
        var parsed: ParsedDocument?
        var format:String?
        init(_ value: DocumentSnapshot, includeParsed: Bool) {
            id=value.id; name=value.name; role=value.role; bytes=value.bytes;format=value.format
            sha256=value.sha256; acquiredAt=value.acquiredAt; fileModifiedAt=value.fileModifiedAt
            parsed=includeParsed ? value.parsed : nil
        }
        func restored(requireParsed: Bool,legacyDOCX:Bool) throws -> DocumentSnapshot {
            try Task.checkCancellation()
            guard sha256 == Hashing.sha256(bytes), !requireParsed || parsed != nil else { throw AstarothError.integrity }
            guard legacyDOCX || ["DOCX","XLSX","PDF"].contains(format ?? "") else {throw AstarothError.schema}
            let extracted = try legacyDOCX || format=="DOCX" ? DOCXParser.parse(bytes):DocumentParser.parse(bytes)
            if !legacyDOCX,format != extracted.format {throw AstarothError.integrity}
            if let parsed, parsed != extracted { throw AstarothError.integrity }
            var value=DocumentSnapshot(name:name,role:role,bytes:bytes,acquiredAt:acquiredAt,fileModifiedAt:fileModifiedAt,parsed:extracted)
            value.id=id; return value
        }
    }
    private struct StoredProject: Codable {
        var schema: Int; var name: String; var documents: [StoredDocument]
        var configuration: AnalysisConfiguration; var comparison: Comparison?
        var activePair: PairAnalysis?; var corpus: CorpusResult?; var reviewEvents: [ReviewEvent]?
        var errors: [String]; var lastRunAt: Date?
        init(_ value: Project) {
            schema=value.schema; name=value.name
            documents=value.documents.map { StoredDocument($0,includeParsed:value.schema == 1) }
            configuration=value.configuration; comparison=value.comparison; activePair=value.activePair
            corpus=value.corpus; reviewEvents=value.reviewEvents; errors=value.errors; lastRunAt=value.lastRunAt
        }
        func restored() throws -> Project {
            guard [1,2,3,4].contains(schema) else { throw AstarothError.schema }
            // Bound source bytes before parsing any of the stored documents.
            guard documents.count <= CorpusBudget.subjects+1,
                  documents.reduce(0, { $0+$1.bytes.count }) <= (documents.count <= 3 ? 96*1024*1024 : CorpusBudget.acquiredBytes) else { throw AstarothError.integrity }
            var value=Project(name:name); value.schema=schema
            var extractedBytes=0
            for document in documents {
                let restored=try document.restored(requireParsed:schema == 1,legacyDOCX:schema<3)
                if schema >= 2 && documents.count > 3 {
                    extractedBytes += try JSONEncoder().encode(restored.parsed).count
                    guard extractedBytes <= CorpusBudget.extractedBytes else { throw AstarothError.limit("128 MiB de modelos extraídos del corpus") }
                }
                value.documents.append(restored)
            }
            value.configuration=configuration; value.comparison=comparison; value.activePair=activePair
            value.corpus=corpus; value.reviewEvents=reviewEvents; value.errors=errors; value.lastRunAt=lastRunAt
            return value
        }
    }
    public static let notebookBytes = 8 * 1024 * 1024
    public static func encoded(_ project: Project) throws -> Data {
        guard [1,2,3,4].contains(project.schema),project.schema>=3 || project.documents.allSatisfy({$0.parsed.workbook == nil}) else {throw AstarothError.schema}
        guard project.schema>=4 || project.documents.allSatisfy({$0.parsed.pdf == nil}) else {throw AstarothError.schema}
        let encoder=JSONEncoder(); encoder.outputFormatting=[.sortedKeys]
        let data=try encoder.encode(StoredProject(project))
        guard data.count <= 160*1024*1024 else { throw AstarothError.limit("proyecto de 160 MiB") }
        return data
    }
    @concurrent public static func ensureFits(_ project: Project) async throws {
        if project.documents.count > 3 {
            var extractedBytes=0
            for document in project.documents {
                try Task.checkCancellation()
                extractedBytes += try JSONEncoder().encode(document.parsed).count
                guard extractedBytes <= CorpusBudget.extractedBytes else { throw AstarothError.limit("128 MiB de modelos extraídos del corpus") }
            }
        }
        let data=try encoded(project)
        let notes=try JSONEncoder().encode(project.reviewEvents ?? []).count
        // Reserve the remaining journal allocation before publishing derived results.
        let unusedJournal: Int=max(0,notebookBytes-notes)
        let requiredBytes: Int=data.count+unusedJournal
        let analysisCeiling: Int=159*1024*1024
        guard requiredBytes <= analysisCeiling else { throw AstarothError.limit("representación del proyecto; se conservó el resultado anterior") }
        try Task.checkCancellation()
    }
    @concurrent public static func reviewCapacity(_ project: Project) async throws -> Int {
        var compact=project; compact.schema=max(2,project.schema)
        let bytes=try encoded(compact).count, notes=try JSONEncoder().encode(project.reviewEvents ?? []).count
        let sourceBytes: Int=bytes-notes
        let available: Int=159*1024*1024-sourceBytes
        return min(notebookBytes,max(0,available))
    }
    public static func checkNotebook(_ events: [ReviewEvent], limit: Int = notebookBytes) throws {
        guard try JSONEncoder().encode(events).count <= limit else { throw AstarothError.limit("8 MiB del cuaderno; se conserva el borrador") }
    }
    public static func decoded(_ data: Data) throws -> Project {
        guard data.count <= 160 * 1024 * 1024 else { throw AstarothError.limit("proyecto de 160 MiB") }
        let project = try JSONDecoder().decode(StoredProject.self, from: data).restored()
        guard [1, 2, 3, 4].contains(project.schema), project.configuration == AnalysisConfiguration() else { throw AstarothError.schema }
        let subjectsLimit = project.schema == 1 ? 2 : CorpusBudget.subjects
        guard project.documents.count <= subjectsLimit+1, project.documents.filter({ $0.role == .subject }).count <= subjectsLimit,
              project.documents.filter({ $0.role == .reference }).count <= 1,
              Set(project.documents.map(\.id)).count == project.documents.count,
              project.documents.reduce(0, { $0+$1.bytes.count }) <= (project.documents.count <= 3 ? 96 * 1024 * 1024 : CorpusBudget.acquiredBytes) else { throw AstarothError.integrity }
        guard project.schema>=3 || project.documents.allSatisfy({$0.parsed.workbook == nil}) else { throw AstarothError.schema }
        guard project.schema>=4 || project.documents.allSatisfy({$0.parsed.pdf == nil}) else {throw AstarothError.schema}
        if project.schema == 1, project.activePair != nil || project.corpus != nil || project.reviewEvents != nil { throw AstarothError.integrity }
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
            if let coverage=pair.textCoverage {
                guard coverage == (try TextCoverageEngine.run(left,right,reference:reference)) else {throw AstarothError.integrity}
            }
            if let range=pair.rangeComparison {
                guard range == (try SpreadsheetRangeEngine.run(left,right,leftSelection:range.leftSelection,rightSelection:range.rightSelection)) else {throw AstarothError.integrity}
            }
            if let visual=pair.visual {
                let a=try VisualIndexBuilder.run(left),b=try VisualIndexBuilder.run(right)
                guard visual == (try VisualComparisonEngine.run(a,b)) else { throw AstarothError.integrity }
            }
        }
        if let corpus = project.corpus {
            guard corpus == (try CorpusEngine.run(project.documents.filter { $0.role == .subject }, reference: project.documents.first { $0.role == .reference })) else { throw AstarothError.integrity }
        }
        var history: [UUID: ReviewEvent] = [:], lastByKey: [String: UUID] = [:]
        try checkNotebook(project.reviewEvents ?? [])
        guard (project.reviewEvents?.count ?? 0) <= CorpusBudget.reviewEvents else { throw AstarothError.limit("2000 anotaciones") }
        for event in project.reviewEvents ?? [] {
            guard history[event.id] == nil, event.context.leftID != event.context.rightID,
                  event.note.count <= 4000, event.author.count <= 120, !event.author.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                  event.context.title.count <= 1000, event.context.targetID.count <= 128,
                  event.context.leftHash.count == 64, event.context.rightHash.count == 64 else { throw AstarothError.integrity }
            guard event.previousID == lastByKey[event.context.key] else { throw AstarothError.integrity }
            for (id, hash) in [(event.context.leftID,event.context.leftHash),(event.context.rightID,event.context.rightHash)] {
                if let document = project.documents.first(where: { $0.id == id }), document.sha256 != hash { throw AstarothError.integrity }
            }
            history[event.id] = event; lastByKey[event.context.key] = event.id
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
