import Foundation
import ImageIO
import UniformTypeIdentifiers
import AstarothCore

public struct ResourceThumbnail: Sendable {
    public let png: Data
    public let width: Int
    public let height: Int
}
public actor ThumbnailService {
    public static let shared = ThumbnailService()
    private var cache: [String: ResourceThumbnail] = [:]
    private var order: [String] = []
    // Actor serializes ZIP reads and ImageIO decoding; only small PNG values cross to UI.
    public func load(_ document: DocumentSnapshot, resource: Resource) throws -> ResourceThumbnail {
        try Task.checkCancellation()
        let key = document.sha256 + resource.part + resource.sha256
        if let hit = cache[key] { return hit }
        let parts = try SafeZIP.read(document.bytes, limits: Limits(), deadline: ContinuousClock.now.advanced(by: .seconds(60)))
        guard let bytes = parts[resource.part], Hashing.sha256(bytes) == resource.sha256 else { throw AstarothError.integrity }
        let raster=try RasterDecoder.decode(bytes)
        let image=raster.image, width=raster.width, height=raster.height
        let output = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(output,UTType.png.identifier as CFString,1,nil) else { throw AstarothError.invalid("miniatura no disponible") }
        CGImageDestinationAddImage(destination,image,nil)
        guard CGImageDestinationFinalize(destination), output.length <= 1024*1024 else { throw AstarothError.limit("miniatura de 1 MiB") }
        let result = ResourceThumbnail(png:output as Data,width:width,height:height)
        try Task.checkCancellation()
        if order.count == 16 { cache.removeValue(forKey:order.removeFirst()) }
        order.append(key); cache[key]=result
        return result
    }
}
