import SwiftUI
import RemoveDistractionsModels
import RemoveDistractionsSync

@main
struct RemoveDistractionsMacApp: App {
    @State private var syncController = SyncController()
    @StateObject private var contentFilterInstaller = ContentFilterInstaller()

    var body: some Scene {
        WindowGroup {
            ContentView(
                syncController: syncController,
                contentFilterInstaller: contentFilterInstaller
            )
        }
        .commands {
            CommandGroup(replacing: .newItem) {}
        }
    }
}

struct ContentView: View {
    @Bindable var syncController: SyncController
    @ObservedObject var contentFilterInstaller: ContentFilterInstaller
    @Environment(\.scenePhase) private var scenePhase
    @State private var sampleBlocklistName: String = "—"

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Remove Distractions")
                .font(.largeTitle.weight(.semibold))
            Text("Mac scaffold — content filter system extension stub (no real blocking yet).")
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

            Group {
                Text("Content filter")
                    .font(.headline)
                Text(contentFilterInstaller.statusNote)
                    .foregroundStyle(.secondary)
                Button("Request system extension activation (stub)") {
                    contentFilterInstaller.requestActivation()
                }
                Button("Configure NEFilterManager (stub)") {
                    Task { await contentFilterInstaller.configureFilterManagerPlaceholder() }
                }
            }

            Text(macPlaceholderNotes)
                .font(.caption)
                .foregroundStyle(.secondary)
                .textSelection(.enabled)
        }
        .padding(24)
        .frame(minWidth: 480, minHeight: 360)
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
        Stub targets:
        • ContentFilterExtension (NEFilterDataProvider) — always allows
        • BlockPage.html placeholder for custom remediation UI
        • App-blocking helper still later
        Notarized path (paid Developer ID): sign app + system extension → notarytool submit → staple → user approves in System Settings. See docs/local-testing.md.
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
