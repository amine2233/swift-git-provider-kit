import Foundation
import GitHubRestAPIIssues
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle
import NetworkingMiddleOpenApiRuntime

/// A factory that creates instances of `LabelsRepository`.
extension LabelsRepositoryFactory {
    /// Creates and returns an instance of `LabelsRepository`.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - owner: The account owner of the repository. The name is not case sensitive.
    ///   - repo: The name of the repository without the `.git` extension. The name is not case sensitive.
    ///   - jsonDecoder: The JSON decoder to parse the API response. Defaults to `JSONDecoder()`.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `ReleasesRepository`.
    public static func makeGithub(
        baseURL: String,
        owner: String,
        repo: String,
        networkProvider: any NetworkProvider
    ) -> LabelsRepository {
        let client = Client(
            serverURL: URL(string: baseURL)!,
            transport: NetworkProviderFactory.clientTransport(networkProvider: networkProvider)
        )
        return LabelsRepositoryGithub(
            owner: owner,
            repo: repo,
            client: client
        )
    }
}

private struct LabelsRepositoryGithub: LabelsRepository {
    private let owner: String
    private let repo: String
    private let client: Client

    private var path: Operations.IssuesCreateLabel.Input.Path {
        Operations.IssuesCreateLabel.Input.Path(
            owner: owner,
            repo: repo
        )
    }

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
        requestBody: LabelRequest?
    ) async throws -> Label {
        guard let requestBody else {
            throw GitProviderNetworkError(
                code: .requestBodyNotFound,
                message: "Not found request body when creating a label"
            )
        }

        let response = try await client.issuesCreateLabel(
            Operations.IssuesCreateLabel.Input(
                path: path,
                body: Operations.IssuesCreateLabel.Input.Body.json(
                    .init(
                        name: requestBody.name,
                        color: requestBody.color,
                        description: requestBody.description
                    )
                )
            )
        )

        switch response {
        case let .created(result):
            return try Label(
                id: Int(result.body.json.id),
                name: result.body.json.name,
                color: result.body.json.color,
                textColor: result.body.json.color,
                description: result.body.json.description,
                descriptionHTML: nil,
                openIssuesCount: nil,
                closedIssuesCount: nil,
                openMergeRequestsCount: nil,
                subscribed: false,
                priority: nil,
                isProjectLabel: false
            )
        case .notFound:
            throw GitProviderNetworkError(
                code: .notFound,
                message: "Not found"
            )
        case let .undocumented(statusCode: statusCode, _):
            throw GitProviderNetworkError(
                code: .undocumented,
                message: "undocumented response: \(statusCode)"
            )
        case let .unprocessableContent(failed):
            throw try GitProviderNetworkError(
                code: .validationError,
                message: failed.body.json.message
            )
        }
    }

    func update(
        labelId: String,
        requestBody: UpdateLabelRequest?
    ) async throws -> Label {
        guard let requestBody else {
            throw GitProviderNetworkError(
                code: .requestBodyNotFound,
                message: "Not found request body when creating a label"
            )
        }

        let response = try await client.issuesUpdateLabel(
            path: Operations.IssuesUpdateLabel.Input.Path(
                owner: owner,
                repo: repo,
                name: labelId
            ),
            body: Operations.IssuesUpdateLabel.Input.Body.json(
                .init(
                    newName: requestBody.name,
                    color: requestBody.color,
                    description: requestBody.description
                )
            )
        )

        switch response {
        case let .ok(result):
            return try Label(
                id: Int(result.body.json.id),
                name: result.body.json.name,
                color: result.body.json.color,
                textColor: result.body.json.color,
                description: result.body.json.description,
                descriptionHTML: nil,
                openIssuesCount: nil,
                closedIssuesCount: nil,
                openMergeRequestsCount: nil,
                subscribed: false,
                priority: nil,
                isProjectLabel: false
            )
        case let .undocumented(statusCode: statusCode, _):
            throw GitProviderNetworkError(
                code: .undocumented,
                message: "undocumented response: \(statusCode)"
            )
        }
    }

    func delete(
        labelId: String
    ) async throws {
        let response = try await client.issuesDeleteLabel(
            path: Operations.IssuesDeleteLabel.Input.Path(
                owner: owner,
                repo: repo,
                name: labelId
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

    func labels(
        queryParameters: QueryParametersLabel?
    ) async throws -> Pagination<Label> {
        let response = try await client.issuesListLabelsForRepo(
            path: Operations.IssuesListLabelsForRepo.Input.Path(
                owner: owner,
                repo: repo
            )
        )

        switch response {
        case let .ok(result):
            let json = try result.body.json
            return Pagination(
                data: json.map {
                    Label(
                        id: Int($0.id),
                        name: $0.name,
                        color: $0.color,
                        textColor: $0.color,
                        description: $0.description,
                        descriptionHTML: nil,
                        openIssuesCount: nil,
                        closedIssuesCount: nil,
                        openMergeRequestsCount: nil,
                        subscribed: false,
                        priority: nil,
                        isProjectLabel: false
                    )
                },
                xTotal: json.count,
                xTotalPages: 1,
                xPrevPage: nil,
                xPerPage: nil,
                xPage: 1,
                xNextPage: nil
            )
        case let .undocumented(statusCode: statusCode, _):
            throw GitProviderNetworkError(
                code: .undocumented,
                message: "undocumented response: \(statusCode)"
            )
        case .notFound:
            throw GitProviderNetworkError(
                code: .notFound,
                message: "Not found"
            )
        }
    }

    func label(
        labelId: String,
        queryParameters: QueryParametersLabel?
    ) async throws -> Label {
        let response = try await client.issuesGetLabel(
            path: Operations.IssuesGetLabel.Input.Path(
                owner: owner,
                repo: repo,
                name: labelId
            )
        )

        switch response {
        case let .ok(result):
            return try Label(
                id: Int(result.body.json.id),
                name: result.body.json.name,
                color: result.body.json.color,
                textColor: result.body.json.color,
                description: result.body.json.description,
                descriptionHTML: nil,
                openIssuesCount: nil,
                closedIssuesCount: nil,
                openMergeRequestsCount: nil,
                subscribed: false,
                priority: nil,
                isProjectLabel: false
            )
        case .notFound:
            throw GitProviderNetworkError(
                code: .notFound,
                message: "Not found"
            )
        case let .undocumented(statusCode: statusCode, _):
            throw GitProviderNetworkError(
                code: .undocumented,
                message: "undocumented response: \(statusCode)"
            )
        }
    }
}
