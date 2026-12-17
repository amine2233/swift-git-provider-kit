import Foundation
import GitHubRestAPIIssues
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle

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
        LabelsRepositoryGithub(
            owner: owner,
            repo: repo,
            api: GithubAPI(baseURL: baseURL, networkProvider: networkProvider)
        )
    }
}

private struct LabelsRepositoryGithub: LabelsRepository {
    let owner: String
    let repo: String
    let api: GithubAPI

    func create(
        requestBody: LabelRequest?
    ) async throws -> Label {
        guard let requestBody else {
            throw GitProviderNetworkError(
                code: .requestBodyNotFound,
                message: "Not found request body when creating a label"
            )
        }

        return try await api.call { url, transport in
            try await Client(serverURL: url, transport: transport)
                .issuesCreateLabel(
                    path: .init(owner: owner, repo: repo),
                    body: .json(.init(
                        name: requestBody.name,
                        color: requestBody.color,
                        description: requestBody.description
                    ))
                )
                .created.body.json
        }.output.model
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

        return try await api.call { url, transport in
            try await Client(serverURL: url, transport: transport)
                .issuesUpdateLabel(
                    path: .init(owner: owner, repo: repo, name: labelId),
                    body: .json(.init(
                        newName: requestBody.name,
                        color: requestBody.color,
                        description: requestBody.description
                    ))
                )
                .ok.body.json
        }.output.model
    }

    func delete(
        labelId: String
    ) async throws {
        _ = try await api.call { url, transport in
            try await Client(serverURL: url, transport: transport)
                .issuesDeleteLabel(path: .init(owner: owner, repo: repo, name: labelId))
                .noContent
        }
    }

    /// Only `page` and `perPage` apply: GitHub cannot search the labels of a repository.
    func labels(
        queryParameters: QueryParametersLabel?
    ) async throws -> Pagination<Label> {
        let (labels, link) = try await api.call { url, transport in
            try await Client(serverURL: url, transport: transport)
                .issuesListLabelsForRepo(
                    path: .init(owner: owner, repo: repo),
                    query: .init(perPage: queryParameters?.perPage, page: queryParameters?.page)
                )
                .ok.body.json
        }

        return link.pagination(
            labels.map(\.model),
            page: queryParameters?.page,
            perPage: queryParameters?.perPage
        )
    }

    func label(
        labelId: String,
        queryParameters: QueryParametersLabel?
    ) async throws -> Label {
        try await api.call { url, transport in
            try await Client(serverURL: url, transport: transport)
                .issuesGetLabel(path: .init(owner: owner, repo: repo, name: labelId))
                .ok.body.json
        }.output.model
    }
}

extension Components.Schemas.Label {
    fileprivate var model: Label {
        Label(
            id: Int(id),
            name: name,
            color: color,
            textColor: color,
            description: description,
            descriptionHTML: nil,
            openIssuesCount: nil,
            closedIssuesCount: nil,
            openMergeRequestsCount: nil,
            subscribed: false,
            priority: nil,
            isProjectLabel: false
        )
    }
}
