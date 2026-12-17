import AppKit
import CoreGraphics
import Foundation
import SQLite3

// Local accounting core. No key contents or window titles are read.
final class ActivityRecorder {
    let db: OpaquePointer
    private var prunedOn = ""
    private let anyInput = CGEventType(rawValue: UInt32.max)!
    private var lastUptime = ProcessInfo.processInfo.systemUptime
    private var paused = false
    private var wasSessionTrackable = false
    private var session: [String: Double] = [:]
    private var lastWall = Date()
    private(set) var isIdle = false
    var afkAfter: Double = 300
    var isPaused: Bool { paused }
    var isSessionTrackable: Bool { wasSessionTrackable }

    init(path: String) throws {
        var handle: OpaquePointer?
        guard sqlite3_open(path, &handle) == SQLITE_OK, let handle else {
            if let handle { sqlite3_close(handle) }
            throw NSError(domain: "ActivityRecorder", code: 1)
        }
        db = handle
        sqlite3_busy_timeout(db,500)
        let schema = """
        CREATE TABLE IF NOT EXISTS activity (day TEXT NOT NULL, bundle TEXT NOT NULL, seconds REAL NOT NULL, PRIMARY KEY(day,bundle));
        CREATE TABLE IF NOT EXISTS activity_options (key TEXT PRIMARY KEY, value INTEGER NOT NULL);
        """
        guard sqlite3_exec(db, schema, nil, nil, nil) == SQLITE_OK else {
            sqlite3_close(db)
            throw NSError(domain: "ActivityRecorder", code: 2)
        }
    }

    deinit { sqlite3_close(db) }
    func setPaused(_ value: Bool) {
        paused = value
        if value { endSession() }
        lastUptime = ProcessInfo.processInfo.systemUptime
        lastWall = Date()
    }

    private func endSession() { session.removeAll(); isIdle = false }
    func resetSession(_ bundle:String? = nil) {
        if let bundle { session.removeValue(forKey:bundle) } else { endSession() }
        lastUptime=ProcessInfo.processInfo.systemUptime; lastWall=Date()
    }

    func maintainHistory(at time:Date=Date()) {
        let day=Self.dayString(time)
        guard prunedOn != day else { return }
        do { try pruneHistory(days:retentionDays,at:time); prunedOn=day } catch {}
    }

