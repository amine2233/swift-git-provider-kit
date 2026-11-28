---
description: given/when/then layout, test naming, and the sut() helper convention
---

# Test Structure

Every test uses `// given` / `// when` / `// then` section comments.

```swift
func test_request_labels() async throws {
    // given
    let repository = sut()

    // when
    let result = try await repository.labels(queryParameters: nil)

    // then
    XCTAssertEqual(result.data.count, 5)
}
```

- Name tests `test_<subject>_<case>` (snake_case after `test_`)
- Build the system-under-test in a private `sut(...)` helper with sensible defaults; the test overrides only what it cares about
- Keep the three sections even when one is empty (e.g. a `delete` test with an empty `// then`)
