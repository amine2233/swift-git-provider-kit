# Plan: Expand EnvironmentVariables with Full CI/CD Variable Mapping

## Context

The `EnvironmentVariables` protocol initially only exposed `baseRef`. After analyzing actual CI environment dumps from GitLab CI and GitHub Actions, we expand it with all common CI/CD variables and add provider-specific extensions for variables without cross-provider equivalents.

## Common Properties (Protocol)

| Property | GitLab | GitHub |
|---|---|---|
| `baseRef` | `CI_DEFAULT_BRANCH` | `GITHUB_BASE_REF` |
| `headRef` | `CI_MERGE_REQUEST_SOURCE_BRANCH_NAME` | `GITHUB_HEAD_REF` |
| `commitSha` | `CI_COMMIT_SHA` | `GITHUB_SHA` |
| `commitRefName` | `CI_COMMIT_REF_NAME` | `GITHUB_REF_NAME` |
| `repository` | `CI_PROJECT_PATH` | `GITHUB_REPOSITORY` |
| `apiUrl` | `CI_API_V4_URL` | `GITHUB_API_URL` |
| `serverUrl` | `CI_SERVER_URL` | `GITHUB_SERVER_URL` |
| `pipelineId` | `CI_PIPELINE_ID` | `GITHUB_RUN_ID` |
| `jobName` | `CI_JOB_NAME` | `GITHUB_JOB` |
| `eventName` | `CI_PIPELINE_SOURCE` | `GITHUB_EVENT_NAME` |
| `isCI` | `CI` | `CI` |
| `actor` | `GITLAB_USER_LOGIN` | `GITHUB_ACTOR` |
| `refProtected` | `CI_COMMIT_REF_PROTECTED` | `GITHUB_REF_PROTECTED` |
| `workspace` | `CI_PROJECT_DIR` | `GITHUB_WORKSPACE` |

## Provider-Specific (Extensions)

**GitLab:** `mergeRequestIID`, `mergeRequestTitle`, `projectId`, `projectName`, `projectNamespace`, `commitShortSha`, `commitMessage`, `pipelineUrl`, `jobId`, `jobUrl`

**GitHub:** `repositoryOwner`, `runNumber`, `runAttempt`, `workflow`

## Key Changes

- Implementation structs changed from `private` to `public`
- `EnvironmentVariablesDefault` renamed to `EnvironmentVariablesGitlab`
- Extensions use `self["KEY"]` (protocol subscript) for access
