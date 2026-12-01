import Foundation
import Testing
@testable import OrbitaCore

@Suite("Usage client")
struct AnthropicUsageClientTests {
    private let now = Fixtures.date("2026-12-01T18:00:00Z")

    private func credential(expiresIn seconds: TimeInterval = 3600) -> ClaudeCredential {
        ClaudeCredential(accessToken: "test-token", expiresAt: now.addingTimeInterval(seconds), plan: "max")
    }

    private func client(
        credentials: Result<ClaudeCredential, UsageError>,
        transport: StubTransport
    ) -> AnthropicUsageClient {
        let now = now
        return AnthropicUsageClient(
            credentials: StubCredentials(result: credentials),
            transport: transport,
            configuration: .init(userAgent: "Orbita/test"),
            now: { now }
        )
    }

    private func failure(of client: AnthropicUsageClient) async -> UsageError? {
        do {
            _ = try await client.fetchUsage()
            return nil
        } catch {
            return error
        }
    }

    @Test func sendsAnAuthenticatedReadOnlyRequest() async throws {
        let transport = StubTransport(body: Fixtures.currentResponse)
        let snapshot = try await client(credentials: .success(credential()), transport: transport).fetchUsage()

        let request = try #require(transport.requests.first)
        #expect(transport.requests.count == 1)
        #expect(request.httpMethod == "GET")
        #expect(request.url?.absoluteString == "https://api.anthropic.com/api/oauth/usage")
        #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer test-token")
        #expect(request.value(forHTTPHeaderField: "anthropic-beta") == "oauth-2025-04-20")
        #expect(request.value(forHTTPHeaderField: "User-Agent") == "Orbita/test")

        #expect(snapshot.limits.count == 3)
        #expect(snapshot.plan == "max")
        #expect(snapshot.fetchedAt == now)
    }

    @Test func anExpiredTokenNeverLeavesTheMac() async {
        let transport = StubTransport(body: Fixtures.currentResponse)
        let error = await failure(of: client(credentials: .success(credential(expiresIn: -1)), transport: transport))

        #expect(error == .sessionExpired)
        #expect(transport.requests.isEmpty)
    }

    @Test func missingLoginIsReportedWithoutARequest() async {
        let transport = StubTransport()
        let error = await failure(of: client(credentials: .failure(.credentialsNotFound), transport: transport))

        #expect(error == .credentialsNotFound)
        #expect(transport.requests.isEmpty)
    }

    @Test(arguments: [
        (401, UsageError.sessionExpired),
        (403, .unauthorized),
        (500, .server(status: 500)),
        (503, .server(status: 503)),
    ])
    func mapsHTTPStatuses(status: Int, expected: UsageError) async {
        let transport = StubTransport(status: status)
        #expect(await failure(of: client(credentials: .success(credential()), transport: transport)) == expected)
    }

    @Test func readsRetryAfterWhenRateLimited() async {
        let transport = StubTransport(status: 429, headers: ["Retry-After": "120"])
        let error = await failure(of: client(credentials: .success(credential()), transport: transport))

        #expect(error == .rateLimited(retryAfter: 120))
    }

    @Test func mapsTransportFailuresToNetwork() async {
        let transport = StubTransport(failure: URLError(.notConnectedToInternet))
        #expect(await failure(of: client(credentials: .success(credential()), transport: transport)) == .network)
    }

    @Test func rejectsABodyThatIsNotJSON() async {
        let transport = StubTransport(body: Data("<html>".utf8))
        #expect(await failure(of: client(credentials: .success(credential()), transport: transport)) == .invalidResponse)
    }
}

@Suite("Claude Code credential payload")
struct ClaudeCredentialTests {
    @Test func readsOnlyTheFieldsItNeeds() throws {
        let payload = Data("""
        {"claudeAiOauth": {"accessToken": "abc", "refreshToken": "never-read", "expiresAt": 1796151600000,
                           "subscriptionType": "max", "scopes": ["user:profile"]},
         "mcpOAuth": {"some-server": {"accessToken": "never-read"}}}
        """.utf8)
        let credential = try ClaudeCredential(claudeCodePayload: payload)

        #expect(credential.accessToken == "abc")
        #expect(credential.plan == "max")
        #expect(credential.expiresAt == Date(timeIntervalSince1970: 1_796_151_600))
    }

    @Test func aPayloadWithoutASubscriptionLoginIsNotFound() {
        #expect(throws: UsageError.credentialsNotFound) {
            try ClaudeCredential(claudeCodePayload: Data(#"{"mcpOAuth": {}}"#.utf8))
        }
    }

    @Test func garbageIsUnreadable() {
        #expect(throws: UsageError.credentialsUnreadable) {
            try ClaudeCredential(claudeCodePayload: Data("not json".utf8))
        }
    }

    @Test func descriptionNeverContainsTheToken() {
        let credential = ClaudeCredential(accessToken: "super-secret", expiresAt: nil, plan: nil)
        #expect(!"\(credential)".contains("super-secret"))
        #expect(!String(reflecting: credential).contains("super-secret"))
    }
}
