import AppKit
import CoreGraphics
import Foundation
import SQLite3

// Prototype of the local accounting core. No key contents or window titles are read.
final class ActivityRecorder {
    private let db: OpaquePointer
    private let anyInput = CGEventType(rawValue: UInt32.max)!
    private var lastUptime = ProcessInfo.processInfo.systemUptime
    private var paused = false
    var afkAfter: Double = 300

    init(path: String) throws {
        var handle: OpaquePointer?
        guard sqlite3_open(path, &handle) == SQLITE_OK, let handle else {
            if let handle { sqlite3_close(handle) }
            throw NSError(domain: "ActivityRecorder", code: 1)
        }
        db = handle
        let schema = "CREATE TABLE IF NOT EXISTS activity (day TEXT NOT NULL, bundle TEXT NOT NULL, seconds REAL NOT NULL, PRIMARY KEY(day, bundle));"
        guard sqlite3_exec(db, schema, nil, nil, nil) == SQLITE_OK else {
            sqlite3_close(db)
            throw NSError(domain: "ActivityRecorder", code: 2)
        }
    }

    deinit { sqlite3_close(db) }
    func setPaused(_ value: Bool) { paused = value; lastUptime = ProcessInfo.processInfo.systemUptime }

    func sample() {
        let now = ProcessInfo.processInfo.systemUptime
        let elapsed = now - lastUptime
        lastUptime = now
        // Gaps over five seconds are discarded: the process may have slept or been suspended.
        guard !paused, elapsed > 0, elapsed <= 5 else { return }
        let idle = CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: anyInput)
        guard idle.isFinite, idle >= 0, idle < 86_400,
              let bundle = NSWorkspace.shared.frontmostApplication?.bundleIdentifier else { return }
        let active = elapsed - min(elapsed, max(0, idle - afkAfter))
        guard active > 0 else { return }
        let formatter = DateFormatter()
        formatter.calendar = Calendar.current
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy-MM-dd"
        let day = formatter.string(from: Date())
        let sql = "INSERT INTO activity(day,bundle,seconds) VALUES(?,?,?) ON CONFLICT(day,bundle) DO UPDATE SET seconds=seconds+excluded.seconds"
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK else { return }
        defer { sqlite3_finalize(statement) }
        let dayText = day as NSString
        let bundleText = bundle as NSString
        sqlite3_bind_text(statement, 1, dayText.utf8String, -1, unsafeBitCast(-1, to: sqlite3_destructor_type.self))
        sqlite3_bind_text(statement, 2, bundleText.utf8String, -1, unsafeBitCast(-1, to: sqlite3_destructor_type.self))
        sqlite3_bind_double(statement, 3, active)
        _ = sqlite3_step(statement)
    }
}
