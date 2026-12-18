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
        guard let client, client.send(Data(#"{"fixture":true}"#.utf8)) else { exit(3) }
    }
}
