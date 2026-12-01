import Foundation

/// Shared App Group store for domain-blocking snapshot + hard-unlock overrides.
/// Host is the writer for snapshots; unlock UI (later) writes overrides; the filter only reads.
public enum DomainBlockingStore {
    public static let appGroupId = "group.app.removedistracted"
    public static let snapshotFileName = "domain-blocking-snapshot.json"
    public static let overridesFileName = "hard-unlock-overrides.json"

    public enum StoreError: Error, Equatable, Sendable {
        case appGroupUnavailable
        case encodeFailed
        case decodeFailed
        case ioFailed(String)
    }

    private static let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()

    private static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    public static func containerURL(
        fileManager: FileManager = .default
    ) -> URL? {
        fileManager.containerURL(forSecurityApplicationGroupIdentifier: appGroupId)
    }

    public static func writeSnapshot(
        _ snapshot: DomainBlockingSnapshot,
        fileManager: FileManager = .default
    ) throws {
        let url = try fileURL(named: snapshotFileName, fileManager: fileManager)
        let data: Data
        do {
            data = try encoder.encode(snapshot)
        } catch {
            throw StoreError.encodeFailed
        }
        try writeAtomically(data, to: url, fileManager: fileManager)
    }

    public static func readSnapshot(
        fileManager: FileManager = .default
    ) throws -> DomainBlockingSnapshot? {
        let url = try fileURL(named: snapshotFileName, fileManager: fileManager)
        guard fileManager.fileExists(atPath: url.path) else { return nil }
        do {
            let data = try Data(contentsOf: url)
            return try decoder.decode(DomainBlockingSnapshot.self, from: data)
        } catch let error as StoreError {
            throw error
        } catch {
            throw StoreError.decodeFailed
        }
    }

    public static func writeOverrides(
        _ overrides: [HardUnlockOverride],
        fileManager: FileManager = .default
    ) throws {
        let url = try fileURL(named: overridesFileName, fileManager: fileManager)
        let data: Data
        do {
            data = try encoder.encode(overrides)
        } catch {
            throw StoreError.encodeFailed
        }
        try writeAtomically(data, to: url, fileManager: fileManager)
    }

    public static func readOverrides(
        fileManager: FileManager = .default
    ) throws -> [HardUnlockOverride] {
        let url = try fileURL(named: overridesFileName, fileManager: fileManager)
        guard fileManager.fileExists(atPath: url.path) else { return [] }
        do {
            let data = try Data(contentsOf: url)
            return try decoder.decode([HardUnlockOverride].self, from: data)
        } catch let error as StoreError {
            throw error
        } catch {
            throw StoreError.decodeFailed
        }
    }

    private static func fileURL(named name: String, fileManager: FileManager) throws -> URL {
        guard let root = containerURL(fileManager: fileManager) else {
            throw StoreError.appGroupUnavailable
        }
        return root.appendingPathComponent(name, isDirectory: false)
    }

    private static func writeAtomically(
        _ data: Data,
        to url: URL,
        fileManager: FileManager
    ) throws {
        do {
            try fileManager.createDirectory(
                at: url.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            try data.write(to: url, options: .atomic)
        } catch let error as StoreError {
            throw error
        } catch {
            throw StoreError.ioFailed(error.localizedDescription)
        }
    }
}
