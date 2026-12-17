import Foundation
import CoreGraphics
import SQLite3

@main struct RecorderPeriodTest {
    static func main() throws {
        let path = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("activity-period-\(UUID().uuidString).sqlite3").path
        defer { try? FileManager.default.removeItem(atPath: path) }
        let recorder = try ActivityRecorder(path: path)
        let now = Date()
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        let dates = [today, calendar.date(byAdding: .day, value: -1, to: today)!,
                     calendar.date(byAdding: .day, value: -8, to: today)!]
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy-MM-dd"
        var db: OpaquePointer?
        guard sqlite3_open(path, &db) == SQLITE_OK, let db else { fatalError("SQLite open") }
        for (index, date) in dates.enumerated() {
            let day = formatter.string(from: date)
            let sql = "INSERT INTO activity(day,bundle,seconds) VALUES('\(day)','com.test.app',\(120 + index * 60))"
            assert(sqlite3_exec(db, sql, nil, nil, nil) == SQLITE_OK)
        }
        sqlite3_close(db)
        assert(recorder.totalSeconds(period: "today", now: now) == 120)
        assert(recorder.totalSeconds(period: "yesterday", now: now) == 180)
        assert(recorder.totalSeconds(period: "today", bundle: "com.test.app", now: now) == 120)
        assert(recorder.totalSeconds(period: "today", bundle: "com.other.app", now: now) == 0)
        assert(recorder.totalSeconds(period: "lifetime", now: now) == 540)
        let history = recorder.dailyHistory(now: now)
        assert(history.count == 7)
        assert(history[6].1 == 120 && history[5].1 == 180)
        assert(history.map(\.1).reduce(0, +) == 300)
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today)!
        recorder.record(seconds: 3.5, endingAt: tomorrow.addingTimeInterval(1.25), bundle: "com.test.app")
        assert(abs(recorder.totalSeconds(period: "today", now: now) - 122.25) < 0.001)
        assert(abs(recorder.totalSeconds(period: "today", now: tomorrow.addingTimeInterval(2)) - 1.25) < 0.001)
        assert(recorder.totalSeconds(period: "last7", now: now) == 302.25)
        assert(recorder.totalSeconds(period: "session", bundle:"com.test.app") == 3.5)
        recorder.setPaused(true)
        assert(recorder.totalSeconds(period: "session") == 0)
        let available: [String: Any] = [kCGSessionOnConsoleKey: true, kCGSessionLoginDoneKey: true]
        assert(ActivityRecorder.sessionAllowsTracking(available))
        assert(!ActivityRecorder.sessionAllowsTracking(nil))
        assert(!ActivityRecorder.sessionAllowsTracking(available.merging(["CGSSessionScreenIsLocked": true]) { _, value in value }))
        assert(!ActivityRecorder.sessionAllowsTracking(available.merging([kCGSessionOnConsoleKey: false]) { _, value in value }))
        assert(!ActivityRecorder.sessionAllowsTracking(available.merging([kCGSessionLoginDoneKey: false]) { _, value in value }))
        let original=try recorder.exportHistory(csv:false)
        let csv=try recorder.exportHistory(csv:true)
        assert(String(decoding:csv,as:UTF8.self).contains("day,bundle,seconds"))
        let target=URL(fileURLWithPath:path).deletingPathExtension().appendingPathExtension("copy.sqlite3").path
        defer {try? FileManager.default.removeItem(atPath:target)}
        let second=try ActivityRecorder(path:target)
        let imported=try second.importHistory(original,at:now)
        let again=try second.importHistory(original,at:now)
        assert(imported==4 && again==0)
        let firstTotal=second.totalSeconds(period:"lifetime",now:now)
        let damaged=try JSONSerialization.data(withJSONObject:[
            "format":"fifine.activity-days","version":1,"rows":[
                ["day":ActivityRecorder.dayString(today),"bundle":"com.new","seconds":10],
                ["day":"2026-99-99","bundle":"com.bad","seconds":-1]]])
        do {_ = try second.importHistory(damaged);assertionFailure("bad backup imported")} catch {}
        assert(second.totalSeconds(period:"lifetime",now:now)==firstTotal)
        try second.setRetention(7,at:now)
        assert(second.retentionDays==7 && second.totalSeconds(period:"lifetime",now:now)<firstTotal)
        let stillSkipped=try second.importHistory(original,at:now)
        assert(stillSkipped==0)
        try second.removeHistory(bundle:"com.test.app",day:ActivityRecorder.dayString(today))
        assert(second.totalSeconds(period:"today",now:now)==0)
        try second.removeHistory(bundle:"com.test.app")
        assert(second.totalSeconds(period:"lifetime",now:now)==0)
        _=try second.importHistory(original,at:now);try second.removeHistory(bundle:nil)
        assert(second.totalSeconds(period:"lifetime",now:now)==0 && second.retentionDays==7)
        print("Activity periods, sessions, atomic backup merge, CSV, retention and selective erasure passed")
    }
}
