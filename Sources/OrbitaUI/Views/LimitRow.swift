import OrbitaCore
import SwiftUI

/// One limit: what it is, how much is used, and when it resets.
struct LimitRow: View {
    let limit: UsageLimit
    let now: Date

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let presentation = LimitPresentation(limit: limit, now: now)
        let tint = Theme.tint(for: limit.severity)

        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            HStack(alignment: .lastTextBaseline, spacing: Theme.Spacing.s) {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 5) {
                        Text(presentation.title.uppercased())
                            .font(Theme.Typography.label)
                            .tracking(Theme.Typography.labelTracking)
                            .foregroundStyle(Theme.textPrimary)
                        // Severity is never signalled by color alone.
                        if limit.severity != .normal {
                            Image(systemName: limit.severity == .critical
                                ? "exclamationmark.triangle.fill"
                                : "exclamationmark.circle.fill")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(tint)
                        }
                    }
                    if !presentation.detail.isEmpty {
                        Text(presentation.detail)
                            .font(Theme.Typography.caption)
                            .foregroundStyle(Theme.textSecondary)
                    }
                }

                Spacer(minLength: Theme.Spacing.s)

                HStack(alignment: .lastTextBaseline, spacing: 1) {
                    Text(verbatim: "\(presentation.percent)")
                        .font(Theme.Typography.readout)
                        .foregroundStyle(limit.severity == .normal ? Theme.textPrimary : tint)
                        .contentTransition(.numericText())
                    Text(verbatim: "%")
                        .font(Theme.Typography.readoutUnit)
                        .foregroundStyle(Theme.textSecondary)
                }
            }

            SegmentedMeter(
                progress: limit.fraction,
                pace: limit.elapsedFraction(at: now),
                tint: tint
            )
            .animation(reduceMotion ? nil : Theme.Motion.meter, value: limit.fraction)
            .help(L10n.paceHelp)

            HStack(spacing: Theme.Spacing.s) {
                Text(presentation.countdown)
                    .font(Theme.Typography.captionDigits)
                    .foregroundStyle(Theme.textSecondary)
                Spacer(minLength: Theme.Spacing.s)
                if let resetDate = presentation.resetDate {
                    Text(resetDate)
                        .font(Theme.Typography.captionDigits)
                        .foregroundStyle(Theme.textTertiary)
                }
            }
        }
        .padding(.vertical, Theme.Spacing.m)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(presentation.accessibilityLabel)
        .accessibilityValue(presentation.resetDate ?? "")
    }
}
