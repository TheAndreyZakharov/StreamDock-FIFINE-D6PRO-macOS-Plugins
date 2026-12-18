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

/// Reset times are independent of quota percentages. Match known windows by
/// their authoritative lengths, including sparse or reordered App Server data.
struct ResetCountdownSnapshot {
    let short: Date?
    let long: Date?
    let updatedAt: Date

    init?(result: [String: Any], now: Date = Date()) {
        guard let (_, limits) = UsageSnapshot.selectLimits(in: result) else { return nil }
        let windows = ["primary","secondary"].compactMap { limits[$0] as? [String: Any] }
        func reset(for duration: Double) -> Date? {
            let dates = Set(windows.compactMap { window -> Date? in
                guard let length = number(window["windowDurationMins"]), length == duration,
                      let epoch = number(window["resetsAt"]), epoch > 0, epoch <= 253_402_300_799 else { return nil }
                return Date(timeIntervalSince1970:epoch)
            })
            // Conflicting duplicates are not authoritative for this window.
            return dates.count == 1 ? dates.first : nil
        }
        short = reset(for:300)
        long = reset(for:10_080)
        updatedAt = now
    }
}

private func number(_ raw: Any?) -> Double? {
    guard let value = raw as? NSNumber, CFGetTypeID(value) != CFBooleanGetTypeID(),
          value.doubleValue.isFinite else { return nil }
    return value.doubleValue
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

    fileprivate static func selectLimits(in result: [String: Any]) -> (String, [String: Any])? {
        let groups = result["rateLimitsByLimitId"] as? [String: [String: Any]] ?? [:]
        if let codex = groups["codex"] { return ("codex", codex) }
        if let first = groups.sorted(by: { $0.key < $1.key }).first { return first }
        if let single = result["rateLimits"] as? [String: Any] {
            return (single["limitId"] as? String ?? "codex", single)
        }
        return nil
    }

    init?(result: [String: Any], now: Date = Date()) {
        accountId = result["accountId"] as? String
        guard let selected = Self.selectLimits(in:result) else { return nil }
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
