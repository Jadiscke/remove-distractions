import Foundation
import RemoveDistractionsModels

/// Where the sync shell stores JSON documents.
public enum SyncBackendKind: String, Codable, Sendable, Equatable {
    case iCloudDrive
    case localFallback
}

public struct SyncRoot: Sendable, Equatable {
    public let url: URL
    public let kind: SyncBackendKind

    public init(url: URL, kind: SyncBackendKind) {
        self.url = url
        self.kind = kind
    }
}

public struct SyncSnapshot: Sendable, Equatable {
    public var blocklists: [BlocklistDocument]
    public var schedules: [ScheduleDocument]
    public var syncedAt: Date
    public var backend: SyncBackendKind

    public init(
        blocklists: [BlocklistDocument],
        schedules: [ScheduleDocument],
        syncedAt: Date,
        backend: SyncBackendKind
    ) {
        self.blocklists = blocklists
        self.schedules = schedules
        self.syncedAt = syncedAt
        self.backend = backend
    }
}

public struct SyncState: Codable, Sendable, Equatable {
    public var lastSuccessfulSync: Date?
    public var lastAttemptAt: Date?
    public var lastErrorDescription: String?
    public var backend: SyncBackendKind

    public init(
        lastSuccessfulSync: Date? = nil,
        lastAttemptAt: Date? = nil,
        lastErrorDescription: String? = nil,
        backend: SyncBackendKind = .localFallback
    ) {
        self.lastSuccessfulSync = lastSuccessfulSync
        self.lastAttemptAt = lastAttemptAt
        self.lastErrorDescription = lastErrorDescription
        self.backend = backend
    }
}

public enum SyncTrigger: String, Sendable {
    case manual
    case scheduledDaily
}

public enum SyncError: Error, Sendable, Equatable {
    case decodeFailed(path: String, message: String)
    case validationFailed(path: String, issues: [String])
    case ioFailed(message: String)
}

/// Rolling 24-hour gate for automatic sync.
public struct DailySyncPolicy: Sendable {
    public var minimumInterval: TimeInterval

    public init(minimumInterval: TimeInterval = 24 * 60 * 60) {
        self.minimumInterval = minimumInterval
    }

    public func shouldRunAutomaticSync(lastSuccess: Date?, now: Date = .now) -> Bool {
        guard let lastSuccess else { return true }
        return now.timeIntervalSince(lastSuccess) >= minimumInterval
    }
}
