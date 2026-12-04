import Foundation
import AstarothCore

public enum TextCoverageEngine {
    public static let explanation="word-coverage-1. Palabras incluidas en grupos de tres compartidos dentro de párrafos del cuerpo actual, sin duplicar posiciones solapadas. Denominador: todas las palabras normalizadas del cuerpo. Los párrafos de menos de tres palabras no generan grupos; sin grupos comparables, N/D. No depende de los límites de fichas o pasajes. Con referencia DOCX, se excluyen de cada lado todas las posiciones cubiertas por sus grupos, tanto del numerador como del denominador; es un método distinto del ajuste Jaccard. No mide autoría ni probabilidad de plagio."
    @concurrent public static func analyze(_ left:DocumentSnapshot,_ right:DocumentSnapshot,reference:DocumentSnapshot?=nil,limits:Limits=Limits()) async throws -> TextCoverageReport? {
        try run(left,right,reference:reference,limits:limits)
    }
    public static func run(_ left:DocumentSnapshot,_ right:DocumentSnapshot,reference:DocumentSnapshot?=nil,limits:Limits=Limits()) throws -> TextCoverageReport? {
        try Task.checkCancellation()
        guard left.parsed.workbook == nil,right.parsed.workbook == nil else {return nil}
        let deadline=ContinuousClock.now.advanced(by:.seconds(limits.seconds))
        guard ContinuousClock.now<deadline else {throw AstarothError.limit("tiempo de cobertura textual")}
        let reference=reference?.parsed.workbook == nil ? reference:nil
        let a=try TextIndex(left),b=try TextIndex(right),ref=try reference.map {try TextIndex($0)}
        guard a.tokens<=limits.tokens,b.tokens<=limits.tokens,(ref?.tokens ?? 0)<=limits.tokens else {throw AstarothError.limit("palabras de cobertura textual")}
        let shared=a.keys.intersection(b.keys)
        func side(_ index:TextIndex) throws -> WordCoverage {
            var wordsInGroups=0,sharedWords=0,referenceWords=0,outside=0
            for paragraph in index.coverageParagraphs {
                try Task.checkCancellation()
                guard ContinuousClock.now<deadline else {throw AstarothError.limit("tiempo de cobertura textual")}
                if !paragraph.keys.isEmpty {wordsInGroups += paragraph.words}
                var covered=[Bool](repeating:false,count:paragraph.words),template=covered
                for (i,key) in paragraph.keys.enumerated() {
                    if i.isMultiple(of:1024) {
                        try Task.checkCancellation()
                        guard ContinuousClock.now<deadline else {throw AstarothError.limit("tiempo de cobertura textual")}
                    }
                    if shared.contains(key) {for token in i..<(i+3) {covered[token]=true}}
                    if ref?.keys.contains(key)==true {for token in i..<(i+3) {template[token]=true}}
                }
                for i in covered.indices {
                    if covered[i] {sharedWords += 1}
                    if template[i] {referenceWords += 1}
                    if covered[i] && !template[i] {outside += 1}
                }
            }
            return WordCoverage(words:index.tokens,wordsInGroups:wordsInGroups,sharedWords:sharedWords,referenceWords:ref == nil ? nil:referenceWords,sharedOutsideReference:ref == nil ? nil:outside)
        }
        let x=try side(a),y=try side(b)
        try Task.checkCancellation()
        guard ContinuousClock.now<deadline else {throw AstarothError.limit("tiempo de cobertura textual")}
        return TextCoverageReport(leftHash:left.sha256,rightHash:right.sha256,referenceHash:reference?.sha256,left:x,right:y)
    }
}
