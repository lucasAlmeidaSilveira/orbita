import Foundation

/// Every limit of the account at one point in time.
public struct UsageSnapshot: Equatable, Sendable {
    public let limits: [UsageLimit]
    /// Subscription plan as reported by the saved login (e.g. "max").
    public let plan: String?
    public let fetchedAt: Date

    public init(limits: [UsageLimit], plan: String?, fetchedAt: Date) {
        self.limits = limits
        self.plan = plan
        self.fetchedAt = fetchedAt
    }

    public func limit(_ kind: UsageLimit.Kind) -> UsageLimit? {
        limits.first { $0.kind == kind }
    }

    /// The limit closest to being exhausted.
    public var highest: UsageLimit? {
        limits.max { $0.usedPercent < $1.usedPercent }
    }

    /// The snapshot with every limit resolved at `now`
    /// (see ``UsageLimit/resolved(at:)``).
    public func resolved(at now: Date) -> UsageSnapshot {
        UsageSnapshot(limits: limits.map { $0.resolved(at: now) }, plan: plan, fetchedAt: fetchedAt)
    }
}
