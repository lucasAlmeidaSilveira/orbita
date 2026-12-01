import Foundation

/// Reads the account's usage from the same endpoint Claude Code's `/usage`
/// command uses. One GET per refresh; nothing is ever written.
public struct AnthropicUsageClient: UsageProviding {
    public struct Configuration: Sendable {
        public var endpoint: URL
        public var userAgent: String
        public var oauthBeta: String

        public init(
            endpoint: URL = URL(string: "https://api.anthropic.com/api/oauth/usage")!,
            userAgent: String,
            oauthBeta: String = "oauth-2025-04-20"
        ) {
            self.endpoint = endpoint
            self.userAgent = userAgent
            self.oauthBeta = oauthBeta
        }
    }

    private let credentials: any CredentialProviding
    private let transport: any HTTPTransport
    private let configuration: Configuration
    private let now: @Sendable () -> Date

    public init(
        credentials: any CredentialProviding,
        transport: any HTTPTransport = URLSessionTransport(),
        configuration: Configuration,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.credentials = credentials
        self.transport = transport
        self.configuration = configuration
        self.now = now
    }

    public func fetchUsage() async throws(UsageError) -> UsageSnapshot {
        let credential = try await credentials.loadCredential()
        // An expired token is certain to be rejected; skip the round trip.
        guard !credential.isExpired(at: now()) else { throw .sessionExpired }

        var request = URLRequest(url: configuration.endpoint)
        request.httpMethod = "GET"
        request.setValue("Bearer \(credential.accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue(configuration.oauthBeta, forHTTPHeaderField: "anthropic-beta")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue(configuration.userAgent, forHTTPHeaderField: "User-Agent")

        let data: Data
        let response: HTTPURLResponse
        do {
            (data, response) = try await transport.send(request)
        } catch {
            throw .network
        }

        switch response.statusCode {
        case 200:
            break
        case 401:
            throw .sessionExpired
        case 403:
            throw .unauthorized
        case 429:
            let retryAfter = response.value(forHTTPHeaderField: "Retry-After").flatMap(TimeInterval.init)
            throw .rateLimited(retryAfter: retryAfter)
        default:
            throw .server(status: response.statusCode)
        }

        do {
            let decoded = try UsageResponse.decode(data)
            return UsageSnapshot(response: decoded, plan: credential.plan, fetchedAt: now())
        } catch {
            throw .invalidResponse
        }
    }
}
