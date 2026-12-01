import Foundation

/// One usage limit reported for the account (for example the 5-hour session
/// or the weekly allowance of a specific model).
public struct UsageLimit: Identifiable, Equatable, Sendable {
    public enum Kind: Hashable, Sendable {
        /// The rolling 5-hour session window.
        case session
        /// The weekly allowance shared by every model.
        case weekly
        /// A weekly allowance scoped to one model family (e.g. "Fable").
        case weeklyModel(String)
        /// A limit this version does not know about yet; shown generically.
        case other(String)

        /// Length of the window the limit resets on, when it is known.
        public var window: TimeInterval? {
            switch self {
            case .session: 5 * 3600
            case .weekly, .weeklyModel: 7 * 86_400
            case .other: nil
            }
        }
    }

    public enum Severity: Int, Comparable, Sendable {
        case normal, elevated, critical

        public static let elevatedThreshold = 70.0
        public static let criticalThreshold = 90.0

        public init(usedPercent: Double) {
            switch usedPercent {
            case Self.criticalThreshold...: self = .critical
            case Self.elevatedThreshold...: self = .elevated
            default: self = .normal
            }
        }

        public static func < (lhs: Severity, rhs: Severity) -> Bool {
            lhs.rawValue < rhs.rawValue
        }
    }

    public let id: String
    public let kind: Kind
    /// Share of the limit already used, clamped to `0...100`.
    public let usedPercent: Double
    /// When the window resets. `nil` when no window is currently open.
    public let resetsAt: Date?

    public init(id: String, kind: Kind, usedPercent: Double, resetsAt: Date?) {
        self.id = id
        self.kind = kind
        self.usedPercent = min(max(usedPercent, 0), 100)
        self.resetsAt = resetsAt
    }

    public var severity: Severity { Severity(usedPercent: usedPercent) }

    /// `usedPercent` as a `0...1` fraction.
    public var fraction: Double { usedPercent / 100 }

    /// Seconds until the window resets, never negative.
    public func timeRemaining(at now: Date) -> TimeInterval? {
        resetsAt.map { max($0.timeIntervalSince(now), 0) }
    }

    /// How much of the window has already passed (`0...1`). Comparing this
    /// with `fraction` tells whether usage is ahead of an even pace.
    public func elapsedFraction(at now: Date) -> Double? {
        guard let window = kind.window, let remaining = timeRemaining(at: now) else { return nil }
        return min(max(1 - remaining / window, 0), 1)
    }

    /// The limit as it stands at `now`: once the reset time has passed the
    /// window is over, so a stale reading is shown as empty rather than as
    /// usage that no longer counts.
    public func resolved(at now: Date) -> UsageLimit {
        guard let resetsAt, resetsAt <= now else { return self }
        return UsageLimit(id: id, kind: kind, usedPercent: 0, resetsAt: nil)
    }
}
