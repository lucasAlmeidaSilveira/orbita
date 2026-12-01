import OrbitaCore
import SwiftUI

/// The panel that opens from the menu bar.
public struct PopoverView: View {
    private let store: UsageStore
    private let loginItem: LoginItemModel
    private let fixedNow: Date?

    /// - Parameter now: pins the clock, for deterministic snapshots.
    public init(store: UsageStore, loginItem: LoginItemModel, now: Date? = nil) {
        self.store = store
        self.loginItem = loginItem
        fixedNow = now
    }

    public var body: some View {
        // Countdowns only need minute precision; a 30s tick keeps them honest
        // without waking the app more than necessary.
        TimelineView(.periodic(from: .now, by: 30)) { timeline in
            panel(now: fixedNow ?? timeline.date)
        }
        .frame(width: Theme.Layout.panelWidth)
        .background(PanelBackground())
        .task {
            loginItem.reload()
            await store.refreshIfStale()
        }
    }

    private func panel(now: Date) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HeaderView(store: store, loginItem: loginItem)
                .padding(.bottom, Theme.Spacing.xs)

            content(now: now)
        }
        .padding(.horizontal, Theme.Spacing.l)
        .padding(.top, Theme.Spacing.m)
        .padding(.bottom, Theme.Spacing.m)
    }

    @ViewBuilder
    private func content(now: Date) -> some View {
        if !store.settings.isConnected {
            OnboardingView(onConnect: store.connect)
        } else if let snapshot = store.snapshot {
            let limits = store.limits(at: now)
            if limits.isEmpty {
                MessageView(systemImage: "circle.dashed", title: L10n.emptyTitle, message: L10n.emptyBody)
            } else {
                LimitList(limits: limits, now: now)
            }
            Rectangle()
                .fill(Theme.hairline)
                .frame(height: 1)
                .padding(.bottom, Theme.Spacing.m)
            FooterView(
                fetchedAt: snapshot.fetchedAt,
                error: store.lastError,
                isRefreshing: store.isRefreshing,
                now: now
            )
        } else if let error = store.lastError {
            MessageView(error: error) {
                Task { await store.refresh() }
            }
        } else {
            LoadingView()
        }
    }
}

private struct PanelBackground: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Theme.backgroundTop, Theme.backgroundBottom],
                startPoint: .top,
                endPoint: .bottom
            )
            RadialGradient(
                colors: [Theme.accent.opacity(colorScheme == .dark ? 0.16 : 0.09), .clear],
                center: .topLeading,
                startRadius: 0,
                endRadius: 240
            )
        }
    }
}
