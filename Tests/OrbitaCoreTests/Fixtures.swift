import Foundation
@testable import OrbitaCore

enum Fixtures {
    /// Trimmed copy of a real response (December 2026), values included.
    static let currentResponse = Data("""
    {
      "five_hour": {"utilization": 9.0, "resets_at": "2026-12-01T23:00:00.489797+00:00", "limit_dollars": null},
      "seven_day": {"utilization": 25.0, "resets_at": "2026-12-07T04:00:00.489816+00:00"},
      "seven_day_opus": null,
      "seven_day_sonnet": null,
      "extra_usage": {"is_enabled": false, "monthly_limit": 4000},
      "limits": [
        {"kind": "session", "group": "session", "percent": 9, "severity": "normal",
         "resets_at": "2026-12-01T23:00:00.489797+00:00", "scope": null, "is_active": false},
        {"kind": "weekly_all", "group": "weekly", "percent": 25, "severity": "normal",
         "resets_at": "2026-12-07T04:00:00.489816+00:00", "scope": null, "is_active": false},
        {"kind": "weekly_scoped", "group": "weekly", "percent": 46, "severity": "normal",
         "resets_at": "2026-12-07T04:00:00.489975+00:00",
         "scope": {"model": {"id": null, "display_name": "Fable"}, "surface": null}, "is_active": true}
      ]
    }
    """.utf8)

    /// The older shape, without the `limits` array.
    static let legacyResponse = Data("""
    {
      "five_hour": {"utilization": 12.5, "resets_at": "2026-12-01T23:00:00Z"},
      "seven_day": {"utilization": 40.0, "resets_at": "2026-12-07T04:00:00Z"},
      "seven_day_opus": {"utilization": 71.0, "resets_at": "2026-12-07T04:00:00Z"},
      "seven_day_sonnet": null
    }
    """.utf8)

    static func date(_ iso: String) -> Date {
        try! Date(iso, strategy: .iso8601)
    }
}

struct StubCredentials: CredentialProviding {
    var result: Result<ClaudeCredential, UsageError>

    func loadCredential() async throws(UsageError) -> ClaudeCredential {
        try result.get()
    }
}

/// Answers every request with a canned response and records what was sent.
final class StubTransport: HTTPTransport, @unchecked Sendable {
    private let lock = NSLock()
    private var recorded: [URLRequest] = []
    private let status: Int
    private let headers: [String: String]
    private let body: Data
    private let failure: URLError?

    init(status: Int = 200, headers: [String: String] = [:], body: Data = Data(), failure: URLError? = nil) {
        self.status = status
        self.headers = headers
        self.body = body
        self.failure = failure
    }

    var requests: [URLRequest] {
        lock.withLock { recorded }
    }

    func send(_ request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        lock.withLock { recorded.append(request) }
        if let failure { throw failure }
        let response = HTTPURLResponse(
            url: request.url!, statusCode: status, httpVersion: "HTTP/1.1", headerFields: headers
        )!
        return (body, response)
    }
}
