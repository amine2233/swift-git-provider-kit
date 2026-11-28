import Foundation
import GitProviderModel

/// A protocol defining the methods for releases repository.
/// https://docs.gitlab.com/api/releases/links
public protocol ReleaseLinkRepository: Sendable {
    /// Fetches the list of projects using the provided access token and optional query parameters.
    ///
    /// - Parameters:
    ///   - requestBody: The body to request.
    /// - Returns: An object with `Release` objects.
    /// - Throws: An error if the operation fails.
    func create(
        requestBody: ReleaseLinkRequest
    ) async throws -> ReleaseLinkResponse
}

/// A factory that creates instances of `ReleaseLinkRepository`.
public enum ReleaseLinkRepositoryFactory {}
