import AppKit
import SwiftUI

/// Preferences live in a native menu: there are few of them and none needs a
/// window of its own.
struct SettingsMenu: View {
    let store: UsageStore
    let loginItem: LoginItemModel

    var body: some View {
        let settings = store.settings

        Menu {
            if settings.isConnected {
                Picker(L10n.settingsRefreshEvery, selection: Binding(
                    get: { settings.refreshInterval },
                    set: { store.setRefreshInterval($0) }
                )) {
                    ForEach(RefreshInterval.allCases) { interval in
                        Text(Self.title(for: interval)).tag(interval)
                    }
                }

                Picker(L10n.settingsMenuBarShows, selection: Binding(
                    get: { settings.menuBarMetric },
                    set: { settings.setMenuBarMetric($0) }
                )) {
                    ForEach(MenuBarMetric.allCases) { metric in
                        Text(Self.title(for: metric)).tag(metric)
                    }
                }

                Toggle(L10n.settingsShowPercent, isOn: Binding(
                    get: { settings.showsPercentInMenuBar },
                    set: { settings.setShowsPercentInMenuBar($0) }
                ))
            }

            if loginItem.isSupported {
                Toggle(L10n.settingsLaunchAtLogin, isOn: Binding(
                    get: { loginItem.isEnabled },
                    set: { loginItem.setEnabled($0) }
                ))
            }

            Divider()

            if let url = AppInfo.repositoryURL {
                Button(L10n.about) { NSWorkspace.shared.open(url) }
            }
            if settings.isConnected {
                Button(L10n.disconnect) { store.disconnect() }
            }
            Button(L10n.quit) { NSApplication.shared.terminate(nil) }
                .keyboardShortcut("q", modifiers: .command)
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 12, weight: .medium))
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .foregroundStyle(Theme.textSecondary)
        .frame(width: Theme.Layout.controlSize, height: Theme.Layout.controlSize)
        .help(L10n.settings)
        .accessibilityLabel(L10n.settings)
    }

    private static func title(for interval: RefreshInterval) -> String {
        Duration.seconds(interval.rawValue).formatted(.units(allowed: [.minutes], width: .abbreviated))
    }

    private static func title(for metric: MenuBarMetric) -> String {
        switch metric {
        case .session: L10n.metricSession
        case .weekly: L10n.metricWeekly
        case .highest: L10n.metricHighest
        }
    }
}
