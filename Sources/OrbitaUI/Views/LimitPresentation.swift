import Foundation
import OrbitaCore

/// Turns a limit into the strings a row displays. Kept out of the view so the
/// wording rules are in one place and independent of layout.
struct LimitPresentation {
    let title: String
    let detail: String
    let percent: Int
    let countdown: String
    let resetDate: String?
    let accessibilityLabel: String

    init(limit: UsageLimit, now: Date, calendar: Calendar = .current) {
        switch limit.kind {
        case .session:
            title = L10n.sessionTitle
            detail = L10n.sessionDetail
        case .weekly:
            title = L10n.weeklyTitle
            detail = L10n.weeklyDetail
        case .weeklyModel(let model):
            title = L10n.weeklyTitle
            detail = L10n.modelOnly(model)
        case .other(let name):
            title = name.replacingOccurrences(of: "_", with: " ").capitalized
            detail = ""
        }

        percent = Int(limit.usedPercent.rounded())

        if let resetsAt = limit.resetsAt, let remaining = limit.timeRemaining(at: now) {
            countdown = Self.countdown(remaining)
            resetDate = Self.resetDate(resetsAt, now: now, calendar: calendar)
        } else {
            countdown = L10n.noWindow
            resetDate = nil
        }

        accessibilityLabel = [title, detail, L10n.percentUsed(percent), countdown]
            .filter { !$0.isEmpty }
            .joined(separator: ", ")
    }

    static func countdown(_ remaining: TimeInterval) -> String {
        guard remaining >= 60 else { return L10n.resetsSoon }
        let duration = Duration.seconds(Int64(remaining))
        return L10n.resetsIn(duration.formatted(
            .units(allowed: [.days, .hours, .minutes], width: .narrow, maximumUnitCount: 2)
        ))
    }

    static func resetDate(_ date: Date, now: Date, calendar: Calendar) -> String {
        if calendar.isDate(date, inSameDayAs: now) {
            return date.formatted(date: .omitted, time: .shortened)
        }
        if date.timeIntervalSince(now) < 6 * 86_400 {
            return date.formatted(.dateTime.weekday(.abbreviated).hour().minute())
        }
        return date.formatted(.dateTime.day().month(.abbreviated).hour().minute())
    }

    /// "Updated …" line for the footer.
    static func updated(_ fetchedAt: Date, now: Date) -> String {
        let age = now.timeIntervalSince(fetchedAt)
        guard age >= 60 else { return L10n.updatedNow }
        let duration = Duration.seconds(Int64(age))
        return L10n.updatedAgo(duration.formatted(
            .units(allowed: [.days, .hours, .minutes], width: .abbreviated, maximumUnitCount: 1)
        ))
    }
}
