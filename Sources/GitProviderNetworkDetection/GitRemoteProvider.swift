import Foundation

/// Abstracts fetching the git remote origin URL.
public protocol GitRemoteProvider: Sendable {
    /// Returns the remote origin URL string, or `nil` if unavailable.
    func remoteOriginURL() throws -> String?
}

#if os(macOS) || os(Linux)
/// Default implementation using `Foundation.Process` to run `git remote get-url origin`.
public struct GitRemoteProviderDefault: GitRemoteProvider {
    public init() {}

    public func remoteOriginURL() throws -> String? {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/git")
        process.arguments = ["remote", "get-url", "origin"]

        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = Pipe()

        try process.run()
        process.waitUntilExit()

        guard process.terminationStatus == 0 else { return nil }

        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        return String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
#else
/// Fallback implementation for platforms without `Process` (e.g., iOS).
public struct GitRemoteProviderDefault: GitRemoteProvider {
    public init() {}

    public func remoteOriginURL() throws -> String? {
        nil
    }
}
#endif
