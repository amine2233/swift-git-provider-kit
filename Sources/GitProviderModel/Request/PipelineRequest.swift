public struct PipelineCreateRequest: Encodable, Sendable {
    /// The branch or tag to run the pipeline on. For merge request pipelines use the merge requests endpoint.
    public let ref: String?
    /// An array of hashes containing the variables available in the pipeline, matching the structure [{
    /// 'key': 'UPLOAD_TO_S3', 'variable_type': 'file', 'value': 'true' }, {'key': 'TEST', 'value': 'test
    /// variable'}]. If variable_type is excluded, it defaults to env_var.
    public let variables: [[String: String]]?
    /// A hash containing the inputs, as key-value pairs, to use when creating the pipeline.
    public let inputs: String?

    public init(
        ref: String?,
        variables: [[String: String]]?,
        inputs: String?
    ) {
        self.ref = ref
        self.variables = variables
        self.inputs = inputs
    }
}

public struct PipelineUpdateRequest: Encodable, Sendable {
    /// The new name of the pipeline
    public let name: String?

    public init(
        name: String?
    ) {
        self.name = name
    }
}
