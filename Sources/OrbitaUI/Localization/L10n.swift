import Foundation
import OrbitaCore

/// Every user-facing string, in one place. English lives here as the default
/// value; translations live in `Resources/<lang>.lproj/Localizable.strings`
/// and are copied into the app bundle by the build script.
enum L10n {
    // MARK: Actions
    static var refresh: String { tr("action.refresh", "Refresh now") }
    static var settings: String { tr("action.settings", "Settings") }
    static var retry: String { tr("action.retry", "Try again") }
    static var connect: String { tr("action.connect", "Connect to Claude Code") }
    static var disconnect: String { tr("action.disconnect", "Disconnect") }
    static var quit: String { tr("action.quit", "Quit Orbita") }
    static var about: String { tr("action.about", "Orbita on GitHub") }

    // MARK: Limits
    static var sessionTitle: String { tr("limit.session.title", "Session") }
    static var sessionDetail: String { tr("limit.session.detail", "5-hour window") }
    static var weeklyTitle: String { tr("limit.weekly.title", "Weekly") }
    static var weeklyDetail: String { tr("limit.weekly.detail", "All models") }
    static func modelOnly(_ model: String) -> String {
        String(localized: "limit.weekly_model.detail", defaultValue: "\(model) only", bundle: .main)
    }
    static func resetsIn(_ duration: String) -> String {
        String(localized: "limit.resets_in", defaultValue: "Resets in \(duration)", bundle: .main)
    }
    static var resetsSoon: String { tr("limit.resets_soon", "Resets in under a minute") }
    static var noWindow: String { tr("limit.no_window", "No active window") }
    static func percentUsed(_ percent: Int) -> String {
        String(localized: "limit.percent_used", defaultValue: "\(percent) percent used", bundle: .main)
    }
    static var paceHelp: String {
        tr("limit.pace_help", "The marker shows how much of the window has passed. Usage to the left of it is within an even pace.")
    }

    // MARK: Footer
    static var updatedNow: String { tr("footer.updated_now", "Updated just now") }
    static func updatedAgo(_ duration: String) -> String {
        String(localized: "footer.updated_ago", defaultValue: "Updated \(duration) ago", bundle: .main)
    }
    static var updating: String { tr("footer.updating", "Updating…") }

    // MARK: Onboarding
    static var onboardingTitle: String { tr("onboarding.title", "Your Claude Code limits, at a glance") }
    static var onboardingBody: String {
        tr("onboarding.body", "Orbita uses the login Claude Code already saved on this Mac to ask Anthropic for your current usage.")
    }
    static var onboardingPrivacy: String {
        tr("onboarding.privacy", "Read-only. Your token is sent to api.anthropic.com and nowhere else.")
    }

    // MARK: Empty and loading
    static var emptyTitle: String { tr("empty.title", "No limits reported") }
    static var emptyBody: String { tr("empty.body", "This account has no usage limits to show right now.") }
    static var loading: String { tr("loading.label", "Loading usage") }

    // MARK: Settings
    static var settingsRefreshEvery: String { tr("settings.refresh_every", "Refresh every") }
    static var settingsMenuBarShows: String { tr("settings.menu_bar_shows", "Menu bar shows") }
    static var metricSession: String { tr("settings.metric.session", "Session") }
    static var metricWeekly: String { tr("settings.metric.weekly", "Weekly") }
    static var metricHighest: String { tr("settings.metric.highest", "Highest limit") }
    static var settingsShowPercent: String { tr("settings.show_percent", "Show percentage in menu bar") }
    static var settingsLaunchAtLogin: String { tr("settings.launch_at_login", "Launch at login") }

    // MARK: Menu bar
    static var menuBarIdle: String { tr("menubar.idle", "Orbita") }
    static func menuBarUsage(_ percent: Int) -> String {
        String(localized: "menubar.usage", defaultValue: "Orbita, \(percent) percent used", bundle: .main)
    }

    // MARK: Errors
    static func errorTitle(_ error: UsageError) -> String {
        switch error {
        case .credentialsNotFound: tr("error.not_found.title", "Claude Code login not found")
        case .credentialsUnreadable: tr("error.unreadable.title", "Couldn't read the Claude Code login")
        case .sessionExpired: tr("error.expired.title", "Claude Code session expired")
        case .unauthorized: tr("error.unauthorized.title", "This account can't read usage")
        case .rateLimited: tr("error.rate_limited.title", "Too many requests")
        case .network: tr("error.network.title", "Can't reach Anthropic")
        case .server, .invalidResponse: tr("error.server.title", "Unexpected answer from Anthropic")
        }
    }

    static func errorMessage(_ error: UsageError) -> String {
        switch error {
        case .credentialsNotFound:
            tr("error.not_found.message", "Run claude in a terminal and sign in with your subscription, then try again.")
        case .credentialsUnreadable:
            tr("error.unreadable.message", "Unlock your Keychain, or sign in to Claude Code again, then try again.")
        case .sessionExpired:
            tr("error.expired.message", "Open Claude Code once to renew the login. Orbita picks it up on its own.")
        case .unauthorized:
            tr("error.unauthorized.message", "Usage limits are available for Claude subscription logins only.")
        case .rateLimited:
            tr("error.rate_limited.message", "Orbita will slow down and retry automatically.")
        case .network:
            tr("error.network.message", "Check your internet connection. Orbita keeps retrying in the background.")
        case .server, .invalidResponse:
            tr("error.server.message", "The service may be unavailable or may have changed. Orbita keeps retrying; check for an update if this persists.")
        }
    }

    private static func tr(_ key: StaticString, _ defaultValue: String.LocalizationValue) -> String {
        String(localized: key, defaultValue: defaultValue, bundle: .main)
    }
}
