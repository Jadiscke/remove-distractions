import NetworkExtension

/// Stub content-filter data provider. Always allows flows.
/// Real host matching, schedule checks, and hard-unlock overrides land later.
final class FilterDataProvider: NEFilterDataProvider {
    override func startFilter(completionHandler: @escaping (Error?) -> Void) {
        completionHandler(nil)
    }

    override func stopFilter(
        with reason: NEProviderStopReason,
        completionHandler: @escaping () -> Void
    ) {
        completionHandler()
    }

    override func handleNewFlow(_ flow: NEFilterFlow) -> NEFilterNewFlowVerdict {
        _ = flow
        return .allow()
    }
}
