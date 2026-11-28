---
description: How to disable a test without deleting it
---

# Disabling a Test

Rename `test_` to `xtest_` to stop XCTest from running it — don't delete or
comment out the body. Pair with a `// TODO:` saying why.

```swift
// TODO: can't test error handling actually
func xtest_request_whenUnauthorized_throw_error() async throws {
    ...
}
```

- Keeps the test discoverable and re-enableable (drop the `x`)
- The `// TODO:` states the blocker, not just "disabled"
- Swift Testing equivalent: `@Test(.disabled("reason"))`
