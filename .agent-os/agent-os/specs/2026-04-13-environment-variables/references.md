# References for EnvironmentVariables

## Similar Implementations

### LabelsRepository (Protocol + Factory Pattern)

- **Location:** `Sources/GitProviderNetwork/LabelsRepository.swift`
- **Relevance:** Canonical example of the protocol + factory enum pattern
- **Key patterns:** Protocol with `Sendable`, empty `LabelsRepositoryFactory` enum in same file

### LabelsRepository GitLab Implementation

- **Location:** `Sources/GitProviderNetworkGitlab/LabelsRepository.swift`
- **Relevance:** Shows factory extension + private `LabelsRepositoryDefault` struct
- **Key patterns:** `makeGitlab(...)` factory method, private struct implementing protocol

### LabelsRepository GitHub Implementation

- **Location:** `Sources/GitProviderNetworkGithub/LabelsRepository.swift`
- **Relevance:** Shows GitHub factory extension + private `LabelsRepositoryGithub` struct
- **Key patterns:** `makeGithub(...)` factory method, different naming suffix for non-GitLab providers

### LabelsRepository Tests

- **Location:** `Tests/GitProviderNetworkGitlabTests/LabelsRepositoryTests.swift`
- **Relevance:** Shows test structure (XCTest + MockingBird)
- **Key patterns:** New tests will use Swift Testing instead, but factory usage pattern applies
