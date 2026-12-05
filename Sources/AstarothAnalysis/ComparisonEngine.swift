import Foundation
import AstarothCore

public enum ComparisonEngine {
    struct Occurrence { var source: Location; var original: String }
    struct Grams { var values: [String: [Occurrence]] = [:] }
    public static func normalizedTokens(_ text: String) -> [String] {
        rawTokens(text).map { $0.precomposedStringWithCanonicalMapping.lowercased(with: Locale(identifier: "en_US_POSIX")) }
    }
    private static func rawTokens(_ text: String) -> [String] {
        // Combining marks belong to words; NFC also makes decomposed and composed forms equivalent.
        text.precomposedStringWithCanonicalMapping.components(separatedBy: CharacterSet.alphanumerics.union(.nonBaseCharacters).inverted).filter { $0.isEmpty == false }
    }
    private static func grams(_ document: DocumentSnapshot, limits: Limits) throws -> Grams {
        var output = Grams(), count = 0
        let aligned = document.parsed.pdf == nil ? [:] : Dictionary(uniqueKeysWithValues:try TextIndex(document).paragraphs.map {($0.segment.id,$0)})
        for segment in document.parsed.segments where segment.kind == .current {
            try Task.checkCancellation()
            let original = rawTokens(segment.text)
            count += original.count
            guard count <= limits.tokens else { throw AstarothError.limit("tokens de comparación") }
            let tokens = original.map { $0.lowercased(with: Locale(identifier: "en_US_POSIX")) }
            guard tokens.count >= 3 else { continue }
            for index in 0...(tokens.count - 3) {
                if index % 1024 == 0 { try Task.checkCancellation() }
                let key = tokens[index..<(index + 3)].joined(separator: "\u{1f}")
                if (output.values[key]?.count ?? 0) < 8 {
                    var location = segment.source; location.tokenStart = index; location.tokenCount = 3
                    if document.parsed.pdf != nil {
                        if let paragraph=aligned[segment.id],paragraph.keys.indices.contains(index),paragraph.keys[index]==key,var pdf=location.pdf {pdf.start=paragraph.ranges[index].location;pdf.count=NSMaxRange(paragraph.ranges[index+2])-pdf.start;location.pdf=pdf}
                        else {location.pdf=nil}
                    }
                    output.values[key, default: []].append(Occurrence(source: location, original: original[index..<(index + 3)].joined(separator: " ")))
                }
            }
        }
        return output
    }
    @concurrent public static func compare(_ left: DocumentSnapshot, _ right: DocumentSnapshot, reference: DocumentSnapshot? = nil, configuration: AnalysisConfiguration = AnalysisConfiguration(), limits: Limits = Limits()) async throws -> Comparison {
        try run(left, right, reference: reference, configuration: configuration, limits: limits)
    }
    public static func run(_ left: DocumentSnapshot, _ right: DocumentSnapshot, reference: DocumentSnapshot? = nil, configuration: AnalysisConfiguration = AnalysisConfiguration(), limits: Limits = Limits()) throws -> Comparison {
        guard configuration == AnalysisConfiguration() else { throw AstarothError.schema }
        guard left.canCompare(to:right) else { throw AstarothError.invalid("par DOCX/XLSX no comparable; selecciona dos archivos del mismo formato") }
        if left.parsed.workbook != nil { return try SpreadsheetEngine.compare(left,right,reference:reference,limits:limits) }
        let reference=reference?.parsed.workbook == nil ? reference:nil
        let usesPDF=left.parsed.pdf != nil || right.parsed.pdf != nil
        try Task.checkCancellation()
        let deadline = ContinuousClock.now.advanced(by: .seconds(limits.seconds))
        func check() throws {
            try Task.checkCancellation()
            guard ContinuousClock.now < deadline else { throw AstarothError.limit("tiempo de comparación") }
        }
        let a = try grams(left, limits: limits), b = try grams(right, limits: limits)
        let aKeys = Set(a.values.keys), bKeys = Set(b.values.keys)
        let referenceGrams = try reference.map { try grams($0, limits: limits) }
        let referenceKeys = Set(referenceGrams?.values.keys.map { $0 } ?? [])
        let shared = aKeys.intersection(bKeys)
        func metric(_ x: Set<String>, _ y: Set<String>, excludedLeft: Int = 0, excludedRight: Int = 0) -> TextMetric {
            TextMetric(shared: x.intersection(y).count, union: x.union(y).count, left: x.count, right: y.count, excludedLeft: excludedLeft, excludedRight: excludedRight)
        }
        var raw = metric(aKeys, bKeys)
        raw.unavailableReason=PDFTextAvailability.reason(left,hasGroups:!aKeys.isEmpty) ?? PDFTextAvailability.reason(right,hasGroups:!bKeys.isEmpty)
        var adjusted = reference == nil ? nil : metric(aKeys.subtracting(referenceKeys), bKeys.subtracting(referenceKeys), excludedLeft: aKeys.intersection(referenceKeys).count, excludedRight: bKeys.intersection(referenceKeys).count)
        adjusted?.unavailableReason=raw.unavailableReason ?? PDFTextAvailability.reason(reference,hasGroups:!referenceKeys.isEmpty)
        var findings: [Finding] = []
        let caveat = "Puede proceder de una plantilla, material común o el generador. No demuestra copia, autoría, intención o infracción."
        func source(_ side: String, _ doc: DocumentSnapshot, _ value: String, _ locations: [Location]) -> SourceEvidence { SourceEvidence(side, doc.sha256, value, locations) }
        if left.sha256 == right.sha256 {
            findings.append(Finding(dimension: "Identidad binaria", description: "Los bytes adquiridos tienen el mismo SHA-256.", sources: [source("A", left, left.sha256, [Location("(bytes)", "/")]), source("B", right, right.sha256, [Location("(bytes)", "/")])], method: "SHA-256 · CryptoKit", numerator: left.bytes.count, denominator: left.bytes.count, coverage: "Todos los bytes adquiridos", limitations: caveat))
        }
        for key in shared.sorted().prefix(200) {
            try check()
            guard let av = a.values[key], let bv = b.values[key] else { continue }
            var sources = [source("A", left, av.first?.original ?? "", av.map(\.source)), source("B", right, bv.first?.original ?? "", bv.map(\.source))]
            if let reference, let rv = referenceGrams?.values[key] { sources.append(source("Referencia", reference, rv.first?.original ?? "", rv.map(\.source))) }
            findings.append(Finding(dimension: "Texto", description: "3-grama compartido: " + key.replacingOccurrences(of: "\u{1f}", with: " ") + (referenceKeys.contains(key) ? " · excluido en el ajuste por referencia" : ""), sources: sources, method: "astaroth-1 · text-1 · n=3 · Jaccard", numerator: 1, denominator: raw.union, coverage: (usesPDF ? "PDF: dentro de páginas; DOCX: dentro de párrafos. " : "Cuerpo actual, dentro de párrafos. ") + "Primeras 8 ubicaciones por 3-grama; hasta 200 de \(shared.count) 3-gramas compartidos. Valores: tokens originales en NFC, separadores sustituidos por espacios.", limitations: caveat + " No compara significado ni renderizado. No ajusta estilos, identificadores o recursos."))
        }
        let availableA = left.parsed.properties.filter { $0.state == .available && ($0.original?.isEmpty == false) }
        let availableB = right.parsed.properties.filter { $0.state == .available && ($0.original?.isEmpty == false) }
        let bProperties = Dictionary(grouping: availableB, by: { $0.key + "\u{0}" + ($0.original ?? "") })
        for property in availableA.prefix(2000) {
            try check()
            if let matches = bProperties[property.key + "\u{0}" + (property.original ?? "")], let value = property.original {
                let dimension = ["ins.", "del.", "comment."].contains(where: property.key.hasPrefix) ? "Rastros de edición" : "Metadatos"
                findings.append(Finding(dimension: dimension, description: "Valor declarado compartido: " + property.key, sources: [source("A", left, value, [property.source]), source("B", right, value, matches.prefix(8).map(\.source))], method: "exact-property-1 · clave y valor original", numerator: 1, denominator: availableA.count, coverage: "Hasta 2000 propiedades disponibles en A, primeras 8 ubicaciones en B; no se comparan ausencias.", limitations: "Son declaraciones del editor; no identifican a una persona ni una cronología completa. " + caveat))
            }
        }
        let aIDs = Dictionary(grouping: left.parsed.identifiers, by: { $0.kind + "|" + $0.value })
        let bIDs = Dictionary(grouping: right.parsed.identifiers, by: { $0.kind + "|" + $0.value })
        for key in Set(aIDs.keys).intersection(bIDs.keys).sorted().prefix(200) {
            try check()
            guard let av = aIDs[key], let bv = bIDs[key], let first = av.first else { continue }
            findings.append(Finding(dimension: "Identificadores", description: first.kind + " compartido", sources: [source("A", left, first.value, av.prefix(8).map(\.source)), source("B", right, first.value, bv.prefix(8).map(\.source))], method: "exact-id-1", numerator: 1, denominator: aIDs.count, coverage: "Hasta 200 identificadores únicos, primeras 8 ubicaciones por lado.", limitations: "Un RSID o identificador compartido no establece procedencia; puede heredarse de una plantilla. " + caveat))
        }
        let bMedia = Dictionary(grouping: right.parsed.resources, by: \.sha256)
        for item in left.parsed.resources.prefix(200) {
            try check()
            if let matches = bMedia[item.sha256] {
                findings.append(Finding(dimension: "Recursos", description: "Recurso incorporado binariamente idéntico", sources: [source("A", left, item.sha256, [Location(item.part, "/(bytes)")]), source("B", right, item.sha256, matches.map { Location($0.part, "/(bytes)") })], method: "SHA-256 · resource-1", numerator: 1, denominator: left.parsed.resources.count, coverage: "Hasta 200 recursos en A; imágenes relacionadas y word/media inventariados, sin decodificar.", limitations: "Un recurso puede ser un logotipo o parte de una plantilla. Sin comparación perceptual. " + caveat))
            }
        }
        let sa = left.parsed.structure, sb = right.parsed.structure
        if !usesPDF && (sa.isEmpty == false || sb.isEmpty == false) {
            let equal = sa.map(\.signature) == sb.map(\.signature)
            let index = (0..<max(sa.count, sb.count)).first { i in i >= sa.count || i >= sb.count || sa[i].signature != sb[i].signature } ?? 0
            let av = index < sa.count ? sa[index] : nil, bv = index < sb.count ? sb[index] : nil
            findings.append(Finding(dimension: "Estructura", description: equal ? "La secuencia de bloques y estilos explícitos coincide." : "Primera diferencia estructural en el bloque \(index + 1).", sources: [source("A", left, av?.signature ?? "(fin de secuencia)", av.map { [$0.source] } ?? [Location(left.parsed.mainPart, "/")]), source("B", right, bv?.signature ?? "(fin de secuencia)", bv.map { [$0.source] } ?? [Location(right.parsed.mainPart, "/")])], method: "structure-1 · igualdad ordenada", numerator: equal ? 1 : 0, denominator: 1, coverage: "Secuencia completa soportada: \(sa.count) bloques A y \(sb.count) B. Ubicación del primer bloque coincidente o diferente.", limitations: "Sin estilos heredados, diseño visual o equivalencia XML completa. " + caveat))
        }
        let paragraphsA = left.parsed.segments.filter { $0.kind == .current && $0.text.isEmpty == false }
        let paragraphsB = right.parsed.segments.filter { $0.kind == .current && $0.text.isEmpty == false }
        let normalizedA = Set(paragraphsA.map { normalizedTokens($0.text).joined(separator: " ") })
        let normalizedB = Set(paragraphsB.map { normalizedTokens($0.text).joined(separator: " ") })
        for (side, doc, paragraphs, other) in usesPDF ? [] : [("A", left, paragraphsA, normalizedB), ("B", right, paragraphsB, normalizedA)] {
            for segment in paragraphs.filter({ other.contains(normalizedTokens($0.text).joined(separator: " ")) == false }).prefix(20) {
                try check()
                findings.append(Finding(dimension: "Diferencias textuales", description: "Párrafo de \(side) sin equivalente textual exacto en el otro documento.", sources: [source(side, doc, segment.text, [segment.source])], method: "paragraph-difference-1 · text-1", numerator: 1, denominator: paragraphs.count, coverage: "Primeros 20 párrafos diferentes por lado; sin alineación LCS, dirección temporal o similitud semántica.", limitations: "No significa que el párrafo sea nuevo, original o añadido. Solo registra ausencia de un equivalente normalizado exacto en el cuerpo del otro documento."))
            }
        }
        try check()
        return Comparison(configuration: configuration, leftHash: left.sha256, rightHash: right.sha256, referenceHash: reference?.sha256, binaryEqual: left.sha256 == right.sha256, raw: raw, adjusted: adjusted, findings: findings.sorted { ($0.dimension, $0.id) < ($1.dimension, $1.id) }, limitations: PDFTextAvailability.notes([left,right,reference]) + [raw.unavailableReason,adjusted?.unavailableReason].compactMap {$0} + (usesPDF ? ["PDF: texto seleccionable en orden PDFKit, grupos dentro de páginas; DOCX dentro de párrafos. Sin OCR ni equivalencia de diseño, columnas, estructura o rastros de edición. Páginas sin texto reducen cobertura."] : []) + [caveat, "Sin índice global ni categorías calibradas.", "Si unión=0, similitud no disponible; menos de 3 tokens no generan 3-gramas.", "Referencia descuenta solo conjuntos de 3-gramas, sin descontaminación estructural.", "Las propiedades opcionales ilegibles reducen cobertura; véase inspector."])
    }
}
