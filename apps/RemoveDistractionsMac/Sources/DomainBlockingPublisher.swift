import Foundation
import RemoveDistractionsModels
import RemoveDistractionsSync
import os.log

private let log = Logger(subsystem: "app.removedistracted.mac", category: "DomainBlocking")

/// Host-side publisher: sync pull → pure snapshot → App Group write for the content filter.
enum DomainBlockingPublisher {
    @discardableResult
    static func publish(from syncSnapshot: SyncSnapshot, now: Date = Date()) -> String {
        let blocking = DomainBlocking.buildSnapshot(
            blocklists: syncSnapshot.blocklists,
            schedules: syncSnapshot.schedules,
            now: now
        )
        do {
            try DomainBlockingStore.writeSnapshot(blocking)
            let note =
                "Published \(blocking.rules.count) domain rule(s) to App Group \(DomainBlockingStore.appGroupId)."
            log.info("\(note, privacy: .public)")
            return note
        } catch DomainBlockingStore.StoreError.appGroupUnavailable {
            let note =
                "App Group \(DomainBlockingStore.appGroupId) unavailable (personal-team Debug omits it; use Release / paid team)."
            log.error("\(note, privacy: .public)")
            return note
        } catch {
            let note = "Failed to publish domain-blocking snapshot: \(error.localizedDescription)"
            log.error("\(note, privacy: .public)")
            return note
        }
    }
}
