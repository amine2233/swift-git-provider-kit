import Foundation
import NetworkingMiddle
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

extension NetworkServiceMock {
    /// Answers with a JSON fixture of the test bundle, or with no body when `fixture` is `nil`.
    func stub(
        _ method: String,
        _ path: String,
        query: [String: String] = [:],
        fixture: String? = nil,
        status: Int = 200,
        headers: [String: String] = [:]
    ) {
        let data = fixture.flatMap { name in
            Bundle.module.url(forResource: name, withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        } ?? Data()
        precondition(fixture == nil || !data.isEmpty, "Missing fixture \(fixture ?? "")")
        on(method, path, query: query) { _ in .init(status: status, data: data, headers: headers) }
    }

    var networkProvider: any NetworkProvider {
        NetworkProviderFactory.create(networkService: self)
    }
}

extension URLRequest {
    /// The decoded query items.
    var query: [String: String] {
        let items = url.flatMap { URLComponents(url: $0, resolvingAgainstBaseURL: false)?.queryItems }
        return Dictionary((items ?? []).map { ($0.name, $0.value ?? "") }) { first, _ in first }
    }
}
