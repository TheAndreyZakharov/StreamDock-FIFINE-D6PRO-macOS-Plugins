import AppKit
import Foundation

@main struct CalendarLaunchTest {
    @MainActor static func main() async throws {
        NSApplication.shared.setActivationPolicy(.prohibited)
        let helper = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        for flags in [[], ["--test-refuse-hash"]] {
            let accepted = flags.isEmpty
            let verified: Bool = await withCheckedContinuation { continuation in
                DispatchQueue.global().async {
                    do {
                        let result = try CalendarHelperLaunch.snapshot(app: helper, flags: flags, interactive: false, seconds: 8)
                        continuation.resume(returning: result["fixture"] as? Bool == true)
                    } catch {
                        print("Calendar transport fixture helper result: \(error)")
                        continuation.resume(returning: false)
                    }
                }
            }
            guard accepted == verified else {
                let msg = accepted ? "signed Calendar peer did not authenticate" : "wrong CDHash returned data"
                fputs(msg + "\n", stderr)
                exit(1)
            }
        }
        let sawSignals: Bool = await withCheckedContinuation { continuation in
            DispatchQueue.global().async {
                let cancel = CalendarHelperLaunch.Cancellation()
                var signals: [CalendarReplySocket.Signal] = []
                let start = ProcessInfo.processInfo.systemUptime
                try? CalendarHelperLaunch.observe(app: helper, cancellation: cancel, seconds: 6) { signal in
                    signals.append(signal)
                    if signal == .heartbeat { cancel.cancel() }
                }
                continuation.resume(returning: signals == [.ready, .changed, .heartbeat] &&
                                    cancel.stopped && ProcessInfo.processInfo.systemUptime-start < 5)
            }
        }
        guard sawSignals else { fputs("Signed watcher did not authenticate/deliver/cancel\n", stderr); exit(1) }
        let rejected: Bool = await withCheckedContinuation { continuation in
            DispatchQueue.global().async {
                do {
                    try CalendarHelperLaunch.observe(app: helper, cancellation: .init(), seconds: 5,
                                                     flags: ["--test-invalid-signal"]) { _ in }
                    continuation.resume(returning: false)
                } catch CalendarReplySocket.Failure.invalid {
                    continuation.resume(returning: true)
                } catch { continuation.resume(returning: false) }
            }
        }
        guard rejected else { fputs("Unexpected signal accepted\n", stderr); exit(1) }
        print("Calendar transport: exact signed app, wrong caller hash rejection, authenticated signals and cancellation; no EventKit loaded.")
    }
}
