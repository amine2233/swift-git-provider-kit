import XCTest
@testable import GitProviderNetwork

final class SemanticVersionUseCaseTests: XCTestCase {
    // MARK: - parseVersion Tests

    func test_given_simple_version_when_parseVersion_then_returns_correct_semantic_version() throws {
        // GIVEN
        let useCase = SemanticVersionUseCaseDefault()
        let tag = "1.2.3"

        // WHEN
        let result = try useCase.parseVersion(from: tag)

        // THEN
        XCTAssertEqual(result.major, 1)
        XCTAssertEqual(result.minor, 2)
        XCTAssertEqual(result.patch, 3)
    }

    func test_given_version_with_lowercase_v_prefix_when_parseVersion_then_strips_prefix_and_parses() throws {
        // GIVEN
        let useCase = SemanticVersionUseCaseDefault()
        let tag = "v1.2.3"

        // WHEN
        let result = try useCase.parseVersion(from: tag)

        // THEN
        XCTAssertEqual(result.major, 1)
        XCTAssertEqual(result.minor, 2)
        XCTAssertEqual(result.patch, 3)
    }

    func test_given_version_with_uppercase_V_prefix_when_parseVersion_then_strips_prefix_and_parses() throws {
        // GIVEN
        let useCase = SemanticVersionUseCaseDefault()
        let tag = "V2.5.7"

        // WHEN
        let result = try useCase.parseVersion(from: tag)

        // THEN
        XCTAssertEqual(result.major, 2)
        XCTAssertEqual(result.minor, 5)
        XCTAssertEqual(result.patch, 7)
    }

    func test_given_zero_version_when_parseVersion_then_returns_all_zeros() throws {
        // GIVEN
        let useCase = SemanticVersionUseCaseDefault()
        let tag = "0.0.0"

        // WHEN
        let result = try useCase.parseVersion(from: tag)

        // THEN
        XCTAssertEqual(result.major, 0)
        XCTAssertEqual(result.minor, 0)
        XCTAssertEqual(result.patch, 0)
    }

    func test_given_major_version_only_when_parseVersion_then_returns_correct_major() throws {
        // GIVEN
        let useCase = SemanticVersionUseCaseDefault()
        let tag = "10.0.0"

        // WHEN
        let result = try useCase.parseVersion(from: tag)

        // THEN
        XCTAssertEqual(result.major, 10)
        XCTAssertEqual(result.minor, 0)
        XCTAssertEqual(result.patch, 0)
    }

    func test_given_large_version_numbers_when_parseVersion_then_parses_correctly() throws {
        // GIVEN
        let useCase = SemanticVersionUseCaseDefault()
        let tag = "123.456.789"

        // WHEN
        let result = try useCase.parseVersion(from: tag)

        // THEN
        XCTAssertEqual(result.major, 123)
        XCTAssertEqual(result.minor, 456)
        XCTAssertEqual(result.patch, 789)
    }

    func test_given_invalid_tag_with_two_components_when_parseVersion_then_throws_error() throws {
        // GIVEN
        let useCase = SemanticVersionUseCaseDefault()
        let tag = "1.2"

        // WHEN & THEN
        XCTAssertThrowsError(try useCase.parseVersion(from: tag)) { error in
            guard let gitError = error as? GitProviderNetworkError else {
                XCTFail("Expected GitProviderNetworkError, got \(error)")
                return
            }

            XCTAssertEqual(gitError.code, .semverVersionNotFound)
        }
    }

    func test_given_invalid_tag_with_four_components_when_parseVersion_then_throws_error() throws {
        // GIVEN
        let useCase = SemanticVersionUseCaseDefault()
        let tag = "1.2.3.4"

        // WHEN & THEN
        XCTAssertThrowsError(try useCase.parseVersion(from: tag)) { error in
            guard let gitError = error as? GitProviderNetworkError else {
                XCTFail("Expected GitProviderNetworkError, got \(error)")
                return
            }

            XCTAssertEqual(gitError.code, .semverVersionNotFound)
        }
    }

