import Foundation

enum SyncPaths {
    static let blocklistsFolder = "blocklists"
    static let schedulesFolder = "schedules"
    static let blocklistSuffix = ".blocklist.json"
    static let scheduleSuffix = ".schedule.json"

    static func ensureLayout(at root: URL, fileManager: FileManager) throws {
        let blocklists = root.appendingPathComponent(blocklistsFolder, isDirectory: true)
        let schedules = root.appendingPathComponent(schedulesFolder, isDirectory: true)
        try fileManager.createDirectory(at: blocklists, withIntermediateDirectories: true)
        try fileManager.createDirectory(at: schedules, withIntermediateDirectories: true)
    }

    static func blocklistURL(root: URL, id: String) -> URL {
        root
            .appendingPathComponent(blocklistsFolder, isDirectory: true)
            .appendingPathComponent("\(id)\(blocklistSuffix)", isDirectory: false)
    }

    static func scheduleURL(root: URL, id: String) -> URL {
        root
            .appendingPathComponent(schedulesFolder, isDirectory: true)
            .appendingPathComponent("\(id)\(scheduleSuffix)", isDirectory: false)
    }
}
