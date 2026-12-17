import GitProviderNetwork
import Testing

@Suite("HTTP errors")
struct GitProviderNetworkErrorTests {
    @Test("maps a status to a code", arguments: [
        (400, GitProviderNetworkErrorCode.validationError),
        (401, .unauthorized),
        (403, .forbidden),
        (404, .notFound),
        (410, .notFound),
        (429, .rateLimited),
        (503, .undocumented)
    ])
    func status(status: Int, code: GitProviderNetworkErrorCode) {
        #expect(GitProviderNetworkError.httpStatus(status, message: "x").code == code)
    }

    @Test("falls back to the status when the provider gives no message")
    func message() {
        #expect(GitProviderNetworkError.httpStatus(500, message: nil).message == "HTTP 500")
    }
}
