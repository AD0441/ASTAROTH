import Foundation

public enum CorpusBudget {
    public static let subjects = 40
    public static let extractedBytes = 128 * 1024 * 1024
    public static let acquiredBytes = 64 * 1024 * 1024
    public static let tokens = 500_000
    public static let reviewEvents = 2000
}
public struct PassageTextRun: Codable, Equatable, Sendable {
    public var text: String
    public var inReference: Bool
    public init(_ text: String, inReference: Bool) { self.text = text; self.inReference = inReference }
}
public struct PassageSide: Codable, Equatable, Sendable {
    public var location: Location
    public var runs: [PassageTextRun]
    public var text: String { runs.map(\.text).joined() }
    public init(location: Location, runs: [PassageTextRun]) { self.location = location; self.runs = runs }
}
public struct MatchedPassage: Codable, Equatable, Identifiable, Sendable {
    public var id: String
    public var left: PassageSide
    public var right: PassageSide
    public var words: Int
    public var referenceGrams: Int
    public var referenceLocations: [Location]
    public var allGramsInReference: Bool { referenceGrams == words - 2 }
    public init(left: PassageSide, right: PassageSide, words: Int, referenceGrams: Int, referenceLocations: [Location], leftHash: String, rightHash: String, referenceHash: String?) {
        self.left = left; self.right = right; self.words = words; self.referenceGrams = referenceGrams; self.referenceLocations = referenceLocations
        let seed = "passages-1|" + leftHash + rightHash + (referenceHash ?? "none") + left.location.label + right.location.label
        id = Hashing.sha256(Data(seed.utf8))
    }
}
public struct PassageReport: Codable, Equatable, Sendable {
    public var version = "passages-1"
    public var passages: [MatchedPassage]
    public var partial: Bool
    public var candidatePairs: Int
    public var coverage: String
    public init(passages: [MatchedPassage], partial: Bool, candidatePairs: Int) {
        self.passages = passages; self.partial = partial; self.candidatePairs = candidatePairs
        coverage = "Cuerpo actual, dentro de párrafos. Hasta 64 posiciones por grupo en B, 250000 candidatos, 4000 rangos, 2000000 comprobaciones de extensión, 500 pasajes y 8 MiB de texto de pasajes. Se omiten rangos sin alineación Unicode verificable y semillas cuya extensión no termina dentro del presupuesto. La limitación de pasajes no cambia Jaccard."
    }
}
public struct PairAnalysis: Codable, Equatable, Sendable {
    public var textCoverage:TextCoverageReport?
    public var rangeComparison:SpreadsheetRangeReport?
    public var leftID: UUID
    public var rightID: UUID
    public var comparison: Comparison
    public var passages: PassageReport
    public var visual: VisualReport?
    public init(leftID: UUID, rightID: UUID, comparison: Comparison, passages: PassageReport) {
        self.leftID = leftID; self.rightID = rightID; self.comparison = comparison; self.passages = passages
    }
}
public struct CorpusPair: Codable, Equatable, Identifiable, Sendable {
    public var spreadsheet:SpreadsheetMetrics?
    public var leftID: UUID
    public var rightID: UUID
    public var raw: TextMetric?
    public var adjusted: TextMetric?
    public var binaryEqual: Bool
    public var issue: String?
    public var id: String { leftID.uuidString + rightID.uuidString }
    public init(leftID: UUID, rightID: UUID, raw: TextMetric?, adjusted: TextMetric?, binaryEqual: Bool, issue: String? = nil) {
        self.leftID = leftID; self.rightID = rightID; self.raw = raw; self.adjusted = adjusted; self.binaryEqual = binaryEqual; self.issue = issue
    }
}
public struct CorpusFrequency: Codable, Equatable, Identifiable, Sendable {
    public var text: String
    public var documents: Int
    public var inReference: Bool
    public var id: String { text }
    public init(text: String, documents: Int, inReference: Bool) { self.text = text; self.documents = documents; self.inReference = inReference }
}
public struct CorpusResult: Codable, Equatable, Sendable {
    public var version = "corpus-1"
    public var documentIDs: [UUID]
    public var hashes: [String]
    public var indexedDocumentIDs: [UUID]
    public var referenceHash: String?
    public var pairs: [CorpusPair]
    public var frequencies: [CorpusFrequency]
    public init(documentIDs: [UUID], hashes: [String], indexedDocumentIDs: [UUID], referenceHash: String?, pairs: [CorpusPair], frequencies: [CorpusFrequency]) {
        self.documentIDs = documentIDs; self.hashes = hashes; self.indexedDocumentIDs = indexedDocumentIDs; self.referenceHash = referenceHash; self.pairs = pairs; self.frequencies = frequencies
    }
}
public enum ReviewStatus: String, Codable, CaseIterable, Identifiable, Sendable {
    case pending = "Sin revisar", reviewed = "Revisado", reference = "Explicado por referencia", contrast = "Requiere contraste"
    public var id: String { rawValue }
}
public struct ReviewContext: Codable, Equatable, Sendable {
    public var leftID: UUID
    public var rightID: UUID
    public var leftHash: String
    public var rightHash: String
    public var referenceHash: String?
    public var targetID: String
    public var title: String
    public var key: String { leftID.uuidString + rightID.uuidString + leftHash + rightHash + (referenceHash ?? "none") + targetID }
    public func isAvailable(in documents: [DocumentSnapshot]) -> Bool {
        documents.contains { $0.id == leftID && $0.role == .subject && $0.sha256 == leftHash } &&
        documents.contains { $0.id == rightID && $0.role == .subject && $0.sha256 == rightHash } &&
        documents.first { $0.role == .reference }?.sha256 == referenceHash
    }
    public init(leftID: UUID, rightID: UUID, leftHash: String, rightHash: String, referenceHash: String?, targetID: String, title: String) {
        self.leftID = leftID; self.rightID = rightID; self.leftHash = leftHash; self.rightHash = rightHash; self.referenceHash = referenceHash; self.targetID = targetID; self.title = title
    }
}
public struct ReviewEvent: Codable, Equatable, Identifiable, Sendable {
    public var id: UUID
    public var context: ReviewContext
    public var previousID: UUID?
    public var status: ReviewStatus
    public var note: String
    public var bookmarked: Bool
    public var author: String
    public var recordedAt: Date
    public init(context: ReviewContext, previousID: UUID?, status: ReviewStatus, note: String, bookmarked: Bool, author: String, recordedAt: Date = Date()) {
        id = UUID(); self.context = context; self.previousID = previousID; self.status = status; self.note = note; self.bookmarked = bookmarked; self.author = author; self.recordedAt = recordedAt
    }
}
