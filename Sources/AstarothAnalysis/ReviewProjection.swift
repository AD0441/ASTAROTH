import Foundation
import AstarothCore

public enum ReviewDimension: String, CaseIterable, Identifiable, Sendable {
    case overview, spreadsheet, text, structure, metadata, identifiers, resources, editing
    public var id: String { rawValue }
    public var title: String {
        switch self { case .overview: "Resumen"; case .spreadsheet: "Excel"; case .text: "Texto"; case .structure: "Estructura"; case .metadata: "Metadatos"; case .identifiers: "Identificadores"; case .resources: "Recursos"; case .editing: "Edición" }
    }
    public var icon: String {
        switch self { case .overview: "chart.bar.xaxis"; case .spreadsheet: "tablecells"; case .text: "text.alignleft"; case .structure: "list.bullet.indent"; case .metadata: "info.circle"; case .identifiers: "number"; case .resources: "photo.on.rectangle"; case .editing: "pencil.and.list.clipboard" }
    }
    public func includes(_ finding: Finding) -> Bool {
        switch self {
        case .overview: true
        case .spreadsheet: ["Valores Excel","Fórmulas Excel","Referencias Excel"].contains(finding.dimension)
        case .text: ["Texto", "Diferencias textuales"].contains(finding.dimension)
        case .structure: finding.dimension == "Estructura"
        case .metadata: finding.dimension == "Metadatos"
        case .identifiers: finding.dimension == "Identificadores"
        case .resources: finding.dimension == "Recursos"
        case .editing: finding.dimension == "Rastros de edición"
        }
    }
    public var scope: String {
        switch self {
        case .overview: "Dimensiones independientes; sin índice global."
        case .spreadsheet: "Valores, fórmulas guardadas y referencias locales. Sin ejecutar cálculos o enlaces."
        case .text: "Texto extraído; grupos de tres palabras dentro de párrafos DOCX o páginas PDF. Sin OCR."
        case .structure: "Bloques en orden y estilos explícitos. No compara el diseño visual de Word."
        case .metadata: "Propiedades declaradas, valores originales y procedencia; sin autoría verificada."
        case .identifiers: "RSID, paraId y textId observados; no reconstruye sesiones ni atribuye rareza."
        case .resources: "Identidad exacta por SHA-256 y candidatos de parecido visual. No se abren enlaces externos."
        case .editing: "Inserciones, eliminaciones, oculto explícito y autores declarados. No es historial completo."
        }
    }
}
public struct ReviewCoverage: Sendable, Equatable {
    public let state: FieldState
    public let count: Int
    public let partial: Bool
}
public struct MetadataComparisonRow: Identifiable, Sendable {
    public let key: String
    public let left: [Property]
    public let right: [Property]
    public var id: String { key }
    public var title: String {
        let local = key.split(separator: "}").last.map(String.init) ?? key
        return ["creator": "Autor registrado", "lastModifiedBy": "Último modificador", "created": "Creación interna", "modified": "Modificación interna", "revision": "Revisión declarada", "title": "Título", "Application": "Aplicación generadora", "TotalTime": "Tiempo de edición declarado" ][local] ?? local
    }
}
public struct IdentifierComparisonRow: Identifiable, Sendable {
    public let kind: String
    public let value: String
    public let left: [Identifier]
    public let right: [Identifier]
    public var id: String { kind + "|" + value }
}
public struct ResourceComparisonRow: Identifiable, Sendable {
    public let hash: String
    public let left: [Resource]
    public let right: [Resource]
    public var id: String { hash }
}
public enum ReviewProjection {
    public static func dimensions(for document:ParsedDocument?)->[ReviewDimension] {
        if document?.pdf != nil {return [.overview,.text,.metadata]}
        return document?.workbook == nil ? ReviewDimension.allCases.filter { $0 != .spreadsheet }:[.overview,.spreadsheet,.structure,.metadata,.resources]
    }
    public static func coverage(_ dimension: ReviewDimension, document: ParsedDocument) -> ReviewCoverage {
        if document.pdf != nil && ![ReviewDimension.overview,.text,.metadata].contains(dimension) {return ReviewCoverage(state:.unsupported,count:0,partial:false)}
        if dimension == .text,let pdf=document.pdf {return ReviewCoverage(state:pdf.pages.contains {$0.state == .available} ? .available:.unreadable,count:document.segments.count,partial:pdf.pages.contains {$0.state != .available})}
        let count: Int = switch dimension {
        case .overview: document.parts.count
        case .spreadsheet: document.workbook?.cellsCount ?? 0
        case .text: document.segments.filter { $0.kind == .current }.count
        case .structure: document.structure.count
        case .metadata: document.properties.filter { $0.state == .available }.count
        case .identifiers: document.identifiers.count
        case .resources: document.resources.count
        case .editing: document.segments.filter { [.inserted, .deleted, .hidden, .comment].contains($0.kind) }.count
        }
        if dimension == .spreadsheet { return ReviewCoverage(state:document.workbook == nil ? .unsupported:.available,count:count,partial:!document.issues.isEmpty) }
        let relevant: [String] = switch dimension {
        case .metadata: ["core-properties", "extended-properties", "custom-properties", "styles", "numbering"]
        case .editing: ["main", "comments"]
        case .identifiers: ["main", "settings"]
        default: ["main"]
        }
        let states = document.coverage.filter { relevant.contains($0.key) }.map(\.state)
        let missingResource = dimension == .resources && document.issues.contains("Un recurso relacionado no está presente.")
        let partial = states.contains(.error) || states.contains(.unreadable) || missingResource
        let state: FieldState
        if count > 0 { state = .available }
        else if states.contains(.error) { state = .error }
        else if states.contains(.unreadable) || missingResource { state = .unreadable }
        else if states.contains(.available) { state = .absent }
        else if states.contains(.absent) { state = .absent }
        else { state = .unsupported }
        return ReviewCoverage(state: state, count: count, partial: partial)
    }
    public static func metadata(left: ParsedDocument, right: ParsedDocument) -> [MetadataComparisonRow] {
        let a = Dictionary(grouping: left.properties, by: \.key), b = Dictionary(grouping: right.properties, by: \.key)
        return Set(a.keys).union(b.keys).sorted().map { MetadataComparisonRow(key: $0, left: a[$0] ?? [], right: b[$0] ?? []) }
    }
    public static func identifiers(left: ParsedDocument, right: ParsedDocument) -> [IdentifierComparisonRow] {
        let a = Dictionary(grouping: left.identifiers, by: { $0.kind + "|" + $0.value })
        let b = Dictionary(grouping: right.identifiers, by: { $0.kind + "|" + $0.value })
        return Set(a.keys).union(b.keys).sorted().compactMap { key in
            guard let item = a[key]?.first ?? b[key]?.first else { return nil }
            return IdentifierComparisonRow(kind: item.kind, value: item.value, left: a[key] ?? [], right: b[key] ?? [])
        }
    }
    public static func resources(left: ParsedDocument, right: ParsedDocument) -> [ResourceComparisonRow] {
        let a = Dictionary(grouping: left.resources, by: \.sha256), b = Dictionary(grouping: right.resources, by: \.sha256)
        return Set(a.keys).union(b.keys).sorted().map { ResourceComparisonRow(hash: $0, left: a[$0] ?? [], right: b[$0] ?? []) }
    }
    public static func segment(at location: Location, document: ParsedDocument) -> Segment? {
        let candidates = document.segments.filter { $0.source.part == location.part }
        return candidates.first { $0.source.path == location.path } ?? candidates.filter { location.path.hasPrefix($0.source.path + "/") }.max { $0.source.path.count < $1.source.path.count }
    }
}
