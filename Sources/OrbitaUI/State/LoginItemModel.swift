import Foundation
import Observation
import ServiceManagement

/// "Launch at login" backed by `SMAppService`. The system is the source of
/// truth (the user can also toggle it in System Settings), so the state is
/// re-read instead of stored.
@MainActor
@Observable
public final class LoginItemModel {
    public private(set) var isEnabled = false
    /// Login items only work from a real `.app` bundle.
    public let isSupported: Bool

    @ObservationIgnored private let readStatus: @MainActor () -> Bool
    @ObservationIgnored private let apply: @MainActor (Bool) throws -> Void

    public init(
        isSupported: Bool,
        readStatus: @escaping @MainActor () -> Bool,
        apply: @escaping @MainActor (Bool) throws -> Void
    ) {
        self.isSupported = isSupported
        self.readStatus = readStatus
        self.apply = apply
        isEnabled = isSupported && readStatus()
    }

    public func reload() {
        isEnabled = isSupported && readStatus()
    }

    public func setEnabled(_ enabled: Bool) {
        guard isSupported else { return }
        // A failure leaves the system state unchanged; reload() reflects it.
        try? apply(enabled)
        reload()
    }

    public static func system() -> LoginItemModel {
        LoginItemModel(
            isSupported: Bundle.main.bundleURL.pathExtension == "app",
            readStatus: { SMAppService.mainApp.status == .enabled },
            apply: { enabled in
                if enabled {
                    try SMAppService.mainApp.register()
                } else {
                    try SMAppService.mainApp.unregister()
                }
            }
        )
    }

    /// For previews and snapshots.
    public static func unavailable() -> LoginItemModel {
        LoginItemModel(isSupported: false, readStatus: { false }, apply: { _ in })
    }
}
