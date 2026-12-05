import Foundation
import CryptoKit

public enum AstarothError: Error, LocalizedError, Equatable, Sendable {
    case unsupported, invalid(String), limit(String), changedSource, schema, integrity
    public var errorDescription: String? {
        switch self {
        case .unsupported: "Formato no admitido. Selecciona un archivo DOCX, PDF o XLSX."
        case .invalid(let detail): "No se pudo inspeccionar el documento: \(detail)"
        case .limit(let detail): "Límite de seguridad excedido: \(detail)."
        case .changedSource: "El archivo cambió durante la adquisición. Reintenta con una copia estable."
        case .schema: "Proyecto incompatible con esta versión de ASTAROTH."
        case .integrity: "La integridad o los resultados del proyecto no coinciden. Conserva el archivo y vuelve a importar los originales."
        }
    }
}
public struct Limits: Codable, Equatable, Sendable {
    public var archiveBytes = 32 * 1024 * 1024
    public var entryBytes = 16 * 1024 * 1024
    public var xmlBytes = 8 * 1024 * 1024
    public var expandedBytes = 128 * 1024 * 1024
    public var entries = 2048
    public var depth = 64
    public var nodes = 200_000
    public var tokens = 100_000
    public var seconds: Double = 60
    public init() {}
}
public enum Hashing {
    public static func sha256(_ data: Data) -> String { SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined() }
}
public enum ExtractionIssue {
    public static let missingResource = "Un recurso relacionado no está presente."
}
public enum FieldState: String, Codable, Sendable { case available, absent, unsupported, unreadable, error }
public struct Location: Codable, Equatable, Hashable, Sendable {
    public var pdf: PDFTextSource?
    public var part: String
    public var path: String
    public var tokenStart: Int?
    public var tokenCount: Int?
    public init(_ part: String, _ path: String, tokenStart: Int? = nil, tokenCount: Int? = nil) {
        self.part = part; self.path = path; self.tokenStart = tokenStart; self.tokenCount = tokenCount
    }
    public var label: String { part + " · " + path + (tokenStart.map { " · tokens \($0 + 1)…\($0 + (tokenCount ?? 1))" } ?? "") }
}
public struct Property: Codable, Equatable, Identifiable, Sendable {
    public var key: String
    public var original: String?
    public var state: FieldState
    public var source: Location
    public var id: String { key + "|" + source.label }
    public init(_ key: String, _ original: String?, _ state: FieldState, _ source: Location) {
        self.key = key; self.original = original; self.state = state; self.source = source
    }
}
public enum TextKind: String, Codable, Sendable { case current, inserted, deleted, hidden, comment, header, footer }
public struct Segment: Codable, Equatable, Identifiable, Sendable {
    public var text: String
    public var kind: TextKind
    public var source: Location
    public var style: String?
    public var id: String { source.label + "|" + kind.rawValue }
    public init(_ text: String, _ kind: TextKind, _ source: Location, style: String? = nil) {
        self.text = text; self.kind = kind; self.source = source; self.style = style
    }
}
public struct Identifier: Codable, Equatable, Sendable {
    public var kind: String
    public var value: String
    public var source: Location
    public init(_ kind: String, _ value: String, _ source: Location) { self.kind = kind; self.value = value; self.source = source }
}
public struct Resource: Codable, Equatable, Sendable {
    public var part: String
    public var bytes: Int
    public var sha256: String
    public init(_ part: String, _ bytes: Int, _ sha256: String) { self.part = part; self.bytes = bytes; self.sha256 = sha256 }
}
public struct StructureBlock: Codable, Equatable, Sendable {
    public var kind: String
    public var style: String?
    public var source: Location
    public var signature: String { kind + ":" + (style ?? "") }
    public init(_ kind: String, style: String? = nil, source: Location) { self.kind = kind; self.style = style; self.source = source }
}
public struct ParsedDocument: Codable, Equatable, Sendable {
    public static let version = "docx-1"
    public var workbook:SpreadsheetBook?
    public var pdf:PDFExtraction?
    public var parserVersion = version
    public var mainPart: String
    public var properties: [Property]
    public var segments: [Segment]
    public var identifiers: [Identifier]
    public var resources: [Resource]
    public var structure: [StructureBlock]
    public var parts: [String]
    public var coverage: [Property]
    public var issues: [String]
    public init(mainPart: String, properties: [Property], segments: [Segment], identifiers: [Identifier], resources: [Resource], structure: [StructureBlock], parts: [String], coverage: [Property], issues: [String]) {
        self.mainPart = mainPart; self.properties = properties; self.segments = segments; self.identifiers = identifiers
        self.resources = resources; self.structure = structure; self.parts = parts; self.coverage = coverage; self.issues = issues
    }
}
public enum DocumentRole: String, Codable, CaseIterable, Sendable { case subject, reference }
public struct DocumentSnapshot: Codable, Equatable, Identifiable, Sendable {
    public var id: UUID
    public var name: String
    public var role: DocumentRole
    public var bytes: Data
    public var sha256: String
    public var acquiredAt: Date
    public var fileModifiedAt: Date?
    public var parsed: ParsedDocument
    public var format:String { parsed.format }
    public init(name: String, role: DocumentRole, bytes: Data, acquiredAt: Date, fileModifiedAt: Date?, parsed: ParsedDocument) {
        id = UUID(); self.name = name; self.role = role; self.bytes = bytes; sha256 = Hashing.sha256(bytes)
        self.acquiredAt = acquiredAt; self.fileModifiedAt = fileModifiedAt; self.parsed = parsed
    }
}
public struct AnalysisConfiguration: Codable, Equatable, Sendable {
    public var version = "astaroth-1"
    public var normalization = "text-1"
    public var ngramSize = 3
    public init() {}
}
public struct SourceOccurrence: Codable, Equatable, Identifiable, Sendable {
    public var value:String
    public var location:Location
    public var id:String { location.label }
    public init(value:String,location:Location) {self.value=value;self.location=location}
}
public struct SourceEvidence: Codable, Equatable, Sendable {
    public var occurrences:[SourceOccurrence]?
    public var side: String
    public var sha256: String
    public var value: String
    public var locations: [Location]
    public init(_ side: String, _ sha256: String, _ value: String, _ locations: [Location],occurrences:[SourceOccurrence]?=nil) {
        self.occurrences=occurrences
        self.side = side; self.sha256 = sha256; self.value = value; self.locations = locations
    }
}
public struct Finding: Codable, Equatable, Identifiable, Sendable {
    public var id: String
    public var dimension: String
    public var description: String
    public var sources: [SourceEvidence]
    public var method: String
    public var numerator: Int
    public var denominator: Int
    public var coverage: String
    public var rule = "Observación factual; sin prioridad o probabilidad asignada."
    public var limitations: String
    public init(dimension: String, description: String, sources: [SourceEvidence], method: String, numerator: Int, denominator: Int, coverage: String, limitations: String) {
        self.dimension = dimension; self.description = description; self.sources = sources; self.method = method
        self.numerator = numerator; self.denominator = denominator; self.coverage = coverage; self.limitations = limitations
        let seed = dimension + "|" + description + "|" + sources.map { $0.sha256 + $0.value + $0.locations.map(\.label).joined()+($0.occurrences?.map { $0.value+$0.location.label }.joined() ?? "") }.joined(separator: "|")
        id = Hashing.sha256(Data(seed.utf8))
    }
}
public struct TextMetric: Codable, Equatable, Sendable {
    public var unavailableReason:String?
    public var shared: Int
    public var union: Int
    public var left: Int
    public var right: Int
    public var excludedLeft: Int
    public var excludedRight: Int
    public var score: Double? { union == 0 || unavailableReason != nil ? nil : Double(shared) / Double(union) }
    public init(shared: Int, union: Int, left: Int, right: Int, excludedLeft: Int = 0, excludedRight: Int = 0) {
        self.shared = shared; self.union = union; self.left = left; self.right = right
        self.excludedLeft = excludedLeft; self.excludedRight = excludedRight
    }
}
public struct Comparison: Codable, Equatable, Sendable {
    public var spreadsheet:SpreadsheetMetrics?
    public var configuration: AnalysisConfiguration
    public var leftHash: String
    public var rightHash: String
    public var referenceHash: String?
    public var binaryEqual: Bool
    public var raw: TextMetric
    public var adjusted: TextMetric?
    public var findings: [Finding]
    public var limitations: [String]
    public init(configuration: AnalysisConfiguration, leftHash: String, rightHash: String, referenceHash: String?, binaryEqual: Bool, raw: TextMetric, adjusted: TextMetric?, findings: [Finding], limitations: [String]) {
        self.configuration = configuration; self.leftHash = leftHash; self.rightHash = rightHash; self.referenceHash = referenceHash
        self.binaryEqual = binaryEqual; self.raw = raw; self.adjusted = adjusted; self.findings = findings; self.limitations = limitations
    }
}
public struct Project: Codable, Equatable, Sendable {
    public var schema = 2
    public var activePair: PairAnalysis?
    public var corpus: CorpusResult?
    public var reviewEvents: [ReviewEvent]?
    public var name: String
    public var documents: [DocumentSnapshot] = []
    public var configuration = AnalysisConfiguration()
    public var comparison: Comparison?
    public var errors: [String] = []
    public var lastRunAt: Date?
    public var storageSchema:Int { max(schema,documents.contains { $0.parsed.pdf != nil } ? 4 : documents.contains { $0.parsed.workbook != nil } ? 3:2) }
    public init(name: String = "Proyecto sin título") { self.name = name }
}
