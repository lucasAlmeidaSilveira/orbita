import SwiftUI

/// The Orbita symbol: two orbits around a core, each partly travelled.
/// It reads as a gauge (how much is used) and as a cycle (it comes back).
public struct OrbitMark: View {
    public init() {}

    public var body: some View {
        GeometryReader { geometry in
            let side = min(geometry.size.width, geometry.size.height)
            let stroke = side * 0.115
            let gradient = LinearGradient(
                colors: [Theme.Brand.mint, Theme.Brand.cyan],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            ZStack {
                orbit(diameter: side - stroke, stroke: stroke, travelled: 0.72, start: -90, gradient: gradient)
                orbit(diameter: side * 0.56 - stroke * 0.4, stroke: stroke, travelled: 0.46, start: 60, gradient: gradient)
                Circle()
                    .fill(gradient)
                    .frame(width: side * 0.17, height: side * 0.17)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }

    private func orbit(
        diameter: CGFloat,
        stroke: CGFloat,
        travelled: CGFloat,
        start: Double,
        gradient: LinearGradient
    ) -> some View {
        ZStack {
            Circle()
                .stroke(Theme.Brand.mint.opacity(0.2), lineWidth: stroke)
            Circle()
                .trim(from: 0, to: travelled)
                .stroke(gradient, style: StrokeStyle(lineWidth: stroke, lineCap: .round))
                .rotationEffect(.degrees(start))
        }
        .frame(width: diameter, height: diameter)
    }
}
