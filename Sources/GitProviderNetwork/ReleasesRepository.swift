import Foundation
import GitProviderModel

/// A protocol defining the methods for releases repository.
/// https://docs.gitlab.com/api/releases/
public protocol ReleasesRepository: Sendable {
    /// Fetches the list of projects using the provided access token and optional query parameters.
    ///
    /// - Parameters:
    ///   - requestBody: The body to request.
    /// - Returns: An object with `Release` objects.
    /// - Throws: An error if the operation fails.
    func create(
        requestBody: ReleaseRequest?
    ) async throws -> Release

    /// Fetches the list of projects for a specific user using the provided access token and optional query
    /// parameters.
    ///
    /// - Parameters:
    ///   - tagName: The tag name
    ///   - requestBody: The body to request.
    /// - Returns: An object with `Release` objects.
    /// - Throws: An error if the operation fails.
    func update(
        tagName: String,
        requestBody: ReleaseRequest?
    ) async throws -> Release

    /// Fetches the list of projects for a specific user using the provided access token and optional query
    /// parameters.
    ///
    /// - Parameters:
    ///   - tagName: The tag name
    ///   - queryParameters: Optional query parameters to refine the project search.
    /// - Returns: An object with `Release` objects.
    /// - Throws: An error if the operation fails.
    @discardableResult
    func delete(
        tagName: String
    ) async throws -> Release?

    /// Fetches the list of projects using the provided access token and optional query parameters.
    ///
    /// - Parameters:
    ///   - queryParameters: Optional query parameters to refine the project search.
    /// - Returns: An pagination object with array of `Release` objects.
    /// - Throws: An error if the operation fails.
    func releases(
        queryParameters: QueryParametersRelease?
    ) async throws -> Pagination<Release>

    /// Fetches the list of projects using the provided access token and optional query parameters.
    ///
    /// - Parameters:
    ///   - tagName: The tag name
    ///   - queryParameters: Optional query parameters to refine the project search.
    /// - Returns: An object with `Release` objects.
    /// - Throws: An error if the operation fails.
    func release(
        tagName: String,
        queryParameters: QueryParametersRelease?
    ) async throws -> Release
}

/// A factory that creates instances of `ReleasesRepository`.
public enum ReleasesRepositoryFactory {}
