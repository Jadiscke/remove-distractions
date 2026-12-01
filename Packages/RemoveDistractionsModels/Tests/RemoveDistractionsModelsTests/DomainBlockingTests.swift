import Foundation
import Testing
@testable import RemoveDistractionsModels

@Suite("Domain blocking")
struct DomainBlockingTests {
    private let blocklist = BlocklistDocument(
        id: "workday",
        name: "Workday",
        targets: [
            .domain(DomainWebTarget(
                id: "reddit",
                displayName: "Reddit",
                domains: ["reddit.com", "redd.it"]
            )),
            .domain(DomainWebTarget(
                id: "youtube",
                displayName: "YouTube",
                domains: ["youtube.com"]
            )),
            .page(PageWebTarget(
                id: "youtube-shorts",
                displayName: "YouTube Shorts",
                urlPrefix: "https://www.youtube.com/shorts"
            )),
            .app(AppTarget(
                id: "slack",
                displayName: "Slack",
                bundleIds: BundleIds(macos: "com.tinyspeck.slackmacgap")
            )),
        ]
    )

    private func schedule(
        id: String = "weekday-focus",
        targetIds: [String] = ["reddit", "youtube", "youtube-shorts", "slack"],
        windows: [ScheduleWindow]
    ) -> ScheduleDocument {
        ScheduleDocument(
            id: id,
            name: "Focus",
            blocklistId: "workday",
            targetIds: targetIds,
            timeZone: "UTC",
            windows: windows
        )
    }

    @Test("Builder emits domain rules only for active schedules and selected targets")
    func builderActiveDomainRules() {
        // Monday 2026-03-02 10:00 UTC — inside 09:00–12:00.
        let now = Date(timeIntervalSince1970: 1_772_445_600)
        let active = schedule(windows: [
            ScheduleWindow(id: "am", daysOfWeek: [.mon], start: "09:00", end: "12:00"),
        ])
        let snapshot = DomainBlocking.buildSnapshot(
            blocklists: [blocklist],
            schedules: [active],
            now: now
        )

        #expect(Set(snapshot.rules.map(\.host)) == ["redd.it", "reddit.com", "youtube.com"])
        #expect(snapshot.rules.allSatisfy { $0.scheduleId == "weekday-focus" })
        #expect(snapshot.rules.contains { $0.host == "reddit.com" && $0.targetId == "reddit" })
        #expect(!snapshot.rules.contains { $0.targetId == "youtube-shorts" })
        #expect(!snapshot.rules.contains { $0.targetId == "slack" })
        #expect(snapshot.computedAt == now)
    }

    @Test("Builder skips inactive schedules and unselected domain targets")
    func builderInactiveOrUnselected() {
        let now = Date(timeIntervalSince1970: 1_772_445_600) // Mon 10:00 UTC
        let inactive = schedule(windows: [
            ScheduleWindow(id: "am", daysOfWeek: [.mon], start: "13:00", end: "18:00"),
        ])
        let selectedRedditOnly = schedule(
            targetIds: ["reddit"],
            windows: [
                ScheduleWindow(id: "am", daysOfWeek: [.mon], start: "09:00", end: "12:00"),
            ]
        )

        let empty = DomainBlocking.buildSnapshot(
            blocklists: [blocklist],
            schedules: [inactive],
            now: now
        )
        #expect(empty.rules.isEmpty)

        let redditOnly = DomainBlocking.buildSnapshot(
            blocklists: [blocklist],
            schedules: [selectedRedditOnly],
            now: now
        )
        #expect(Set(redditOnly.rules.map(\.host)) == ["redd.it", "reddit.com"])
        #expect(!redditOnly.rules.contains { $0.targetId == "youtube" })
    }

    @Test("Hostname suffix match covers subdomains without partial-label false positives")
    func hostnameSuffixMatch() {
        #expect(DomainBlocking.hostMatchesRule(host: "reddit.com", ruleHost: "reddit.com"))
        #expect(DomainBlocking.hostMatchesRule(host: "www.reddit.com", ruleHost: "reddit.com"))
        #expect(DomainBlocking.hostMatchesRule(host: "old.www.reddit.com", ruleHost: "reddit.com"))
        #expect(!DomainBlocking.hostMatchesRule(host: "notreddit.com", ruleHost: "reddit.com"))
        #expect(!DomainBlocking.hostMatchesRule(host: "com", ruleHost: "reddit.com"))
        #expect(DomainBlocking.hostMatchesRule(host: "Reddit.COM.", ruleHost: "reddit.com"))
    }

    @Test("Decision blocks matching hosts unless a live override covers the target")
    func decisionAllowBlockOverride() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let snapshot = DomainBlockingSnapshot(
            rules: [
                DomainBlockingRule(host: "reddit.com", targetId: "reddit", scheduleId: "weekday-focus"),
            ],
            computedAt: now
        )

        #expect(
            DomainBlocking.decide(snapshot: snapshot, overrides: [], host: "news.ycombinator.com", now: now)
                == .allow
        )

        if case .block(let rule) = DomainBlocking.decide(
            snapshot: snapshot,
            overrides: [],
            host: "www.reddit.com",
            now: now
        ) {
            #expect(rule.targetId == "reddit")
        } else {
            Issue.record("Expected block for www.reddit.com")
        }

        let liveOverride = HardUnlockOverride(
            scheduleId: "weekday-focus",
            targetIds: ["reddit"],
            expiresAt: now.addingTimeInterval(600),
            grantedAt: now.addingTimeInterval(-60),
            source: .inApp
        )
        #expect(
            DomainBlocking.decide(
                snapshot: snapshot,
                overrides: [liveOverride],
                host: "www.reddit.com",
                now: now
            ) == .allow
        )

        let expired = HardUnlockOverride(
            scheduleId: "weekday-focus",
            targetIds: ["reddit"],
            expiresAt: now.addingTimeInterval(-1),
            grantedAt: now.addingTimeInterval(-900),
            source: .inApp
        )
        if case .block = DomainBlocking.decide(
            snapshot: snapshot,
            overrides: [expired],
            host: "www.reddit.com",
            now: now
        ) {
            // expected
        } else {
            Issue.record("Expected block when override expired")
        }

        let otherTarget = HardUnlockOverride(
            scheduleId: "weekday-focus",
            targetIds: ["youtube"],
            expiresAt: now.addingTimeInterval(600),
            grantedAt: now,
            source: .inApp
        )
        if case .block = DomainBlocking.decide(
            snapshot: snapshot,
            overrides: [otherTarget],
            host: "www.reddit.com",
            now: now
        ) {
            // expected
        } else {
            Issue.record("Expected block when override covers a different target")
        }
    }
}
