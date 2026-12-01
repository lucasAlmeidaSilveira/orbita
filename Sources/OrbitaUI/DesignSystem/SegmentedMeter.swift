import SwiftUI

/// A segmented progress bar. Filled segments show usage; the optional thin
/// marker shows how much of the time window has elapsed.
struct SegmentedMeter: View, Animatable {
    var progress: Double
    var pace: Double?
    var tint: Color
    var segments = 40

    @Environment(\.colorScheme) private var colorScheme

    nonisolated var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    private enum Metrics {
        static let barHeight: CGFloat = 8
        static let gap: CGFloat = 2
        static let height: CGFloat = 16
    }

    var body: some View {
        Canvas { context, size in
            let count = CGFloat(segments)
            let width = (size.width - Metrics.gap * (count - 1)) / count
            let originY = (size.height - Metrics.barHeight) / 2
            let filled = min(max(progress, 0), 1) * Double(segments)

            func segmentPath(_ index: Int) -> Path {
                let rect = CGRect(
                    x: CGFloat(index) * (width + Metrics.gap),
                    y: originY,
                    width: width,
                    height: Metrics.barHeight
                )
                return Path(roundedRect: rect, cornerRadius: 1.5)
            }

            for index in 0..<segments {
                context.fill(segmentPath(index), with: .color(Theme.track))
            }

            context.drawLayer { layer in
                if colorScheme == .dark {
                    layer.addFilter(.shadow(color: tint.opacity(0.55), radius: 3))
                }
                for index in 0..<segments {
                    // The last lit segment fades in with the fractional part.
                    let level = min(max(filled - Double(index), 0), 1)
                    guard level > 0 else { break }
                    layer.fill(segmentPath(index), with: .color(tint.opacity(0.3 + 0.7 * level)))
                }
            }

            if let pace {
                let x = min(max(pace, 0), 1) * size.width
                let marker = CGRect(x: x - 0.75, y: 0, width: 1.5, height: size.height)
                context.fill(Path(roundedRect: marker, cornerRadius: 0.75), with: .color(Theme.textSecondary))
            }
        }
        .frame(height: Metrics.height)
        .accessibilityHidden(true)
    }
}
