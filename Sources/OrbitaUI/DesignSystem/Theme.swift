import AppKit
import OrbitaCore
import SwiftUI

/// Design tokens. Views never use raw colors, sizes or fonts directly.
///
/// Text colors keep a contrast of at least 4.5:1 against the panel background
/// in both appearances.
enum Theme {
    // MARK: Surfaces
    static let backgroundTop = Color.adaptive(light: 0xF8FAFC, dark: 0x0C111D)
    static let backgroundBottom = Color.adaptive(light: 0xEEF2F7, dark: 0x080B13)
    static let hairline = Color.adaptive(light: 0x0F172A, dark: 0xFFFFFF, alpha: 0.09)
    static let track = Color.adaptive(light: 0x0F172A, dark: 0xFFFFFF, alpha: 0.11)
    static let controlHover = Color.adaptive(light: 0x0F172A, dark: 0xFFFFFF, alpha: 0.08)

    // MARK: Text
    static let textPrimary = Color.adaptive(light: 0x0F172A, dark: 0xF1F5F9)
    static let textSecondary = Color.adaptive(light: 0x475569, dark: 0x9AA8BC)
    static let textTertiary = Color.adaptive(light: 0x566579, dark: 0x7D8CA3)

    // MARK: Status
    static let accent = Color.adaptive(light: 0x0F766E, dark: 0x2DD4BF)
    static let onAccent = Color.adaptive(light: 0xFFFFFF, dark: 0x042F2E)
    static let warning = Color.adaptive(light: 0xB45309, dark: 0xFBBF24)
    static let critical = Color.adaptive(light: 0xDC2626, dark: 0xF87171)

    static func tint(for severity: UsageLimit.Severity) -> Color {
        switch severity {
        case .normal: accent
        case .elevated: warning
        case .critical: critical
        }
    }

    // MARK: Brand (fixed, independent of appearance)
    enum Brand {
        static let mint = Color(hex: 0x5EEAD4)
        static let cyan = Color(hex: 0x22D3EE)
        static let nightTop = Color(hex: 0x111A2E)
        static let nightBottom = Color(hex: 0x05070D)
    }

    enum Spacing {
        static let xs: CGFloat = 4
        static let s: CGFloat = 8
        static let m: CGFloat = 12
        static let l: CGFloat = 16
        static let xl: CGFloat = 24
    }

    enum Layout {
        static let panelWidth: CGFloat = 320
        static let controlSize: CGFloat = 26
        static let controlRadius: CGFloat = 7
    }

    enum Typography {
        /// Small caps-style section label.
        static let label = Font.system(size: 11, weight: .semibold)
        static let labelTracking: CGFloat = 1.4
        static let caption = Font.system(size: 11)
        static let captionDigits = Font.system(size: 11).monospacedDigit()
        static let body = Font.system(size: 13)
        static let title = Font.system(size: 15, weight: .semibold)
        /// The large percentage readout.
        static let readout = Font.system(size: 28, weight: .medium, design: .monospaced)
        static let readoutUnit = Font.system(size: 13, weight: .medium, design: .monospaced)
        static let wordmark = Font.system(size: 12, weight: .semibold)
        static let wordmarkTracking: CGFloat = 2.6
    }

    enum Motion {
        static let quick = Animation.easeOut(duration: 0.15)
        static let meter = Animation.easeOut(duration: 0.4)
    }
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }

    /// A color that follows the light/dark appearance of the view it is drawn in.
    static func adaptive(light: UInt32, dark: UInt32, alpha: Double = 1) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            let hex = isDark ? dark : light
            return NSColor(
                srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
                green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255,
                alpha: alpha
            )
        })
    }
}
