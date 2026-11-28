---
description: When to use Swift Testing vs XCTest for new and existing tests
---

# Test Framework Choice

Swift Testing (`@Test` / `@Suite` / `#expect`) for all new tests.

```swift
import Testing

@Suite("CI Environment Detection")
struct CIEnvironmentDetectionTests {
    @Test("detects GitLab CI when GITLAB_CI is true")
    func detectGitlabCI() {
        #expect(sut.detectCIEnvironment() == .gitlabCI)
    }
}
```

- New tests: Swift Testing, always
- XCTest stays ONLY where MockingBird HTTP playback needs `XCTestCase.setUp` (the repository/network tests)
- Migrate existing XCTest to Swift Testing opportunistically
- Pure-logic deps are faked with private protocol-conforming mock structs (e.g. `ProcessInfoProviderMock`), not recordings
