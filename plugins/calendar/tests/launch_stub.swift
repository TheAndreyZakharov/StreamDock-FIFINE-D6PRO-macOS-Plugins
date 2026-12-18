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
        if flags.contains("--test-invalid-frame") {
            guard client.send(Data([0xFF, 0xFF, 0xFF, 0xFF])) else { exit(4) }
            return
        }
        guard client.publish(["type":"auth","events":"fullAccess","reminders":"fullAccess"]),
              client.publish(["type":"events","state":"ready","sources":[["id":"example"]],"rows":[]]) else { exit(5) }
        if flags.contains("--test-stalled-reminders") { Thread.sleep(forTimeInterval: 4) }
        guard client.publish(["type":"reminders","state":"ready","sources":[["id":"example-tasks"]],"rows":[]]),
              client.publish(["type":"completed","state":"ready","sources":[["id":"example-tasks"]],"rows":[]]),
              client.publish(["type":"complete"]) else { exit(6) }
    }
}
