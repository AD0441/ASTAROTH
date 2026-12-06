import Foundation
import AstarothCore

public enum PassageEngine {
    struct Position { let paragraph: Int; let start: Int }
    struct Diagonal: Hashable { let paragraph: Int; let shift: Int }
    struct Run { let a: Int; let b: Int; var from: Int; var last: Int; let shift: Int; var length: Int { last - from + 3 } }
    @concurrent public static func analyze(_ left: DocumentSnapshot, _ right: DocumentSnapshot, reference: DocumentSnapshot? = nil) async throws -> PassageReport { try run(left, right, reference: reference) }
    public static func run(_ left: DocumentSnapshot, _ right: DocumentSnapshot, reference: DocumentSnapshot? = nil) throws -> PassageReport {
        if left.parsed.workbook != nil || right.parsed.workbook != nil {
            var report=PassageReport(passages:[],partial:false,candidatePairs:0)
            report.coverage="Pasajes de párrafos DOCX no aplicables a XLSX; consulta las celdas y fórmulas."
            return report
        }
        let reference=reference?.parsed.workbook == nil ? reference:nil
        let a = try TextIndex(left), b = try TextIndex(right), ref = try reference.map { try TextIndex($0) }
        var positions: [String: [Position]] = [:], partial = a.unalignedParagraphs + b.unalignedParagraphs + (ref?.unalignedParagraphs ?? 0) > 0, candidates = 0
        for (pi, p) in b.paragraphs.enumerated() {
            for (i, key) in p.keys.enumerated() {
                if (positions[key]?.count ?? 0) < 64 { positions[key, default: []].append(Position(paragraph: pi, start: i)) }
                else { partial = true }
            }
        }
        var runs: [Run] = []
        let deadline = ContinuousClock.now.advanced(by: .seconds(60))
        outer: for (pi, p) in a.paragraphs.enumerated() {
            var active: [Diagonal: Run] = [:]
            for (i, key) in p.keys.enumerated() {
                try Task.checkCancellation()
                guard ContinuousClock.now < deadline else { throw AstarothError.limit("tiempo de pasajes") }
                for pos in positions[key] ?? [] {
                    candidates += 1
                    if candidates > 250_000 { partial = true; break }
                    let diagonal = Diagonal(paragraph: pos.paragraph, shift: pos.start - i)
                    if var prior = active[diagonal], prior.last + 1 == i { prior.last = i; active[diagonal] = prior }
                    else {
                        if let prior = active[diagonal] { runs.append(prior) }
                        active[diagonal] = Run(a: pi, b: pos.paragraph, from: i, last: i, shift: diagonal.shift)
                    }
                    if runs.count + active.count >= 4000 { partial = true; break }
                }
                if candidates > 250_000 || runs.count + active.count >= 4000 { break }
            }
            runs += active.values.sorted { ($0.b, $0.from, $0.shift) < ($1.b, $1.from, $1.shift) }
            if candidates > 250_000 || runs.count >= 4000 { break outer }
        }
        // Extend retained seeds against the complete diagonal, including positions
        // omitted by the repeated-gram cap. Never publish a budget-truncated seed.
        var extended: [Run] = [], seen = Set<String>(), checked = 0
        extensionLoop: for var run in runs {
            let x = a.paragraphs[run.a].tokens, y = b.paragraphs[run.b].tokens
            while run.from > 0 && run.from + run.shift > 0 {
                checked += 1
                if checked > 2_000_000 { partial = true; break extensionLoop }
                if x[run.from-1] != y[run.from+run.shift-1] { break }
                run.from -= 1
            }
            while run.last + 3 < x.count && run.last + run.shift + 3 < y.count {
                checked += 1
                if checked > 2_000_000 { partial = true; break extensionLoop }
                if x[run.last+3] != y[run.last+run.shift+3] { break }
                run.last += 1
            }
            try Task.checkCancellation()
            guard ContinuousClock.now < deadline else { throw AstarothError.limit("tiempo de pasajes") }
            let key = "\(run.a):\(run.b):\(run.from):\(run.last):\(run.shift)"
            if seen.insert(key).inserted { extended.append(run) }
        }
        runs = extended
        runs.sort { l, r in l.length != r.length ? l.length > r.length : (l.a, l.from, l.b, l.shift) < (r.a, r.from, r.b, r.shift) }
        var selected: [Run] = []
        for run in runs {
            let contained = selected.contains { other in
                other.a == run.a && other.b == run.b && other.from <= run.from && other.last >= run.last && other.from + other.shift <= run.from + run.shift && other.last + other.shift >= run.last + run.shift
            }
            if !contained { selected.append(run) }
            if selected.count == 500 { partial = partial || runs.count > 500; break }
        }
        var referencePositions: [String: Location] = [:]
        if let ref {
            for p in ref.paragraphs {
                for (i, key) in p.keys.enumerated() where referencePositions[key] == nil {
                    var location = p.segment.source; location.tokenStart = i; location.tokenCount = 3
                    if var pdf=location.pdf {pdf.start=p.ranges[i].location;pdf.count=NSMaxRange(p.ranges[i+2])-pdf.start;location.pdf=pdf}
                    referencePositions[key] = location
                }
            }
        }
        var passages: [MatchedPassage] = [], textBytes = 0
        for r in selected {
            let paragraph = a.paragraphs[r.a]
            var marked = Set<Int>(), sources: [Location] = [], excluded = 0
            for i in r.from...r.last where ref?.keys.contains(paragraph.keys[i]) == true {
                marked.formUnion(i...(i+2)); excluded += 1
                if sources.count < 8, let source = referencePositions[paragraph.keys[i]], !sources.contains(source) { sources.append(source) }
            }
            let leftSide = side(paragraph, start: r.from, length: r.length, referenceOffsets: Set(marked.map { $0-r.from }))
            let rightSide = side(b.paragraphs[r.b], start: r.from+r.shift, length: r.length, referenceOffsets: Set(marked.map { $0-r.from }))
            let bytes = leftSide.text.utf8.count + rightSide.text.utf8.count
            guard textBytes + bytes <= 8 * 1024 * 1024 else { partial = true; continue }
            textBytes += bytes
            passages.append(MatchedPassage(left: leftSide, right: rightSide, words: r.length, referenceGrams: excluded, referenceLocations: sources, leftHash: left.sha256, rightHash: right.sha256, referenceHash: reference?.sha256))
        }
        var report=PassageReport(passages: passages, partial: partial, candidatePairs: min(candidates, 250_000))
        if left.parsed.pdf != nil || right.parsed.pdf != nil || reference?.parsed.pdf != nil {report.coverage="PDF: grupos dentro de cada página, orden PDFKit sin recomponer columnas o guiones. DOCX: dentro de párrafos. Sin OCR. " + report.coverage;report.partial = report.partial || !left.parsed.issues.isEmpty || !right.parsed.issues.isEmpty || !(reference?.parsed.issues.isEmpty ?? true);report.coverage += " " + PDFTextAvailability.notes([left,right,reference]).joined(separator:" ")}
        return report
    }
    private static func side(_ paragraph: IndexedParagraph, start: Int, length: Int, referenceOffsets: Set<Int>) -> PassageSide {
        var location = paragraph.segment.source; location.tokenStart = start; location.tokenCount = length
        let text = paragraph.segment.text as NSString
        if var pdf=location.pdf {
            let from=paragraph.ranges[start].location,to=NSMaxRange(paragraph.ranges[start+length-1])
            pdf.start=from;pdf.count=to-from;location.pdf=pdf
        }
        var runs: [PassageTextRun] = []
        var offset = 0
        while offset < length {
            let marked = referenceOffsets.contains(offset), first = offset
            offset += 1
            while offset < length && referenceOffsets.contains(offset) == marked { offset += 1 }
            let from = paragraph.ranges[start+first].location
            let to = offset == length ? NSMaxRange(paragraph.ranges[start+length-1]) : paragraph.ranges[start+offset].location
            runs.append(PassageTextRun(text.substring(with: NSRange(location: from, length: to-from)), inReference: marked))
        }
        return PassageSide(location: location, runs: runs)
    }
}
