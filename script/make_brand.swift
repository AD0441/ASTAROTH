import AppKit

@main enum BrandGenerator {
    static func main() throws {
        let root = URL(fileURLWithPath: CommandLine.arguments.dropFirst().first ?? FileManager.default.currentDirectoryPath)
        let brand = root.appendingPathComponent("Resources/Brand"), iconset = root.appendingPathComponent("Resources/AppIcon.iconset")
        try FileManager.default.createDirectory(at: brand, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
        func pathSVG() -> String {
            var d = ""
            BrandGeometry.path(in: CGRect(x: 0, y: 0, width: 100, height: 100)).applyWithBlock { element in
                let e = element.pointee
                func point(_ n: Int) -> String { "\(e.points[n].x),\(e.points[n].y)" }
                switch e.type {
                case .moveToPoint: d += "M" + point(0)
                case .addLineToPoint: d += "L" + point(0)
                case .addQuadCurveToPoint: d += "Q" + point(0) + " " + point(1)
                case .addCurveToPoint: d += "C" + point(0) + " " + point(1) + " " + point(2)
                case .closeSubpath: d += "Z"
                @unknown default: break
                }
            }
            return d
        }
        let d = pathSVG()
        for (name, ink) in [("symbol-light", "#234A60"), ("symbol-dark", "#E8E6D9")] {
            let svg = "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 100 100\"><path d=\"\(d)\" fill=\"none\" stroke=\"\(ink)\" stroke-width=\"2.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/></svg>\n"
            try svg.write(to: brand.appendingPathComponent(name + ".svg"), atomically: true, encoding: .utf8)
        }
        let svg = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1024\" height=\"1024\" viewBox=\"0 0 1024 1024\"><rect x=\"75\" y=\"75\" width=\"874\" height=\"874\" rx=\"194\" fill=\"#111B26\"/><g transform=\"translate(112 112) scale(8)\"><path d=\"\(d)\" fill=\"none\" stroke=\"#E8E6D9\" stroke-width=\"2.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/></g></svg>\n"
        try svg.write(to: brand.appendingPathComponent("app-icon.svg"), atomically: true, encoding: .utf8)
        func png(_ size: Int, symbol: Bool = false, dark: Bool = false) throws -> Data {
            guard let c = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { throw CocoaError(.fileWriteUnknown) }
            let s = CGFloat(size); c.translateBy(x: 0, y: s); c.scaleBy(x: 1, y: -1)
            if symbol == false {
                c.setFillColor(CGColor(red: 17/255, green: 27/255, blue: 38/255, alpha: 1))
                c.addPath(CGPath(roundedRect: CGRect(x: s * 75/1024, y: s * 75/1024, width: s * 874/1024, height: s * 874/1024), cornerWidth: s * 194/1024, cornerHeight: s * 194/1024, transform: nil)); c.fillPath()
            }
            c.setStrokeColor(symbol && dark == false ? CGColor(red: 35/255, green: 74/255, blue: 96/255, alpha: 1) : CGColor(red: 232/255, green: 230/255, blue: 217/255, alpha: 1))
            let rect = symbol ? CGRect(x: 0, y: 0, width: s, height: s) : CGRect(x: s * 112/1024, y: s * 112/1024, width: s * 800/1024, height: s * 800/1024)
            c.setLineCap(.round); c.setLineJoin(.round)
            c.setLineWidth(rect.width * (size <= 32 ? 4.2 : 2.8) / 100)
            c.addPath(BrandGeometry.path(in: rect, compact: size <= 32)); c.strokePath()
            guard let image = c.makeImage(), let data = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]) else { throw CocoaError(.fileWriteUnknown) }
            return data
        }
        for size in [16, 32, 64, 128, 256, 512, 1024] { try png(size).write(to: brand.appendingPathComponent("icon-\(size).png")) }
        try png(1024).write(to: brand.appendingPathComponent("app-icon.png"))
        try png(512, symbol: true).write(to: brand.appendingPathComponent("symbol-light.png"))
        try png(512, symbol: true, dark: true).write(to: brand.appendingPathComponent("symbol-dark.png"))
        for size in [16, 32, 128, 256, 512] {
            try png(size).write(to: iconset.appendingPathComponent("icon_\(size)x\(size).png"))
            try png(size * 2).write(to: iconset.appendingPathComponent("icon_\(size)x\(size)@2x.png"))
        }
    }
}
