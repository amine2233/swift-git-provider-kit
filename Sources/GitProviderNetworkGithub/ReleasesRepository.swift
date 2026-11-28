import Foundation
import GitHubRestAPIRepos
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle

extension ReleasesRepositoryFactory {
    /// Creates and returns an instance of `ProjectsRepository`.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - owner: The account owner of the repository. The name is not case sensitive.
    ///   - repo: The name of the repository without the `.git` extension. The name is not case sensitive.
    ///   - jsonDecoder: The JSON decoder to parse the API response. Defaults to `JSONDecoder()`.
    ///   - jsonEncoder: The JSON encoder to encode the API body. Defaults to `JSONDecoder()`.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `ReleasesRepository`.
    public static func makeGithub(
        baseURL: String,
        owner: String,
        repo: String,
        jsonDecoder: JSONDecoder = JSONDecoder(),
        jsonEncoder: JSONEncoder = JSONEncoder(),
        networkProvider: any NetworkProvider
    ) -> ReleasesRepository {
        let client = Client(
            serverURL: URL(string: baseURL)!,
            transport: NetworkProviderFactory.clientTransport(networkProvider: networkProvider)
        )
        let semanticVersionUseCase = GitProviderNetworkFactory
            .UseCases.semanticVersionUseCase()
        return ReleasesRepositoryGithub(
            owner: owner,
            repo: repo,
            client: client,
            semanticVersionUseCase: semanticVersionUseCase
        )
    }
}

private struct ReleasesRepositoryGithub: ReleasesRepository {
    private let owner: String
    private let repo: String
    private let client: Client
    private let semanticVersionUseCase: SemanticVersionUseCase

    private var path: Operations.ReposCreateRelease.Input.Path {
        Operations.ReposCreateRelease.Input.Path(
            owner: owner,
            repo: repo
        )
    }

    init(
        owner: String,
        repo: String,
        client: Client,
        semanticVersionUseCase: SemanticVersionUseCase
    ) {
        self.owner = owner
        self.repo = repo
        self.client = client
        self.semanticVersionUseCase = semanticVersionUseCase
    }

    func create(
        requestBody: ReleaseRequest?
    ) async throws -> Release {
        guard let requestBody else {
            throw GitProviderNetworkError(
                code: .requestBodyNotFound,
                message: "Not found request body when creating a release"
            )
        }

        let response = try await client.reposCreateRelease(
            path: path,
            body: Operations.ReposCreateRelease.Input.Body.json(
                .init(
                    tagName: requestBody.tagName,
                    targetCommitish: requestBody.ref,
                    name: requestBody.name,
                    body: requestBody.description,
                    draft: false,
                    prerelease: false,
                    discussionCategoryName: nil,
                    generateReleaseNotes: false,
                    makeLatest: Operations.ReposCreateRelease.Input.Body.JsonPayload.MakeLatestPayload._true
                )
            )
        )

        switch response {
        case let .created(result):
            return try result.body.json.toRelease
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
        tagName: String,
        requestBody: ReleaseRequest?
    ) async throws -> Release {
        guard let requestBody else {
            throw GitProviderNetworkError(
                code: .requestBodyNotFound,
                message: "Not found request body when update a release"
            )
        }

        let response = try await client.reposUpdateRelease(
            path: path(usingID: tagName),
            body: Operations.ReposUpdateRelease.Input.Body.json(
                .init(
                    tagName: requestBody.tagName,
                    targetCommitish: requestBody.ref,
                    name: requestBody.name,
                    body: requestBody.description,
                    draft: false,
                    prerelease: false,
                    makeLatest: Operations.ReposUpdateRelease.Input.Body.JsonPayload.MakeLatestPayload._true,
                    discussionCategoryName: nil
                )
            )
        )

        return try transform(response: response)
    }

    func delete(
        tagName: String
    ) async throws -> Release? {
        guard let releaseID = Int(tagName) else {
            throw GitProviderNetworkError(
                code: .notIntegerValue,
                message: "not integer value for release id"
            )
        }

        let response = try await client.reposDeleteRelease(
            path: Operations.ReposDeleteRelease.Input.Path(
                owner: owner,
                repo: repo,
                releaseId: Components.Parameters.ReleaseId(releaseID)
            )
        )

        switch response {
        case .noContent:
            return nil
        case let .undocumented(statusCode: statusCode, _):
            throw GitProviderNetworkError(
                code: .undocumented,
                message: "undocumented response: \(statusCode)"
            )
        case let .notFound(noFound):
            let message = try noFound.body.json.message ?? "Not found release"
            throw GitProviderNetworkError(
                code: .notFound,
                message: message
            )
        }
    }

    func releases(
        queryParameters: QueryParametersRelease?
    ) async throws -> Pagination<Release> {
        let response = try await client.reposListReleases(
            path: Operations.ReposListReleases.Input.Path(owner: owner, repo: repo),
            query: Operations.ReposListReleases.Input.Query(
                perPage: queryParameters?.perPage,
                page: queryParameters?.page
            )
        )

        switch response {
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
        case let .ok(releases):
            return try Pagination(
                data: releases.body.json.map(\.toRelease),
                xTotal: nil,
                xTotalPages: nil,
                xPrevPage: nil,
                xPerPage: nil,
                xPage: nil,
                xNextPage: nil
            )
        }
    }

    func release(
        tagName: String,
        queryParameters: QueryParametersRelease?
    ) async throws -> Release {
        if let tagName = try? semanticVersionUseCase.parseVersion(from: tagName) {
            let response = try await client.reposGetReleaseByTag(
                path: Operations.ReposGetReleaseByTag.Input.Path(
                    owner: owner,
                    repo: repo,
                    tag: tagName.description
                )
            )
            return try transform(response: response)
        } else {
            let response = try await client.reposGetRelease(
                path: Operations.ReposGetRelease.Input.Path(
                    owner: owner,
                    repo: repo,
                    releaseId: Components.Parameters.ReleaseId(tagName, format: .number)
                )
            )

            return try transform(response: response)
        }
    }

    // MARK: Privates

    private func path(usingID id: String) throws -> Operations.ReposUpdateRelease.Input.Path {
        try Operations.ReposUpdateRelease.Input.Path(
            owner: owner,
            repo: repo,
            releaseId: Components.Parameters.ReleaseId(id, format: .number)
        )
    }

    private func transform(response: Operations.ReposUpdateRelease.Output) throws -> Release {
        switch response {
        case let .ok(result):
            return try result.body.json.toRelease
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

    private func transform(response: Operations.ReposGetRelease.Output) throws -> Release {
        switch response {
        case let .ok(result):
            return try result.body.json.toRelease
        case let .undocumented(statusCode: statusCode, _):
            throw GitProviderNetworkError(
                code: .undocumented,
                message: "undocumented response: \(statusCode)"
            )
        case let .unauthorized(value):
            throw GitProviderNetworkError(
                code: .unauthorized,
                message: "Unauthorized: \(value)"
            )
        }
    }

    private func transform(response: Operations.ReposGetReleaseByTag.Output) throws -> Release {
        switch response {
        case let .ok(result):
            return try result.body.json.toRelease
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
}
