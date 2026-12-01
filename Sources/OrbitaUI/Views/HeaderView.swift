import SwiftUI

struct HeaderView: View {
    let store: UsageStore
    let loginItem: LoginItemModel

    var body: some View {
        HStack(spacing: Theme.Spacing.s) {
            OrbitMark()
                .frame(width: 18, height: 18)

            Text(verbatim: AppInfo.name.uppercased())
                .font(Theme.Typography.wordmark)
                .tracking(Theme.Typography.wordmarkTracking)
                .foregroundStyle(Theme.textPrimary)

            if store.settings.isConnected, let plan = store.snapshot?.plan, !plan.isEmpty {
                PlanBadge(plan: plan)
            }

            Spacer(minLength: Theme.Spacing.s)

            if store.settings.isConnected {
                if store.isRefreshing {
                    ProgressView()
                        .controlSize(.small)
                        .frame(width: Theme.Layout.controlSize, height: Theme.Layout.controlSize)
                        .accessibilityLabel(L10n.updating)
                } else {
                    IconButton(systemName: "arrow.clockwise", label: L10n.refresh) {
                        Task { await store.refresh() }
                    }
                    .keyboardShortcut("r", modifiers: .command)
                }
            }

            SettingsMenu(store: store, loginItem: loginItem)
        }
        .accessibilityElement(children: .contain)
    }
}

private struct PlanBadge: View {
    let plan: String

    var body: some View {
        Text(plan.uppercased())
            .font(.system(size: 9, weight: .bold))
            .tracking(1)
            .foregroundStyle(Theme.accent)
            .padding(.horizontal, 5)
            .padding(.vertical, 2)
            .overlay(
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .strokeBorder(Theme.accent.opacity(0.55), lineWidth: 1)
            )
            .accessibilityLabel(plan)
    }
}
