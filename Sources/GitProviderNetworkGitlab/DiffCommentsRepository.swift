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
            position: DiffPosition(version: version, requestBody: requestBody)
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

    /// Creates one draft note per comment, then publishes them together: one notification instead of one
    /// per comment. A draft GitLab refuses is skipped; this throws only when every draft is refused.
    func createBatch(
        mergeRequestIID: Int,
        requestBodies: [DiffCommentRequest]
    ) async throws -> [DiffComment] {
        guard !requestBodies.isEmpty else { return [] }

        let version = try await latestVersion(mergeRequestIID: mergeRequestIID)
        var drafted: [DiffCommentRequest] = []
        var firstError: (any Error)?
        for requestBody in requestBodies {
            do {
                try await createDraft(
                    mergeRequestIID: mergeRequestIID,
                    version: version,
                    requestBody: requestBody
                )
                drafted.append(requestBody)
            } catch {
                firstError = firstError ?? error
            }
        }
        if drafted.isEmpty, let firstError {
            throw firstError
        }

        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: draftNotesPath(mergeRequestIID: mergeRequestIID) + "/bulk_publish",
                method: .post
            )
        )
        try response
            .validateToken(using: jsonDecoder)
            .validate()
            .requireSuccess()

        // Publishing gives the notes new ids: read them back to return comments that can be updated or
        // deleted.
        var published = try await list(mergeRequestIID: mergeRequestIID)
        return drafted.compactMap { requestBody in
            guard let index = published.lastIndex(where: {
                $0.path == requestBody.path && $0.line == requestBody.line && $0.body == requestBody.body
            }) else { return nil }

            return published.remove(at: index)
        }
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

    private func createDraft(
        mergeRequestIID: Int,
        version: MergeRequestVersion,
        requestBody: DiffCommentRequest
    ) async throws {
        let draft = DraftNoteRequest(
            note: requestBody.body,
            position: DiffPosition(version: version, requestBody: requestBody)
        )
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: draftNotesPath(mergeRequestIID: mergeRequestIID),
                method: .post,
                body: RequestBodyFactory.encodableBody(model: draft)
            )
        )
        try response
            .validateToken(using: jsonDecoder)
            .validate()
            .requireSuccess()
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

    private func draftNotesPath(mergeRequestIID: Int) -> String {
        "projects/\(projectID)/merge_requests/\(mergeRequestIID)/draft_notes"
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

extension Response {
    /// The network layer does not turn an HTTP error status into an error.
    @discardableResult
    fileprivate func requireSuccess() throws -> Self {
        guard (200 ..< 300).contains(statusCode) else {
            throw GitProviderNetworkError(
                code: GitProviderNetworkErrorCode(rawValue: "validation_error"),
                message: "Unexpected response: \(statusCode)"
            )
        }

        return self
    }
}

private struct DiffPosition: Encodable, Sendable {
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

    init(version: MergeRequestVersion, requestBody: DiffCommentRequest) {
        self.positionType = "text"
        self.baseSHA = version.baseCommitSHA
        self.headSHA = version.headCommitSHA
        self.startSHA = version.startCommitSHA
        self.oldPath = requestBody.path
        self.newPath = requestBody.path
        self.newLine = requestBody.line
    }
}

private struct DiscussionRequest: Encodable, Sendable {
    let body: String
    let position: DiffPosition
}

private struct DraftNoteRequest: Encodable, Sendable {
    let note: String
    let position: DiffPosition
}

private struct Discussion: Decodable, Sendable {
    let notes: [DiffNote]
}

private struct DiffNotePosition: Decodable, Sendable {
    let newPath: String?
    let newLine: Int?

    enum CodingKeys: String, CodingKey {
        case newPath = "new_path"
        case newLine = "new_line"
    }
}

private struct DiffNote: Decodable, Sendable {
    let id: Int
    let body: String
    let position: DiffNotePosition?

    /// `nil` for the notes that are not on a line of the diff.
    var diffComment: DiffComment? {
        guard let path = position?.newPath, let line = position?.newLine else { return nil }

        return DiffComment(id: id, body: body, path: path, line: line)
    }
}
