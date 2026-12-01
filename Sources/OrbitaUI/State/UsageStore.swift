import Foundation
import Observation
import OrbitaCore

/// The app's single source of truth: holds the latest snapshot, drives
/// polling and exposes what the views need to render.
@MainActor
@Observable
public final class UsageStore {
    public enum Phase: Equatable, Sendable {
        case idle
        case loading
        case loaded
        case failed(UsageError)
    }

    public private(set) var snapshot: UsageSnapshot?
    public private(set) var phase: Phase
    public private(set) var isRefreshing = false
    public let settings: SettingsStore

    @ObservationIgnored private let provider: any UsageProviding
    @ObservationIgnored private var pollingTask: Task<Void, Never>?
    @ObservationIgnored private var consecutiveFailures = 0
    @ObservationIgnored private var serverRetryAfter: TimeInterval?

    /// Longest wait between attempts while requests keep failing.
    private static let maximumBackoff: TimeInterval = 15 * 60

    public convenience init(provider: any UsageProviding, settings: SettingsStore) {
        self.init(provider: provider, settings: settings, snapshot: nil, phase: .idle)
    }

    init(provider: any UsageProviding, settings: SettingsStore, snapshot: UsageSnapshot?, phase: Phase) {
        self.provider = provider
        self.settings = settings
        self.snapshot = snapshot
        self.phase = phase
    }

    // MARK: Lifecycle

    /// Starts (or restarts) background polling. Does nothing until the user
    /// has connected the app.
    public func start() {
        pollingTask?.cancel()
        guard settings.isConnected else { return }
        pollingTask = Task { [weak self] in
            while !Task.isCancelled {
                guard let delay = await self?.pollOnce() else { return }
                try? await Task.sleep(for: .seconds(delay))
            }
        }
    }

    public func stop() {
        pollingTask?.cancel()
        pollingTask = nil
    }

    public func connect() {
        settings.setConnected(true)
        start()
    }

    public func disconnect() {
        stop()
        settings.setConnected(false)
        snapshot = nil
        phase = .idle
        consecutiveFailures = 0
        serverRetryAfter = nil
    }

    public func setRefreshInterval(_ interval: RefreshInterval) {
        settings.setRefreshInterval(interval)
        start()
    }

    // MARK: Refreshing

    public func refresh() async {
        guard settings.isConnected, !isRefreshing else { return }
        isRefreshing = true
        defer { isRefreshing = false }
        if snapshot == nil { phase = .loading }

        do {
            let fresh = try await provider.fetchUsage()
            // The user may have disconnected while the request was in flight.
            guard settings.isConnected else { return }
            snapshot = fresh
            phase = .loaded
            consecutiveFailures = 0
            serverRetryAfter = nil
        } catch {
            guard settings.isConnected else { return }
            phase = .failed(error)
            consecutiveFailures += 1
            if case .rateLimited(let retryAfter) = error {
                serverRetryAfter = retryAfter
            }
        }
    }

    /// Refreshes when the data on screen is older than `maxAge` or the last
    /// attempt failed. Called when the panel opens.
    public func refreshIfStale(maxAge: TimeInterval = 30, now: Date = .now) async {
        if case .failed = phase {
            await refresh()
        } else if let snapshot, now.timeIntervalSince(snapshot.fetchedAt) < maxAge {
            return
        } else {
            await refresh()
        }
    }

    private func pollOnce() async -> TimeInterval {
        await refresh()
        return nextDelay
    }

    /// Regular interval when healthy; exponential backoff while failing,
    /// never sooner than the server asked for.
    var nextDelay: TimeInterval {
        let base = settings.refreshInterval.seconds
        guard consecutiveFailures > 0 else { return base }
        let backoff = base * pow(2, Double(min(consecutiveFailures - 1, 4)))
        let capped = min(backoff, max(Self.maximumBackoff, base))
        return max(capped, serverRetryAfter ?? 0)
    }

    // MARK: Presentation

    /// Limits as they stand at `now` (windows past their reset read as empty).
    public func limits(at now: Date) -> [UsageLimit] {
        snapshot?.resolved(at: now).limits ?? []
    }

    /// Value for the menu bar icon, `nil` when there is nothing to show.
    public func menuBarPercent(at now: Date = .now) -> Double? {
        guard settings.isConnected, let snapshot = snapshot?.resolved(at: now) else { return nil }
        let preferred: UsageLimit? = switch settings.menuBarMetric {
        case .session: snapshot.limit(.session)
        case .weekly: snapshot.limit(.weekly)
        case .highest: snapshot.highest
        }
        return (preferred ?? snapshot.highest)?.usedPercent
    }

    /// The error to surface, if the last refresh failed.
    public var lastError: UsageError? {
        if case .failed(let error) = phase { return error }
        return nil
    }
}
