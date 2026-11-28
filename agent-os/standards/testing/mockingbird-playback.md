---
description: Recording and replaying HTTP responses with MockingBird at the URLProtocol level
---

# MockingBird HTTP Playback

Network tests replay recorded JSON at the URLProtocol level — no live calls.
XCTest only (needs `setUp`).

```swift
let session = URLSession.shared

override func setUp() async throws {
    try MockingBird.setMockBundle(withPath: Bundle.module.resourcePath)
    MockingBird.register(inSession: session)
    XCTAssertTrue(URLProtocol.registerClass(MockingBird.self))
}
```

## Add a new recorded test

1. Drop the response body in `Tests/<Module>/Resources/<name>.json`
2. Register it in that module's `Resources/bundle.json`:

```json
{
  "request":  { "url": "://gitlab.com/api/v4/projects/1/labels", "method": "GET" },
  "response": { "code": 200, "file": "labels.json", "mime_type": "application/json" }
}
```

3. Write the test against the real factory + `NetworkProviderFactory.create(networkService: session)`

- `url` is scheme-stripped: starts with `://`, then host + path
- Match is url + method; vary `code` to stage error responses
- One `bundle.json` per test module
