import Foundation

/// A source of usage snapshots. The UI depends on this protocol only, so a
/// different backend (or a fixture) can be swapped in without touching views.
public protocol UsageProviding: Sendable {
    func fetchUsage() async throws(UsageError) -> UsageSnapshot
}
