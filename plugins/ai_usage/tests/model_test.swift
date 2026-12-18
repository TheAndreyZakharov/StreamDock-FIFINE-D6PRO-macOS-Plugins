import Foundation

@main struct UsageModelTest {
    static func main() {
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let result: [String: Any] = ["rateLimitsByLimitId": ["codex": [
            "limitName": "Codex", "planType": "plus",
            "primary": ["usedPercent": 25, "windowDurationMins": 300, "resetsAt": 1_700_007_200],
            "secondary": ["usedPercent": 60, "windowDurationMins": 10080, "resetsAt": 1_700_259_200]
        ]]]
        guard let snapshot = UsageSnapshot(result: result, now: now) else { fatalError("snapshot") }
        precondition(snapshot.short?.remainingPercent == 75)
        precondition(snapshot.long?.remainingPercent == 40)
        precondition(snapshot.short?.countdown(now: now) == "2h 0m")
        precondition(snapshot.long?.countdown(now: now) == "3d 0h")
        let missing: [String: Any] = ["rateLimits": ["primary": ["usedPercent": 20]]]
        guard let one = UsageSnapshot(result: missing) else { fatalError("partial") }
        precondition(one.short?.remainingPercent == 80 && one.long == nil)
        precondition(one.short?.countdown() == "TIME N/A")
        let onlyLong = UsageSnapshot(result: ["rateLimits": ["secondary": ["usedPercent": 8]]])
        precondition(onlyLong?.short == nil && onlyLong?.long?.remainingPercent == 92)
        for duration in [0, 60] {
            let pair = UsageSnapshot(result: ["rateLimits": [
                "primary": ["usedPercent": 10, "windowDurationMins": duration],
                "secondary": ["usedPercent": 20, "windowDurationMins": duration]
            ]])
            precondition(pair?.short?.usedPercent == 10 && pair?.long?.usedPercent == 20)
        }
        precondition(UsageSnapshot(result: ["rateLimits": [:]]) == nil)
        precondition(snapshot.availableResetCredits(now:now) == nil)
        func read(_ summary: Any) -> UsageSnapshot? {
            var record = result
            record["rateLimitResetCredits"] = summary
            return UsageSnapshot(result:record,now:now)
        }
        for count in [0,1,2,3,120] {
            let current = read(["availableCount":count,"credits":[] as [Any]])
            precondition(current?.availableResetCredits(now:now) == Int64(count))
            precondition(current?.availableResetCredits(now:now.addingTimeInterval(301)) == nil)
        }
        precondition(read(["availableCount":Int64.max])?.availableResetCredits(now:now) == Int64.max)
        for invalid in [NSNull(), true, "2", -1, 1.5, UInt64.max] as [Any] {
            precondition(read(["availableCount":invalid])?.availableResetCredits(now:now) == nil)
        }
        precondition(read(NSNull())?.availableResetCredits(now:now) == nil)
        precondition(read(["credits":[["id":"irrelevant"]]])?.availableResetCredits(now:now) == nil)
        let exact = now.addingTimeInterval(0.2)
        func timing(_ primary: [String: Any], _ secondary: [String: Any]? = nil) -> ResetCountdownSnapshot? {
            var limits = ["primary":primary]
            limits["secondary"] = secondary
            return ResetCountdownSnapshot(result:["rateLimits":limits],now:now)
        }
        let short = ["windowDurationMins":300,"resetsAt":exact.timeIntervalSince1970] as [String: Any]
        let long = ["windowDurationMins":10080,"resetsAt":now.timeIntervalSince1970+3600] as [String: Any]
        precondition(timing(long)?.short == nil && timing(long)?.long == now.addingTimeInterval(3600))
        precondition(timing(long,short)?.short == exact)
        precondition(timing(short,short)?.short == exact)
        precondition(timing(short,["windowDurationMins":300,"resetsAt":now.timeIntervalSince1970])?.short == nil)
        for malformed in [true, "1700000012", 0, -1, NSNull(), Double.infinity] as [Any] {
            precondition(timing(["windowDurationMins":300,"resetsAt":malformed],long)?.short == nil)
        }
        precondition(timing(["windowDurationMins":300.1,"resetsAt":exact.timeIntervalSince1970])?.short == nil)
        print("codex usage model: authoritative reset clocks, quota windows and reset credits OK")

    }
}
