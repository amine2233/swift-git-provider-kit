import GitProviderModel
import NetworkingMiddle
import NetworkingMiddleMocking
import XCTest
@testable import GitProviderNetworkGitlab
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

final class RequestModifierAuthenticationTests: XCTestCase {
    let session = URLSession.shared

    func test_request_modifier_for_authentication() throws {
        // given
        let accessToken = "any-access-token"
        let path = "https://gitlab.com"
        var request = RequestFactory.create(path: path, method: .get)

        // when
        let modifier = GitLabRequestModifierFactory.authentication(accessToken: accessToken)
        try modifier.modify(baseURL: path, request: &request)

        // then
        let expected = [
            "Authorization": "Bearer \(accessToken)"
        ]
        XCTAssertEqual(request.headers, expected)
    }
}
