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
    @State private var domainBlockingNote: String = "Domain-blocking snapshot not published yet."

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Remove Distracted")
                .font(.largeTitle.weight(.semibold))
            Text("Mac host — publishes active domain rules to the content filter via App Group.")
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
                Text(domainBlockingNote)
                    .foregroundStyle(.secondary)
            }

            Button {
                Task {
                    await syncController.syncNow()
                    publishDomainBlocking()
                }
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
                Button("Request system extension activation") {
                    contentFilterInstaller.requestActivation()
                }
                Button("Configure NEFilterManager") {
                    Task { await contentFilterInstaller.configureFilterManager() }
                }
            }

            Text(macNotes)
                .font(.caption)
                .foregroundStyle(.secondary)
                .textSelection(.enabled)
        }
        .padding(24)
        .frame(minWidth: 480, minHeight: 360)
        .task {
            sampleBlocklistName = loadBundledSampleName()
            await syncController.syncIfDue()
            publishDomainBlocking()
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            Task {
                await syncController.syncIfDue()
                publishDomainBlocking()
            }
        }
        .onChange(of: syncController.lastSnapshot?.syncedAt) { _, _ in
            publishDomainBlocking()
        }
    }

    private var macNotes: String {
        """
        Domain blocking:
        • After sync, host writes DomainBlockingSnapshot to App Group group.app.removedistracted
        • ContentFilterExtension drops matching socket flows; BlockPage.html is remediation map key “block”
        • Hard-unlock overrides in the App Group are honored when present (challenge UI later)
        • App-blocking helper still later
        Notarized path (paid Developer ID): sign app + system extension → notarytool submit → staple → approve in System Settings → Configure NEFilterManager. See docs/local-testing.md.
        """
    }

    private func publishDomainBlocking() {
        guard let snapshot = syncController.lastSnapshot else {
            domainBlockingNote = "No sync snapshot yet — domain rules not published."
            return
        }
        domainBlockingNote = DomainBlockingPublisher.publish(from: snapshot)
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
