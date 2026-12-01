import Foundation
import Testing
@testable import RemoveDistractionsModels

@Suite("Example JSON documents")
struct ExampleDocumentsTests {
    @Test("Decodes and validates workday.blocklist.json")
    func workdayBlocklist() throws {
        let data = try exampleData("workday.blocklist.json")
        let document = try DocumentCodec.decodeBlocklist(from: data)
        #expect(document.id == "workday")
        #expect(document.targets.count == 5)
        #expect(BlocklistValidation.validate(document).isEmpty)

        if case .app(let slack) = document.targets[1] {
            #expect(slack.bundleIds.ios == "com.tinyspeck.chatlyio")
            #expect(slack.bundleIds.macos == "com.tinyspeck.slackmacgap")
        } else {
            Issue.record("Expected slack app target at index 1")
        }
    }

    @Test("Decodes and validates weekday-focus.schedule.json")
    func weekdayFocusSchedule() throws {
        let data = try exampleData("weekday-focus.schedule.json")
        let document = try DocumentCodec.decodeSchedule(from: data)
        #expect(document.id == "weekday-focus")
        #expect(document.blocklistId == "workday")
        #expect(document.windows.count == 2)
        #expect(ScheduleValidation.validate(document).isEmpty)
    }

    @Test("Decodes and validates weekday-focus.hard-unlock.json")
    func weekdayFocusHardUnlock() throws {
        let data = try exampleData("weekday-focus.hard-unlock.json")
        let document = try DocumentCodec.decodeHardUnlock(from: data)
        #expect(document.id == "weekday-focus-unlock")
        #expect(document.scheduleId == "weekday-focus")
        #expect(document.challenges.count == 2)
        #expect(document.grace.seconds == 900)
        #expect(HardUnlockValidation.validate(document).isEmpty)

        if case .delay(let seconds) = document.challenges[0] {
            #expect(seconds == 60)
        } else {
            Issue.record("Expected delay challenge at index 0")
        }
        if case .typing(let phrase) = document.challenges[1] {
            #expect(phrase.contains("{app}"))
        } else {
            Issue.record("Expected typing challenge at index 1")
        }
    }

    @Test("Built-in hard unlock defaults validate")
    func builtInHardUnlockDefaults() {
        let document = HardUnlockPolicy.builtInDefault(scheduleId: "weekday-focus")
        #expect(HardUnlockValidation.validate(document).isEmpty)
        #expect(document.challenges.map(\.kind) == ["delay", "typing"])
        let expires = HardUnlockRuntime.overrideExpires(
            grantedAt: Date(timeIntervalSince1970: 1_772_470_200),
            graceSeconds: document.grace.seconds
        )
        #expect(expires.timeIntervalSince1970 == 1_772_471_100)
    }

    @Test("findOverlaps reports intersecting schedule windows")
    func scheduleOverlaps() {
        let morning = ScheduleDocument(
            id: "morning-focus",
            name: "Morning",
            blocklistId: "workday",
            targetIds: ["instagram"],
            timeZone: "UTC",
            windows: [
                ScheduleWindow(id: "am", daysOfWeek: [.mon], start: "09:00", end: "12:00"),
            ]
        )
        let deepWork = ScheduleDocument(
            id: "deep-work",
            name: "Deep work",
            blocklistId: "workday",
            targetIds: ["slack"],
            timeZone: "UTC",
            windows: [
                ScheduleWindow(id: "mid", daysOfWeek: [.mon], start: "11:00", end: "13:00"),
            ]
        )
        let afternoon = ScheduleDocument(
            id: "afternoon-focus",
            name: "Afternoon",
            blocklistId: "workday",
            targetIds: ["reddit"],
            timeZone: "UTC",
            windows: [
                ScheduleWindow(id: "pm", daysOfWeek: [.mon], start: "12:00", end: "15:00"),
            ]
        )
        let hits = ScheduleValidation.findOverlaps([morning, deepWork])
        #expect(hits.count == 1)
        #expect(hits[0].leftId == "deep-work")
        #expect(hits[0].rightId == "morning-focus")
        #expect(ScheduleValidation.findOverlaps([morning, afternoon]).isEmpty)
    }

    private func exampleData(_ name: String) throws -> Data {
        let testsFile = URL(fileURLWithPath: #filePath)
        // .../Packages/RemoveDistractionsModels/Tests/RemoveDistractionsModelsTests/ThisFile.swift
        let repoRoot = testsFile
            .deletingLastPathComponent() // RemoveDistractionsModelsTests
            .deletingLastPathComponent() // Tests
            .deletingLastPathComponent() // RemoveDistractionsModels
            .deletingLastPathComponent() // Packages
            .deletingLastPathComponent() // repo root
        let url = repoRoot.appendingPathComponent("examples").appendingPathComponent(name)
        return try Data(contentsOf: url)
    }
}
