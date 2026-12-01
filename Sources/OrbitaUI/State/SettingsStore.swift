import Foundation
import Observation

public enum RefreshInterval: Int, CaseIterable, Identifiable, Sendable {
    case oneMinute = 60
    case twoMinutes = 120
    case fiveMinutes = 300
    case fifteenMinutes = 900

    public var id: Int { rawValue }
    public var seconds: TimeInterval { TimeInterval(rawValue) }
}

/// Which limit the menu bar icon reflects.
public enum MenuBarMetric: String, CaseIterable, Identifiable, Sendable {
    case session
    case weekly
    case highest

    public var id: String { rawValue }
}

/// User preferences, persisted in `UserDefaults`. Mutations go through the
/// setters so every change is written exactly once.
@MainActor
@Observable
public final class SettingsStore {
    public private(set) var isConnected: Bool
    public private(set) var refreshInterval: RefreshInterval
    public private(set) var menuBarMetric: MenuBarMetric
    public private(set) var showsPercentInMenuBar: Bool

    /// `nil` keeps the settings in memory only (previews and snapshots).
    @ObservationIgnored private let defaults: UserDefaults?

    private enum Key {
        static let isConnected = "isConnected"
        static let refreshInterval = "refreshIntervalSeconds"
        static let menuBarMetric = "menuBarMetric"
        static let showsPercentInMenuBar = "showsPercentInMenuBar"
    }

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        isConnected = defaults.bool(forKey: Key.isConnected)
        refreshInterval = RefreshInterval(rawValue: defaults.integer(forKey: Key.refreshInterval)) ?? .twoMinutes
        menuBarMetric = defaults.string(forKey: Key.menuBarMetric).flatMap(MenuBarMetric.init) ?? .session
        showsPercentInMenuBar = defaults.object(forKey: Key.showsPercentInMenuBar) as? Bool ?? true
    }

    private init(isConnected: Bool) {
        defaults = nil
        self.isConnected = isConnected
        refreshInterval = .twoMinutes
        menuBarMetric = .session
        showsPercentInMenuBar = true
    }

    /// Settings that are never written to disk.
    public static func inMemory(isConnected: Bool) -> SettingsStore {
        SettingsStore(isConnected: isConnected)
    }

    public func setConnected(_ value: Bool) {
        isConnected = value
        defaults?.set(value, forKey: Key.isConnected)
    }

    public func setRefreshInterval(_ value: RefreshInterval) {
        refreshInterval = value
        defaults?.set(value.rawValue, forKey: Key.refreshInterval)
    }

    public func setMenuBarMetric(_ value: MenuBarMetric) {
        menuBarMetric = value
        defaults?.set(value.rawValue, forKey: Key.menuBarMetric)
    }

    public func setShowsPercentInMenuBar(_ value: Bool) {
        showsPercentInMenuBar = value
        defaults?.set(value, forKey: Key.showsPercentInMenuBar)
    }
}
