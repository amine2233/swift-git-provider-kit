// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "swift-git-provider-kit",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other
        // packages.
        .library(
            name: "GitProviderNetworkGitlab",
            targets: ["GitProviderNetworkGitlab"]
        ),
        .library(
            name: "GitProviderNetworkGithub",
            targets: ["GitProviderNetworkGithub"]
        ),
        .library(
            name: "GitProviderNetwork",
            targets: ["GitProviderNetwork"]
        ),
        .library(
            name: "GitProviderNetworkDetection",
            targets: ["GitProviderNetworkDetection"]
        ),
        .library(
            name: "GitProviderModel",
            targets: ["GitProviderModel"]
        )
    ],
    dependencies: [
        .package(
            url: "https://github.com/amine2233/swift-networking-middle",
            exact: "1.0.0"
        ),
        .package(
            url: "https://github.com/amine2233/swift-networking-middle-openapi-runtime",
            from: "1.0.0"
        ),
        .package(
            url: "https://github.com/wei18/github-rest-api-swift-openapi.git",
            from: "3.0.12"
        ),
        .package(
            url: "https://github.com/apple/swift-openapi-runtime",
            from: "1.0.0"
        )
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "GitProviderModel"
        ),
        .testTarget(
            name: "GitProviderModelTests",
            dependencies: [
                .target(name: "GitProviderModel")
            ]
        ),
        .target(
            name: "GitProviderNetwork",
            dependencies: [
                .target(name: "GitProviderModel")
            ]
        ),
        .testTarget(
            name: "GitProviderNetworkTests",
            dependencies: [
                .target(name: "GitProviderNetwork")
            ]
        ),
        .target(
            name: "GitProviderNetworkDetection",
            dependencies: [
                .target(name: "GitProviderNetwork")
            ]
        ),
        .testTarget(
            name: "GitProviderNetworkDetectionTests",
            dependencies: [
                .target(name: "GitProviderNetworkDetection")
            ]
        ),
        .target(
            name: "GitProviderNetworkGitlab",
            dependencies: [
                .target(name: "GitProviderModel"),
                .target(name: "GitProviderNetwork"),
                .product(name: "NetworkingMiddle", package: "swift-networking-middle")
            ]
        ),
        .testTarget(
            name: "GitProviderNetworkGitlabTests",
            dependencies: [
                .target(name: "GitProviderNetworkGitlab"),
                .product(name: "NetworkingMiddleMocking", package: "swift-networking-middle")
            ],
            resources: [
                .copy("Resources/bundle.json"),
                .copy("Resources/pipelines/pipelines.json"),
                .copy("Resources/pipelines/pipeline.json"),
                .copy("Resources/pipelines/test_report.json"),
                .copy("Resources/pipelines/report_summary.json"),
                .copy("Resources/pipelines/latest.json"),
                .copy("Resources/pipelines/create.json"),
                .copy("Resources/pipelines/update.json"),
                .copy("Resources/pipelines/cancel.json"),
                .copy("Resources/pipelines/retry.json"),
                .copy("Resources/lints/lint.json"),
                .copy("Resources/lints/invalid_configuration.json"),
                .copy("Resources/lints/valid_configuration.json"),
                .copy("Resources/groups/groups.json"),
                .copy("Resources/groups/groups_projects.json"),
                .copy("Resources/projects/projects.json"),
                .copy("Resources/projects/projects_any_user.json"),
                .copy("Resources/releases/release_create.json"),
                .copy("Resources/releases/release_delete.json"),
                .copy("Resources/releases/release_list.json"),
                .copy("Resources/releases/release_get.json"),
                .copy("Resources/releases/release_update.json"),
                .copy("Resources/releases_link/releases_link_create.json"),
                .copy("Resources/tags/tags_delete.json"),
                .copy("Resources/tags/tags_list.json"),
                .copy("Resources/tags/tags_get.json"),
                .copy("Resources/tags/tags_create.json"),
                .copy("Resources/labels/label_unauthorized.json"),
                .copy("Resources/labels/labels_create.json"),
                .copy("Resources/labels/labels_delete.json"),
                .copy("Resources/labels/labels_list.json"),
                .copy("Resources/labels/labels_get.json"),
                .copy("Resources/labels/labels_invalid_token.json"),
                .copy("Resources/labels/labels_update.json"),
                .copy("Resources/notes_merge_requests/notes_merge_requests_create.json"),
                .copy("Resources/notes_merge_requests/notes_merge_requests_update.json"),
                .copy("Resources/notes_merge_requests/notes_merge_requests_remove.json"),
                .copy("Resources/notes_merge_requests/notes_merge_requests_list.json"),
                .copy("Resources/notes_merge_requests/notes_merge_requests_get.json"),
                .copy("Resources/merge_requests/merge_requests_versions.json"),
                .copy("Resources/merge_requests/merge_requests_version.json"),
                .copy("Resources/diff_comments/diff_comments_create.json"),
                .copy("Resources/diff_comments/diff_comments_list_page1.json"),
                .copy("Resources/diff_comments/diff_comments_list_page2.json"),
                .copy("Resources/diff_comments/diff_comment_update.json"),
                .copy("Resources/issues/issue.json"),
                .copy("Resources/issues/issue_closed.json"),
                .copy("Resources/issues/issue_list.json"),
                .copy("Resources/comments/issue_comment.json"),
                .copy("Resources/comments/issue_comment_list.json"),
                .copy("Resources/milestones/milestone.json"),
                .copy("Resources/milestones/milestone_closed.json"),
                .copy("Resources/milestones/milestone_list.json"),
                .copy("Resources/members/member_list.json"),
                .copy("Resources/users/current_user.json"),
                .copy("Resources/git_projects/git_project.json"),
                .copy("Resources/git_projects/git_project_list.json"),
                .copy("Resources/errors/error_forbidden.json"),
                .copy("Resources/errors/error_not_found.json"),
                .copy("Resources/errors/error_validation.json")
            ]
        ),
        .target(
            name: "GitProviderNetworkGithub",
            dependencies: [
                .target(name: "GitProviderModel"),
                .target(name: "GitProviderNetwork"),
                .product(name: "NetworkingMiddle", package: "swift-networking-middle"),
                .product(
                    name: "NetworkingMiddleOpenApiRuntime",
                    package: "swift-networking-middle-openapi-runtime"
                ),
                .product(
                    name: "GitHubRestAPIIssues",
                    package: "github-rest-api-swift-openapi"
                ),
                .product(
                    name: "GitHubRestAPIRepos",
                    package: "github-rest-api-swift-openapi"
                ),
                .product(
                    name: "GitHubRestAPISearch",
                    package: "github-rest-api-swift-openapi"
                ),
                .product(
                    name: "GitHubRestAPIUsers",
                    package: "github-rest-api-swift-openapi"
                ),
                .product(name: "OpenAPIRuntime", package: "swift-openapi-runtime")
            ]
        ),
        .testTarget(
            name: "GitProviderNetworkGithubTests",
            dependencies: [
                .target(name: "GitProviderNetworkGithub"),
                .product(name: "NetworkingMiddleMocking", package: "swift-networking-middle")
            ],
            resources: [
                .copy("Resources/bundle.json"),
                .copy("Resources/labels/label_unauthorized.json"),
                .copy("Resources/labels/labels_create.json"),
                .copy("Resources/labels/labels_delete.json"),
                .copy("Resources/labels/labels_list.json"),
                .copy("Resources/labels/labels_get.json"),
                .copy("Resources/labels/labels_invalid_token.json"),
                .copy("Resources/labels/labels_update.json"),
                .copy("Resources/releases/release_create.json"),
                .copy("Resources/releases/release_delete.json"),
                .copy("Resources/releases/release_list.json"),
                .copy("Resources/releases/release_get.json"),
                .copy("Resources/releases/release_update.json"),
                .copy("Resources/notes/note_create.json"),
                .copy("Resources/notes/note_list.json"),
                .copy("Resources/notes/note_get.json"),
                .copy("Resources/notes/note_update.json"),
                .copy("Resources/notes/note_remove.json"),
                .copy("Resources/diff_comments/pull_request.json"),
                .copy("Resources/diff_comments/diff_comment_create.json"),
                .copy("Resources/diff_comments/diff_comments_list.json"),
                .copy("Resources/diff_comments/diff_comment_update.json"),
                .copy("Resources/diff_comments/diff_comment_remove.json"),
                .copy("Resources/issues/issue.json"),
                .copy("Resources/issues/issue_closed.json"),
                .copy("Resources/issues/issue_list.json"),
                .copy("Resources/issues/issue_pull_request.json"),
                .copy("Resources/issues/issue_search.json"),
                .copy("Resources/comments/issue_comment.json"),
                .copy("Resources/comments/issue_comment_list.json"),
                .copy("Resources/milestones/milestone.json"),
                .copy("Resources/milestones/milestone_list.json"),
                .copy("Resources/members/member_list.json"),
                .copy("Resources/users/current_user.json"),
                .copy("Resources/repositories/repository.json"),
                .copy("Resources/repositories/repository_list.json"),
                .copy("Resources/repositories/repository_list_for_user.json"),
                .copy("Resources/errors/error_not_found.json"),
                .copy("Resources/errors/error_validation.json")
            ]
        )
    ]
)
