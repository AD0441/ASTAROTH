import Foundation
import AstarothCore

public enum CorpusEngine {
    @concurrent public static func analyze(_ subjects: [DocumentSnapshot], reference: DocumentSnapshot? = nil, progress: @Sendable (Int, Int) -> Void = { _, _ in }) async throws -> CorpusResult {
        try build(subjects, reference: reference, progress: progress)
    }
    public static func run(_ subjects: [DocumentSnapshot], reference: DocumentSnapshot? = nil) throws -> CorpusResult { try build(subjects, reference: reference) }
    private static func build(_ subjects: [DocumentSnapshot], reference: DocumentSnapshot?, progress: @Sendable (Int, Int) -> Void = { _, _ in }) throws -> CorpusResult {
        guard subjects.count >= 2, subjects.count <= CorpusBudget.subjects, subjects.allSatisfy({ $0.role == .subject }), Set(subjects.map(\.id)).count == subjects.count else { throw AstarothError.invalid("corpus de 2 a 40 sujetos") }
        guard subjects.reduce(reference?.bytes.count ?? 0, { $0+$1.bytes.count }) <= CorpusBudget.acquiredBytes else { throw AstarothError.limit("64 MiB adquiridos en el corpus") }
        let refIndex = try reference.flatMap { $0.parsed.workbook == nil ? try TextIndex($0):nil }
        let sheetRef=try reference.flatMap { $0.parsed.workbook == nil ? nil:try SpreadsheetIndex($0) }
        var sheets:[SpreadsheetIndex?]=[]
        var indices: [TextIndex?] = [], issues: [String?] = [], tokens = (refIndex?.tokens ?? 0)+(sheetRef?.cost ?? 0)
        for document in subjects {
            try Task.checkCancellation()
            do {
                if document.parsed.workbook != nil {
                    let sheet=try SpreadsheetIndex(document);tokens += sheet.cost
                    guard tokens<=CorpusBudget.tokens else { throw AstarothError.limit("500000 tokens y celdas del corpus") }
                    sheets.append(sheet);indices.append(nil);issues.append(nil);continue
                }
                let index = try TextIndex(document); tokens += index.tokens
                guard tokens <= CorpusBudget.tokens else { throw AstarothError.limit("500000 tokens del corpus") }
                indices.append(index); sheets.append(nil);issues.append(nil)
            } catch is CancellationError { throw CancellationError() }
            catch {
                if tokens > CorpusBudget.tokens { throw error }
                indices.append(nil);sheets.append(nil);issues.append(error.localizedDescription)
            }
        }
        var pairs: [CorpusPair] = [], frequencies: [String: Int] = [:]
        for index in indices.compactMap({ $0 }) { for key in index.keys { frequencies[key, default: 0] += 1 } }
        let total = subjects.count * (subjects.count-1) / 2
        let deadline = ContinuousClock.now.advanced(by: .seconds(120))
        for i in 0..<subjects.count {
            for j in (i+1)..<subjects.count {
                try Task.checkCancellation()
                guard ContinuousClock.now < deadline else { throw AstarothError.limit("tiempo del corpus") }
                defer { if pairs.count % max(1,total/100) == 0 || pairs.count == total { progress(pairs.count,total) } }
                if let a=sheets[i],let b=sheets[j] {
                    var pair=CorpusPair(leftID:subjects[i].id,rightID:subjects[j].id,raw:nil,adjusted:nil,binaryEqual:subjects[i].sha256==subjects[j].sha256)
                    pair.spreadsheet=SpreadsheetEngine.metrics(a,b,reference:sheetRef);pairs.append(pair);continue
                }
                if !subjects[i].canCompare(to:subjects[j]) {
                    pairs.append(CorpusPair(leftID:subjects[i].id,rightID:subjects[j].id,raw:nil,adjusted:nil,binaryEqual:false,issue:subjects[i].parsed.pdf != nil || subjects[j].parsed.pdf != nil ? "Texto PDF y celdas XLSX no comparables en estas métricas.":"Formatos DOCX/XLSX no comparables en estas métricas."));continue
                }
                guard let a = indices[i], let b = indices[j] else {
                    pairs.append(CorpusPair(leftID: subjects[i].id, rightID: subjects[j].id, raw: nil, adjusted: nil, binaryEqual: subjects[i].sha256 == subjects[j].sha256, issue: issues[i] ?? issues[j] ?? "Índice no disponible")); continue
                }
                var raw = metric(a.keys, b.keys)
                raw.unavailableReason=PDFTextAvailability.reason(subjects[i],hasGroups:!a.keys.isEmpty) ?? PDFTextAvailability.reason(subjects[j],hasGroups:!b.keys.isEmpty)
                var adjusted = refIndex.map { ref in metric(a.keys.subtracting(ref.keys), b.keys.subtracting(ref.keys), excludedLeft: a.keys.intersection(ref.keys).count, excludedRight: b.keys.intersection(ref.keys).count) }
                adjusted?.unavailableReason=raw.unavailableReason ?? PDFTextAvailability.reason(reference,hasGroups:!(refIndex?.keys.isEmpty ?? true))
                pairs.append(CorpusPair(leftID: subjects[i].id, rightID: subjects[j].id, raw: raw, adjusted: adjusted, binaryEqual: subjects[i].sha256 == subjects[j].sha256))
            }
        }
        let common = frequencies.filter { $0.value > 1 }.sorted { $0.value != $1.value ? $0.value > $1.value : $0.key < $1.key }.prefix(200).map { CorpusFrequency(text: $0.key.replacingOccurrences(of: "\u{1f}", with: " "), documents: $0.value, inReference: refIndex?.keys.contains($0.key) == true) }
        return CorpusResult(documentIDs: subjects.map(\.id), hashes: subjects.map(\.sha256), indexedDocumentIDs: subjects.indices.filter { indices[$0] != nil || sheets[$0] != nil }.map { subjects[$0].id }, referenceHash: reference?.sha256, pairs: pairs, frequencies: common)
    }
    private static func metric(_ a: Set<String>, _ b: Set<String>, excludedLeft: Int = 0, excludedRight: Int = 0) -> TextMetric {
        TextMetric(shared: a.intersection(b).count, union: a.union(b).count, left: a.count, right: b.count, excludedLeft: excludedLeft, excludedRight: excludedRight)
    }
}
