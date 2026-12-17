import Foundation
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle

/// A factory that creates instances of `NotesMergeRequestRepository`.
extension NotesMergeRequestRepositoryFactory {
    /// Creates and returns an instance of `NotesMergeRequestRepository`.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - projectID: The project ID.
    ///   - jsonDecoder: The JSON decoder to parse the API response. Defaults to `JSONDecoder()`.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `Repository`.
    public static func make(
        baseURL: String,
        projectID: Int,
        jsonDecoder: JSONDecoder = JSONDecoder(),
        networkProvider: any NetworkProvider
    ) -> NotesMergeRequestRepository {
        NotesMergeRequestRepositoryDefault(
            baseURL: baseURL,
            projectID: projectID,
            jsonDecoder: jsonDecoder,
            networkProvider: networkProvider
        )
    }
}

struct NotesMergeRequestRepositoryDefault: NotesMergeRequestRepository {
    private static let pageSize = 100

    private let baseURL: String
    private let networkProvider: any NetworkProvider
    private let jsonDecoder: JSONDecoder
    private let projectID: Int

    init(
        baseURL: String,
        projectID: Int,
        jsonDecoder: JSONDecoder = JSONDecoder(),
        networkProvider: any NetworkProvider
    ) {
        self.baseURL = baseURL
        self.projectID = projectID
        self.networkProvider = networkProvider
        self.jsonDecoder = jsonDecoder
    }

    func create(
        mergeRequestIID: Int,
        requestBody: GitProviderModel.NotesMergeRequestRequest?
    ) async throws -> GitProviderModel.MergeRequestNote {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/merge_requests/:merge_request_iid/notes"
                    .replacingOccurrences(of: ":id", with: "\(projectID)")
                    .replacingOccurrences(of: ":merge_request_iid", with: "\(mergeRequestIID)"),
                method: .post,
                body: RequestBodyFactory.encodableBody(model: requestBody)
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .decode(MergeRequestNote.self, using: jsonDecoder)
    }

    func update(
        mergeRequestIID: Int,
        objectID: Int,
        requestBody: GitProviderModel.NotesMergeRequestRequest?
    ) async throws -> GitProviderModel.MergeRequestNote {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/merge_requests/:merge_request_iid/notes/:note_id"
                    .replacingOccurrences(of: ":id", with: "\(projectID)")
                    .replacingOccurrences(of: ":merge_request_iid", with: "\(mergeRequestIID)")
                    .replacingOccurrences(of: ":note_id", with: "\(objectID)"),
                method: .put,
                body: RequestBodyFactory.encodableBody(model: requestBody)
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .decode(MergeRequestNote.self, using: jsonDecoder)
    }

    func delete(
        mergeRequestIID: Int,
        objectID: Int
    ) async throws {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/merge_requests/:merge_request_iid/notes/:note_id"
                    .replacingOccurrences(of: ":id", with: "\(projectID)")
                    .replacingOccurrences(of: ":merge_request_iid", with: "\(mergeRequestIID)")
                    .replacingOccurrences(of: ":note_id", with: "\(objectID)"),
                method: .delete
            )
        )
        try response
            .validateToken(using: jsonDecoder)
            .validate()
    }

    /// Returns every note: the pages are followed until `x-next-page` is empty.
    func list(
        mergeRequestIID: Int,
        queryParameters: QueryParametersNotesMergeRequest?
    ) async throws -> GitProviderModel.Pagination<GitProviderModel.MergeRequestNote> {
        var notes: [MergeRequestNote] = []
        var page: Int? = 1
        while let current = page {
            let response = try await networkProvider.request(
                baseURL: baseURL,
                request: RequestFactory.create(
                    path: "projects/:id/merge_requests/:merge_request_iid/notes"
                        .replacingOccurrences(of: ":id", with: "\(projectID)")
                        .replacingOccurrences(of: ":merge_request_iid", with: "\(mergeRequestIID)"),
                    method: .get,
                    parameters: RequestParametersFactory.queryEncodableParameters(
                        NotesPageParameters(
                            orderBy: queryParameters?.orderBy,
                            sort: queryParameters?.sort,
                            perPage: Self.pageSize,
                            page: current
                        )
                    )
                )
            )
            let result = try response
                .validateToken(using: jsonDecoder)
                .validate()
                .pagination([MergeRequestNote].self, using: jsonDecoder)
            notes += result.data
            page = result.xNextPage
        }
        return Pagination(
            data: notes,
            xTotal: notes.count,
            xTotalPages: 1,
            xPrevPage: nil,
            xPerPage: notes.count,
            xPage: 1,
            xNextPage: nil
        )
    }

    func get(
        mergeRequestIID: Int,
        objectID: Int
    ) async throws -> GitProviderModel.MergeRequestNote {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/merge_requests/:merge_request_iid/notes/:note_id"
                    .replacingOccurrences(of: ":id", with: "\(projectID)")
                    .replacingOccurrences(of: ":merge_request_iid", with: "\(mergeRequestIID)")
                    .replacingOccurrences(of: ":note_id", with: "\(objectID)"),
                method: .get
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .decode(MergeRequestNote.self, using: jsonDecoder)
    }
}

private struct NotesPageParameters: Encodable, Sendable {
    let orderBy: String?
    let sort: String?
    let perPage: Int
    let page: Int

    enum CodingKeys: String, CodingKey {
        case orderBy = "order_by"
        case sort
        case perPage = "per_page"
        case page
    }
}
