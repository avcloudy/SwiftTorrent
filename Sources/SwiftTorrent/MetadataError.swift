public enum MetadataError: Error {
    case invalidFormat(_: String)
    case missingInfoDict
    case cantHashInfoDict
}
