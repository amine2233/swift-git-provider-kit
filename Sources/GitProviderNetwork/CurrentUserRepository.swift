import GitProviderModel

/// A protocol defining how to identify the owner of the credentials.
public protocol CurrentUserRepository: Sendable {
    /// Fetches the authenticated user, for example to list the issues assigned to them.
    ///
    /// - Returns: The user.
    func currentUser() async throws -> GitUser
}

/// A factory that creates instances of `CurrentUserRepository`.
public enum CurrentUserRepositoryFactory {}
