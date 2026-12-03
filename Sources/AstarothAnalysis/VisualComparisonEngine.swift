import Foundation
import AstarothCore

public enum VisualComparisonEngine {
    @concurrent public static func compare(_ left:VisualIndex,_ right:VisualIndex) async throws -> VisualReport { try run(left,right) }
    public static func run(_ left:VisualIndex,_ right:VisualIndex) throws -> VisualReport {
        guard left.images.count<=32,right.images.count<=32 else { throw AstarothError.limit("32 recursos por lado") }
        var matches:[VisualMatch]=[]
        for a in left.images {
            for b in right.images {
                try Task.checkCancellation()
                if a.resource.sha256 == b.resource.sha256 {
                    matches.append(VisualMatch(left:a.resource,right:b.resource,exactBytes:true,distance:nil,regionSide:"AB",region:.full));continue
                }
                guard let af=a.samples.first(where:{$0.region == .full}),let bf=b.samples.first(where:{$0.region == .full}) else { continue }
                var distance=(af.bits ^ bf.bits).nonzeroBitCount, side="AB", region=ImageRegion.full
                for sample in b.samples {
                    let d=(af.bits ^ sample.bits).nonzeroBitCount
                    if d<distance { distance=d;side="B";region=sample.region }
                }
                for sample in a.samples {
                    let d=(bf.bits ^ sample.bits).nonzeroBitCount
                    if d<distance { distance=d;side="A";region=sample.region }
                }
                if distance<=10 { matches.append(VisualMatch(left:a.resource,right:b.resource,exactBytes:false,distance:distance,regionSide:side,region:region)) }
            }
        }
        matches.sort { a,b in
            if a.exactBytes != b.exactBytes { return a.exactBytes }
            if a.distance != b.distance { return (a.distance ?? -1)<(b.distance ?? -1) }
            return (a.left.part,a.right.part)<(b.left.part,b.right.part)
        }
        return VisualReport(left:left,right:right,matches:Array(matches.prefix(256)),omittedMatches:max(0,matches.count-256))
    }
}
