# ``GitProviderNetworkGitlab``

GitLab API v4 implementations of the `GitProviderNetwork` repositories.

## Overview

Each repository is created through a factory (for example `ProjectsRepositoryFactory`) and calls the
GitLab REST API through `NetworkingMiddle`. Requests carry a bearer token, and paginated responses read the
`x-total`, `x-page` and related headers into `Pagination`.

## Topics

### Essentials

- <doc:GettingStarted>
