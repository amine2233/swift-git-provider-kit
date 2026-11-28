import GitProviderModel

/// A protocol defining the methods for releases repository.
public protocol LabelsRepository: Sendable {
    /// Creates a new label for the given repository with the given name and color.
    ///
    /// - Parameters:
    ///   - requestBody: The body to request.
    /// - Returns: An object with `Label` objects.
    /// - Throws: An error if the operation fails.
    func create(
        requestBody: LabelRequest?
    ) async throws -> Label

    /// Fetches the list of projects for a specific user using the provided access token and optional query
    /// parameters.
    ///
    /// - Parameters:
    ///   - id: The project ID.
    ///   - labelId: The label id
    ///   - requestBody: The body to request.
    /// - Returns: An object with `Label` objects.
    /// - Throws: An error if the operation fails.
    func update(
        labelId: String,
        requestBody: UpdateLabelRequest?
    ) async throws -> Label

    /// Deletes a label with a given name.
    ///
    /// - Parameters:
    ///   - id: The project ID.
    ///   - labelId: The tag name
    /// - Throws: An error if the operation fails.
    func delete(
        labelId: String
    ) async throws

    /// Fetches the list of projects using the provided access token and optional query parameters.
    ///
    /// - Parameters:
    ///   - id: The project ID.
    ///   - queryParameters: Optional query parameters to refine the project search.
    /// - Returns: An pagination object with array of `Label` objects.
    /// - Throws: An error if the operation fails.
    func labels(
        queryParameters: QueryParametersLabel?
    ) async throws -> Pagination<Label>

    /// Fetches the list of projects using the provided access token and optional query parameters.
    ///
    /// - Parameters:
    ///   - id: The project ID.
    ///   - labelId: The label id
    ///   - queryParameters: Optional query parameters to refine the project search.
    /// - Returns: An object with `Label` objects.
    /// - Throws: An error if the operation fails.
    func label(
        labelId: String,
        queryParameters: QueryParametersLabel?
    ) async throws -> Label
}

/// Factory for creating ``LabelsRepository`` instances.
public enum LabelsRepositoryFactory {}
