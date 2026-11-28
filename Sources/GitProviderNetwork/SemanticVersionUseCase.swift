import Foundation
import GitProviderModel

public protocol SemanticVersionUseCase: Sendable {
    func parseVersion(from tag: String) throws -> SemanticVersion
}

struct SemanticVersionUseCaseDefault: SemanticVersionUseCase {
    func parseVersion(from tag: String) throws -> SemanticVersion {
        var versionString = tag
        if versionString.lowercased().hasPrefix("v") {
            versionString = String(versionString.dropFirst())
        }

        let components = versionString.split(separator: ".").map(String.init)

        guard components.count == 3,
              let components0 = components[safe: 0], let major = Int(components0),
              let components1 = components[safe: 1], let minor = Int(components1),
              let components2 = components[safe: 2], let patch = Int(components2) else {
            throw GitProviderNetworkError(
                code: .semverVersionNotFound,
                message: "Not a valid semantic version: \(versionString)"
            )
        }

        return SemanticVersion(major: major, minor: minor, patch: patch)
    }
}

extension Collection {
    /// Safely accesses an element in the collection using an index.
    ///
    /// - Parameter index: The index of the element to access.
    /// - Returns: The element at the specified index if it exists, or `nil` otherwise.
    ///
    /// This subscript provides a safe way to access an element in the collection using an index. It checks
    /// whether the collection contains the specified index before accessing the element. If the index is
    /// valid, it returns the element at that index; otherwise, it returns `nil`.
    package subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
