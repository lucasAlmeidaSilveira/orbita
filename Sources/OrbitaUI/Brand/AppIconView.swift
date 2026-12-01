import SwiftUI

/// The app icon, drawn in code so it stays in sync with the in-app symbol.
/// Designed on the standard 1024pt canvas with an 824pt body.
public struct AppIconView: View {
    public static let canvas: CGFloat = 1024

    public init() {}

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: 186, style: .continuous)

        ZStack {
            shape
                .fill(
                    LinearGradient(
                        colors: [Theme.Brand.nightTop, Theme.Brand.nightBottom],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    RadialGradient(
                        colors: [Theme.Brand.cyan.opacity(0.28), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 430
                    )
                    .clipShape(shape)
                )
                .overlay(shape.strokeBorder(Color.white.opacity(0.1), lineWidth: 4))
                .frame(width: 824, height: 824)
                .shadow(color: .black.opacity(0.35), radius: 24, y: 12)

            OrbitMark()
                .frame(width: 470, height: 470)
                .shadow(color: Theme.Brand.cyan.opacity(0.5), radius: 30)
        }
        .frame(width: Self.canvas, height: Self.canvas)
    }
}
