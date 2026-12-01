import Foundation

/// v1 blocklist document aligned with `schema/blocklist.schema.json`.
public struct BlocklistDocument: Equatable, Sendable {
    public var schemaVersion: Int
    public var id: String
    public var name: String
    public var targets: [BlocklistTarget]

    public init(schemaVersion: Int = 1, id: String, name: String, targets: [BlocklistTarget]) {
        self.schemaVersion = schemaVersion
        self.id = id
        self.name = name
        self.targets = targets
    }
}

public enum BlocklistTarget: Equatable, Sendable {
    case app(AppTarget)
    case domain(DomainWebTarget)
    case page(PageWebTarget)

    public var id: String {
        switch self {
        case .app(let target): target.id
        case .domain(let target): target.id
        case .page(let target): target.id
        }
    }

    public var displayName: String {
        switch self {
        case .app(let target): target.displayName
        case .domain(let target): target.displayName
        case .page(let target): target.displayName
        }
    }
}

public struct AppTarget: Equatable, Sendable {
    public var id: String
    public var displayName: String
    public var bundleIds: BundleIds

    public init(id: String, displayName: String, bundleIds: BundleIds) {
        self.id = id
        self.displayName = displayName
        self.bundleIds = bundleIds
    }
}

public struct BundleIds: Equatable, Sendable {
    public var ios: String?
    public var macos: String?

    public init(ios: String? = nil, macos: String? = nil) {
        self.ios = ios
        self.macos = macos
    }
}

public struct DomainWebTarget: Equatable, Sendable {
    public var id: String
    public var displayName: String
    public var domains: [String]

    public init(id: String, displayName: String, domains: [String]) {
        self.id = id
        self.displayName = displayName
        self.domains = domains
    }
}

public struct PageWebTarget: Equatable, Sendable {
    public var id: String
    public var displayName: String
    public var urlPrefix: String

    public init(id: String, displayName: String, urlPrefix: String) {
        self.id = id
        self.displayName = displayName
        self.urlPrefix = urlPrefix
    }
}

extension BlocklistDocument: Codable {
    enum CodingKeys: String, CodingKey {
        case schemaVersion, id, name, targets
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        schemaVersion = try container.decode(Int.self, forKey: .schemaVersion)
        id = try container.decode(String.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        targets = try container.decode([BlocklistTarget].self, forKey: .targets)
        let unknown = Set(container.allKeys.map(\.stringValue)).subtracting(
            CodingKeys.allCases.map(\.stringValue)
        )
        guard unknown.isEmpty else {
            throw DecodingError.dataCorrupted(
                .init(codingPath: decoder.codingPath, debugDescription: "Unknown keys: \(unknown.sorted())")
            )
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(schemaVersion, forKey: .schemaVersion)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(targets, forKey: .targets)
    }
}

extension BlocklistDocument.CodingKeys: CaseIterable {}

extension BlocklistTarget: Codable {
    private enum KindKeys: String, CodingKey {
        case kind
        case scope
    }

    public init(from decoder: Decoder) throws {
        let probe = try decoder.container(keyedBy: KindKeys.self)
        let kind = try probe.decode(String.self, forKey: .kind)
        switch kind {
        case "app":
            self = .app(try AppTarget(from: decoder))
        case "web":
            let scope = try probe.decode(String.self, forKey: .scope)
            switch scope {
            case "domain":
                self = .domain(try DomainWebTarget(from: decoder))
            case "page":
                self = .page(try PageWebTarget(from: decoder))
            default:
                throw DecodingError.dataCorruptedError(
                    forKey: .scope,
                    in: probe,
                    debugDescription: "Unsupported web scope: \(scope)"
                )
            }
        default:
            throw DecodingError.dataCorruptedError(
                forKey: .kind,
                in: probe,
                debugDescription: "Unsupported target kind: \(kind)"
            )
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .app(let target):
            try target.encode(to: encoder)
        case .domain(let target):
            try target.encode(to: encoder)
        case .page(let target):
            try target.encode(to: encoder)
        }
    }
}

extension AppTarget: Codable {
    enum CodingKeys: String, CodingKey {
        case kind, id, displayName, bundleIds
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        _ = try container.decode(String.self, forKey: .kind)
        id = try container.decode(String.self, forKey: .id)
        displayName = try container.decode(String.self, forKey: .displayName)
        bundleIds = try container.decode(BundleIds.self, forKey: .bundleIds)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode("app", forKey: .kind)
        try container.encode(id, forKey: .id)
        try container.encode(displayName, forKey: .displayName)
        try container.encode(bundleIds, forKey: .bundleIds)
    }
}

extension BundleIds: Codable {
    enum CodingKeys: String, CodingKey {
        case ios, macos
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        ios = try container.decodeIfPresent(String.self, forKey: .ios)
        macos = try container.decodeIfPresent(String.self, forKey: .macos)
    }
}

extension DomainWebTarget: Codable {
    enum CodingKeys: String, CodingKey {
        case kind, id, displayName, scope, domains
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        _ = try container.decode(String.self, forKey: .kind)
        _ = try container.decode(String.self, forKey: .scope)
        id = try container.decode(String.self, forKey: .id)
        displayName = try container.decode(String.self, forKey: .displayName)
        domains = try container.decode([String].self, forKey: .domains)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode("web", forKey: .kind)
        try container.encode("domain", forKey: .scope)
        try container.encode(id, forKey: .id)
        try container.encode(displayName, forKey: .displayName)
        try container.encode(domains, forKey: .domains)
    }
}

extension PageWebTarget: Codable {
    enum CodingKeys: String, CodingKey {
        case kind, id, displayName, scope, urlPrefix
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        _ = try container.decode(String.self, forKey: .kind)
        _ = try container.decode(String.self, forKey: .scope)
        id = try container.decode(String.self, forKey: .id)
        displayName = try container.decode(String.self, forKey: .displayName)
        urlPrefix = try container.decode(String.self, forKey: .urlPrefix)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode("web", forKey: .kind)
        try container.encode("page", forKey: .scope)
        try container.encode(id, forKey: .id)
        try container.encode(displayName, forKey: .displayName)
        try container.encode(urlPrefix, forKey: .urlPrefix)
    }
}
