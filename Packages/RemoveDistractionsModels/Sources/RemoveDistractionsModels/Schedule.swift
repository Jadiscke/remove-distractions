import Foundation

/// v1 schedule document aligned with `schema/schedule.schema.json`.
public struct ScheduleDocument: Equatable, Sendable {
    public var schemaVersion: Int
    public var id: String
    public var name: String
    public var blocklistId: String
    public var targetIds: [String]
    public var timeZone: String
    public var windows: [ScheduleWindow]

    public init(
        schemaVersion: Int = 1,
        id: String,
        name: String,
        blocklistId: String,
        targetIds: [String],
        timeZone: String,
        windows: [ScheduleWindow]
    ) {
        self.schemaVersion = schemaVersion
        self.id = id
        self.name = name
        self.blocklistId = blocklistId
        self.targetIds = targetIds
        self.timeZone = timeZone
        self.windows = windows
    }
}

public struct ScheduleWindow: Equatable, Sendable {
    public var id: String
    public var daysOfWeek: [DayOfWeek]
    public var start: String
    public var end: String

    public init(id: String, daysOfWeek: [DayOfWeek], start: String, end: String) {
        self.id = id
        self.daysOfWeek = daysOfWeek
        self.start = start
        self.end = end
    }
}

public enum DayOfWeek: String, Codable, Equatable, Sendable, CaseIterable {
    case mon, tue, wed, thu, fri, sat, sun

    public var weekdayIndex: Int {
        // Matches JS Date.getDay() Sunday=0 … Saturday=6 after IANA conversion helpers.
        switch self {
        case .sun: 0
        case .mon: 1
        case .tue: 2
        case .wed: 3
        case .thu: 4
        case .fri: 5
        case .sat: 6
        }
    }
}

extension ScheduleDocument: Codable {
    enum CodingKeys: String, CodingKey {
        case schemaVersion, id, name, blocklistId, targetIds, timeZone, windows
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        schemaVersion = try container.decode(Int.self, forKey: .schemaVersion)
        id = try container.decode(String.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        blocklistId = try container.decode(String.self, forKey: .blocklistId)
        targetIds = try container.decode([String].self, forKey: .targetIds)
        timeZone = try container.decode(String.self, forKey: .timeZone)
        windows = try container.decode([ScheduleWindow].self, forKey: .windows)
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
        try container.encode(blocklistId, forKey: .blocklistId)
        try container.encode(targetIds, forKey: .targetIds)
        try container.encode(timeZone, forKey: .timeZone)
        try container.encode(windows, forKey: .windows)
    }
}

extension ScheduleDocument.CodingKeys: CaseIterable {}

extension ScheduleWindow: Codable {
    enum CodingKeys: String, CodingKey {
        case id, daysOfWeek, start, end
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        daysOfWeek = try container.decode([DayOfWeek].self, forKey: .daysOfWeek)
        start = try container.decode(String.self, forKey: .start)
        end = try container.decode(String.self, forKey: .end)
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

extension ScheduleWindow.CodingKeys: CaseIterable {}
