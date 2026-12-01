import Foundation
import Testing
import RemoveDistractionsModels
@testable import RemoveDistractionsSync

@Suite("DocumentSyncStore local backend")
struct DocumentSyncStoreTests {
    @Test("Push and pull blocklist + schedule under a temp root")
    func roundTrip() async throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("RemoveDistractionsSyncTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }

        let store = DocumentSyncStore(
            containerIdentifier: nil,
            localRootOverride: root
        )

        let blocklist = BlocklistDocument(
            id: "workday",
            name: "Workday",
            targets: [
                .app(AppTarget(id: "instagram", displayName: "Instagram", bundleIds: BundleIds(ios: "com.burbn.instagram")))
            ]
        )
        let schedule = ScheduleDocument(
            id: "weekday-focus",
            name: "Weekday Focus",
            blocklistId: "workday",
            targetIds: ["instagram"],
            timeZone: "America/Sao_Paulo",
            windows: [
                ScheduleWindow(id: "morning", daysOfWeek: [.mon], start: "09:00", end: "12:00")
            ]
        )

        try await store.push(blocklists: [blocklist], schedules: [schedule])
        let snapshot = try await store.pull()

        #expect(snapshot.backend == .localFallback)
        #expect(snapshot.blocklists.count == 1)
        #expect(snapshot.schedules.count == 1)
        #expect(snapshot.blocklists[0].id == "workday")
        #expect(snapshot.schedules[0].id == "weekday-focus")
        #expect(FileManager.default.fileExists(
            atPath: root.appendingPathComponent("blocklists/workday.blocklist.json").path
        ))
        #expect(FileManager.default.fileExists(
            atPath: root.appendingPathComponent("schedules/weekday-focus.schedule.json").path
        ))
    }

    @Test("DailySyncPolicy gates on a rolling 24h window")
    func dailyPolicy() {
        let policy = DailySyncPolicy(minimumInterval: 24 * 60 * 60)
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        #expect(policy.shouldRunAutomaticSync(lastSuccess: nil, now: now))
        #expect(policy.shouldRunAutomaticSync(
            lastSuccess: now.addingTimeInterval(-25 * 60 * 60),
            now: now
        ))
        #expect(!policy.shouldRunAutomaticSync(
            lastSuccess: now.addingTimeInterval(-1 * 60 * 60),
            now: now
        ))
    }
}
