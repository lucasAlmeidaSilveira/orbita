import Foundation

/// Parses the timestamps the API sends, e.g. `2026-12-01T23:00:00.489797+00:00`.
enum ISO8601Timestamp {
    static func parse(_ string: String) -> Date? {
        if let date = try? Date(string, strategy: fractional) { return date }
        if let date = try? Date(string, strategy: plain) { return date }
        // Fractional seconds of an unexpected precision: drop them and retry.
        let stripped = string.replacing(/\.\d+/, with: "")
        return try? Date(stripped, strategy: plain)
    }

    private static let fractional = Date.ISO8601FormatStyle(includingFractionalSeconds: true)
    private static let plain = Date.ISO8601FormatStyle()
}
