import SwiftUI
struct AstarothMark: Shape {
    nonisolated func path(in rect: CGRect) -> Path { Path(BrandGeometry.path(in: rect, compact: rect.width <= 32)) }
}
