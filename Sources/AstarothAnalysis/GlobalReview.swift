import Foundation
import AstarothCore

public enum ReviewMetric:String,CaseIterable,Identifiable,Sendable {
    case text="Texto DOCX/PDF",values="Valores Excel",formulas="Fórmulas Excel",shifted="Patrones A1 Excel"
    public var id:Self { self }
    public func metric(_ row:GlobalReviewRow,adjusted:Bool)->TextMetric? {
        switch self {
        case .text:return adjusted ? row.adjusted:row.raw
        case .values:return adjusted ? row.spreadsheet?.adjustedValues:row.spreadsheet?.values
        case .formulas:return adjusted ? row.spreadsheet?.adjustedFormulas:row.spreadsheet?.formulas
        case .shifted:return adjusted ? row.spreadsheet?.adjustedShifted:row.spreadsheet?.shifted
        }
    }
}
public struct GlobalReviewRow: Identifiable,Sendable {
    public let leftID:UUID,rightID:UUID
    public let leftName:String,rightName:String,format:String
    public let comparable:Bool,calculated:Bool,binaryEqual:Bool,partial:Bool
    public let issue:String?
    public let raw:TextMetric?,adjusted:TextMetric?,spreadsheet:SpreadsheetMetrics?
    public let annotations:Int,contrast:Int,bookmarks:Int
    public let active:Bool
    public let textCoverage:TextCoverageReport?
    public let visualCandidates:Int?,visualExact:Int?,passages:Int?
    public var id:String { leftID.uuidString+rightID.uuidString }
    public var state:String {
        if !comparable { return "Formatos distintos" }
        if issue != nil { return "Error" }
        if !calculated { return "Pendiente" }
        return partial ? "Parcial":"Calculado"
    }
}
public struct GlobalReview: Sendable {
    public let rows:[GlobalReviewRow]
    public let docx:Int,pdf:Int,xlsx:Int,currentAnnotations:Int,historicalAnnotations:Int,contrast:Int,bookmarks:Int
    public var comparable:Int { rows.filter(\.comparable).count }
    public var calculated:Int { rows.filter { $0.comparable && $0.calculated && $0.issue == nil }.count }
    public var pending:Int { rows.filter { $0.comparable && !$0.calculated }.count }
    public var partial:Int { rows.filter { $0.calculated && $0.partial }.count }
    public static func build(_ project:Project)->Self {
        let subjects=project.documents.filter { $0.role == .subject }
        var latest:[String:ReviewEvent]=[:]
        for event in project.reviewEvents ?? [] { latest[event.context.key]=event }
        let current=latest.values.filter { $0.context.isAvailable(in:project.documents) }
        func pairKey(_ a:UUID,_ b:UUID)->String { a.uuidString<b.uuidString ? a.uuidString+b.uuidString:b.uuidString+a.uuidString }
        let notesByPair=Dictionary(grouping:current,by:{pairKey($0.context.leftID,$0.context.rightID)})
        var lookup:[String:CorpusPair]=[:]
        for pair in project.corpus?.pairs ?? [] { lookup[pair.id]=pair }
        var rows:[GlobalReviewRow]=[]
        func flip(_ metric:TextMetric)->TextMetric { var value=TextMetric(shared:metric.shared,union:metric.union,left:metric.right,right:metric.left,excludedLeft:metric.excludedRight,excludedRight:metric.excludedLeft);value.unavailableReason=metric.unavailableReason;return value }
        func flip(_ metrics:SpreadsheetMetrics)->SpreadsheetMetrics {
            SpreadsheetMetrics(values:flip(metrics.values),formulas:flip(metrics.formulas),shifted:flip(metrics.shifted),adjustedValues:metrics.adjustedValues.map(flip),adjustedFormulas:metrics.adjustedFormulas.map(flip),adjustedShifted:metrics.adjustedShifted.map(flip),unsupportedFormulasLeft:metrics.unsupportedFormulasRight,unsupportedFormulasRight:metrics.unsupportedFormulasLeft,partial:metrics.partial)
        }
        for i in subjects.indices {
            for j in subjects.indices where j>i {
                let a=subjects[i],b=subjects[j]
                let direct=a.id.uuidString+b.id.uuidString,reverse=b.id.uuidString+a.id.uuidString
                let corpus=lookup[direct] ?? lookup[reverse],reversed=corpus?.leftID==b.id
                var raw=corpus?.raw,adjusted=corpus?.adjusted,sheet=corpus?.spreadsheet
                if reversed { raw=raw.map(flip);adjusted=adjusted.map(flip);sheet=sheet.map(flip) }
                var calculated=corpus != nil,issue=corpus?.issue
                var visualCandidates:Int?,visualExact:Int?,passages:Int?
                var activeRow=false,coverage:TextCoverageReport?
                var partial = (a.parsed.isTextDocument && project.documents.first(where:{$0.role == .reference})?.parsed.pdf?.pages.contains(where:{$0.state != .available}) == true) || !a.parsed.issues.isEmpty || !b.parsed.issues.isEmpty || sheet?.partial == true
                if let active=project.activePair,pairKey(active.leftID,active.rightID)==pairKey(a.id,b.id) {
                    activeRow=true;coverage=active.textCoverage
                    let reverse=active.leftID==b.id
                    if reverse,let original=coverage {coverage=TextCoverageReport(leftHash:original.rightHash,rightHash:original.leftHash,referenceHash:original.referenceHash,left:original.right,right:original.left)}
                    raw=active.comparison.spreadsheet == nil ? active.comparison.raw:nil
                    adjusted=active.comparison.adjusted;sheet=active.comparison.spreadsheet
                    if reverse { raw=raw.map(flip);adjusted=adjusted.map(flip);sheet=sheet.map(flip) }
                    calculated=true;issue=nil
                    passages=active.comparison.spreadsheet == nil ? active.passages.passages.count:nil
                    visualCandidates=active.visual.map { $0.matches.filter { !$0.exactBytes }.count }
                    visualExact=active.visual.map { $0.matches.filter(\.exactBytes).count }
                    partial = partial || active.passages.partial || active.visual?.partial == true || sheet?.partial == true
                } else if project.activePair == nil,subjects.count==2,let comparison=project.comparison {
                    raw=comparison.spreadsheet == nil ? comparison.raw:nil;adjusted=comparison.adjusted;sheet=comparison.spreadsheet;partial = partial || sheet?.partial == true;calculated=true
                }
                let notes=notesByPair[pairKey(a.id,b.id)] ?? []
                rows.append(GlobalReviewRow(leftID:a.id,rightID:b.id,leftName:a.name,rightName:b.name,format:a.format==b.format ? a.format:a.format+" / "+b.format,comparable:a.canCompare(to:b),calculated:calculated,binaryEqual:a.sha256==b.sha256,partial:partial,issue:issue,raw:raw,adjusted:adjusted,spreadsheet:sheet,annotations:notes.count,contrast:notes.filter { $0.status == .contrast }.count,bookmarks:notes.filter(\.bookmarked).count,active:activeRow,textCoverage:coverage,visualCandidates:visualCandidates,visualExact:visualExact,passages:passages))
            }
        }
        return Self(rows:rows,docx:subjects.filter { $0.format=="DOCX" }.count,pdf:subjects.filter { $0.format=="PDF" }.count,xlsx:subjects.filter { $0.format=="XLSX" }.count,currentAnnotations:current.count,historicalAnnotations:latest.count-current.count,contrast:current.filter { $0.status == .contrast }.count,bookmarks:current.filter(\.bookmarked).count)
    }
}
