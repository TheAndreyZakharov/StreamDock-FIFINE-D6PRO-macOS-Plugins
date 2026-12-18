import Foundation

/// A day is a half-open local calendar interval, not 86,400 seconds.
struct CalendarStats {
    struct Event {
        let id, source, title: String
        let start, end: Date
        let allDay: Bool
        let color: String?

        init?(_ row: [String: Any], parser: ISO8601DateFormatter) {
            guard let src = row["source"] as? String,
                  let startText = row["start"] as? String, let start = parser.date(from: startText),
                  let endText = row["end"] as? String, let end = parser.date(from: endText), end >= start,
                  row["cancelled"] as? Bool != true else { return nil }
            id = row["id"] as? String ?? ""
            source = src
            title = row["title"] as? String ?? ""
            self.start = start
            self.end = end
            allDay = row["allDay"] as? Bool == true
            color = row["color"] as? String
        }

        func overlaps(_ interval: DateInterval) -> Bool {
            start < interval.end && (end > interval.start || (start == end && start >= interval.start))
        }
    }

    struct Task {
        let id, source, title: String
        let due, completed: Date?
        let dueAllDay: Bool
        init?(_ row: [String: Any], parser: ISO8601DateFormatter) {
            guard let src = row["source"] as? String else { return nil }
            id = row["id"] as? String ?? ""
            source = src
            title = row["title"] as? String ?? "Reminder"
            due = (row["due"] as? String).flatMap { parser.date(from: $0) }
            completed = (row["completed"] as? String).flatMap { parser.date(from: $0) }
            dueAllDay = row["dueAllDay"] as? Bool == true
        }
    }

    struct Feed {
        let state: String
        let sourceCount: Int
        let missingCount: Int
        let ids: Set<String>
        var canRead: Bool { state == "ready" || state == "selectionPartial" }
        var complete: Bool { state == "ready" }

        init(snapshot: [String: Any], settings: [String: Any], stateKey: String,
             authorization: String, sourceKey: String) {
            let all = Set((snapshot[sourceKey] as? [[String: String]] ?? []).compactMap { $0["id"] })
            let selected = (settings[sourceKey] as? [String]).map(Set.init)
            let raw = snapshot[stateKey] as? String ?? "unknown"
            sourceCount = all.count
            missingCount = selected?.subtracting(all).count ?? 0
            ids = selected.map { $0.intersection(all) } ?? all
            if raw != "ready" { state = raw }
            else if snapshot[authorization] as? Bool != true { state = "denied" }
            else if all.isEmpty { state = "noSources" }
            else if selected?.isEmpty == true { state = "noneSelected" }
            else if ids.isEmpty { state = "selectionMissing" }
            else if missingCount > 0 { state = "selectionPartial" }
            else { state = "ready" }
        }

        func reading(_ value: Int?) -> String {
            guard let value, canRead else { return "—" }
            if !complete { return value > 0 ? "\(value)+" : "—" }
            return String(value)
        }
    }

    let calendar: Calendar
    let now: Date
    let settings: [String: Any]
    let eventFeed, reminderFeed, completedFeed: Feed
    var eventsReady: Bool { eventFeed.canRead }
    var remindersReady: Bool { reminderFeed.canRead }
    var completedReady: Bool { completedFeed.canRead }
    let events: [Event]
    let tasks: [Task]
    let completed: [Task]
    private let eventColors, taskColors: [String: String]

    init(snapshot: [String: Any], settings: [String: Any], now: Date, calendar: Calendar) {
        self.calendar = calendar
        self.now = now
        self.settings = settings
        let eventFeed = Feed(snapshot: snapshot, settings: settings, stateKey: "eventsState",
                             authorization: "eventsAuthorized", sourceKey: "eventSources")
        let reminderFeed = Feed(snapshot: snapshot, settings: settings, stateKey: "remindersState",
                                authorization: "remindersAuthorized", sourceKey: "reminderSources")
        let completedFeed = Feed(snapshot: snapshot, settings: settings, stateKey: "completedState",
                                 authorization: "remindersAuthorized", sourceKey: "reminderSources")
        self.eventFeed = eventFeed
        self.reminderFeed = reminderFeed
        self.completedFeed = completedFeed
        func colors(_ key: String) -> [String: String] {
            var mapped: [String: String] = [:]
            for row in snapshot[key] as? [[String: String]] ?? [] {
                if let id = row["id"], let color = row["color"] { mapped[id] = color }
            }
            return mapped
        }
        eventColors = colors("eventSources")
        taskColors = colors("reminderSources")
        let parser = ISO8601DateFormatter()
        var occurrences = Set<[String]>()
        let eventRows = eventFeed.canRead ? (snapshot["events"] as? [[String: Any]] ?? []) : []
        events = eventRows.compactMap { row in
            guard let event = Event(row, parser: parser), eventFeed.ids.contains(event.source),
                  !event.allDay || settings["allDay"] as? Bool == true,
                  row["declined"] as? Bool != true || settings["includeDeclined"] as? Bool == true else { return nil }
            if !event.id.isEmpty && !occurrences.insert([event.source, event.id, String(event.start.timeIntervalSince1970), String(event.end.timeIntervalSince1970)]).inserted { return nil }
            return event
        }.sorted { $0.start == $1.start ? $0.end < $1.end : $0.start < $1.start }
        func taskRows(_ key: String, feed: Feed, needsCompletion: Bool) -> [Task] {
            guard feed.canRead else { return [] }
            var identifiers = Set<[String]>()
            return (snapshot[key] as? [[String: Any]] ?? []).compactMap { row in
                guard let task = Task(row, parser: parser), feed.ids.contains(task.source),
                      (task.completed != nil) == needsCompletion else { return nil }
                if !task.id.isEmpty && !identifiers.insert([task.source, task.id]).inserted { return nil }
                return task
            }
        }
        tasks = taskRows("reminders", feed: reminderFeed, needsCompletion: false)
        completed = taskRows("completedReminders", feed: completedFeed, needsCompletion: true)
    }

