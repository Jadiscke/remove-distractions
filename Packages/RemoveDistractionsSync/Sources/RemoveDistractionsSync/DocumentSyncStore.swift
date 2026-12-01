import Foundation
import RemoveDistractionsModels

/// Reads and writes blocklist/schedule JSON under an iCloud ubiquity Documents
/// folder when available, otherwise under Application Support (personal-team path).
public actor DocumentSyncStore {
    /// Placeholder until a real Apple Developer container id is configured.
    /// TODO: replace with a team-owned `iCloud.<bundle-prefix>` identifier.
    public static let placeholderContainerID = "iCloud.app.removedistractions"

    private let containerIdentifier: String?
    private let fileManager: FileManager
    private let localRootOverride: URL?

    public init(
        containerIdentifier: String? = DocumentSyncStore.placeholderContainerID,
        fileManager: FileManager = .default,
        localRootOverride: URL? = nil
    ) {
        self.containerIdentifier = containerIdentifier
        self.fileManager = fileManager
        self.localRootOverride = localRootOverride
    }

    public func resolveRoot() throws -> SyncRoot {
        if let localRootOverride {
            try SyncPaths.ensureLayout(at: localRootOverride, fileManager: fileManager)
            return SyncRoot(url: localRootOverride, kind: .localFallback)
        }

        if let containerIdentifier,
           let containerURL = fileManager.url(forUbiquityContainerIdentifier: containerIdentifier)
        {
            let documents = containerURL.appendingPathComponent("Documents", isDirectory: true)
            let root = documents.appendingPathComponent("RemoveDistractions", isDirectory: true)
            try SyncPaths.ensureLayout(at: root, fileManager: fileManager)
            return SyncRoot(url: root, kind: .iCloudDrive)
        }

        let support = try fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let root = support
            .appendingPathComponent("RemoveDistractions", isDirectory: true)
            .appendingPathComponent("Sync", isDirectory: true)
        try SyncPaths.ensureLayout(at: root, fileManager: fileManager)
        return SyncRoot(url: root, kind: .localFallback)
    }

    public func pull() async throws -> SyncSnapshot {
        let root = try resolveRoot()
        try await downloadUbiquitousContentsIfNeeded(at: root)

        let blocklists = try loadBlocklists(from: root.url)
        let schedules = try loadSchedules(from: root.url)
        return SyncSnapshot(
            blocklists: blocklists,
            schedules: schedules,
            syncedAt: Date(),
            backend: root.kind
        )
    }

    public func push(blocklists: [BlocklistDocument], schedules: [ScheduleDocument]) async throws {
        let root = try resolveRoot()
        try SyncPaths.ensureLayout(at: root.url, fileManager: fileManager)

        for document in blocklists {
            let issues = BlocklistValidation.validate(document)
            guard issues.isEmpty else {
                throw SyncError.validationFailed(
                    path: document.id,
                    issues: issues.map(\.description)
                )
            }
            let data = try DocumentCodec.encode(document)
            let url = SyncPaths.blocklistURL(root: root.url, id: document.id)
            try writeAtomically(data, to: url)
        }

        for document in schedules {
            let issues = ScheduleValidation.validate(document)
            guard issues.isEmpty else {
                throw SyncError.validationFailed(
                    path: document.id,
                    issues: issues.map(\.description)
                )
            }
            let data = try DocumentCodec.encode(document)
            let url = SyncPaths.scheduleURL(root: root.url, id: document.id)
            try writeAtomically(data, to: url)
        }
    }

    // MARK: - Private

    private func downloadUbiquitousContentsIfNeeded(at root: SyncRoot) async throws {
        guard root.kind == .iCloudDrive else { return }
        // TODO: use NSMetadataQuery / startDownloadingUbiquitousItem for pending cloud files.
        _ = root
    }

    private func loadBlocklists(from root: URL) throws -> [BlocklistDocument] {
        let folder = root.appendingPathComponent(SyncPaths.blocklistsFolder, isDirectory: true)
        let urls = try listFiles(in: folder, suffix: SyncPaths.blocklistSuffix)
        var documents: [BlocklistDocument] = []
        for url in urls {
            do {
                try coordinateRead(at: url) { readable in
                    let data = try Data(contentsOf: readable)
                    let document = try DocumentCodec.decodeBlocklist(from: data)
                    let issues = BlocklistValidation.validate(document)
                    if !issues.isEmpty {
                        throw SyncError.validationFailed(
                            path: readable.path,
                            issues: issues.map(\.description)
                        )
                    }
                    documents.append(document)
                }
            } catch let error as SyncError {
                throw error
            } catch {
                throw SyncError.decodeFailed(path: url.path, message: error.localizedDescription)
            }
        }
        return documents.sorted { $0.id < $1.id }
    }

    private func loadSchedules(from root: URL) throws -> [ScheduleDocument] {
        let folder = root.appendingPathComponent(SyncPaths.schedulesFolder, isDirectory: true)
        let urls = try listFiles(in: folder, suffix: SyncPaths.scheduleSuffix)
        var documents: [ScheduleDocument] = []
        for url in urls {
            do {
                try coordinateRead(at: url) { readable in
                    let data = try Data(contentsOf: readable)
                    let document = try DocumentCodec.decodeSchedule(from: data)
                    let issues = ScheduleValidation.validate(document)
                    if !issues.isEmpty {
                        throw SyncError.validationFailed(
                            path: readable.path,
                            issues: issues.map(\.description)
                        )
                    }
                    documents.append(document)
                }
            } catch let error as SyncError {
                throw error
            } catch {
                throw SyncError.decodeFailed(path: url.path, message: error.localizedDescription)
            }
        }
        return documents.sorted { $0.id < $1.id }
    }

    private func listFiles(in folder: URL, suffix: String) throws -> [URL] {
        guard fileManager.fileExists(atPath: folder.path) else { return [] }
        let contents = try fileManager.contentsOfDirectory(
            at: folder,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        )
        return contents
            .filter { $0.lastPathComponent.hasSuffix(suffix) }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
    }

    private func writeAtomically(_ data: Data, to url: URL) throws {
        // TODO: wrap with NSFileCoordinator for multi-device ubiquity writers.
        try data.write(to: url, options: .atomic)
    }

    private func coordinateRead(at url: URL, _ body: (URL) throws -> Void) throws {
        // Shell: direct read. Production multi-writer should use NSFileCoordinator.
        try body(url)
    }
}
