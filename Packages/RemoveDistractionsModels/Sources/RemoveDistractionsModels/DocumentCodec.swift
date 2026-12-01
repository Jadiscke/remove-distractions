import Foundation

public enum DocumentCodec {
    public static let jsonDecoder: JSONDecoder = {
        let decoder = JSONDecoder()
        return decoder
    }()

    public static let jsonEncoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        return encoder
    }()

    public static func decodeBlocklist(from data: Data) throws -> BlocklistDocument {
        try jsonDecoder.decode(BlocklistDocument.self, from: data)
    }

    public static func decodeSchedule(from data: Data) throws -> ScheduleDocument {
        try jsonDecoder.decode(ScheduleDocument.self, from: data)
    }

    public static func decodeHardUnlock(from data: Data) throws -> HardUnlockPolicy {
        try jsonDecoder.decode(HardUnlockPolicy.self, from: data)
    }

    public static func encode(_ document: BlocklistDocument) throws -> Data {
        try jsonEncoder.encode(document)
    }

    public static func encode(_ document: ScheduleDocument) throws -> Data {
        try jsonEncoder.encode(document)
    }

    public static func encode(_ document: HardUnlockPolicy) throws -> Data {
        try jsonEncoder.encode(document)
    }
}
