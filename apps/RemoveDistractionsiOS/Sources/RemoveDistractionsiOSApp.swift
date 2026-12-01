import SwiftUI
import RemoveDistractionsModels
import RemoveDistractionsSync

#if canImport(FamilyControls)
import FamilyControls
#endif

@main
struct RemoveDistractionsiOSApp: App {
    @State private var syncController = SyncController()

    var body: some Scene {
        WindowGroup {
            ContentView(syncController: syncController)
        }
    }
}

struct ContentView: View {
    @Bindable var syncController: SyncController
    @Environment(\.scenePhase) private var scenePhase
    @State private var authorizationNote = "Screen Time authorization not requested yet."
    @State private var sampleScheduleName = "—"

    var body: some View {
        NavigationStack {
            Form {
                Section("Remove Distractions") {
                    Text("iOS scaffold — ManagedSettings / DeviceActivity / shields land later.")
                        .foregroundStyle(.secondary)
                    Text("Shared models sample: \(sampleScheduleName)")
                }

                Section("Screen Time") {
                    Text(authorizationNote)
                        .foregroundStyle(.secondary)
                    Button("Request FamilyControls access (placeholder)") {
                        requestFamilyControlsAccess()
                    }
                    Text(screenTimeNotes)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Sync") {
                    Text("iCloud Drive files · auto ≥ once/day · manual button")
                        .foregroundStyle(.secondary)
                    Text("Backend: \(syncController.backendLabel)")
                        .foregroundStyle(.secondary)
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
                    if let last = syncController.state.lastSuccessfulSync {
                        Text("Last sync: \(last.formatted())")
                            .foregroundStyle(.secondary)
                    }
                    if let error = syncController.state.lastErrorDescription {
                        Text("Last error: \(error)")
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Remove Distractions")
        }
        .task {
            sampleScheduleName = loadBundledSampleName()
            // TODO: SyncController.registerBackgroundTasks() / BGAppRefreshTask for opportunistic daily sync.
            await syncController.syncIfDue()
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            Task { await syncController.syncIfDue() }
        }
    }

    private var screenTimeNotes: String {
        """
        Capability placeholders:
        • Family Controls (request managed entitlement before TestFlight/App Store)
        • Managed Settings / Device Activity / Shield extensions — not wired yet
        Local personal-team installs can explore UI; full Family Controls distribution needs the paid Apple Developer Program. See docs/local-testing.md.
        """
    }

    private func requestFamilyControlsAccess() {
        #if canImport(FamilyControls)
        Task {
            do {
                try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
                authorizationNote = "FamilyControls authorization requested (.individual)."
            } catch {
                authorizationNote = "Authorization failed or unavailable in this build: \(error.localizedDescription)"
            }
        }
        #else
        authorizationNote = "FamilyControls framework not available on this SDK/target."
        #endif
    }

    private func loadBundledSampleName() -> String {
        let sample = ScheduleDocument(
            id: "weekday-focus",
            name: "Weekday Focus",
            blocklistId: "workday",
            targetIds: ["instagram"],
            timeZone: "America/Sao_Paulo",
            windows: [
                ScheduleWindow(id: "morning", daysOfWeek: [.mon], start: "09:00", end: "12:00")
            ]
        )
        let issues = ScheduleValidation.validate(sample)
        return issues.isEmpty ? sample.name : "invalid sample"
    }
}
