import Foundation

@main struct CalendarStatsTest {
    static func main() {
        let formatter = ISO8601DateFormatter()
        func stamp(_ value: String) -> Date { formatter.date(from: value)! }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York")!
        calendar.firstWeekday = 2
        let now = stamp("2026-03-08T14:00:00Z") // 10:00 after the spring DST transition.
        func event(_ id: String, _ start: String, _ end: String, allDay: Bool = false, extra: [String: Any] = [:]) -> [String:Any] {
            ["id": id, "source":"work", "title":id, "start":start, "end":end, "allDay":allDay].merging(extra) { _, new in new }
        }
        func task(_ id: String, _ due: String? = nil, _ finished: String? = nil, dateOnly: Bool = false) -> [String: Any] {
            var row: [String: Any] = ["id":id, "source":"tasks", "title":id, "dueAllDay":dateOnly]
            if let due { row["due"] = due }; if let finished { row["completed"] = finished }
            return row
        }
        let cross = event("cross", "2026-03-08T16:00:00Z", "2026-03-09T05:00:00Z")
        let events = [
            event("ongoing", "2026-03-08T13:00:00Z", "2026-03-08T15:00:00Z"),
            event("past", "2026-03-08T11:00:00Z", "2026-03-08T12:00:00Z"),
            cross, cross,
            event("recurring", "2026-03-09T15:00:00Z", "2026-03-09T16:30:00Z"),
            event("recurring", "2026-03-10T15:00:00Z", "2026-03-10T16:00:00Z"),
            event("overlap", "2026-03-09T15:30:00Z", "2026-03-09T17:00:00Z"),
            event("all-day", "2026-03-09T04:00:00Z", "2026-03-10T04:00:00Z", allDay:true),
            event("declined", "2026-03-09T11:00:00Z", "2026-03-09T12:00:00Z", extra:["declined":true]),
            event("canceled", "2026-03-09T12:00:00Z", "2026-03-09T13:00:00Z", extra:["cancelled":true]),
            event("boundary", "2026-03-09T04:00:00Z", "2026-03-09T04:00:00Z"),
        ]
        let snapshot: [String:Any] = [
            "eventsAuthorized":true,"eventsState":"ready","events":events,
            "remindersAuthorized":true,"remindersState":"ready","completedState":"ready",
            "reminders":[task("yesterday","2026-03-07T18:00:00Z"), task("today","2026-03-08T16:00:00Z"),
                task("date-only","2026-03-08T05:00:00Z", dateOnly:true), task("tomorrow","2026-03-09T18:00:00Z"),
                task("undated"), task("finished","2026-03-08T14:00:00Z","2026-03-08T13:30:00Z")],
            "completedReminders":[task("finished","2026-03-08T14:00:00Z","2026-03-08T13:30:00Z")]
        ]
        func model(_ settings: [String:Any] = [:], overriding: [String:Any] = [:]) -> CalendarStats {
            CalendarStats(snapshot:snapshot.merging(overriding) { _, new in new },settings:settings,now:now,calendar:calendar)
        }
        let m = model()
        precondition(m.today?.duration == 23 * 3600, "DST day is 23 hours")
        precondition(m.events(in:m.today,mode:"remaining").map(\.id) == ["ongoing","cross"])
        precondition(m.events(in:m.today,mode:"remaining",includeOngoing:false).map(\.id) == ["cross"])
        precondition(m.events(in:m.today,mode:"current").map(\.id) == ["ongoing"])
        precondition(m.events(in:m.today,mode:"elapsed").map(\.id) == ["past"])
        precondition(m.events(in:m.tomorrow).map(\.id) == ["cross","boundary","recurring","overlap"])
        precondition(m.firstMeeting(in:m.tomorrow)?.id == "boundary", "zero-duration timed midnight event is intentional, not an all-day event")
        precondition(m.lastMeeting(in:m.tomorrow)?.id == "overlap")
        precondition(m.busyMinutes(in:m.tomorrow) == 180, "merge overlapping timed intervals")
        precondition(m.nextEvent(includeOngoing:true,days:14)?.event.id == "ongoing")
        precondition(m.nextEvent(includeOngoing:false,days:14)?.event.id == "cross")
        precondition(m.events.filter { $0.id == "recurring" }.count == 2, "keep different occurrences")
        precondition(model(["allDay":true,"includeDeclined":true]).events(in:m.tomorrow).count == 6)
        precondition(model(["eventSources":[],"reminderSources":["missing"]]).events.isEmpty)
        precondition(model(["eventSources":[],"reminderSources":["missing"]]).tasks.isEmpty)
        precondition(m.tasks(in:m.today).count == 2 && m.tasks(in:m.today,overdue:true).count == 3)
        precondition(m.tasks(in:m.tomorrow).map(\.id) == ["tomorrow"])
        precondition(m.overdue.map(\.id) == ["yesterday"] && m.completedToday == 1 && m.undated == 1)
        precondition(m.nextTask?.id == "today")
        precondition(m.week(1)?.start == m.tomorrow?.start)
        precondition(m.customDay("2026-03-09") == m.tomorrow && m.customDay("2026-03-45") == nil)
        precondition(m.customDay("2026-08-02") == nil)
        let timedOut = model(overriding:["remindersState":"timeout"])
        precondition(timedOut.eventsReady && !timedOut.remindersReady && timedOut.tasks.isEmpty && timedOut.completedReady)
        let denied = model(overriding:["eventsAuthorized":false,"remindersAuthorized":false])
        precondition(!denied.eventsReady && !denied.remindersReady && !denied.completedReady && denied.events.isEmpty && denied.tasks.isEmpty)
        print("Calendar model: daylight saving, midnight/multi-day, recurrence/dedup, attendance, overlaps, due/completed, source filter and true unavailable OK")
    }
}
