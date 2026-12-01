import Foundation
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle

/// A factory that creates instances of `DiffCommentsRepository`.
extension DiffCommentsRepositoryFactory {
    /// Creates and returns an instance of `DiffCommentsRepository` backed by GitLab discussions.
    ///
    /// A new comment is a discussion positioned on the latest version of the merge request diff.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - projectID: The project ID.
    ///   - jsonDecoder: The JSON decoder to parse the API response. Defaults to `JSONDecoder()`.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `DiffCommentsRepository`.
    public static func make(
        baseURL: String,
        projectID: Int,
        jsonDecoder: JSONDecoder = JSONDecoder(),
        networkProvider: any NetworkProvider
    ) -> DiffCommentsRepository {
        DiffCommentsRepositoryDefault(
            baseURL: baseURL,
            projectID: projectID,
            jsonDecoder: jsonDecoder,
            networkProvider: networkProvider
        )
    }
}

private struct DiffCommentsRepositoryDefault: DiffCommentsRepository {
    private static let pageSize = 100

    private let baseURL: String
    private let projectID: Int
    private let jsonDecoder: JSONDecoder
    private let networkProvider: any NetworkProvider

    init(
        baseURL: String,
        projectID: Int,
        jsonDecoder: JSONDecoder,
        networkProvider: any NetworkProvider
    ) {
        self.baseURL = baseURL
        self.projectID = projectID
        self.jsonDecoder = jsonDecoder
        self.networkProvider = networkProvider
    }

    func create(
        mergeRequestIID: Int,
        requestBody: DiffCommentRequest
    ) async throws -> DiffComment {
        let version = try await latestVersion(mergeRequestIID: mergeRequestIID)
        let discussion = DiscussionRequest(
            body: requestBody.body,
            position: .init(
                positionType: "text",
                baseSHA: version.baseCommitSHA,
                headSHA: version.headCommitSHA,
                startSHA: version.startCommitSHA,
                oldPath: requestBody.path,
                newPath: requestBody.path,
                newLine: requestBody.line
            )
        )
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: discussionsPath(mergeRequestIID: mergeRequestIID),
                method: .post,
                body: RequestBodyFactory.encodableBody(model: discussion)
            )
        )
        let created = try response
            .validateToken(using: jsonDecoder)
            .validate()
            .decode(Discussion.self, using: jsonDecoder)
        guard let comment = created.notes.compactMap(\.diffComment).first else {
            throw GitProviderNetworkError(
                code: GitProviderNetworkErrorCode(rawValue: "validation_error"),
                message: "The discussion has no comment on a line of the diff"
            )
        }
        return comment
    }

    func list(
        mergeRequestIID: Int
    ) async throws -> [DiffComment] {
        var comments: [DiffComment] = []
        var page: Int? = 1
        while let current = page {
            let response = try await networkProvider.request(
                baseURL: baseURL,
                request: RequestFactory.create(
                    path: discussionsPath(mergeRequestIID: mergeRequestIID),
                    method: .get,
                    parameters: RequestParametersFactory.queryEncodableParameters(
                        PageParameters(perPage: Self.pageSize, page: current)
                    )
                )
            )
            let discussions = try response
                .validateToken(using: jsonDecoder)
                .validate()
                .pagination([Discussion].self, using: jsonDecoder)
            comments += discussions.data.flatMap(\.notes).compactMap(\.diffComment)
            page = discussions.xNextPage
        }
        return comments
    }

    func update(
        mergeRequestIID: Int,
        objectID: Int,
        body: String
    ) async throws -> DiffComment {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: notePath(mergeRequestIID: mergeRequestIID, objectID: objectID),
                method: .put,
                body: RequestBodyFactory.encodableBody(model: NotesMergeRequestRequest.update(body: body))
            )
        )
        let note = try response
            .validateToken(using: jsonDecoder)
            .validate()
            .decode(DiffNote.self, using: jsonDecoder)
        guard let comment = note.diffComment else {
            throw GitProviderNetworkError(
                code: GitProviderNetworkErrorCode(rawValue: "validation_error"),
                message: "The note is not a comment on a line of the diff"
            )
        }
        return comment
    }

    func delete(
        mergeRequestIID: Int,
        objectID: Int
    ) async throws {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: notePath(mergeRequestIID: mergeRequestIID, objectID: objectID),
                method: .delete
            )
        )
        try response
            .validateToken(using: jsonDecoder)
            .validate()
    }

    private func latestVersion(mergeRequestIID: Int) async throws -> MergeRequestVersion {
        let versions = try await MergeRequestsRepositoryFactory
            .make(baseURL: baseURL, jsonDecoder: jsonDecoder, networkProvider: networkProvider)
            .versions(forProjectWithID: projectID, mergeRequestIID: mergeRequestIID)
        // GitLab lists the latest version first.
        guard let latest = versions.data.first else {
            throw GitProviderNetworkError(
                code: GitProviderNetworkErrorCode(rawValue: "not_found"),
                message: "The merge request has no diff version"
            )
        }
        return latest
    }

    private func discussionsPath(mergeRequestIID: Int) -> String {
        "projects/\(projectID)/merge_requests/\(mergeRequestIID)/discussions"
    }

    private func notePath(mergeRequestIID: Int, objectID: Int) -> String {
        "projects/\(projectID)/merge_requests/\(mergeRequestIID)/notes/\(objectID)"
    }
}

private struct PageParameters: Encodable, Sendable {
    let perPage: Int
    let page: Int

    enum CodingKeys: String, CodingKey {
        case perPage = "per_page"
        case page
    }
}

private struct DiscussionRequest: Encodable, Sendable {
    struct Position: Encodable, Sendable {
        let positionType: String
        let baseSHA: String
        let headSHA: String
        let startSHA: String
        let oldPath: String
        let newPath: String
        let newLine: Int

        enum CodingKeys: String, CodingKey {
            case positionType = "position_type"
            case baseSHA = "base_sha"
            case headSHA = "head_sha"
            case startSHA = "start_sha"
            case oldPath = "old_path"
            case newPath = "new_path"
            case newLine = "new_line"
        }
    }

    let body: String
    let position: Position
}

private struct Discussion: Decodable, Sendable {
    let notes: [DiffNote]
}

private struct DiffNote: Decodable, Sendable {
    struct Position: Decodable, Sendable {
        let newPath: String?
        let newLine: Int?

        enum CodingKeys: String, CodingKey {
            case newPath = "new_path"
            case newLine = "new_line"
        }
    }

    let id: Int
    let body: String
    let position: Position?

    /// `nil` for the notes that are not on a line of the diff.
    var diffComment: DiffComment? {
        guard let path = position?.newPath, let line = position?.newLine else { return nil }

        return DiffComment(id: id, body: body, path: path, line: line)
    }
}
