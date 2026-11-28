# swift-git-provides-network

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
        url: "https://github.com/amine2233/swift-git-provides-network.git",
        from: "1.0.0"
    )
],
targets: [
    .target(name: "App", dependencies: [
        .product(name: "GitProviderNetworkGitlab", package: "swift-git-provides-network"),
        .product(name: "GitProviderModel", package: "swift-git-provides-network"),
    ])
]
```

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

Documentation: https://amine2233.github.io/swift-git-provides-network/documentation/gitprovidernetworkgitlab/
