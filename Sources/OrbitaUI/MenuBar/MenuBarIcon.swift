import AppKit

/// Draws the menu bar glyph: an orbit that fills clockwise with usage.
/// It is a template image, so macOS tints it for light, dark and highlighted
/// menu bars.
public enum MenuBarIcon {
    public static let pointSize = NSSize(width: 18, height: 18)

    /// - Parameter progress: `0...1`, or `nil` when there is no data yet.
    public static func image(progress: Double?) -> NSImage {
        let image = NSImage(size: pointSize, flipped: false) { rect in
            let center = NSPoint(x: rect.midX, y: rect.midY)
            let radius: CGFloat = 6.4
            let lineWidth: CGFloat = 2.1

            let track = NSBezierPath()
            track.appendArc(withCenter: center, radius: radius, startAngle: 0, endAngle: 360)
            track.lineWidth = lineWidth
            NSColor.black.withAlphaComponent(progress == nil ? 0.45 : 0.3).setStroke()
            track.stroke()

            if let progress, progress > 0 {
                let clamped = min(max(progress, 0), 1)
                let arc = NSBezierPath()
                // Starts at 12 o'clock and runs clockwise.
                arc.appendArc(
                    withCenter: center,
                    radius: radius,
                    startAngle: 90,
                    endAngle: 90 - 360 * clamped,
                    clockwise: true
                )
                arc.lineWidth = lineWidth
                arc.lineCapStyle = .round
                NSColor.black.setStroke()
                arc.stroke()
            }

            let coreRadius: CGFloat = 1.7
            let core = NSBezierPath(ovalIn: NSRect(
                x: center.x - coreRadius,
                y: center.y - coreRadius,
                width: coreRadius * 2,
                height: coreRadius * 2
            ))
            NSColor.black.withAlphaComponent(progress == nil ? 0.45 : 1).setFill()
            core.fill()
            return true
        }
        image.isTemplate = true
        return image
    }
}
