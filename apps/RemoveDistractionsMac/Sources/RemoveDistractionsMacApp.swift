import SwiftUI
import RemoveDistractionsModels

@main
struct RemoveDistractionsMacApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .commands {
            CommandGroup(replacing: .newItem) {}
        }
    }
}

struct ContentView: View {
    @State private var lastManualSync: Date?
    @State private var sampleBlocklistName: String = "—"

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Remove Distractions")
                .font(.largeTitle.weight(.semibold))
            Text("Mac scaffold — content filter system extension and app helper land later.")
                .foregroundStyle(.secondary)

            Group {
                Text("Shared models: \(sampleBlocklistName)")
                Text("Sync: iCloud Drive (auto ≥ once/day + manual). No custom server.")
                    .foregroundStyle(.secondary)
                if let lastManualSync {
                    Text("Last manual sync: \(lastManualSync.formatted())")
                        .foregroundStyle(.secondary)
                }
            }

            Button("Sync Now") {
                lastManualSync = Date()
            }
            .keyboardShortcut("r", modifiers: [.command])

            Text(macPlaceholderNotes)
                .font(.caption)
                .foregroundStyle(.secondary)
                .textSelection(.enabled)
        }
        .padding(24)
        .frame(minWidth: 480, minHeight: 320)
        .task {
            sampleBlocklistName = loadBundledSampleName()
        }
    }

    private var macPlaceholderNotes: String {
        """
        Placeholders (not implemented):
        • Network Extension content filter (NEFilterDataProvider) for domain blocking
        • App-blocking helper for bundleIds.macos while a schedule is active
        • Developer ID + notarized direct download for testing distribution
        """
    }

    private func loadBundledSampleName() -> String {
        // Apps will load JSON from iCloud Drive; this only proves the package link.
        let sample = BlocklistDocument(
            id: "workday",
            name: "Workday",
            targets: []
        )
        let issues = BlocklistValidation.validate(sample)
        return issues.isEmpty ? sample.name : "invalid sample"
    }
}
