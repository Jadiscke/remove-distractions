import Foundation
import NetworkExtension
import SystemExtensions
import os.log

private let log = Logger(subsystem: "app.removedistracted.mac", category: "ContentFilter")

/// Host-app wiring for activating the content-filter system extension.
/// Stub only: request APIs are present; no production install / filter config yet.
@MainActor
final class ContentFilterInstaller: NSObject, ObservableObject {
    @Published private(set) var statusNote =
        "Content filter system extension not requested yet."

    private let extensionBundleIdentifier = "app.removedistracted.mac.contentfilter"

    /// Ask macOS to activate the embedded system extension (Developer ID / notarized path).
    func requestActivation() {
        let request = OSSystemExtensionRequest.activationRequest(
            forExtensionWithIdentifier: extensionBundleIdentifier,
            queue: .main
        )
        request.delegate = self
        OSSystemExtensionManager.shared.submitRequest(request)
        statusNote = "Submitted OSSystemExtensionRequest for \(extensionBundleIdentifier)."
        log.info("Submitted system extension activation request")
    }

    /// Placeholder for loading an `NEFilterManager` configuration after the extension is approved.
    func configureFilterManagerPlaceholder() async {
        // Real flow (later):
        // 1. Wait until System Settings shows the extension as allowed.
        // 2. NEFilterManager.shared().loadFromPreferences
        // 3. Attach providerConfiguration pointing at the system extension
        // 4. enable + saveToPreferences
        // 5. Honor schedule + hard-unlock overrides before drop/remediate
        statusNote = "Filter manager configuration is a stub — no preferences written."
    }
}

extension ContentFilterInstaller: OSSystemExtensionRequestDelegate {
    nonisolated func request(
        _ request: OSSystemExtensionRequest,
        didFinishWithResult result: OSSystemExtensionRequest.Result
    ) {
        Task { @MainActor in
            statusNote = "System extension request finished: \(String(describing: result))."
        }
    }

    nonisolated func request(
        _ request: OSSystemExtensionRequest,
        didFailWithError error: Error
    ) {
        Task { @MainActor in
            statusNote = "System extension request failed: \(error.localizedDescription)"
        }
    }

    nonisolated func requestNeedsUserApproval(_ request: OSSystemExtensionRequest) {
        Task { @MainActor in
            statusNote =
                "Approve the extension in System Settings → Network (or Privacy & Security)."
        }
    }

    nonisolated func request(
        _ request: OSSystemExtensionRequest,
        actionForReplacingExtension existing: OSSystemExtensionProperties,
        withExtension extension: OSSystemExtensionProperties
    ) -> OSSystemExtensionRequest.ReplacementAction {
        .replace
    }
}
