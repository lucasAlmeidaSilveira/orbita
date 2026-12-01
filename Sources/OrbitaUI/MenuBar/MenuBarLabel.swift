import SwiftUI

/// What sits in the menu bar: the orbit glyph and, optionally, the percentage.
public struct MenuBarLabel: View {
    private let store: UsageStore

    public init(store: UsageStore) {
        self.store = store
    }

    public var body: some View {
        let percent = store.menuBarPercent().map { Int($0.rounded()) }

        HStack(spacing: 4) {
            Image(nsImage: MenuBarIcon.image(progress: percent.map { Double($0) / 100 }))
            if store.settings.showsPercentInMenuBar, let percent {
                Text(verbatim: "\(percent)%")
                    .monospacedDigit()
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(percent.map(L10n.menuBarUsage) ?? L10n.menuBarIdle)
    }
}
