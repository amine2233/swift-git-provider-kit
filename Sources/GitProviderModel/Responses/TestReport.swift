import Foundation

// MARK: - TestReport

public struct TestReport: Decodable, Sendable {
    public let totalTime, totalCount, successCount, failedCount: Int
    public let skippedCount, errorCount: Int
    public let testSuites: [TestReport]?
    public let name: String?
    public let testCases: [TestCase]?

    enum CodingKeys: String, CodingKey {
        case totalTime = "total_time"
        case totalCount = "total_count"
        case successCount = "success_count"
        case failedCount = "failed_count"
        case skippedCount = "skipped_count"
        case errorCount = "error_count"
        case testSuites = "test_suites"
        case name
        case testCases = "test_cases"
    }
}

// MARK: - TestCase

public struct TestCase: Decodable, Sendable {
    public let status, name, classname: String
    public let executionTime: Int
    public let systemOutput, stackTrace: String?

    enum CodingKeys: String, CodingKey {
        case status
        case name
        case classname
        case executionTime = "execution_time"
        case systemOutput = "system_output"
        case stackTrace = "stack_trace"
    }
}

// MARK: - ReportSummary

public struct ReportSummary: Decodable, Sendable {
    public let total: Total
    public let testSuites: [TestSuite]

    enum CodingKeys: String, CodingKey {
        case total
        case testSuites = "test_suites"
    }
}

// MARK: - TestSuite

public struct TestSuite: Decodable, Sendable {
    public let name: String
    public let totalTime, totalCount, successCount, failedCount: Int
    public let skippedCount, errorCount: Int
    public let buildIDS: [Int]
    public let suiteError: Int?

    enum CodingKeys: String, CodingKey {
        case name
        case totalTime = "total_time"
        case totalCount = "total_count"
        case successCount = "success_count"
        case failedCount = "failed_count"
        case skippedCount = "skipped_count"
        case errorCount = "error_count"
        case buildIDS = "build_ids"
        case suiteError = "suite_error"
    }
}

// MARK: - Total

public struct Total: Decodable, Sendable {
    public let time, count, success, failed: Int
    public let skipped, error: Int
    public let suiteError: Int?

    enum CodingKeys: String, CodingKey {
        case time
        case count
        case success
        case failed
        case skipped
        case error
        case suiteError = "suite_error"
    }
}
