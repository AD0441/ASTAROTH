import Foundation

/// Zero-based page and UTF-16 offsets into PDFKit's unmodified page string.
public struct PDFTextSource: Codable, Equatable, Hashable, Sendable {
    public var pageIndex: Int
    public var start: Int
    public var count: Int
    public init(pageIndex: Int, start: Int, count: Int) { self.pageIndex=pageIndex;self.start=start;self.count=count }
}
public struct PDFPageRecord: Codable, Equatable, Sendable {
    public var characters: Int
    public var state: FieldState
    public init(characters: Int, state: FieldState) {self.characters=characters;self.state=state}
}
public struct PDFExtraction: Codable, Equatable, Sendable {
    public var version = "pdf-text-1"
    public var pages: [PDFPageRecord]
    public init(pages: [PDFPageRecord]) {self.pages=pages}
}
public extension ParsedDocument {
    var format: String { pdf != nil ? "PDF" : workbook != nil ? "XLSX" : "DOCX" }
    var isTextDocument: Bool { workbook == nil }
}
public extension DocumentSnapshot {
    func canCompare(to other: DocumentSnapshot) -> Bool { parsed.isTextDocument == other.parsed.isTextDocument }
}
