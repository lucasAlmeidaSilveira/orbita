import OrbitaCore
import OrbitaUI
import SwiftUI

/// Composition root: the only place that knows which concrete services the
/// app runs on. Everything below it depends on protocols.
@main
struct OrbitaApp: App {
    @State private var store: UsageStore
    @State private var loginItem: LoginItemModel

    init() {
        let client = AnthropicUsageClient(
            credentials: ClaudeCodeCredentialProvider(),
            configuration: .init(userAgent: AppInfo.userAgent)
        )
        let store = UsageStore(provider: client, settings: SettingsStore())
        store.start()

        _store = State(initialValue: store)
        _loginItem = State(initialValue: .system())
    }

    var body: some Scene {
        MenuBarExtra {
            PopoverView(store: store, loginItem: loginItem)
        } label: {
            MenuBarLabel(store: store)
        }
        .menuBarExtraStyle(.window)
    }
}
