import Foundation
import Testing
@testable import OrbitaCore

@Suite("Decoding the usage response")
struct UsageDecodingTests {
    private let fetchedAt = Fixtures.date("2026-12-01T18:18:34Z")

    private func snapshot(_ data: Data) throws -> UsageSnapshot {
        UsageSnapshot(response: try UsageResponse.decode(data), plan: "max", fetchedAt: fetchedAt)
    }

    @Test func mapsTheThreeLimitsOfTheCurrentShape() throws {
        let snapshot = try snapshot(Fixtures.currentResponse)

        #expect(snapshot.limits.map(\.kind) == [.session, .weekly, .weeklyModel("Fable")])
        #expect(snapshot.limits.map(\.usedPercent) == [9, 25, 46])
        #expect(snapshot.plan == "max")

        let sessionReset = try #require(snapshot.limit(.session)?.resetsAt)
        #expect(abs(sessionReset.timeIntervalSince(Fixtures.date("2026-12-01T23:00:00Z"))) < 1)
        let fableReset = try #require(snapshot.limit(.weeklyModel("Fable"))?.resetsAt)
        #expect(abs(fableReset.timeIntervalSince(Fixtures.date("2026-12-07T04:00:00Z"))) < 1)
    }

    @Test func fallsBackToTheLegacyShape() throws {
        let snapshot = try snapshot(Fixtures.legacyResponse)

        #expect(snapshot.limits.map(\.kind) == [.session, .weekly, .weeklyModel("Opus")])
        #expect(snapshot.limits.map(\.usedPercent) == [12.5, 40, 71])
    }

    @Test func skipsMalformedLimitsAndKeepsUnknownKinds() throws {
        let data = Data("""
        {"limits": [
          "garbage",
          {"percent": 50},
          {"kind": "monthly_team", "percent": 33, "resets_at": null},
          {"kind": "session", "percent": 5, "resets_at": null}
        ]}
        """.utf8)
        let snapshot = try snapshot(data)

        // Known kinds are ordered first; the unknown one is still shown.
        #expect(snapshot.limits.map(\.kind) == [.session, .other("monthly_team")])
        #expect(snapshot.limit(.session)?.resetsAt == nil)
    }

    @Test func givesDuplicateLimitsDistinctIds() throws {
        let data = Data("""
        {"limits": [
          {"kind": "weekly_scoped", "percent": 10, "scope": {"model": {"display_name": "Fable"}}},
          {"kind": "weekly_scoped", "percent": 20, "scope": {"model": {"display_name": "Fable"}}}
        ]}
        """.utf8)
        let ids = try snapshot(data).limits.map(\.id)

        #expect(Set(ids).count == 2)
    }

    @Test func anEmptyAccountDecodesToNoLimits() throws {
        #expect(try snapshot(Data("{}".utf8)).limits.isEmpty)
    }

    @Test(arguments: [
        "2026-12-01T23:00:00.489797+00:00",
        "2026-12-01T23:00:00.489Z",
        "2026-12-01T23:00:00Z",
        "2026-12-01T20:00:00-03:00",
    ])
    func parsesTimestampVariants(_ string: String) throws {
        let date = try #require(ISO8601Timestamp.parse(string))
        #expect(abs(date.timeIntervalSince(Fixtures.date("2026-12-01T23:00:00Z"))) < 1)
    }

    @Test func rejectsNonTimestamps() {
        #expect(ISO8601Timestamp.parse("soon") == nil)
    }
}