    func color(for event: Event) -> String? { eventColors[event.source] ?? event.color }

    /// Most represented colors first, with stable tie ordering. Any unusually
    /// large palette is capped at LCD legibility; the tail gets a neutral segment.
    func sourceSegments(events items: [Event], tasks reminders: [Task]) -> [(hex: String, count: Int)] {
        func normalized(_ value: String?) -> String? {
            guard let value, value.count == 7, value.first == "#", UInt32(value.dropFirst(), radix: 16) != nil else { return nil }
            return value.lowercased()
        }
        var counts: [String: Int] = [:]
        for event in items {
            if let value = normalized(eventColors[event.source]) ?? normalized(event.color) { counts[value, default: 0] += 1 }
        }
        for task in reminders {
            if let value = normalized(taskColors[task.source]) { counts[value, default: 0] += 1 }
        }
        let unsorted: [(hex: String, count: Int)] = counts.map { entry in (hex: entry.key, count: entry.value) }
        let ordered = unsorted.sorted { lhs, rhs in
            if lhs.count != rhs.count { return lhs.count > rhs.count }
            return lhs.hex < rhs.hex
        }
        guard ordered.count > 12 else { return ordered }
        return Array(ordered.prefix(11)) + [("#686868", ordered.dropFirst(11).reduce(0) { $0 + $1.count })]
    }

    var today: DateInterval? { day(0) }
    var tomorrow: DateInterval? { day(1) }
    func day(_ offset: Int) -> DateInterval? {
        calendar.date(byAdding: .day, value: offset, to: now).flatMap { calendar.dateInterval(of: .day, for: $0) }
    }
    func week(_ offset: Int) -> DateInterval? {
        calendar.date(byAdding: .weekOfYear, value: offset, to: now).flatMap { calendar.dateInterval(of: .weekOfYear, for: $0) }
    }
    func customDay(_ value: String?) -> DateInterval? {
        guard let value, value.count == 10 else { return nil }
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = calendar.timeZone
        formatter.dateFormat = "yyyy-MM-dd"
        guard let date = formatter.date(from: value), formatter.string(from: date) == value,
              let first = day(-7), let last = day(30), date >= first.start && date < last.end else { return nil }
        return calendar.dateInterval(of: .day, for: date)
    }
    func events(in interval: DateInterval?, mode: String = "total", includeOngoing: Bool = true) -> [Event] {
        guard let interval else { return [] }
        return events.filter { event in
            guard event.overlaps(interval) else { return false }
            switch mode {
            case "remaining": return event.start >= now || (event.end > now && (includeOngoing || event.allDay))
            case "current": return event.start <= now && now < event.end
            case "elapsed": return event.end <= now
            default: return true
            }
        }
    }

    func tasks(in interval: DateInterval?, overdue: Bool = false) -> [Task] {
        guard let interval else { return [] }
        return tasks.filter { task in
            guard let due = task.due else { return false }
            return due < interval.end && (overdue || due >= interval.start)
        }
    }

    var overdue: [Task] {
        tasks.filter { task in
            guard let due = task.due else { return false }
            if task.dueAllDay, let end = calendar.dateInterval(of: .day, for: due)?.end { return end <= now }
            return due < now
        }
    }
    var undated: Int { tasks.filter { $0.due == nil }.count }
    var completedToday: Int {
        guard let today else { return 0 }
        return completed.filter { $0.completed.map { $0 >= today.start && $0 < today.end } ?? false }.count
    }

    func firstMeeting(in interval: DateInterval?) -> Event? {
        guard let interval else { return nil }
        return events.first { !$0.allDay && $0.start >= interval.start && $0.start < interval.end }
    }
    func lastMeeting(in interval: DateInterval?) -> Event? {
        guard let interval else { return nil }
        return events.last { !$0.allDay && $0.start >= interval.start && $0.start < interval.end }
    }

    func nextEvent(includeOngoing: Bool, days: Int) -> (event: Event, ongoing: Bool)? {
        guard let limit = day(min(max(days, 1), 30))?.end else { return nil }
        if includeOngoing, let event = events.filter({ !$0.allDay && $0.start <= now && $0.end > now })
            .min(by: { $0.end < $1.end }) { return (event, true) }
        return events.first(where: { $0.start >= now && $0.start < limit }).map { ($0, false) }
    }
    var nextTask: Task? {
        tasks.filter { $0.due.map { $0 >= now } ?? false }.min { ($0.due ?? .distantFuture) < ($1.due ?? .distantFuture) }
    }

    /// Busy time is interval union, so concurrent meetings do not inflate it.
    func busyMinutes(in interval: DateInterval?) -> Int {
        guard let interval else { return 0 }
        var end = interval.start
        var seconds: TimeInterval = 0
        for event in events(in: interval) where !event.allDay {
            let start = max(end, event.start, interval.start)
            let finish = min(event.end, interval.end)
            if finish > start {
                seconds += finish.timeIntervalSince(start)
                end = finish
            }
        }
        return Int(seconds / 60)
    }
}
