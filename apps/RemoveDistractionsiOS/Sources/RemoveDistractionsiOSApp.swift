import SwiftUI
import RemoveDistractionsModels

#if canImport(FamilyControls)
import FamilyControls
#endif

@main
struct RemoveDistractionsiOSApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @State private var authorizationNote = "Screen Time authorization not requested yet."
    @State private var lastManualSync: Date?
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
                    Button("Sync Now") {
                        lastManualSync = Date()
                    }
                    if let lastManualSync {
                        Text("Last manual sync: \(lastManualSync.formatted())")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Remove Distractions")
        }
        .task {
            sampleScheduleName = loadBundledSampleName()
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
