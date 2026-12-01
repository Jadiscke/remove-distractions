import Foundation

public enum BlocklistValidation {
    public static func validate(_ document: BlocklistDocument) -> [ValidationIssue] {
        var errors: [ValidationIssue] = []

        if document.schemaVersion != 1 {
            errors.append(.init(path: "/schemaVersion", code: "schema"))
        }
        checkSlug(document.id, path: "/id", errors: &errors)
        checkDisplayName(document.name, path: "/name", errors: &errors)

        var seenTargetIDs = Set<String>()
        var seenIOS = Set<String>()
        var seenMacOS = Set<String>()

        for (index, target) in document.targets.enumerated() {
            let path = JSONPointer.append("/targets", index)
            validateTarget(
                target,
                path: path,
                seenTargetIDs: &seenTargetIDs,
                seenIOS: &seenIOS,
                seenMacOS: &seenMacOS,
                errors: &errors
            )
        }

        return errors
    }

    private static func validateTarget(
        _ target: BlocklistTarget,
        path: String,
        seenTargetIDs: inout Set<String>,
        seenIOS: inout Set<String>,
        seenMacOS: inout Set<String>,
        errors: inout [ValidationIssue]
    ) {
        let id = target.id
        checkSlug(id, path: JSONPointer.append(path, "id"), errors: &errors)
        if !seenTargetIDs.insert(id).inserted {
            errors.append(.init(path: JSONPointer.append(path, "id"), code: "duplicate-id"))
        }
        checkDisplayName(target.displayName, path: JSONPointer.append(path, "displayName"), errors: &errors)

        switch target {
        case .app(let app):
            validateBundleIds(
                app.bundleIds,
                path: JSONPointer.append(path, "bundleIds"),
                seenIOS: &seenIOS,
                seenMacOS: &seenMacOS,
                errors: &errors
            )
        case .domain(let domain):
            if domain.domains.isEmpty {
                errors.append(.init(path: JSONPointer.append(path, "domains"), code: "schema"))
            }
            for (i, host) in domain.domains.enumerated() {
                checkDomain(host, path: JSONPointer.append(JSONPointer.append(path, "domains"), i), errors: &errors)
            }
        case .page(let page):
            checkURLPrefix(page.urlPrefix, path: JSONPointer.append(path, "urlPrefix"), errors: &errors)
        }
    }

    private static func validateBundleIds(
        _ bundleIds: BundleIds,
        path: String,
        seenIOS: inout Set<String>,
        seenMacOS: inout Set<String>,
        errors: inout [ValidationIssue]
    ) {
        var count = 0
        if let ios = bundleIds.ios {
            count += 1
            checkBundleID(ios, path: JSONPointer.append(path, "ios"), errors: &errors)
            if !seenIOS.insert(ios).inserted {
                errors.append(.init(path: JSONPointer.append(path, "ios"), code: "duplicate-bundle-id"))
            }
        }
        if let macos = bundleIds.macos {
            count += 1
            checkBundleID(macos, path: JSONPointer.append(path, "macos"), errors: &errors)
            if !seenMacOS.insert(macos).inserted {
                errors.append(.init(path: JSONPointer.append(path, "macos"), code: "duplicate-bundle-id"))
            }
        }
        if count < 1 {
            errors.append(.init(path: path, code: "schema"))
        }
    }

    private static func checkSlug(_ value: String, path: String, errors: inout [ValidationIssue]) {
        if !Patterns.matches(value, pattern: Patterns.slug, minLength: 1, maxLength: 64) {
            errors.append(.init(path: path, code: "schema"))
        }
    }

    private static func checkDisplayName(_ value: String, path: String, errors: inout [ValidationIssue]) {
        if !Patterns.matches(value, pattern: Patterns.displayName, minLength: 1, maxLength: 80) {
            errors.append(.init(path: path, code: "schema"))
        }
    }

    private static func checkBundleID(_ value: String, path: String, errors: inout [ValidationIssue]) {
        if !Patterns.matches(value, pattern: Patterns.bundleID, minLength: 3, maxLength: 255) {
            errors.append(.init(path: path, code: "schema"))
        }
    }

    private static func checkDomain(_ value: String, path: String, errors: inout [ValidationIssue]) {
        if !Patterns.matches(value, pattern: Patterns.domain, minLength: 4, maxLength: 253) {
            errors.append(.init(path: path, code: "schema"))
        }
    }

    private static func checkURLPrefix(_ value: String, path: String, errors: inout [ValidationIssue]) {
        if !Patterns.matches(value, pattern: Patterns.urlPrefix, minLength: 10, maxLength: 2048) {
            errors.append(.init(path: path, code: "schema"))
        }
    }
}
