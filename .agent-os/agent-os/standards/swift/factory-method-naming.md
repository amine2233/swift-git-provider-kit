---
description: Naming and signature conventions for repository factory methods
---

# Factory Method Naming

Always use `make{Provider}()` — even if only one provider exists today.

## Method Names

```swift
// Correct
LabelsRepositoryFactory.makeGitlab(...)
LabelsRepositoryFactory.makeGithub(...)
PipelinesRepositoryFactory.makeGitlab(...)  // even if no GitHub yet

// Wrong
PipelinesRepositoryFactory.make(...)  // ambiguous, requires rename later
```

## Parameter Order

All factory methods follow this order:

```swift
public static func makeGitlab(
    baseURL: String,
    projectID: Int,              // provider-specific params after baseURL
    jsonDecoder: JSONDecoder = JSONDecoder(),  // always has default
    networkProvider: any NetworkProvider
) -> LabelsRepository
```

1. `baseURL` — always first
2. Provider-specific params (`projectID`, `owner`/`repo`) — second
3. `jsonDecoder` (with default) — before networkProvider
4. `jsonEncoder` (with default, only if needed) — after decoder
5. `networkProvider` — always last

## Common Mistakes

- Inconsistent parameter order across factories
- Missing default value for `jsonDecoder`
