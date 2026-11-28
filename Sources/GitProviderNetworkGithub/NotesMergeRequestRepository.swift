import Foundation
import GitHubRestAPIIssues
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle
import NetworkingMiddleOpenApiRuntime

/// A factory that creates instances of `NotesMergeRequestRepository`.
extension NotesMergeRequestRepositoryFactory {
    /// Creates and returns an instance of `NotesMergeRequestRepository` backed by GitHub.
    ///
    /// On GitHub a general pull request comment is an *issue comment*, so this maps a
    /// merge request note onto `POST /repos/{owner}/{repo}/issues/{number}/comments`.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - owner: The account owner of the repository. The name is not case sensitive.
    ///   - repo: The name of the repository without the `.git` extension. The name is not case sensitive.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `NotesMergeRequestRepository`.
    public static func makeGithub(
        baseURL: String,
        owner: String,
        repo: String,
        networkProvider: any NetworkProvider
    ) -> NotesMergeRequestRepository {
        let client = Client(
            serverURL: URL(string: baseURL)!,
            transport: NetworkProviderFactory.clientTransport(networkProvider: networkProvider)
        )
        return NotesMergeRequestRepositoryGithub(
            owner: owner,
            repo: repo,
            client: client
        )
    }
}

/// On GitHub, `owner`/`repo` are bound at the factory, so `forProjectWithID` is ignored;
/// `mergeRequestIID` is the pull request (issue) number and `objectID` is the comment id.
private struct NotesMergeRequestRepositoryGithub: NotesMergeRequestRepository {
    private let owner: String
    private let repo: String
    private let client: Client

    init(
        owner: String,
        repo: String,
        client: Client
    ) {
        self.owner = owner
        self.repo = repo
        self.client = client
    }

    func create(
        mergeRequestIID: Int,
        requestBody: NotesMergeRequestRequest?
    ) async throws -> MergeRequestNote {
        guard let requestBody else {
            throw GitProviderNetworkError(
                code: .requestBodyNotFound,
                message: "Not found request body when creating a note"
            )
        }

        let response = try await client.issuesCreateComment(
            Operations.IssuesCreateComment.Input(
                path: .init(owner: owner, repo: repo, issueNumber: mergeRequestIID),
                body: .json(.init(body: requestBody.body))
            )
        )

        switch response {
        case let .created(result):
            return try result.body.json.toMergeRequestNote
        case .notFound:
            throw GitProviderNetworkError(code: .notFound, message: "Not found")
        case .forbidden:
            throw GitProviderNetworkError(code: .unauthorized, message: "Forbidden")
        case .gone:
            throw GitProviderNetworkError(code: .notFound, message: "Gone")
        case let .unprocessableContent(failed):
            throw try GitProviderNetworkError(code: .validationError, message: failed.body.json.message)
        case let .undocumented(statusCode: statusCode, _):
            throw GitProviderNetworkError(
                code: .undocumented,
                message: "undocumented response: \(statusCode)"
            )
        }
    }

    func update(
        mergeRequestIID: Int,
        objectID: Int,
        requestBody: NotesMergeRequestRequest?
    ) async throws -> MergeRequestNote {
        guard let requestBody else {
            throw GitProviderNetworkError(
                code: .requestBodyNotFound,
                message: "Not found request body when updating a note"
            )
        }

        let response = try await client.issuesUpdateComment(
            Operations.IssuesUpdateComment.Input(
                path: .init(owner: owner, repo: repo, commentId: Int64(objectID)),
                body: .json(.init(body: requestBody.body))
            )
        )

        switch response {
        case let .ok(result):
            return try result.body.json.toMergeRequestNote
        case let .unprocessableContent(failed):
            throw try GitProviderNetworkError(code: .validationError, message: failed.body.json.message)
        case let .undocumented(statusCode: statusCode, _):
            throw GitProviderNetworkError(
                code: .undocumented,
                message: "undocumented response: \(statusCode)"
            )
        }
    }

    func delete(
        mergeRequestIID: Int,
        objectID: Int
    ) async throws {
        let response = try await client.issuesDeleteComment(
            Operations.IssuesDeleteComment.Input(
                path: .init(owner: owner, repo: repo, commentId: Int64(objectID))
            )
        )

        switch response {
        case .noContent:
            return
        case let .undocumented(statusCode: statusCode, _):
            throw GitProviderNetworkError(
                code: .undocumented,
                message: "undocumented response: \(statusCode)"
            )
        }
    }

    func list(
        mergeRequestIID: Int,
        queryParameters: QueryParametersNotesMergeRequest?
    ) async throws -> Pagination<MergeRequestNote> {
        // ponytail: GitHub list ignores sort/order; map to since/direction/paging when a caller needs it.
        let response = try await client.issuesListComments(
            Operations.IssuesListComments.Input(
                path: .init(owner: owner, repo: repo, issueNumber: mergeRequestIID)
            )
        )

        switch response {
        case let .ok(result):
            let json = try result.body.json
            return Pagination(
                data: json.map(\.toMergeRequestNote),
                xTotal: json.count,
                xTotalPages: 1,
                xPrevPage: nil,
                xPerPage: nil,
                xPage: 1,
                xNextPage: nil
            )
        case .notFound:
            throw GitProviderNetworkError(code: .notFound, message: "Not found")
        case .gone:
            throw GitProviderNetworkError(code: .notFound, message: "Gone")
        case let .undocumented(statusCode: statusCode, _):
            throw GitProviderNetworkError(
                code: .undocumented,
                message: "undocumented response: \(statusCode)"
            )
        }
    }

    func get(
        mergeRequestIID: Int,
        objectID: Int
    ) async throws -> MergeRequestNote {
        let response = try await client.issuesGetComment(
            Operations.IssuesGetComment.Input(
                path: .init(owner: owner, repo: repo, commentId: Int64(objectID))
            )
        )

        switch response {
        case let .ok(result):
            return try result.body.json.toMergeRequestNote
        case .notFound:
            throw GitProviderNetworkError(code: .notFound, message: "Not found")
        case let .undocumented(statusCode: statusCode, _):
            throw GitProviderNetworkError(
                code: .undocumented,
                message: "undocumented response: \(statusCode)"
            )
        }
    }
}

extension Components.Schemas.IssueComment {
    /// Maps a GitHub issue comment onto the shared `MergeRequestNote` model.
    /// GitLab-only fields have no GitHub equivalent and are filled with neutral defaults.
    var toMergeRequestNote: MergeRequestNote {
        MergeRequestNote(
            id: Int(id),
            body: body ?? "",
            author: user?.toAuthor ?? .empty,
            createdAt: createdAt.ISO8601Format(),
            updatedAt: updatedAt.ISO8601Format(),
            system: false,
            noteableID: 0,
            noteableType: "MergeRequest",
            projectID: 0,
            resolvable: false,
            confidential: false,
            welcomeInternal: false,
            imported: false,
            importedFrom: "none",
            noteableIid: 0
        )
    }
}

extension Components.Schemas.NullableSimpleUser {
    fileprivate var toAuthor: Author {
        Author(
            id: Int(id),
            name: name ?? "",
            username: login,
            state: "",
            avatarURL: avatarUrl,
            webURL: htmlUrl,
            locked: nil
        )
    }
}

extension Author {
    fileprivate static let empty = Author(
        id: 0,
        name: "",
        username: "",
        state: "",
        avatarURL: "",
        webURL: "",
        locked: nil
    )
}
