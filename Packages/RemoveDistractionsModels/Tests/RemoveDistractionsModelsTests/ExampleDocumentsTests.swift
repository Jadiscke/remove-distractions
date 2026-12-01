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
