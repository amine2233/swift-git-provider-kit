import Foundation
import GitHubRestAPIRepos
import GitProviderModel

extension Components.Schemas.Release {
    /// Maps a GitHub API release to the shared `Release` model.
    var toRelease: Release {
        Release(
            tagName: tagName,
            description: body ?? "",
            name: name ?? "",
            createdAt: createdAt.ISO8601Format(),
            releasedAt: publishedAt?.ISO8601Format() ?? createdAt.ISO8601Format(),
            author: Author(
                id: Int(author.id),
                name: author.name ?? "",
                username: author.login,
                state: "",
                avatarURL: author.avatarUrl,
                webURL: author.url,
                locked: nil
            ),
            commit: Commit(
                id: targetCommitish,
                shortID: targetCommitish,
                title: targetCommitish,
                createdAt: "",
                parentIDS: [],
                message: "",
                authorName: "",
                authorEmail: "",
                authoredDate: "",
                committerName: "",
                committerEmail: "",
                committedDate: ""
            ),
            milestones: nil,
            commitPath: nil,
            tagPath: nil,
            evidenceSHA: nil,
            assets: Assets(
                count: assets.count,
                sources: [],
                links: assets.map { Link(
                    id: $0.id,
                    name: $0.name,
                    url: $0.url,
                    linkType: $0.contentType
                ) },
                evidenceFilePath: nil
            )
        )
    }
}
