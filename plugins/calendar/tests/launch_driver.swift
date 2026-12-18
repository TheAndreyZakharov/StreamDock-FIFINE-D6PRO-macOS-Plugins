import AppKit
import Foundation

@main struct CalendarLaunchTest {
    @MainActor static func main() async throws {
        NSApplication.shared.setActivationPolicy(.prohibited)
        let helper = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        for mode in ["snapshot", "test-refuse-hash", "test-stalled-reminders", "test-invalid-frame", "snapshot"] {
            let good: Bool = await withCheckedContinuation { continuation in
                DispatchQueue.global().async {
                    var records: [String] = []
                    let start = ProcessInfo.processInfo.systemUptime
                    do {
                        try CalendarHelperLaunch.snapshot(app: helper, flags: ["--"+mode], interactive: false,
                                                           readSeconds: mode == "test-stalled-reminders" ? 0.45 : 6) {
                            if let type = $0["type"] as? String { records.append(type) }
                        }
                        continuation.resume(returning: mode == "snapshot" && records == ["auth","events","reminders","completed","complete"])
                    } catch CalendarReplySocket.Failure.timeout {
                        continuation.resume(returning: mode == "test-stalled-reminders" && records == ["auth","events"] &&
                                            ProcessInfo.processInfo.systemUptime-start < 4)
                    } catch CalendarReplySocket.Failure.invalid {
                        continuation.resume(returning: ["test-invalid-frame","test-refuse-hash"].contains(mode) && records.isEmpty)
                    } catch CalendarReplySocket.Failure.transport {
                        continuation.resume(returning: mode == "test-refuse-hash" && records.isEmpty)
                    } catch {
                        print("Calendar fixture response: \(error)")
                        continuation.resume(returning: false)
                    }
                }
            }
            guard good else { fputs("Calendar staged transport failed: \(mode)\n", stderr); exit(1) }
        }
        print("Calendar transport: authenticated staged snapshots, wrong caller and invalid frame rejected, early event data survives a real socket read timeout; no EventKit loaded.")
    }
}