    func test_given_invalid_tag_with_non_numeric_major_when_parseVersion_then_throws_error() throws {
        // GIVEN
        let useCase = SemanticVersionUseCaseDefault()
        let tag = "a.2.3"

        // WHEN & THEN
        XCTAssertThrowsError(try useCase.parseVersion(from: tag)) { error in
            guard let gitError = error as? GitProviderNetworkError else {
                XCTFail("Expected GitProviderNetworkError, got \(error)")
                return
            }

            XCTAssertEqual(gitError.code, .semverVersionNotFound)
        }
    }

    func test_given_invalid_tag_with_non_numeric_minor_when_parseVersion_then_throws_error() throws {
        // GIVEN
        let useCase = SemanticVersionUseCaseDefault()
        let tag = "1.b.3"

        // WHEN & THEN
        XCTAssertThrowsError(try useCase.parseVersion(from: tag)) { error in
            guard let gitError = error as? GitProviderNetworkError else {
                XCTFail("Expected GitProviderNetworkError, got \(error)")
                return
            }

            XCTAssertEqual(gitError.code, .semverVersionNotFound)
        }
    }

    func test_given_invalid_tag_with_non_numeric_patch_when_parseVersion_then_throws_error() throws {
        // GIVEN
        let useCase = SemanticVersionUseCaseDefault()
        let tag = "1.2.c"

        // WHEN & THEN
        XCTAssertThrowsError(try useCase.parseVersion(from: tag)) { error in
            guard let gitError = error as? GitProviderNetworkError else {
                XCTFail("Expected GitProviderNetworkError, got \(error)")
                return
            }

            XCTAssertEqual(gitError.code, .semverVersionNotFound)
        }
    }

    func test_given_empty_tag_when_parseVersion_then_throws_error() throws {
        // GIVEN
        let useCase = SemanticVersionUseCaseDefault()
        let tag = ""

        // WHEN & THEN
        XCTAssertThrowsError(try useCase.parseVersion(from: tag)) { error in
            guard let gitError = error as? GitProviderNetworkError else {
                XCTFail("Expected GitProviderNetworkError, got \(error)")
                return
            }

            XCTAssertEqual(gitError.code, .semverVersionNotFound)
        }
    }

    func test_given_tag_with_only_v_when_parseVersion_then_throws_error() throws {
        // GIVEN
        let useCase = SemanticVersionUseCaseDefault()
        let tag = "v"

        // WHEN & THEN
        XCTAssertThrowsError(try useCase.parseVersion(from: tag)) { error in
            guard let gitError = error as? GitProviderNetworkError else {
                XCTFail("Expected GitProviderNetworkError, got \(error)")
                return
            }

            XCTAssertEqual(gitError.code, .semverVersionNotFound)
        }
    }

    func test_given_tag_with_negative_numbers_when_parseVersion_then_parses_as_is() throws {
        // GIVEN
        let useCase = SemanticVersionUseCaseDefault()
        let tag = "-1.2.3"

        // WHEN
        // Note: The current implementation doesn't validate for negative numbers
        // Swift's Int() initializer will parse negative numbers successfully
        let result = try useCase.parseVersion(from: tag)

        // THEN
        XCTAssertEqual(result.major, -1)
        XCTAssertEqual(result.minor, 2)
        XCTAssertEqual(result.patch, 3)
    }

    func test_given_tag_with_spaces_when_parseVersion_then_throws_error() throws {
        // GIVEN
        let useCase = SemanticVersionUseCaseDefault()
        let tag = "1 . 2 . 3"

        // WHEN & THEN
        XCTAssertThrowsError(try useCase.parseVersion(from: tag)) { error in
            guard let gitError = error as? GitProviderNetworkError else {
                XCTFail("Expected GitProviderNetworkError, got \(error)")
                return
            }

            XCTAssertEqual(gitError.code, .semverVersionNotFound)
        }
    }
}
