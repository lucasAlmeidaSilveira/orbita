import OrbitaCore
import SwiftUI

/// Freshness of the data, or what went wrong while showing older values.
struct FooterView: View {
    let fetchedAt: Date
    let error: UsageError?
    let isRefreshing: Bool
    let now: Date

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            if let error {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(Theme.warning)
                    .accessibilityHidden(true)
                // The reason comes first; the age of the values sits under it.
                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.errorTitle(error))
                        .foregroundStyle(Theme.textPrimary)
                    Text(LimitPresentation.updated(fetchedAt, now: now))
                        .foregroundStyle(Theme.textTertiary)
                }
            } else {
                Circle()
                    .fill(Theme.accent)
                    .frame(width: 6, height: 6)
                    .alignmentGuide(.firstTextBaseline) { $0[.bottom] + 2.5 }
                    .accessibilityHidden(true)
                Text(isRefreshing ? L10n.updating : LimitPresentation.updated(fetchedAt, now: now))
                    .foregroundStyle(Theme.textSecondary)
            }
            Spacer(minLength: 0)
        }
        .font(Theme.Typography.captionDigits)
        .fixedSize(horizontal: false, vertical: true)
        .help(error.map(L10n.errorMessage) ?? "")
        .accessibilityElement(children: .combine)
    }
}
