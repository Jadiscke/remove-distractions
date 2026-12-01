import SwiftUI
import RemoveDistractionsModels
import RemoveDistractionsSync

@main
struct RemoveDistractionsMacApp: App {
    @State private var syncController = SyncController()

    var body: some Scene {
        WindowGroup {
            ContentView(syncController: syncController)
        }
        .commands {
            CommandGroup(replacing: .newItem) {}
        }
    }
}

struct ContentView: View {
    @Bindable var syncController: SyncController
    @Environment(\.scenePhase) private var scenePhase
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
                Text("Backend: \(syncController.backendLabel)")
                    .foregroundStyle(.secondary)
                if let last = syncController.state.lastSuccessfulSync {
                    Text("Last sync: \(last.formatted())")
                        .foregroundStyle(.secondary)
                }
                if let error = syncController.state.lastErrorDescription {
                    Text("Last error: \(error)")
                        .foregroundStyle(.red)
                }
            }

            Button {
                Task { await syncController.syncNow() }
            } label: {
                if syncController.isSyncing {
                    Text("Syncing…")
                } else {
                    Text("Sync Now")
                }
            }
            .disabled(syncController.isSyncing)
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
            await syncController.syncIfDue()
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            Task { await syncController.syncIfDue() }
        }
    }

    private var macPlaceholderNotes: String {
        """
        Placeholders (not implemented):
        • Network Extension content filter (NEFilterDataProvider) for domain blocking
        • App-blocking helper for bundleIds.macos while a schedule is active
        • Developer ID + notarized direct download for testing distribution
        • BG / NSBackgroundActivityScheduler for sync while suspended (TODO)
        """
    }

    private func loadBundledSampleName() -> String {
        let sample = BlocklistDocument(
            id: "workday",
            name: "Workday",
            targets: []
        )
        let issues = BlocklistValidation.validate(sample)
        return issues.isEmpty ? sample.name : "invalid sample"
    }
}
