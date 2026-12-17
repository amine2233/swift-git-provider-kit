import Foundation
import GitProviderModel
import Testing

@Suite("Provider-agnostic models")
struct GitModelTests {
    private struct Body: Encodable {
        let due: GitFieldUpdate<String>?
    }

    @Test("a field update encodes a value, null or nothing", arguments: [
        (GitFieldUpdate<String>?.some(.set("2026-12-31")), #"{"due":"2026-12-31"}"#),
        (.some(.clear), #"{"due":null}"#),
        (nil, "{}")
    ])
    func fieldUpdate(update: GitFieldUpdate<String>?, json: String) throws {
        let data = try JSONEncoder().encode(Body(due: update))

        #expect(String(data: data, encoding: .utf8) == json)
    }

    @Test("mapping a page keeps its information")
    func paginationMap() {
        let page = Pagination(
            data: [1, 2],
            xTotal: 5,
            xTotalPages: 3,
            xPrevPage: 1,
            xPerPage: 2,
            xPage: 2,
            xNextPage: 3
        )

        let mapped = page.map(String.init)

        #expect(mapped.data == ["1", "2"])
        #expect(mapped.xTotal == 5)
        #expect(mapped.xTotalPages == 3)
        #expect(mapped.xPrevPage == 1)
        #expect(mapped.xPerPage == 2)
        #expect(mapped.xPage == 2)
        #expect(mapped.xNextPage == 3)
    }
}
