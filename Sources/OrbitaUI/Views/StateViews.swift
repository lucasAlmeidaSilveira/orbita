import OrbitaCore
import SwiftUI

/// First run: explains what connecting does before anything is read.
struct OnboardingView: View {
    let onConnect: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.l) {
            OrbitMark()
                .frame(width: 56, height: 56)
                .padding(.top, Theme.Spacing.s)

            VStack(spacing: Theme.Spacing.s) {
                Text(L10n.onboardingTitle)
                    .font(Theme.Typography.title)
                    .foregroundStyle(Theme.textPrimary)
                Text(L10n.onboardingBody)
                    .font(Theme.Typography.body)
                    .foregroundStyle(Theme.textSecondary)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)

            Button(L10n.connect, action: onConnect)
                .buttonStyle(PrimaryButtonStyle())
                .keyboardShortcut(.defaultAction)

            Label(L10n.onboardingPrivacy, systemImage: "lock.fill")
                .font(Theme.Typography.caption)
                .foregroundStyle(Theme.textTertiary)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, Theme.Spacing.l)
    }
}

/// Shown when there is nothing to display: says what happened and how to fix it.
struct MessageView: View {
    let systemImage: String
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: Theme.Spacing.m) {
            Image(systemName: systemImage)
                .font(.system(size: 24, weight: .light))
                .foregroundStyle(Theme.textSecondary)
                .accessibilityHidden(true)

            VStack(spacing: Theme.Spacing.xs) {
                Text(title)
                    .font(Theme.Typography.title)
                    .foregroundStyle(Theme.textPrimary)
                Text(message)
                    .font(Theme.Typography.body)
                    .foregroundStyle(Theme.textSecondary)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)

            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(SecondaryButtonStyle())
                    .padding(.top, Theme.Spacing.xs)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.xl)
    }
}

extension MessageView {
    init(error: UsageError, onRetry: @escaping () -> Void) {
        let symbol = switch error {
        case .network: "wifi.slash"
        case .credentialsNotFound, .credentialsUnreadable, .sessionExpired, .unauthorized: "person.crop.circle.badge.exclamationmark"
        case .rateLimited: "hourglass"
        case .server, .invalidResponse: "exclamationmark.icloud"
        }
        self.init(
            systemImage: symbol,
            title: L10n.errorTitle(error),
            message: L10n.errorMessage(error),
            actionTitle: L10n.retry,
            action: onRetry
        )
    }
}

/// Placeholder rows with the same height as the real ones, so the panel does
/// not jump when the first reading arrives.
struct LoadingView: View {
    private static let placeholders: [UsageLimit] = [
        UsageLimit(id: "p1", kind: .session, usedPercent: 0, resetsAt: nil),
        UsageLimit(id: "p2", kind: .weekly, usedPercent: 0, resetsAt: nil),
        UsageLimit(id: "p3", kind: .weeklyModel("Model"), usedPercent: 0, resetsAt: nil),
    ]

    var body: some View {
        LimitList(limits: Self.placeholders, now: .now)
            .redacted(reason: .placeholder)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(L10n.loading)
    }
}

struct LimitList: View {
    let limits: [UsageLimit]
    let now: Date

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(limits.enumerated()), id: \.element.id) { index, limit in
                if index > 0 {
                    Rectangle()
                        .fill(Theme.hairline)
                        .frame(height: 1)
                }
                LimitRow(limit: limit, now: now)
            }
        }
    }
}
