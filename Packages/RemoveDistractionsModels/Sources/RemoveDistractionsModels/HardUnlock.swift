import Foundation

/// v1 hard-unlock policy aligned with `schema/hard-unlock.schema.json`.
public struct HardUnlockPolicy: Equatable, Sendable {
    public var schemaVersion: Int
    public var id: String
    public var name: String
    public var scheduleId: String
    public var challenges: [HardUnlockChallenge]
    public var grace: HardUnlockGrace
    public var allowUnlockAllTargets: Bool

    public init(
        schemaVersion: Int = 1,
        id: String,
        name: String,
        scheduleId: String,
        challenges: [HardUnlockChallenge],
        grace: HardUnlockGrace,
        allowUnlockAllTargets: Bool
    ) {
        self.schemaVersion = schemaVersion
        self.id = id
        self.name = name
        self.scheduleId = scheduleId
        self.challenges = challenges
        self.grace = grace
        self.allowUnlockAllTargets = allowUnlockAllTargets
    }

    public static let defaultTypingPhrase =
        "I am choosing to open {app} instead of staying focused on {objective}."

    /// Built-in policy when no hard-unlock document cites the schedule.
    public static func builtInDefault(scheduleId: String) -> HardUnlockPolicy {
        HardUnlockPolicy(
            id: "\(scheduleId)-unlock",
            name: "Default unlock",
            scheduleId: scheduleId,
            challenges: [
                .delay(seconds: 60),
                .typing(phrase: defaultTypingPhrase),
            ],
            grace: HardUnlockGrace(seconds: 900),
            allowUnlockAllTargets: true
        )
    }
}

public enum HardUnlockChallenge: Equatable, Sendable {
    case delay(seconds: Int)
    case typing(phrase: String)
    /// Optional iOS path (HealthKit / Watch). Not required for Mac parity.
    case steps(count: Int)

    public var kind: String {
        switch self {
        case .delay: "delay"
        case .typing: "typing"
        case .steps: "steps"
        }
    }
}

public struct HardUnlockGrace: Equatable, Sendable {
    public var seconds: Int

    public init(seconds: Int) {
        self.seconds = seconds
    }
}

public enum HardUnlockSource: String, Codable, Equatable, Sendable {
    case shield
    case inApp
    case helper
    case filter
}

/// Device-local override. Not part of the synced hard-unlock JSON document.
public struct HardUnlockOverride: Codable, Equatable, Sendable {
    public var scheduleId: String
    public var targetIds: [String]
    public var expiresAt: Date
    public var grantedAt: Date
    public var source: HardUnlockSource
    public var challengeStartedAt: Date?

    public init(
        scheduleId: String,
        targetIds: [String],
        expiresAt: Date,
        grantedAt: Date,
        source: HardUnlockSource,
        challengeStartedAt: Date? = nil
    ) {
        self.scheduleId = scheduleId
        self.targetIds = targetIds
        self.expiresAt = expiresAt
        self.grantedAt = grantedAt
        self.source = source
        self.challengeStartedAt = challengeStartedAt
    }
}

/// Device-local unlock history row for personal reflection (v1).
public struct UnlockHistoryEntry: Codable, Equatable, Sendable {
    public var grantedAt: Date
    public var scheduleId: String
    public var targetIds: [String]
    public var source: HardUnlockSource

    public init(grantedAt: Date, scheduleId: String, targetIds: [String], source: HardUnlockSource) {
        self.grantedAt = grantedAt
        self.scheduleId = scheduleId
        self.targetIds = targetIds
        self.source = source
    }
}

public enum HardUnlockRuntime {
    /// Absolute expiry after a successful challenge. Grace continues across window gaps.
    public static func overrideExpires(grantedAt: Date, graceSeconds: Int) -> Date {
        grantedAt.addingTimeInterval(TimeInterval(graceSeconds))
    }

    public static func normalizePhrase(_ phrase: String) -> String {
        phrase
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
    }

    public static func renderPhrase(_ template: String, app: String?, objective: String?) -> String {
        normalizePhrase(
            template
                .replacingOccurrences(of: "{app}", with: app ?? "")
                .replacingOccurrences(of: "{objective}", with: objective ?? "")
        )
    }
}

