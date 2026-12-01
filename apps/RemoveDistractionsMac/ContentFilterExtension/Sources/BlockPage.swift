import Foundation

/// Bundled custom block-page resource for later remediation / unlock deep links.
/// macOS content filters use `NEFilterDataProvider` only (`NEFilterControlProvider` is unavailable).
enum BlockPage {
    static var resourceURL: URL? {
        Bundle.main.url(forResource: "BlockPage", withExtension: "html")
    }
}
