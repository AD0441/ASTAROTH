import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
let folder=URL(fileURLWithPath:CommandLine.arguments[1]);try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
func image(_ variant:Int)->CGImage {
 let w=512,h=384
 var data=[UInt8](repeating:255,count:w*h*4)
 for y in 0..<h { for x in 0..<w {
  let i=(y*w+x)*4
  let shape=(x-170)*(x-170)+(y-160)*(y-160)<90*90
  let stripe=(x/39+y/57)%3 == 0
  data[i]=UInt8(variant == 0 ? (shape ? 25 : (x*151/w+65)) : (stripe ? 190 : y*173/h+20))
  data[i+1]=UInt8(variant == 0 ? (stripe ? 145 : y*120/h+40) : (x*y/37)%210+20)
  data[i+2]=UInt8(variant == 0 ? (shape ? 180 : ((x+y)/7)%120+70) : (stripe ? 30 : x*170/w+30))
 } }
 return data.withUnsafeMutableBytes { b in CGContext(data:b.baseAddress,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!.makeImage()! }
}
func save(_ image:CGImage,_ name:String,jpeg:Bool=false) {
 let dest=CGImageDestinationCreateWithURL(folder.appendingPathComponent(name).appendingPathExtension(jpeg ? "jpg":"png") as CFURL,jpeg ? UTType.jpeg.identifier as CFString:UTType.png.identifier as CFString,1,nil)!
 CGImageDestinationAddImage(dest,image,[kCGImageDestinationLossyCompressionQuality:0.65] as CFDictionary);precondition(CGImageDestinationFinalize(dest))
}
let base=image(0);save(base,"base");save(base,"jpeg",jpeg:true);save(image(1),"different")
let scaled=CGContext(data:nil,width:256,height:192,bitsPerComponent:8,bytesPerRow:0,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
scaled.interpolationQuality = .high;scaled.draw(base,in:CGRect(x:0,y:0,width:256,height:192));save(scaled.makeImage()!,"scaled")
save(base.cropping(to:CGRect(x:64,y:48,width:384,height:288))!,"cropped")
let flat=CGContext(data:nil,width:64,height:64,bitsPerComponent:8,bytesPerRow:0,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
flat.setFillColor(gray:0.7,alpha:1);flat.fill(CGRect(x:0,y:0,width:64,height:64));save(flat.makeImage()!,"flat")
