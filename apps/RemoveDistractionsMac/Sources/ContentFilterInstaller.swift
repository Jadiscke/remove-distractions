import Foundation
import NetworkExtension
import SystemExtensions
import os.log

private let log = Logger(subsystem: "app.removedistracted.mac", category: "ContentFilter")

/// Host-app wiring for activating the content-filter system extension and saving filter prefs.
@MainActor
final class ContentFilterInstaller: NSObject, ObservableObject {
    @Published private(set) var statusNote =
        "Content filter system extension not requested yet."

    private let extensionBundleIdentifier = "app.removedistracted.mac.contentfilter"
    /// Remediation map key reserved for BlockPage.html. macOS has no remediationMap API;
    /// the HTML stays bundled in the system extension for the documented `block` key.
    private let remediationMapKey = "block"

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

    /// Load, configure, enable, and save `NEFilterManager` for the embedded system extension.
    ///
    /// macOS content filters use **socket** filtering only (`filterBrowsers` and remediationMap
    /// are unavailable). The provider is the activated system extension
    /// `app.removedistracted.mac.contentfilter`. BlockPage.html remains the remediation asset
    /// for key `block`.
    func configureFilterManager() async {
        let manager = NEFilterManager.shared()
        do {
            try await manager.loadFromPreferences()
        } catch {
            statusNote = "Failed to load filter preferences: \(error.localizedDescription)"
            log.error("loadFromPreferences failed: \(error.localizedDescription, privacy: .public)")
            return
        }

        let configuration = manager.providerConfiguration ?? NEFilterProviderConfiguration()
        configuration.filterSockets = true
        configuration.username = "Remove Distracted"
        configuration.organization = "Remove Distracted"
        configuration.vendorConfiguration = [
            "providerBundleIdentifier": extensionBundleIdentifier,
            "remediationMapKey": remediationMapKey,
            "blockPageResource": "BlockPage.html",
        ]

        manager.providerConfiguration = configuration
        manager.localizedDescription = "Remove Distracted Domain Filter"
        manager.grade = .firewall
        manager.isEnabled = true

        do {
            try await manager.saveToPreferences()
            statusNote =
                "Filter preferences saved (filterSockets → \(extensionBundleIdentifier); remediation key “\(remediationMapKey)” / BlockPage.html noted in vendorConfiguration)."
            log.info("Saved NEFilterManager preferences")
        } catch {
            statusNote = "Failed to save filter preferences: \(error.localizedDescription)"
            log.error("saveToPreferences failed: \(error.localizedDescription, privacy: .public)")
        }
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
