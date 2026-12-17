import Foundation
import CoreFoundation

struct UsageWindow {
    let usedPercent: Int
    let remainingPercent: Int
    let durationMinutes: Int?
    let resetsAt: Date?

    init?(json: [String: Any]) {
        guard let used = json["usedPercent"] as? NSNumber else { return nil }
        usedPercent = min(100, max(0, used.intValue))
        remainingPercent = 100 - usedPercent
        let duration = (json["windowDurationMins"] as? NSNumber)?.intValue
        durationMinutes = duration.flatMap { (1...5_256_000).contains($0) ? $0 : nil }
        if let seconds = (json["resetsAt"] as? NSNumber)?.doubleValue, seconds > 0, seconds <= 253_402_300_799 {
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
    private let resetCreditCount: Int64?

    func availableResetCredits(now: Date = Date()) -> Int64? {
        now.timeIntervalSince(updatedAt) <= 300 ? resetCreditCount : nil
    }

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
        let primary = (selected.1["primary"] as? [String: Any]).flatMap(UsageWindow.init)
        let secondary = (selected.1["secondary"] as? [String: Any]).flatMap(UsageWindow.init)
        if let a = primary?.durationMinutes, let b = secondary?.durationMinutes, a > b {
            short = secondary; long = primary
        } else {
            short = primary; long = secondary
        }
        guard short != nil || long != nil else { return nil }
        // Account-wide and authoritative. The detail list may be missing
        // or capped, and a quota window's timestamp is not a reset credit.
        let summary = result["rateLimitResetCredits"] as? [String: Any]
        if let raw = summary?["availableCount"] as? NSNumber,
           CFGetTypeID(raw) != CFBooleanGetTypeID(),
           let count = Int64(raw.stringValue), count >= 0 {
            resetCreditCount = count
        } else {
            resetCreditCount = nil
        }
        updatedAt = now
    }
}
