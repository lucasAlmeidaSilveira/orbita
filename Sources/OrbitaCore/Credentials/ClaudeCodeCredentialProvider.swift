import Foundation

public protocol CredentialProviding: Sendable {
    func loadCredential() async throws(UsageError) -> ClaudeCredential
}

/// Reads the login Claude Code already saved on this Mac. Read-only: Orbita
/// never writes to the Keychain and never refreshes the token itself, because
/// rotating it would sign Claude Code out.
///
/// The Keychain item is read through `/usr/bin/security`, the same tool
/// Claude Code uses to store it, so the item's existing access list applies.
public struct ClaudeCodeCredentialProvider: CredentialProviding {
    private let service: String
    private let account: String
    private let fallbackFile: URL

    public init(
        service: String = "Claude Code-credentials",
        account: String = NSUserName(),
        fallbackFile: URL = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".claude/.credentials.json")
    ) {
        self.service = service
        self.account = account
        self.fallbackFile = fallbackFile
    }

    public func loadCredential() async throws(UsageError) -> ClaudeCredential {
        if let data = try await readKeychain() {
            return try ClaudeCredential(claudeCodePayload: data)
        }
        // Claude Code falls back to a plain file when no Keychain is available.
        if let data = try? Data(contentsOf: fallbackFile) {
            return try ClaudeCredential(claudeCodePayload: data)
        }
        throw .credentialsNotFound
    }

    /// Returns `nil` when the item does not exist.
    private func readKeychain() async throws(UsageError) -> Data? {
        let service = service
        let account = account
        let result: Result<Data?, UsageError> = await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .utility).async {
                continuation.resume(returning: Self.runSecurity(service: service, account: account))
            }
        }
        return try result.get()
    }

    private static func runSecurity(service: String, account: String) -> Result<Data?, UsageError> {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/security")
        process.arguments = ["find-generic-password", "-s", service, "-a", account, "-w"]
        let output = Pipe()
        process.standardOutput = output
        process.standardError = FileHandle.nullDevice

        do {
            try process.run()
        } catch {
            return .failure(.credentialsUnreadable)
        }
        // Drain the pipe before waiting: the payload can exceed the pipe buffer.
        let data = output.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()

        switch process.terminationStatus {
        case 0: return .success(data)
        case 44: return .success(nil) // errSecItemNotFound
        default: return .failure(.credentialsUnreadable)
        }
    }
}
