import Foundation
import AstarothCore

struct IndexedParagraph: Sendable {
    let segment: Segment
    let tokens: [String]
    let ranges: [NSRange]
    let keys: [String]
}
struct CoverageParagraph: Sendable {
    let words:Int
    let keys:[String]
}
struct TextIndex: Sendable {
    let coverageParagraphs:[CoverageParagraph]
    let paragraphs: [IndexedParagraph]
    let keys: Set<String>
    let tokens: Int
    let unalignedParagraphs: Int
    init(_ document: DocumentSnapshot) throws {
        let allowed = CharacterSet.alphanumerics.union(.nonBaseCharacters)
        var paragraphs: [IndexedParagraph] = [], keys = Set<String>(), count = 0, unaligned = 0
        var coverageParagraphs:[CoverageParagraph]=[]
        for segment in document.parsed.segments where segment.kind == .current {
            try Task.checkCancellation()
            var ranges: [NSRange] = [], start: Int?, offset = 0
            for scalar in segment.text.unicodeScalars {
                if allowed.contains(scalar) { if start == nil { start = offset } }
                else if let from = start { ranges.append(NSRange(location: from, length: offset-from)); start = nil }
                offset += scalar.value > 0xffff ? 2 : 1
            }
            if let from = start { ranges.append(NSRange(location: from, length: offset-from)) }
            let text = segment.text as NSString
            let words = ranges.map { text.substring(with: $0).precomposedStringWithCanonicalMapping.lowercased(with: Locale(identifier: "en_US_POSIX")) }
            let metricWords = ComparisonEngine.normalizedTokens(segment.text)
            count += metricWords.count
            guard count <= Limits().tokens else { throw AstarothError.limit("tokens de comparación") }
            var grams: [String] = []
            if metricWords.count >= 3 {
                for i in 0...(metricWords.count - 3) { grams.append(metricWords[i...i+2].joined(separator: "\u{1f}")) }
            }
            keys.formUnion(grams)
            coverageParagraphs.append(CoverageParagraph(words:metricWords.count,keys:grams))
            // text-1 normalizes before tokenization. Only expose original ranges when
            // normalization preserves this exact alignment; metrics always use text-1.
            if words == metricWords { paragraphs.append(IndexedParagraph(segment: segment, tokens: words, ranges: ranges, keys: grams)) }
            else { unaligned += 1 }
        }
        self.coverageParagraphs=coverageParagraphs
        self.paragraphs = paragraphs; self.keys = keys; tokens = count; unalignedParagraphs = unaligned
    }
}