extension HardUnlockPolicy: Codable {
    enum CodingKeys: String, CodingKey {
        case schemaVersion, id, name, scheduleId, challenges, grace, allowUnlockAllTargets
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        schemaVersion = try container.decode(Int.self, forKey: .schemaVersion)
        id = try container.decode(String.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        scheduleId = try container.decode(String.self, forKey: .scheduleId)
        challenges = try container.decode([HardUnlockChallenge].self, forKey: .challenges)
        grace = try container.decode(HardUnlockGrace.self, forKey: .grace)
        allowUnlockAllTargets = try container.decode(Bool.self, forKey: .allowUnlockAllTargets)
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
        try container.encode(scheduleId, forKey: .scheduleId)
        try container.encode(challenges, forKey: .challenges)
        try container.encode(grace, forKey: .grace)
        try container.encode(allowUnlockAllTargets, forKey: .allowUnlockAllTargets)
    }
}

extension HardUnlockPolicy.CodingKeys: CaseIterable {}

extension HardUnlockGrace: Codable {
    enum CodingKeys: String, CodingKey {
        case seconds
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        seconds = try container.decode(Int.self, forKey: .seconds)
        let unknown = Set(container.allKeys.map(\.stringValue)).subtracting(
            CodingKeys.allCases.map(\.stringValue)
        )
        guard unknown.isEmpty else {
            throw DecodingError.dataCorrupted(
                .init(codingPath: decoder.codingPath, debugDescription: "Unknown keys: \(unknown.sorted())")
            )
        }
    }
}

extension HardUnlockGrace.CodingKeys: CaseIterable {}

extension HardUnlockChallenge: Codable {
    private enum KindKeys: String, CodingKey {
        case kind
    }

    private enum DelayKeys: String, CodingKey {
        case kind, seconds
    }

    private enum TypingKeys: String, CodingKey {
        case kind, phrase
    }

    private enum StepsKeys: String, CodingKey {
        case kind, count
    }

    public init(from decoder: Decoder) throws {
        let probe = try decoder.container(keyedBy: KindKeys.self)
        let kind = try probe.decode(String.self, forKey: .kind)
        switch kind {
        case "delay":
            let container = try decoder.container(keyedBy: DelayKeys.self)
            let seconds = try container.decode(Int.self, forKey: .seconds)
            let unknown = Set(container.allKeys.map(\.stringValue)).subtracting(["kind", "seconds"])
            guard unknown.isEmpty else {
                throw DecodingError.dataCorrupted(
                    .init(codingPath: decoder.codingPath, debugDescription: "Unknown keys: \(unknown.sorted())")
                )
            }
            self = .delay(seconds: seconds)
        case "typing":
            let container = try decoder.container(keyedBy: TypingKeys.self)
            let phrase = try container.decode(String.self, forKey: .phrase)
            let unknown = Set(container.allKeys.map(\.stringValue)).subtracting(["kind", "phrase"])
            guard unknown.isEmpty else {
                throw DecodingError.dataCorrupted(
                    .init(codingPath: decoder.codingPath, debugDescription: "Unknown keys: \(unknown.sorted())")
                )
            }
            self = .typing(phrase: phrase)
        case "steps":
            let container = try decoder.container(keyedBy: StepsKeys.self)
            let count = try container.decode(Int.self, forKey: .count)
            let unknown = Set(container.allKeys.map(\.stringValue)).subtracting(["kind", "count"])
            guard unknown.isEmpty else {
                throw DecodingError.dataCorrupted(
                    .init(codingPath: decoder.codingPath, debugDescription: "Unknown keys: \(unknown.sorted())")
                )
            }
            self = .steps(count: count)
        default:
            throw DecodingError.dataCorruptedError(
                forKey: .kind,
                in: probe,
                debugDescription: "Unsupported challenge kind: \(kind)"
            )
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .delay(let seconds):
            var container = encoder.container(keyedBy: DelayKeys.self)
            try container.encode("delay", forKey: .kind)
            try container.encode(seconds, forKey: .seconds)
        case .typing(let phrase):
            var container = encoder.container(keyedBy: TypingKeys.self)
            try container.encode("typing", forKey: .kind)
            try container.encode(phrase, forKey: .phrase)
        case .steps(let count):
            var container = encoder.container(keyedBy: StepsKeys.self)
            try container.encode("steps", forKey: .kind)
            try container.encode(count, forKey: .count)
        }
    }
}
