import Foundation

/// Everything that can go wrong while reading usage. Each case maps to one
/// message and one recovery path in the UI.
public enum UsageError: Error, Equatable, Sendable {
    /// Claude Code has never signed in on this Mac (or signed in with an API key).
    case credentialsNotFound
    /// The saved login exists but could not be read or understood.
    case credentialsUnreadable
    /// The saved access token is past its expiry; Claude Code renews it on next use.
    case sessionExpired
    /// The account is signed in but is not allowed to read usage.
    case unauthorized
    case rateLimited(retryAfter: TimeInterval?)
    case network
    case server(status: Int)
    /// The server answered with something this version cannot decode.
    case invalidResponse
}
