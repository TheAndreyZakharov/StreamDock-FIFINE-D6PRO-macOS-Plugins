import AppKit
import Foundation

// NSWorkspace runs the app under its own bundle identity instead of spawning
// its executable as a child of Control Deck. Only a request initiated by a
// person can activate the helper in order to present a permission dialog.
enum CalendarHelperLaunch {
    private final class LaunchState: @unchecked Sendable {
        private let lock = NSLock()
        private var app: NSRunningApplication?
        private var failed = false
        private var canceled = false

        var launchFailed: Bool { lock.withLock { failed } }

        private var peer: pid_t?

        func accepts(_ pid: pid_t) -> Bool {
            lock.withLock {
                if failed || (app != nil && app?.processIdentifier != pid) { return false }
                peer = pid
                return true
            }
        }

        func update(_ application: NSRunningApplication?, correct: Bool) {
            let stop = lock.withLock { () -> Bool in
                if correct { app = application } else { failed = true }
                return correct && canceled
            }
            if stop { application?.terminate() }
        }

        func cancel(verify: (pid_t) -> Bool) {
            let (application, pid) = lock.withLock {
                canceled = true
                return (app, peer)
            }
            if let application { DispatchQueue.main.async { application.terminate() } }
            else if let pid, verify(pid) { _ = kill(pid, SIGTERM) }
        }
    }

    final class Cancellation: @unchecked Sendable {
        private let lock = NSLock()
        private var canceled = false
        var stopped: Bool { lock.withLock { canceled } }
        func cancel() { lock.withLock { canceled = true } }
    }

    // Blocking and bounded, always on a worker queue. Both runners use the
    // same code-signing and peer-PID checks before the first byte is accepted.
    private static func run<T>(app: URL, flags: [String], interactive: Bool, canceled: @escaping () -> Bool,
                               reader: (CalendarReplySocket.Listener, () -> Bool, (pid_t) -> Bool) throws -> T) throws -> T {
        guard let hash = CalendarPeerIdentity.signature(at: app),
              let executable = Bundle(url: app)?.executableURL else { throw CalendarReplySocket.Failure.launch }
        let endpoint = try CalendarReplySocket.Listener()
        let state = LaunchState()
        let expected = app.standardizedFileURL.resolvingSymlinksInPath().path
        func verify(_ pid: pid_t) -> Bool {
            CalendarPeerIdentity.matches(pid, executable: app, cdHash: hash) ||
                CalendarPeerIdentity.matches(pid, executable: executable, cdHash: hash)
        }
        DispatchQueue.main.async {
            guard !canceled() else { return }
            let settings = NSWorkspace.OpenConfiguration()
            settings.activates = interactive
            settings.addsToRecentItems = false
            settings.createsNewApplicationInstance = true
            settings.allowsRunningApplicationSubstitution = false
            settings.arguments = flags + ["--reply-socket", endpoint.path]
            NSWorkspace.shared.openApplication(at: app, configuration: settings) { running, error in
                let launched = running?.bundleURL?.standardizedFileURL.resolvingSymlinksInPath().path
                // Background-only apps may yield (nil, nil). In that case
                // the socket still requires the exact helper path and live
                // code hash from the signed bundle on disk.
                state.update(running, correct: error == nil && (launched == nil || launched == expected))
            }
        }
        do {
            return try reader(endpoint, { state.launchFailed || canceled() }, { verify($0) && state.accepts($0) })
        } catch {
            state.cancel(verify: verify)
            throw error
        }
    }

    static func snapshot(app: URL, flags: [String], interactive: Bool, seconds: Double) throws -> [String: Any] {
        try run(app: app, flags: flags, interactive: interactive, canceled: { false }) { endpoint, stopped, verify in
            let data = try endpoint.receive(seconds: seconds, stopped: stopped, verify: verify)
            guard let value = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else {
                throw CalendarReplySocket.Failure.invalid
            }
            return value
        }
    }

    static func observe(app: URL, cancellation: Cancellation, connectSeconds: Double = 9, seconds: Double = 180,
                        flags: [String] = [], signal: (CalendarReplySocket.Signal) -> Void) throws {
        try run(app: app, flags: ["--watch-eventkit"] + flags, interactive: false, canceled: { cancellation.stopped }) {
            endpoint, stopped, verify in
            try endpoint.observe(connectSeconds: connectSeconds, seconds: seconds, stopped: stopped, verify: verify, signal: signal)
        }
    }
}
