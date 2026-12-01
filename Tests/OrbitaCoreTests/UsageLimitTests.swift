import Foundation
import Testing
@testable import OrbitaCore

@Suite("Usage limit rules")
struct UsageLimitTests {
    private let now = Fixtures.date("2026-12-01T18:00:00Z")

    private func limit(_ kind: UsageLimit.Kind = .session, percent: Double, resetsIn seconds: TimeInterval?) -> UsageLimit {
        UsageLimit(id: "t", kind: kind, usedPercent: percent, resetsAt: seconds.map { now.addingTimeInterval($0) })
    }

    @Test func clampsPercentToAValidRange() {
        #expect(limit(percent: 140, resetsIn: nil).usedPercent == 100)
        #expect(limit(percent: -3, resetsIn: nil).usedPercent == 0)
    }

    @Test(arguments: [
        (0.0, UsageLimit.Severity.normal),
        (69.9, .normal),
        (70.0, .elevated),
        (89.9, .elevated),
        (90.0, .critical),
        (100.0, .critical),
    ])
    func derivesSeverityFromPercent(percent: Double, expected: UsageLimit.Severity) {
        #expect(limit(percent: percent, resetsIn: nil).severity == expected)
    }

    @Test func elapsedFractionFollowsTheWindow() throws {
        // One hour left of a five-hour session: 80% of the window is gone.
        let session = limit(.session, percent: 10, resetsIn: 3600)
        #expect(abs(try #require(session.elapsedFraction(at: now)) - 0.8) < 0.0001)

        // Half of the week left.
        let weekly = limit(.weekly, percent: 10, resetsIn: 3.5 * 86_400)
        #expect(abs(try #require(weekly.elapsedFraction(at: now)) - 0.5) < 0.0001)

        #expect(limit(.other("x"), percent: 10, resetsIn: 3600).elapsedFraction(at: now) == nil)
        #expect(limit(.session, percent: 10, resetsIn: nil).elapsedFraction(at: now) == nil)
    }

    @Test func aLimitPastItsResetReadsAsEmpty() {
        let stale = limit(percent: 80, resetsIn: -60).resolved(at: now)
        #expect(stale.usedPercent == 0)
        #expect(stale.resetsAt == nil)

        let live = limit(percent: 80, resetsIn: 60)
        #expect(live.resolved(at: now) == live)
    }

    @Test func timeRemainingNeverGoesNegative() {
        #expect(limit(percent: 1, resetsIn: -500).timeRemaining(at: now) == 0)
        #expect(limit(percent: 1, resetsIn: 90).timeRemaining(at: now) == 90)
    }

    @Test func snapshotFindsTheHighestLimit() {
        let snapshot = UsageSnapshot(
            limits: [limit(.session, percent: 9, resetsIn: 60), limit(.weekly, percent: 46, resetsIn: 60)],
            plan: nil,
            fetchedAt: now
        )
        #expect(snapshot.highest?.kind == .weekly)
    }
}
