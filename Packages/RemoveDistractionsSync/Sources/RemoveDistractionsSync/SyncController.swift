import Foundation
import Observation
import RemoveDistractionsModels

/// App-facing sync shell: manual Sync Now plus rolling 24h automatic sync.
@MainActor
@Observable
public final class SyncController {
    public private(set) var state: SyncState
    public private(set) var lastSnapshot: SyncSnapshot?
    public private(set) var isSyncing = false

    private let store: DocumentSyncStore
    private let policy: DailySyncPolicy
    private let defaults: UserDefaults
    private let stateKey: String

    public init(
        store: DocumentSyncStore = DocumentSyncStore(),
        policy: DailySyncPolicy = DailySyncPolicy(),
        defaults: UserDefaults = .standard,
        stateKey: String = "RemoveDistractions.SyncState"
    ) {
        self.store = store
        self.policy = policy
        self.defaults = defaults
        self.stateKey = stateKey
        self.state = Self.loadState(from: defaults, key: stateKey)
    }

    /// Manual affordance. Always runs (ignores the 24h gate).
    public func syncNow() async {
        await runSync(trigger: .manual)
    }

    /// Automatic path. No-op when a successful sync happened within `policy.minimumInterval`.
    public func syncIfDue(now: Date = .now) async {
        guard policy.shouldRunAutomaticSync(lastSuccess: state.lastSuccessfulSync, now: now) else {
            return
        }
        await runSync(trigger: .scheduledDaily)
    }

    public var backendLabel: String {
        switch state.backend {
        case .iCloudDrive:
            return "iCloud Drive"
        case .localFallback:
            return "Local only (no iCloud entitlement)"
        }
    }

    // MARK: - Private

    private func runSync(trigger: SyncTrigger) async {
        guard !isSyncing else { return }
        isSyncing = true
        defer { isSyncing = false }

        var next = state
        next.lastAttemptAt = Date()
        // Keep trigger visible in debug builds only; shell does not persist it.
        _ = trigger

        do {
            let root = try await store.resolveRoot()
            next.backend = root.kind

            // Shell round-trip: pull existing files, then push the working set back.
            // When the store is empty, seed with nothing (apps will push real docs later).
            var snapshot = try await store.pull()
            if snapshot.blocklists.isEmpty && snapshot.schedules.isEmpty,
               let lastSnapshot
            {
                try await store.push(
                    blocklists: lastSnapshot.blocklists,
                    schedules: lastSnapshot.schedules
                )
                snapshot = try await store.pull()
            } else if !snapshot.blocklists.isEmpty || !snapshot.schedules.isEmpty {
                try await store.push(
                    blocklists: snapshot.blocklists,
                    schedules: snapshot.schedules
                )
            }

            lastSnapshot = snapshot
            next.lastSuccessfulSync = snapshot.syncedAt
            next.lastErrorDescription = nil
            next.backend = snapshot.backend
            state = next
            persistState()
        } catch {
            next.lastErrorDescription = Self.describe(error)
            state = next
            persistState()
        }
    }

    private func persistState() {
        guard let data = try? JSONEncoder().encode(state) else { return }
        defaults.set(data, forKey: stateKey)
    }

    private static func loadState(from defaults: UserDefaults, key: String) -> SyncState {
        guard let data = defaults.data(forKey: key),
              let decoded = try? JSONDecoder().decode(SyncState.self, from: data)
        else {
            return SyncState()
        }
        return decoded
    }

    private static func describe(_ error: Error) -> String {
        if let syncError = error as? SyncError {
            switch syncError {
            case .decodeFailed(let path, let message):
                return "Decode failed (\(path)): \(message)"
            case .validationFailed(let path, let issues):
                return "Validation failed (\(path)): \(issues.joined(separator: "; "))"
            case .ioFailed(let message):
                return "I/O failed: \(message)"
            }
        }
        return error.localizedDescription
    }
}
