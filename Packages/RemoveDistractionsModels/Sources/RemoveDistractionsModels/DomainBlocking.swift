import Foundation

/// One host that should be blocked while a schedule is active.
public struct DomainBlockingRule: Codable, Equatable, Sendable {
    public var host: String
    public var targetId: String
    public var scheduleId: String

    public init(host: String, targetId: String, scheduleId: String) {
        self.host = host
        self.targetId = targetId
        self.scheduleId = scheduleId
    }
}

/// Flattened domain rules published by the host for the content filter to enforce.
public struct DomainBlockingSnapshot: Codable, Equatable, Sendable {
    public var rules: [DomainBlockingRule]
    public var computedAt: Date

    public init(rules: [DomainBlockingRule], computedAt: Date) {
        self.rules = rules
        self.computedAt = computedAt
    }
}

public enum DomainBlockingDecision: Equatable, Sendable {
    case allow
    case block(rule: DomainBlockingRule)
}

public enum DomainBlocking {
    /// Builds active domain rules from synced documents. Page `urlPrefix` targets are out of scope.
    public static func buildSnapshot(
        blocklists: [BlocklistDocument],
        schedules: [ScheduleDocument],
        now: Date = Date()
    ) -> DomainBlockingSnapshot {
        let blocklistById = Dictionary(uniqueKeysWithValues: blocklists.map { ($0.id, $0) })
        var rules: [DomainBlockingRule] = []

        for schedule in schedules where ScheduleValidation.isActive(schedule, at: now) {
            guard let blocklist = blocklistById[schedule.blocklistId] else { continue }
            let activeTargetIds = Set(schedule.targetIds)

            for target in blocklist.targets {
                guard activeTargetIds.contains(target.id) else { continue }
                guard case .domain(let domainTarget) = target else { continue }
                for domain in domainTarget.domains {
                    let host = normalizeHost(domain)
                    guard !host.isEmpty else { continue }
                    rules.append(
                        DomainBlockingRule(
                            host: host,
                            targetId: domainTarget.id,
                            scheduleId: schedule.id
                        )
                    )
                }
            }
        }

        rules.sort {
            if $0.host != $1.host { return $0.host < $1.host }
            if $0.targetId != $1.targetId { return $0.targetId < $1.targetId }
            return $0.scheduleId < $1.scheduleId
        }

        return DomainBlockingSnapshot(rules: rules, computedAt: now)
    }

    /// Hostname suffix match: `reddit.com` covers `www.reddit.com` and itself, not `notreddit.com`.
    public static func hostMatchesRule(host: String, ruleHost: String) -> Bool {
        let candidate = normalizeHost(host)
        let pattern = normalizeHost(ruleHost)
        guard !candidate.isEmpty, !pattern.isEmpty else { return false }
        if candidate == pattern { return true }
        return candidate.hasSuffix("." + pattern)
    }

    /// Allow when no rule matches, or a non-expired override covers the matched rule's `targetId`.
    public static func decide(
        snapshot: DomainBlockingSnapshot,
        overrides: [HardUnlockOverride],
        host: String,
        now: Date = Date()
    ) -> DomainBlockingDecision {
        let matches = snapshot.rules.filter { hostMatchesRule(host: host, ruleHost: $0.host) }
        guard let rule = matches.first else { return .allow }

        let unlocked = overrides.contains { override in
            now < override.expiresAt && override.targetIds.contains(rule.targetId)
        }
        if unlocked { return .allow }
        return .block(rule: rule)
    }

    public static func normalizeHost(_ raw: String) -> String {
        var host = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if host.hasPrefix("http://") || host.hasPrefix("https://"),
           let url = URL(string: host),
           let urlHost = url.host
        {
            host = urlHost.lowercased()
        }
        if let slash = host.firstIndex(of: "/") {
            host = String(host[..<slash])
        }
        if let colon = host.firstIndex(of: ":"), host[colon...].dropFirst().allSatisfy(\.isNumber) {
            host = String(host[..<colon])
        }
        while host.hasSuffix(".") {
            host.removeLast()
        }
        return host
    }
}
