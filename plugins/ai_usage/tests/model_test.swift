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
        print("codex usage model: ok")
    }
}