    func sample() {
        let now = ProcessInfo.processInfo.systemUptime
        let wall = Date()
        let gap = wall.timeIntervalSince(lastWall)
        lastWall = wall
        let elapsed = now - lastUptime
        lastUptime = now
        let trackable = Self.sessionAllowsTracking(CGSessionCopyCurrentDictionary() as? [String: Any])
        let continuous = wasSessionTrackable
        wasSessionTrackable = trackable
        // Gaps over five seconds are discarded: the process may have slept or been suspended.
        // Discard the first sample after unlock: it may straddle the locked interval.
        guard trackable, continuous, !paused, elapsed > 0, elapsed <= 5, (0...5).contains(gap) else { endSession(); return }
        let idle = CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: anyInput)
        guard idle.isFinite, idle >= 0, idle < 86_400,
              let bundle = NSWorkspace.shared.frontmostApplication?.bundleIdentifier else { endSession(); return }
        let active = isIdle ? max(0, min(idle, elapsed)) : elapsed - min(elapsed, max(0, idle - afkAfter))
        if active > 0 && (!isIdle || idle < afkAfter) {
            record(seconds: active, endingAt: wall.addingTimeInterval(-max(0,idle-afkAfter)), bundle: bundle)
        }
        if idle >= afkAfter { endSession(); isIdle = true } else { isIdle = false }
    }

    static func sessionAllowsTracking(_ status: [String: Any]?) -> Bool {
        guard let status,
              status[kCGSessionOnConsoleKey] as? Bool == true,
              status[kCGSessionLoginDoneKey] as? Bool == true else { return false }
        // This read-only WindowServer key is present on the tested macOS build.
        return status["CGSSessionScreenIsLocked"] as? Bool != true
    }

    // The sample interval may cross midnight; account for both calendar days.
    func record(seconds: Double, endingAt end: Date, bundle: String) {
        guard seconds.isFinite, seconds > 0, !bundle.isEmpty else { return }
        session[bundle, default: 0] += seconds
        let start = end.addingTimeInterval(-seconds)
        let midnight = Calendar.current.startOfDay(for: end)
        if start < midnight {
            insert(seconds: midnight.timeIntervalSince(start), day: Self.dayString(start), bundle: bundle)
            let remainder = end.timeIntervalSince(midnight)
            if remainder > 0 { insert(seconds: remainder, day: Self.dayString(end), bundle: bundle) }
        } else {
            insert(seconds: seconds, day: Self.dayString(end), bundle: bundle)
        }
    }

    private func insert(seconds: Double, day: String, bundle: String) {
        let sql = "INSERT INTO activity(day,bundle,seconds) VALUES(?,?,?) ON CONFLICT(day,bundle) DO UPDATE SET seconds=seconds+excluded.seconds"
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK else { return }
        defer { sqlite3_finalize(statement) }
        let dayText = day as NSString
        let bundleText = bundle as NSString
        sqlite3_bind_text(statement, 1, dayText.utf8String, -1, unsafeBitCast(-1, to: sqlite3_destructor_type.self))
        sqlite3_bind_text(statement, 2, bundleText.utf8String, -1, unsafeBitCast(-1, to: sqlite3_destructor_type.self))
        sqlite3_bind_double(statement, 3, seconds)
        _ = sqlite3_step(statement)
    }

    func todaySeconds(bundle: String? = nil) -> Double {
        totalSeconds(period: "today", bundle: bundle)
    }

    func totalSeconds(period: String, bundle: String? = nil, now: Date = Date()) -> Double {
        let calendar = Calendar.current
        let start: Date
        let end: Date?
        switch period {
        case "session": return bundle.map { session[$0] ?? 0 } ?? session.values.reduce(0,+)
        case "last7", "last30":
            let today = calendar.startOfDay(for: now)
            start = calendar.date(byAdding: .day, value: period == "last7" ? -6 : -29, to: today) ?? today
            end = calendar.date(byAdding: .day, value: 1, to: today)
        case "yesterday":
            let today = calendar.startOfDay(for: now)
            start = calendar.date(byAdding: .day, value: -1, to: today) ?? today
            end = today
        case "week", "lastWeek":
            let current = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? calendar.startOfDay(for: now)
            start = period == "lastWeek" ? (calendar.date(byAdding: .weekOfYear, value: -1, to: current) ?? current) : current
            end = period == "lastWeek" ? current : calendar.date(byAdding: .weekOfYear, value: 1, to: current)
        case "month", "lastMonth":
            let current = calendar.dateInterval(of: .month, for: now)?.start ?? calendar.startOfDay(for: now)
            start = period == "lastMonth" ? (calendar.date(byAdding: .month, value: -1, to: current) ?? current) : current
            end = period == "lastMonth" ? current : calendar.date(byAdding: .month, value: 1, to: current)
        case "year":
            start = calendar.dateInterval(of: .year, for: now)?.start ?? calendar.startOfDay(for: now)
            end = calendar.date(byAdding: .year, value: 1, to: start)
        case "lifetime":
            start = Date.distantPast
            end = nil
        default:
            start = calendar.startOfDay(for: now)
            end = calendar.date(byAdding: .day, value: 1, to: start)
        }
        return sum(from: start, until: end, bundle: bundle)
    }

    func dailyHistory(days: Int = 7, now: Date = Date()) -> [(String, Double)] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        return (0..<max(1, min(31, days))).reversed().map { offset in
            let date = calendar.date(byAdding: .day, value: -offset, to: today) ?? today
            let next = calendar.date(byAdding: .day, value: 1, to: date)
            return (Self.dayString(date), sum(from: date, until: next, bundle: nil))
        }
    }

    private func sum(from start: Date, until end: Date?, bundle: String?) -> Double {
        let sql = "SELECT COALESCE(SUM(seconds),0) FROM activity WHERE day>=?" +
            (end == nil ? "" : " AND day<?") + (bundle == nil ? "" : " AND bundle=?")
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK else { return 0 }
        defer { sqlite3_finalize(statement) }
        let day = Self.dayString(start) as NSString
        sqlite3_bind_text(statement, 1, day.utf8String, -1, unsafeBitCast(-1, to: sqlite3_destructor_type.self))
        var parameter: Int32 = 2
        if let end {
            let endDay = Self.dayString(end) as NSString
            sqlite3_bind_text(statement, parameter, endDay.utf8String, -1, unsafeBitCast(-1, to: sqlite3_destructor_type.self))
            parameter += 1
        }
        if let bundle {
            let name = bundle as NSString
            sqlite3_bind_text(statement, parameter, name.utf8String, -1, unsafeBitCast(-1, to: sqlite3_destructor_type.self))
        }
        return sqlite3_step(statement) == SQLITE_ROW ? sqlite3_column_double(statement, 0) : 0
    }

    func recentBundles() -> [String] {
        let sql = "SELECT bundle FROM activity GROUP BY bundle ORDER BY MAX(day) DESC, SUM(seconds) DESC LIMIT 30"
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK else { return [] }
        defer { sqlite3_finalize(statement) }
        var result: [String] = []
        while sqlite3_step(statement) == SQLITE_ROW {
            if let value = sqlite3_column_text(statement, 0) { result.append(String(cString: value)) }
        }
        return result
    }

    private static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = .autoupdatingCurrent
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    static func dayString(_ date: Date) -> String { dayFormatter.string(from: date) }
    static func validDay(_ day:String) -> Bool {
        guard day.utf8.count==10, let date=dayFormatter.date(from:day) else { return false }
        return dayFormatter.string(from:date)==day
    }
}
