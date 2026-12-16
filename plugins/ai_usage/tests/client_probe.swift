import Foundation

@main struct ClientProbe {
    static func main() {
        let client = CodexUsageClient()
        let deadline = Date().addingTimeInterval(20)
        while client.snapshot == nil && Date() < deadline {
            _ = RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.1))
        }
        guard let snapshot = client.snapshot else {
            fputs("Codex usage probe: \(client.status)\n", stderr)
            exit(1)
        }
        precondition(snapshot.short?.durationMinutes == 300)
        precondition(snapshot.long?.durationMinutes == 10080)
        print("Codex usage client: \(snapshot.limitId), 300m and 10080m windows")
        withExtendedLifetime(client) {}
    }
}
