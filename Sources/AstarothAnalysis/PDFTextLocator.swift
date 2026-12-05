import Foundation
import AstarothCore

public enum PDFTextLocator {
    @concurrent public static func locate(_ document:DocumentSnapshot,at location:Location) async throws -> PDFTextSource {try run(document,at:location)}
    public static func run(_ document:DocumentSnapshot,at location:Location) throws -> PDFTextSource {
        guard document.parsed.pdf != nil,let declared=location.pdf else {throw AstarothError.invalid("esta fuente no señala una página PDF")}
        guard let segment=document.parsed.segments.first(where:{$0.source.part==location.part && $0.source.path==location.path}),var source=segment.source.pdf,source.pageIndex==declared.pageIndex else {throw AstarothError.integrity}
        // Reading a page is independent of the comparison index budget.
        guard let start=location.tokenStart else {return source}
        var page=document;page.parsed.segments=[segment]
        let index=try TextIndex(page)
        guard let paragraph=index.paragraphs.first else {throw AstarothError.invalid("el texto no permite alinear el resaltado")}
        let count=location.tokenCount ?? 1
        guard start>=0,count>0,start<=paragraph.ranges.count,count<=paragraph.ranges.count-start else {throw AstarothError.integrity}
        source.start=paragraph.ranges[start].location
        source.count=NSMaxRange(paragraph.ranges[start+count-1])-source.start
        return source
    }
}
