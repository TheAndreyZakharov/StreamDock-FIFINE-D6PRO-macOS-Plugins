import Foundation
import Security

extension CalendarPeerIdentity {
    // A granted helper must not hand Calendar data to another process merely
    // because it belongs to the same user. Bind it to its own bundled caller.
    static func isPlugin(_ pid: pid_t) -> Bool {
        let expected = Bundle.main.bundleURL.deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("bin/calendar").standardizedFileURL.resolvingSymlinksInPath()
        return matches(pid, executable: expected, cdHash: bundledCalendarCDHash)
    }

}
