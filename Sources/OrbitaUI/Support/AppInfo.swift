import Foundation

public enum AppInfo {
    public static let name = "Orbita"

    public static var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "dev"
    }

    /// Sent with every request so the server can tell this client apart.
    /// Deliberately carries nothing that identifies the user.
    public static var userAgent: String { "\(name)/\(version) (macOS)" }

    /// Project page, configured in Info.plist. `nil` hides the menu entry.
    public static var repositoryURL: URL? {
        (Bundle.main.object(forInfoDictionaryKey: "OrbitaRepositoryURL") as? String).flatMap(URL.init(string:))
    }
}
