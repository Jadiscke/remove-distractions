import Foundation

public enum ScheduleValidation {
    public static func validate(_ document: ScheduleDocument) -> [ValidationIssue] {
        var errors: [ValidationIssue] = []

        if document.schemaVersion != 1 {
            errors.append(.init(path: "/schemaVersion", code: "schema"))
        }
        checkSlug(document.id, path: "/id", errors: &errors)
        checkDisplayName(document.name, path: "/name", errors: &errors)
        checkSlug(document.blocklistId, path: "/blocklistId", errors: &errors)
        checkTimeZone(document.timeZone, path: "/timeZone", errors: &errors)

        if document.targetIds.isEmpty {
            errors.append(.init(path: "/targetIds", code: "schema"))
        }
        var seenTargets = Set<String>()
        for (index, id) in document.targetIds.enumerated() {
            let path = JSONPointer.append("/targetIds", index)
            checkSlug(id, path: path, errors: &errors)
            if !seenTargets.insert(id).inserted {
                errors.append(.init(path: path, code: "duplicate-target-id"))
            }
        }

        if document.windows.isEmpty {
            errors.append(.init(path: "/windows", code: "schema"))
        }
        var seenWindows = Set<String>()
        for (index, window) in document.windows.enumerated() {
            let path = JSONPointer.append("/windows", index)
            checkSlug(window.id, path: JSONPointer.append(path, "id"), errors: &errors)
            if !seenWindows.insert(window.id).inserted {
                errors.append(.init(path: JSONPointer.append(path, "id"), code: "duplicate-id"))
            }
            validateWindow(window, path: path, errors: &errors)
        }

        return errors
    }

    /// Whether any window covers `date` in the schedule's IANA time zone.
    public static func isActive(_ document: ScheduleDocument, at date: Date = Date()) -> Bool {
        guard let zone = TimeZone(identifier: document.timeZone) else { return false }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        let weekday = calendar.component(.weekday, from: date) - 1 // 0=Sun … 6=Sat
        let minutes =
            calendar.component(.hour, from: date) * 60 + calendar.component(.minute, from: date)

        for window in document.windows {
            guard
                let start = minutesSinceMidnight(window.start),
                let end = minutesSinceMidnight(window.end),
                start != end
            else { continue }

            let startDays = Set(window.daysOfWeek.map(\.weekdayIndex))
            if start < end {
                if startDays.contains(weekday), minutes >= start, minutes < end {
                    return true
                }
            } else {
                let previous = (weekday + 6) % 7
                if startDays.contains(weekday), minutes >= start {
                    return true
                }
                if startDays.contains(previous), minutes < end {
                    return true
                }
            }
        }
        return false
    }

    private static func validateWindow(
        _ window: ScheduleWindow,
        path: String,
        errors: inout [ValidationIssue]
    ) {
        if window.daysOfWeek.isEmpty {
            errors.append(.init(path: JSONPointer.append(path, "daysOfWeek"), code: "schema"))
        }
        var seenDays = Set<DayOfWeek>()
        for (index, day) in window.daysOfWeek.enumerated() {
            if !seenDays.insert(day).inserted {
                errors.append(
                    .init(path: JSONPointer.append(JSONPointer.append(path, "daysOfWeek"), index), code: "duplicate-day")
                )
            }
        }
        checkClock(window.start, path: JSONPointer.append(path, "start"), errors: &errors)
        checkClock(window.end, path: JSONPointer.append(path, "end"), errors: &errors)
        if window.start == window.end,
           Patterns.matches(window.start, pattern: Patterns.clockTime, minLength: 5, maxLength: 5)
        {
            errors.append(.init(path: JSONPointer.append(path, "end"), code: "schema"))
        }
    }

    private static func minutesSinceMidnight(_ clock: String) -> Int? {
        guard Patterns.matches(clock, pattern: Patterns.clockTime, minLength: 5, maxLength: 5) else {
            return nil
        }
        let hours = Int(clock.prefix(2)) ?? 0
        let minutes = Int(clock.suffix(2)) ?? 0
        return hours * 60 + minutes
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

    private static func checkClock(_ value: String, path: String, errors: inout [ValidationIssue]) {
        if !Patterns.matches(value, pattern: Patterns.clockTime, minLength: 5, maxLength: 5) {
            errors.append(.init(path: path, code: "schema"))
        }
    }

    private static func checkTimeZone(_ value: String, path: String, errors: inout [ValidationIssue]) {
        guard value.count >= 1, value.count <= 64, TimeZone(identifier: value) != nil else {
            errors.append(.init(path: path, code: "schema"))
            return
        }
    }
}
