import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
import AstarothCore

struct DecodedRaster {
    let image:CGImage
    let width:Int, height:Int
}
enum RasterDecoder {
    static func decode(_ bytes:Data) throws -> DecodedRaster {
        guard let source=CGImageSourceCreateWithData(bytes as CFData,[kCGImageSourceShouldCache:false] as CFDictionary),
              let type=CGImageSourceGetType(source),[UTType.png.identifier,UTType.jpeg.identifier,UTType.gif.identifier,UTType.tiff.identifier,UTType.heic.identifier].contains(type as String),
              let properties=CGImageSourceCopyPropertiesAtIndex(source,0,nil) as? [CFString:Any],
              let width=properties[kCGImagePropertyPixelWidth] as? Int,let height=properties[kCGImagePropertyPixelHeight] as? Int,
              width>0,height>0,width<=40000,height<=40000,width<=40_000_000/height else { throw AstarothError.invalid("raster no compatible o dimensiones fuera del límite") }
        try Task.checkCancellation()
        let options:[CFString:Any]=[kCGImageSourceCreateThumbnailFromImageAlways:true,kCGImageSourceCreateThumbnailWithTransform:true,kCGImageSourceThumbnailMaxPixelSize:256,kCGImageSourceShouldCacheImmediately:true]
        guard let image=CGImageSourceCreateThumbnailAtIndex(source,0,options as CFDictionary) else { throw AstarothError.invalid("imagen no decodificable") }
        return DecodedRaster(image:image,width:width,height:height)
    }
}
