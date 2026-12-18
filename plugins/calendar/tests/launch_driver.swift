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
        print("Calendar transport: exact Launch Services app, signed caller and wrong hash rejection; no EventKit loaded.")
    }
}
