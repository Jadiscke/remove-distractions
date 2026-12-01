import Foundation
import NetworkExtension
import RemoveDistractionsModels
import os.log

private let log = Logger(subsystem: "app.removedistracted.mac.contentfilter", category: "Filter")

/// Content-filter data provider. Blocks hosts from the App Group domain-blocking snapshot,
/// honoring non-expired hard-unlock overrides when present.
///
/// macOS exposes socket flows only (`NEFilterBrowserFlow` / `.remediate` are unavailable).
/// Matching hosts are dropped. The host still configures remediation map key `block` →
/// `BlockPage.html` for the system extension configuration.
final class FilterDataProvider: NEFilterDataProvider {
    private var snapshot = DomainBlockingSnapshot(rules: [], computedAt: .distantPast)
    private var overrides: [HardUnlockOverride] = []

    override func startFilter(completionHandler: @escaping (Error?) -> Void) {
        reloadFromStore()
        completionHandler(nil)
    }

    override func stopFilter(
        with reason: NEProviderStopReason,
        completionHandler: @escaping () -> Void
    ) {
        completionHandler()
    }

    override func handleNewFlow(_ flow: NEFilterFlow) -> NEFilterNewFlowVerdict {
        reloadFromStore()

        guard let host = hostname(from: flow) else {
            return .allow()
        }

        switch DomainBlocking.decide(
            snapshot: snapshot,
            overrides: overrides,
            host: host,
            now: Date()
        ) {
        case .allow:
            return .allow()
        case .block(let rule):
            log.info(
                "Dropping \(host, privacy: .public) (target \(rule.targetId, privacy: .public), schedule \(rule.scheduleId, privacy: .public))"
            )
            return .drop()
        }
    }

    private func reloadFromStore() {
        do {
            if let loaded = try DomainBlockingStore.readSnapshot() {
                snapshot = loaded
            }
        } catch {
            log.error("Failed to read domain-blocking snapshot: \(error.localizedDescription, privacy: .public)")
        }

        do {
            overrides = try DomainBlockingStore.readOverrides()
        } catch {
            log.error("Failed to read hard-unlock overrides: \(error.localizedDescription, privacy: .public)")
            overrides = []
        }
    }

    private func hostname(from flow: NEFilterFlow) -> String? {
        if let socket = flow as? NEFilterSocketFlow {
            if let host = socket.remoteHostname, !host.isEmpty {
                return DomainBlocking.normalizeHost(host)
            }
            if let endpoint = socket.remoteEndpoint as? NWHostEndpoint {
                return DomainBlocking.normalizeHost(endpoint.hostname)
            }
        }

        if let url = flow.url, let host = url.host, !host.isEmpty {
            return DomainBlocking.normalizeHost(host)
        }
        return nil
    }
}
