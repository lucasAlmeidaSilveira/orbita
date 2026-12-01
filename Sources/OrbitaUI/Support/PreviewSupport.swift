import Foundation
import OrbitaCore

/// Canned states for snapshots and previews. Nothing here touches the
/// network, the Keychain or the user's preferences.
public enum PreviewScenario: String, CaseIterable, Sendable {
    case loaded
    case elevated
    case stale
    case onboarding
    case loading
    case sessionExpired
    case offline
}

extension UsageStore {
    public static func preview(_ scenario: PreviewScenario, now: Date) -> UsageStore {
        let settings = SettingsStore.inMemory(isConnected: scenario != .onboarding)

        func snapshot(_ percents: (Double, Double, Double), age: TimeInterval) -> UsageSnapshot {
            UsageSnapshot(
                limits: [
                    UsageLimit(id: "session", kind: .session, usedPercent: percents.0,
                               resetsAt: now.addingTimeInterval(4 * 3600 + 41 * 60)),
                    UsageLimit(id: "weekly", kind: .weekly, usedPercent: percents.1,
                               resetsAt: now.addingTimeInterval(5 * 86_400 + 9 * 3600)),
                    UsageLimit(id: "weekly:fable", kind: .weeklyModel("Fable"), usedPercent: percents.2,
                               resetsAt: now.addingTimeInterval(5 * 86_400 + 9 * 3600)),
                ],
                plan: "max",
                fetchedAt: now.addingTimeInterval(-age)
            )
        }

        let state: (UsageSnapshot?, Phase) = switch scenario {
        case .loaded: (snapshot((9, 25, 46), age: 12), .loaded)
        case .elevated: (snapshot((74, 58, 93), age: 12), .loaded)
        case .stale: (snapshot((9, 25, 46), age: 26 * 60), .failed(.sessionExpired))
        case .onboarding: (nil, .idle)
        case .loading: (nil, .loading)
        case .sessionExpired: (nil, .failed(.sessionExpired))
        case .offline: (nil, .failed(.network))
        }

        // A refresh reproduces the scenario instead of replacing it.
        let outcome: Result<UsageSnapshot, UsageError>? = switch (state.0, state.1) {
        case (_, .failed(let error)): .failure(error)
        case (let snapshot?, _): .success(snapshot)
        default: nil
        }

        return UsageStore(
            provider: PreviewProvider(outcome: outcome),
            settings: settings,
            snapshot: state.0,
            phase: state.1
        )
    }
}

private struct PreviewProvider: UsageProviding {
    /// `nil` never answers, which keeps the loading state on screen.
    let outcome: Result<UsageSnapshot, UsageError>?

    func fetchUsage() async throws(UsageError) -> UsageSnapshot {
        guard let outcome else {
            try? await Task.sleep(for: .seconds(3600))
            throw .network
        }
        return try outcome.get()
    }
}
