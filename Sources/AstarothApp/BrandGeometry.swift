import CoreGraphics

// Single geometric source shared by SwiftUI and the reproducible resource generator.
nonisolated enum BrandGeometry {
    static func path(in rect: CGRect, compact: Bool = false) -> CGPath {
        let p = CGMutablePath()
        p.move(to: CGPoint(x: 50, y: 17))
        for point in [CGPoint(x: 72, y: 78), CGPoint(x: 17, y: 39), CGPoint(x: 83, y: 39), CGPoint(x: 28, y: 78), CGPoint(x: 50, y: 17)] { p.addLine(to: point) }
        for x in [CGFloat(36), CGFloat(64)] {
            p.move(to: CGPoint(x: x, y: 20)); p.addLine(to: CGPoint(x: x, y: compact ? 85 : 83))
            p.addEllipse(in: CGRect(x: x - 4, y: 12, width: 8, height: 8))
            if compact == false { p.addEllipse(in: CGRect(x: x - 4, y: 83, width: 8, height: 8)) }
        }
        p.move(to: CGPoint(x: 50, y: compact ? 57 : 54)); p.addLine(to: CGPoint(x: 50, y: 88))
        p.move(to: CGPoint(x: 43, y: 81)); p.addLine(to: CGPoint(x: 57, y: 81))
        if compact == false { p.addEllipse(in: CGRect(x: 46, y: 46, width: 8, height: 8)) }
        let scale = min(rect.width, rect.height) / 100
        var transform = CGAffineTransform(a: scale, b: 0, c: 0, d: scale, tx: rect.midX - 50 * scale, ty: rect.midY - 50 * scale)
        return p.copy(using: &transform) ?? p
    }
}
