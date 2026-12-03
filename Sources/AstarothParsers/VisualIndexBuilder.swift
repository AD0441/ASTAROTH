import Foundation
import CoreGraphics
import AstarothCore

public enum VisualIndexBuilder {
    @concurrent public static func build(_ document:DocumentSnapshot) async throws -> VisualIndex { try run(document) }
    public static func run(_ document:DocumentSnapshot) throws -> VisualIndex {
        let deadline=ContinuousClock.now.advanced(by:.seconds(60))
        let parts=try SafeZIP.read(document.bytes,limits:Limits(),deadline:deadline)
        var images:[VisualImageRecord]=[]
        for resource in document.parsed.resources.sorted(by:{$0.part<$1.part}).prefix(32) {
            try Task.checkCancellation()
            guard ContinuousClock.now<deadline else { throw AstarothError.limit("tiempo del índice visual") }
            guard let bytes=parts[resource.part],Hashing.sha256(bytes)==resource.sha256 else { throw AstarothError.integrity }
            do {
                let decoded=try RasterDecoder.decode(bytes)
                let samples=try samples(decoded.image)
                images.append(VisualImageRecord(resource:resource,width:decoded.width,height:decoded.height,samples:samples,issue:samples.first(where:{$0.region == .full}) == nil ? "Detalle insuficiente para firma visual; se conserva identidad SHA-256." : nil))
            } catch is CancellationError { throw CancellationError() }
            catch { images.append(VisualImageRecord(resource:resource,issue:error.localizedDescription)) }
        }
        return VisualIndex(document:document,images:images)
    }
    private static let basis:[Double]=(0..<8).flatMap { u in (0..<32).map { x in cos(Double(2*x+1)*Double(u)*Double.pi/64) } }
    private static var regions:[ImageRegion] {
        var result=[ImageRegion.full]
        for (w,h) in [(0.75,0.75),(0.5,0.5),(0.75,1.0),(1.0,0.75),(0.5,1.0),(1.0,0.5)] {
            let xs=w == 1 ? [0.0] : [0.0,(1-w)/2,1-w], ys=h == 1 ? [0.0] : [0.0,(1-h)/2,1-h]
            for y in ys { for x in xs { result.append(ImageRegion(x:x,y:y,width:w,height:h)) } }
        }
        return result
    }
    private static func samples(_ image:CGImage) throws -> [VisualSample] {
        var result:[VisualSample]=[]
        for region in regions {
            try Task.checkCancellation()
            let bounds=CGRect(x:region.x*Double(image.width),y:region.y*Double(image.height),width:region.width*Double(image.width),height:region.height*Double(image.height)).integral
            guard let crop=image.cropping(to:bounds),let bits=signature(crop) else { continue }
            result.append(VisualSample(region:region,bits:bits))
        }
        return result
    }
    private static func signature(_ image:CGImage) -> UInt64? {
        var pixels=[UInt8](repeating:0,count:1024)
        let rendered=pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let context=CGContext(data:buffer.baseAddress,width:32,height:32,bitsPerComponent:8,bytesPerRow:32,space:CGColorSpaceCreateDeviceGray(),bitmapInfo:CGImageAlphaInfo.none.rawValue) else { return false }
            context.setFillColor(gray:1,alpha:1);context.fill(CGRect(x:0,y:0,width:32,height:32));context.interpolationQuality = .high
            context.draw(image,in:CGRect(x:0,y:0,width:32,height:32));return true
        }
        guard rendered else { return nil }
        let values=pixels.map { Double($0) }
        let mean=values.reduce(0.0,+)/1024.0
        var squaredDeviation=0.0
        for value in values {
            let difference=value-mean
            squaredDeviation += difference*difference
        }
        guard squaredDeviation/1024.0 >= 25.0 else { return nil }
        var horizontal=[Double](repeating:0,count:256)
        for y in 0..<32 { for u in 0..<8 { var sum=0.0;for x in 0..<32 { sum += values[y*32+x]*basis[u*32+x] };horizontal[y*8+u]=sum } }
        var coefficients:[Double]=[]
        for v in 0..<8 { for u in 0..<8 where u != 0 || v != 0 { var sum=0.0;for y in 0..<32 { sum += horizontal[y*8+u]*basis[v*32+y] };coefficients.append(sum) } }
        let median=coefficients.sorted()[31]
        var bits:UInt64=0
        for (i,value) in coefficients.enumerated() where value>median { bits |= UInt64(1)<<UInt64(i) }
        return bits
    }
}
