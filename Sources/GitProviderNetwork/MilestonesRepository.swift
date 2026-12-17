import GitProviderModel

/// A protocol defining the methods for the milestones of one project.
public protocol MilestonesRepository: Sendable {
    /// Lists the milestones.
    ///
    /// - Parameter queryParameters: The state and page.
    /// - Returns: One page of milestones.
    func milestones(
        queryParameters: QueryParametersMilestones
    ) async throws -> Pagination<GitMilestone>

    /// Fetches one milestone.
    ///
    /// - Parameter id: ``GitMilestone/id``.
    /// - Returns: The milestone.
    func milestone(
        id: Int
    ) async throws -> GitMilestone

    /// Creates a milestone.
    ///
    /// - Parameter requestBody: The content of the milestone.
    /// - Returns: The created milestone.
    func create(
        requestBody: MilestoneRequest
    ) async throws -> GitMilestone

    /// Changes a milestone.
    ///
    /// - Parameters:
    ///   - id: ``GitMilestone/id``.
    ///   - requestBody: The changes.
    /// - Returns: The updated milestone.
    func update(
        id: Int,
        requestBody: UpdateMilestoneRequest
    ) async throws -> GitMilestone
}

extension MilestonesRepository {
    /// Closes a milestone.
    ///
    /// - Parameter id: ``GitMilestone/id``.
    /// - Returns: The closed milestone.
    @discardableResult
    public func close(id: Int) async throws -> GitMilestone {
        try await update(id: id, requestBody: UpdateMilestoneRequest(state: .closed))
    }
}

/// A factory that creates instances of `MilestonesRepository`.
public enum MilestonesRepositoryFactory {}
