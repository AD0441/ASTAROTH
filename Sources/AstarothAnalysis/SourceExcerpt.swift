import Foundation

public struct SourceExcerpt: Sendable {
    public let text: String
    public let match: String?
    public let abbreviated: Bool
}
public enum SourceContext {
    public static func excerpt(_ original: String, tokenStart: Int?, tokenCount: Int?) throws -> SourceExcerpt {
        try Task.checkCancellation()
        guard let start = tokenStart, start >= 0, let count = tokenCount, count > 0 else {
            return SourceExcerpt(text: String(original.prefix(12000)), match: nil, abbreviated: original.count > 12000)
        }
        let pattern = try NSRegularExpression(pattern: "[\\p{L}\\p{N}\\p{M}]+")
        let string = original as NSString
        let tokens = pattern.matches(in: original, range: NSRange(location: 0, length: string.length))
        guard start < tokens.count, count <= tokens.count - start else {
            return SourceExcerpt(text: "Rango de tokens fuera del segmento. Revisa la parte original.", match: nil, abbreviated: true)
        }
        let last = start + count - 1
        let matchRange = NSRange(location: tokens[start].range.location, length: NSMaxRange(tokens[last].range) - tokens[start].range.location)
        let from = max(0, start - 12), to = min(tokens.count - 1, last + 12)
        let contextRange = NSRange(location: tokens[from].range.location, length: NSMaxRange(tokens[to].range) - tokens[from].range.location)
        try Task.checkCancellation()
        let text = string.substring(with: contextRange), match = string.substring(with: matchRange)
        return SourceExcerpt(text: (from > 0 ? "… " : "") + String(text.prefix(12000)) + (to < tokens.count - 1 ? " …" : ""), match: String(match.prefix(12000)), abbreviated: from > 0 || to < tokens.count - 1 || text.count > 12000)
    }
    @concurrent public static func load(_ original: String, tokenStart: Int?, tokenCount: Int?) async throws -> SourceExcerpt {
        try excerpt(original, tokenStart: tokenStart, tokenCount: tokenCount)
    }
}
