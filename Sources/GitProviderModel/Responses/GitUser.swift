import Foundation

/// A user of a Git provider: author, assignee, project member or current user.
public struct GitUser: Decodable, Sendable, Hashable {
    /// The provider identifier of the user. GitLab assigns issues with it.
    public let id: Int
    /// The login of the user. GitHub assigns issues with it.
    public let username: String
    /// The display name, when the provider returns it.
    public let name: String?
    /// The URL of the avatar.
    public let avatarURL: String?
    /// The URL of the profile page.
    public let webURL: String?

    /// Creates a user. Only `id` and `username` are needed to assign an issue.
    public init(
        id: Int,
        username: String,
        name: String? = nil,
        avatarURL: String? = nil,
        webURL: String? = nil
    ) {
        self.id = id
        self.username = username
        self.name = name
        self.avatarURL = avatarURL
        self.webURL = webURL
    }
}
