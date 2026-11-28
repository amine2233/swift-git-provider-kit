import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle
import NetworkingMiddleMocking
import XCTest
@testable import GitProviderNetworkGitlab
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

final class ReleaseLinkRepositoryTests: XCTestCase {
    let session = URLSession.shared

    override func setUp() async throws {
        try MockingBird.setMockBundle(withPath: Bundle.module.resourcePath)
        MockingBird.register(inSession: session)
        let registered = URLProtocol.registerClass(MockingBird.self)
        XCTAssertTrue(registered)
    }

    func test_request_release_create() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = ReleaseLinkRepositoryFactory.makeGitlab(
            baseURL: "https://gitlab.com/api/v4",
            projectID: 1,
            networkProvider: networkProvider
        )
        let result = try await repository.create(
            requestBody: .create(
                name: "hellodarwin-amd64",
                tagName: "1.0.0",
                url: "https://gitlab.example.com/mynamespace/hello/-/jobs/688/artifacts/raw/bin/hello-darwin-amd64",
                directAssetPath: "https://gitlab.example.com/mynamespace/hello/-/releases/v1.7.0/downloads/bin/hellodarwin-amd64",
                linkType: .other
            )
        )

        // then
        XCTAssertEqual(result.name, "hellodarwin-amd64")
    }
}
