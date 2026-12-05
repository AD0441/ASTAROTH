import Foundation
import AstarothCore

public enum PDFTextLocator {
    @concurrent public static func locate(_ document:DocumentSnapshot,at location:Location) async throws -> PDFTextSource {try run(document,at:location)}
    public static func run(_ document:DocumentSnapshot,at location:Location) throws -> PDFTextSource {
        guard document.parsed.pdf != nil,let declared=location.pdf else {throw AstarothError.invalid("esta fuente no señala una página PDF")}
        let index=try TextIndex(document)
        guard let paragraph=index.paragraphs.first(where:{$0.segment.source.part==location.part && $0.segment.source.path==location.path}),var source=paragraph.segment.source.pdf,source.pageIndex==declared.pageIndex else {throw AstarothError.integrity}
        if let start=location.tokenStart {
            let count=location.tokenCount ?? 1
            guard start>=0,count>0,start<=paragraph.ranges.count,count<=paragraph.ranges.count-start else {throw AstarothError.integrity}
            source.start=paragraph.ranges[start].location
            source.count=NSMaxRange(paragraph.ranges[start+count-1])-source.start
        }
        return source
    }
}
