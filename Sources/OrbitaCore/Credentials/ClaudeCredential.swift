import Foundation

/// The part of Claude Code's saved login that Orbita needs. Held in memory
/// only for the duration of one request; never persisted or logged.
public struct ClaudeCredential: Sendable {
    public let accessToken: String
    public let expiresAt: Date?
    public let plan: String?

    public init(accessToken: String, expiresAt: Date?, plan: String?) {
        self.accessToken = accessToken
        self.expiresAt = expiresAt
        self.plan = plan
    }

    public func isExpired(at now: Date) -> Bool {
        expiresAt.map { $0 <= now } ?? false
    }
}

extension ClaudeCredential: CustomStringConvertible, CustomDebugStringConvertible {
    // Keeps the token out of logs and string interpolation.
    public var description: String { "ClaudeCredential(<redacted>)" }
    public var debugDescription: String { description }
}

extension ClaudeCredential {
    /// Decodes the JSON blob Claude Code stores. The blob also carries
    /// unrelated secrets (refresh token, MCP server tokens); only the three
    /// fields below are ever read.
    public init(claudeCodePayload data: Data) throws(UsageError) {
        struct Payload: Decodable {
            struct OAuth: Decodable {
                let accessToken: String
                let expiresAt: Double?
                let subscriptionType: String?
            }
            let claudeAiOauth: OAuth?
        }

        let payload: Payload
        do {
            payload = try JSONDecoder().decode(Payload.self, from: data)
        } catch {
            throw .credentialsUnreadable
        }
        guard let oauth = payload.claudeAiOauth, !oauth.accessToken.isEmpty else {
            throw .credentialsNotFound
        }
        self.init(
            accessToken: oauth.accessToken,
            expiresAt: oauth.expiresAt.map { Date(timeIntervalSince1970: $0 / 1000) },
            plan: oauth.subscriptionType
        )
    }
}
