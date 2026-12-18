import Foundation

@main struct CalendarLaunchStub {
    static func main() {
        let flags = CommandLine.arguments
        guard let index = flags.firstIndex(of: "--reply-socket"), flags.indices.contains(index+1) else { exit(2) }
        let refuse = flags.contains("--test-refuse-hash")
        let diagnostic = Bundle.main.bundleURL.deletingLastPathComponent().appendingPathComponent("fixture-diagnostic")
        try? Data("stub started".utf8).write(to: diagnostic)
        let client = try? CalendarReplySocket.Client(path: flags[index+1]) { pid in
            if !refuse {
                let valid = CalendarPeerIdentity.isPlugin(pid)
                try? Data("stub verified peer: \(valid)".utf8).write(to: diagnostic)
                return valid
            }
            let executable = Bundle.main.bundleURL.deletingLastPathComponent().deletingLastPathComponent()
                .appendingPathComponent("bin/calendar").standardizedFileURL.resolvingSymlinksInPath()
            return CalendarPeerIdentity.matches(pid, executable: executable, cdHash: String(repeating: "0", count: 40))
        }
        guard let client else { exit(3) }
        if flags.contains("--watch-eventkit") {
            if flags.contains("--test-invalid-signal") {
                guard client.send(Data([0xFF])) else { exit(4) }
            } else {
                guard client.send(.ready), client.send(.changed), client.send(.heartbeat) else { exit(4) }
                let end = ProcessInfo.processInfo.systemUptime+6
                while ProcessInfo.processInfo.systemUptime < end && !client.stopped {
                    Thread.sleep(forTimeInterval: 0.03)
                }
            }
        } else if !client.send(Data(#"{"fixture":true}"#.utf8)) { exit(3) }
    }
}
