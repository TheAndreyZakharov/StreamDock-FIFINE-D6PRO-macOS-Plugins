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
            "eventSources":[["id":"work","name":"Fixture work","color":"#ff2200"]],
            "reminderSources":[["id":"tasks","name":"Fixture reminders"]],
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
        precondition(model(["eventSources": []]).eventFeed.state == "noneSelected")
        precondition(model(["eventSources": ["stale"]]).eventFeed.state == "selectionMissing")
        let mixed = model(["eventSources": ["work", "stale"]])
        precondition(mixed.eventsReady && !mixed.eventFeed.complete && mixed.eventFeed.missingCount == 1)
        precondition(mixed.eventFeed.reading(0) == "—" && mixed.eventFeed.reading(2) == "2+")
        precondition(model(overriding: ["eventSources": []]).eventFeed.state == "noSources")
        precondition(model(overriding: ["eventsState": "writeOnly"]).events.isEmpty)
        let completeEmpty = model(overriding: ["events": []])
        precondition(completeEmpty.eventFeed.reading(0) == "0")

        let spring = event("spring", "2026-03-08T06:30:00Z", "2026-03-08T07:30:00Z")
        let timeline = CalendarTimeline(model: model(["allDay": true], overriding: ["events": events + [spring]]))
        let springDay = timeline.days[0].timed
        precondition(springDay.contains { abs($0.start - 90) < 0.01 && abs($0.end - 120) < 0.01 })
        precondition(springDay.contains { abs($0.start - 180) < 0.01 && abs($0.end - 210) < 0.01 })
        precondition(timeline.days[1].allDay.count == 1)
        precondition(timeline.days[1].timed.contains { $0.start == 0 && $0.end == 60 && $0.color == "#ff2200" })
        precondition(timeline.days[1].timed.contains { $0.lanes == 2 })
        let falls = [event("first", "2026-11-01T05:10:00Z", "2026-11-01T05:54:00Z"),
                     event("second", "2026-11-01T06:20:00Z", "2026-11-01T06:48:00Z")]
        let autumn = CalendarStats(snapshot: snapshot.merging(["events": falls]) { _, new in new },
                                  settings: [:], now: stamp("2026-11-01T14:00:00Z"), calendar: calendar)
        let localWeek = CalendarTimeline(model: m, range: .week).days
        precondition(localWeek.count == 7)
        precondition(localWeek.first?.date == m.week(0)?.start && localWeek.last?.date == m.today?.start)
        precondition(CalendarTimeline(model: m, range: .today).days.map(\.date) == [m.today?.start])
        precondition(CalendarTimeline(model: m, range: .tomorrow).days.map(\.date) == [m.tomorrow?.start])
        let repeatHour = CalendarTimeline(model: autumn).days[0].timed
        precondition(autumn.today?.duration == 25*3600 && repeatHour.map(\.start) == [70, 80])
        precondition(repeatHour.map(\.lane) == [0, 1] && repeatHour.allSatisfy { $0.lanes == 2 })
        let base = stamp("2026-09-03T12:00:00Z")
        var cache = CalendarSnapshotCache()
        cache.begin()
        for record in CalendarSnapshotCache.fixtureRecords(snapshot) {
            cache.receive(record, now: base, allowTitles: true)
        }
        cache.finish(failure: nil)
        let original = cache.snapshot(now: base)
        precondition(original["eventsState"] as? String == "ready" && original["remindersState"] as? String == "ready")
        cache.begin()
        cache.finish(failure: "timeout", phase: "launch")
        let stale = cache.snapshot(now: base.addingTimeInterval(10*60))
        precondition(stale["eventsStale"] as? Bool == true && stale["remindersStale"] as? Bool == true)
        precondition((stale["events"] as? [[String:Any]])?.count == events.count)
        precondition(stale["eventsReadAt"] as? Double == base.timeIntervalSince1970)
        cache.dropEventTitles()
        precondition((cache.snapshot(now: base)["events"] as? [[String:Any]])?.allSatisfy { $0["title"] == nil } == true)
        cache.begin()
        cache.receive(["type":"auth","events":"denied","reminders":"fullAccess"], now: base, allowTitles: false)
        let revoked = cache.snapshot(now: base)
        precondition(revoked["eventsAuthorized"] as? Bool == false && (revoked["eventSources"] as? [[String:String]])?.isEmpty == true)
        precondition((revoked["reminders"] as? [[String:Any]])?.isEmpty == false)
        cache.finish(failure: "timeout", phase: "read")
        cache.begin()
        cache.receive(["type":"auth","events":"fullAccess","reminders":"fullAccess"], now: base, allowTitles: false)
        cache.receive(["type":"events","state":"ready","sources":[["id":"work","name":"Synthetic"]],"rows":[]], now: base, allowTitles: false)
        cache.receive(["type":"reminders","state":"timeout"], now: base, allowTitles: false)
        cache.finish(failure: nil)
        let partial = cache.snapshot(now: base)
        precondition(partial["eventsState"] as? String == "ready" && partial["eventsStale"] as? Bool == false)
        precondition(partial["remindersState"] as? String == "ready" && partial["remindersStale"] as? Bool == true)
        cache.discardOldReads(now: base.addingTimeInterval(25*3600), calendar: calendar)
        precondition((cache.snapshot(now: base)["reminders"] as? [[String:Any]])?.isEmpty == true)
        var plan = CalendarRefreshPlan()
        plan.checked(now: base, transient: false)
        precondition(!plan.ready(now: base.addingTimeInterval(599)) && plan.ready(now: base.addingTimeInterval(600)))
        for wait in [4.0,12,30,90,240,600,600] {
            plan.checked(now: base, transient: true)
            precondition(!plan.ready(now: base.addingTimeInterval(wait-1)) && plan.ready(now: base.addingTimeInterval(wait)))
        }
        plan.checked(now: base, transient: false)
        precondition(plan.failures == 0)
        print("Calendar model: daylight saving, midnight/multi-day, recurrence/dedup, attendance, overlaps, due/completed, source states, true unavailable, local two-day timeline and DST, isolated stale/revoked scopes and 600-second cadence OK")
    }
}
