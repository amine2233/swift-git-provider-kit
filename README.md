# swift-git-provider-kit

A Swift package that talks to the GitLab (API v4) and GitHub APIs through one set of provider-agnostic protocols.

| Product | Role |
| --- | --- |
| `GitProviderModel` | Shared domain models (labels, projects, releases, pagination, requests) |
| `GitProviderNetwork` | Provider-agnostic repository protocols and query parameters |
| `GitProviderNetworkGitlab` | GitLab implementations |
| `GitProviderNetworkGithub` | GitHub implementations |
| `GitProviderNetworkDetection` | Detects the provider from CI environment or the git remote |

## Installation

```swift
dependencies: [
    .package(
        url: "https://github.com/amine2233/swift-git-provider-kit.git",
        from: "1.2.0"
    )
],
targets: [
    .target(name: "App", dependencies: [
        .product(name: "GitProviderNetworkGitlab", package: "swift-git-provider-kit"),
        .product(name: "GitProviderModel", package: "swift-git-provider-kit"),
    ])
]
```

## Issues and projects

The same protocols serve both providers: `GitProjectsRepository`, `IssuesRepository`,
`IssueCommentsRepository`, `LabelsRepository`, `MilestonesRepository`, `ProjectMembersRepository` and
`CurrentUserRepository`. Only the factory call differs.

```swift
let network = NetworkProviderFactory.create(
    networkService: URLSession.shared,
    modifiers: [GitLabRequestModifierFactory.authentication(accessToken: token)]
)
let api = "https://gitlab.com/api/v4"

let me = try await CurrentUserRepositoryFactory
    .makeGitlab(baseURL: api, networkProvider: network)
    .currentUser()
let project = try await GitProjectsRepositoryFactory
    .makeGitlab(baseURL: api, networkProvider: network)
    .project(fullPath: "group/project")
let issues = IssuesRepositoryFactory
    .makeGitlab(baseURL: api, projectID: project.id, networkProvider: network)
let mine = try await issues.issues(queryParameters: .init(assignee: .user(me.username)))
```

On GitHub, use `makeGithub(baseURL: "https://api.github.com", owner: project.namespace, repo: project.path, …)`.

Lists return a `Pagination`: request the next page while `xNextPage` is not `nil`. HTTP errors are thrown
as `GitProviderNetworkError`, to match on its `code` (`.unauthorized`, `.notFound`, `.rateLimited`, …).

Provider differences:

- GitHub cannot delete issues: `delete(number:)` throws `.unsupported`.
- GitHub lists pull requests with issues; they are removed, so a page can hold fewer than `perPage` items.
- GitHub refuses deep page numbers on very large repositories (about 10 000 items).
- A GitHub issue search uses the search API: 30 requests a minute, 1000 results at most.
- A GitHub search of repositories or assignees reads every page, then filters on this side.
- Assigning several users needs GitLab Premium.

## CI Detection

Use `.githubActions` to detect if running on GitHub Actions and `.gitlabCI` to detect if running on GitLab CI:

```swift
let githubEnv = EnvironmentVariablesGithub()
let gitlabEnv = EnvironmentVariablesGitlab()

if let _ = gitlabEnv.githubActions {
    // Running on GitHub Actions
}

if let _ = githubEnv.gitlabCI {
    // Running on GitLab CI
}
```

## Development

```bash
mise run test        # tests
mise run lint        # code + documentation lint
mise run format      # format
```

Documentation: https://amine2233.github.io/swift-git-provider-kit/documentation/gitprovidernetworkgitlab/
