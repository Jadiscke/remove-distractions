import Foundation

public enum HardUnlockValidation {
    public static let delaySecondsRange = 30 ... 300
    public static let graceSecondsRange = 60 ... 86_400
    public static let stepsCountRange = 10 ... 20_000
    public static let phraseMaxLength = 280

    public static func validate(_ document: HardUnlockPolicy) -> [ValidationIssue] {
        var errors: [ValidationIssue] = []

        if document.schemaVersion != 1 {
            errors.append(.init(path: "/schemaVersion", code: "schema"))
        }
        checkSlug(document.id, path: "/id", errors: &errors)
        checkDisplayName(document.name, path: "/name", errors: &errors)
        checkSlug(document.scheduleId, path: "/scheduleId", errors: &errors)

        if document.challenges.isEmpty {
            errors.append(.init(path: "/challenges", code: "schema"))
        }
        for (index, challenge) in document.challenges.enumerated() {
            validateChallenge(challenge, path: JSONPointer.append("/challenges", index), errors: &errors)
        }

        if !graceSecondsRange.contains(document.grace.seconds) {
            errors.append(.init(path: "/grace/seconds", code: "schema"))
        }

        return errors
    }

    private static func validateChallenge(
        _ challenge: HardUnlockChallenge,
        path: String,
        errors: inout [ValidationIssue]
    ) {
        switch challenge {
        case .delay(let seconds):
            if !delaySecondsRange.contains(seconds) {
                errors.append(.init(path: JSONPointer.append(path, "seconds"), code: "schema"))
            }
        case .typing(let phrase):
            checkPhrase(phrase, path: JSONPointer.append(path, "phrase"), errors: &errors)
        case .steps(let count):
            if !stepsCountRange.contains(count) {
                errors.append(.init(path: JSONPointer.append(path, "count"), code: "schema"))
            }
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

    private static func checkPhrase(_ value: String, path: String, errors: inout [ValidationIssue]) {
        if !Patterns.matches(value, pattern: Patterns.displayName, minLength: 1, maxLength: phraseMaxLength) {
            errors.append(.init(path: path, code: "schema"))
        }
    }
}
