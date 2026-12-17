import Foundation

struct UsageWindow {
    let usedPercent: Int
    let remainingPercent: Int
    let durationMinutes: Int?
    let resetsAt: Date?

    init?(json: [String: Any]) {
        guard let used = json["usedPercent"] as? NSNumber else { return nil }
        usedPercent = min(100, max(0, used.intValue))
        remainingPercent = 100 - usedPercent
        durationMinutes = (json["windowDurationMins"] as? NSNumber)?.intValue
        if let seconds = (json["resetsAt"] as? NSNumber)?.doubleValue, seconds > 0 {
            resetsAt = Date(timeIntervalSince1970: seconds)
        } else { resetsAt = nil }
    }

    func countdown(now: Date = Date()) -> String {
        guard let resetsAt else { return "TIME N/A" }
        let seconds = Int(resetsAt.timeIntervalSince(now))
        if seconds <= 0 { return "RESET DUE" }
        let minutes = (seconds + 59) / 60
        if minutes >= 1440 { return "\(minutes / 1440)d \((minutes % 1440) / 60)h" }
        if minutes >= 60 { return "\(minutes / 60)h \(minutes % 60)m" }
        return "\(minutes)m"
    }
}

struct UsageSnapshot {
    let accountId: String?
    let limitId: String
    let limitName: String
    let planType: String?
    let short: UsageWindow?
    let long: UsageWindow?
    let updatedAt: Date

    init?(result: [String: Any], now: Date = Date()) {
        accountId = result["accountId"] as? String
        let groups = result["rateLimitsByLimitId"] as? [String: [String: Any]] ?? [:]
        let selected: (String, [String: Any])
        if let codex = groups["codex"] { selected = ("codex", codex) }
        else if let first = groups.sorted(by: { $0.key < $1.key }).first { selected = first }
        else if let single = result["rateLimits"] as? [String: Any] {
            selected = (single["limitId"] as? String ?? "codex", single)
        } else { return nil }
        limitId = selected.0
        limitName = selected.1["limitName"] as? String ?? limitId.uppercased()
        planType = selected.1["planType"] as? String
        let windows = [selected.1["primary"], selected.1["secondary"]]
            .compactMap { $0 as? [String: Any] }.compactMap(UsageWindow.init)
        short = windows.min(by: { ($0.durationMinutes ?? Int.max) < ($1.durationMinutes ?? Int.max) })
        long = windows.count > 1 ? windows.max(by: { ($0.durationMinutes ?? -1) < ($1.durationMinutes ?? -1) }) : nil
        updatedAt = now
    }
}
