import Foundation

/// Bundled custom block-page resource for browser remediation.
/// macOS content filters use `NEFilterDataProvider` only (`NEFilterControlProvider` is unavailable).
enum BlockPage {
    static var resourceURL: URL? {
        Bundle.main.url(forResource: "BlockPage", withExtension: "html")
    }
}
