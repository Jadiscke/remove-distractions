public struct ValidationIssue: Equatable, Sendable, CustomStringConvertible {
    public let path: String
    public let code: String

    public init(path: String, code: String) {
        self.path = path
        self.code = code
    }

    public var description: String {
        "\(path.isEmpty ? "/" : path): \(code)"
    }
}

enum JSONPointer {
    static func append(_ base: String, _ key: String) -> String {
        let token = key
            .replacingOccurrences(of: "~", with: "~0")
            .replacingOccurrences(of: "/", with: "~1")
        return "\(base)/\(token)"
    }

    static func append(_ base: String, _ index: Int) -> String {
        append(base, String(index))
    }
}
