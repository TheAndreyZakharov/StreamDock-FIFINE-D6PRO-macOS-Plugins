import AppKit
import EventKit
import Foundation

let store = EKEventStore()
let args = ProcessInfo.processInfo.arguments
let calendar = Calendar.current
let now = Date()
let iso = ISO8601DateFormatter()

func authorized(_ entity: EKEntityType) -> Bool {
    EKEventStore.authorizationStatus(for: entity) == .fullAccess
}

/// EventKit may complete off the main thread while AppKit presents the prompt.
final class Reply<T>: @unchecked Sendable {
    private let lock = NSLock()
    private var result: T?
    func give(_ value: T) {
        lock.lock()
        result = value
        lock.unlock()
    }
    func wait(seconds: Double) -> T? {
        let stop = ProcessInfo.processInfo.systemUptime + seconds
        repeat {
            lock.lock()
            let value = result
            lock.unlock()
            if let value { return value }
            if !RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.05)) {
                Thread.sleep(forTimeInterval: 0.01)
            }
        } while ProcessInfo.processInfo.systemUptime < stop
        return nil
    }
}

func request(_ entity: EKEntityType) -> String {
    let label = entity == .event ? "events" : "reminders"
    fputs("EventKit status before request: \(EKEventStore.authorizationStatus(for: entity).rawValue)\n", stderr)
    let app = NSApplication.shared
    app.setActivationPolicy(.accessory)
    app.finishLaunching()
    let reply = Reply<String>()
    let completion: (Bool, Error?) -> Void = { granted, error in
        if error != nil { fputs("EventKit permission request failed for \(label)\n", stderr) }
        reply.give(error != nil && !granted ? "failed" : (granted ? "granted" : "denied"))
    }
    if entity == .event { store.requestFullAccessToEvents(completion: completion) }
    else { store.requestFullAccessToReminders(completion: completion) }
    let result = reply.wait(seconds: 75) ?? "timeout"
    fputs("EventKit status after request: \(EKEventStore.authorizationStatus(for: entity).rawValue)\n", stderr)
    return result
}

let permissionResult: String?
if args.contains("--request-events") { permissionResult = request(.event) }
else if args.contains("--request-reminders") { permissionResult = request(.reminder) }
else { permissionResult = nil }

let eventsAuthorized = authorized(.event)
let remindersAuthorized = authorized(.reminder)
var eventSources: [[String: String]] = []
var reminderSources: [[String: String]] = []
var events: [[String: Any]] = []
var reminders: [[String: Any]] = []
var completedReminders: [[String: Any]] = []
var eventsState = eventsAuthorized ? "failed" : "denied"
var remindersState = remindersAuthorized ? "failed" : "denied"
var completedState = remindersAuthorized ? "failed" : "denied"
let today = calendar.startOfDay(for: now)

func colorHex(_ value: CGColor) -> String? {
    guard let color = NSColor(cgColor: value)?.usingColorSpace(.sRGB) else { return nil }
    return String(format: "#%02x%02x%02x", Int((color.redComponent * 255).rounded()),
                  Int((color.greenComponent * 255).rounded()), Int((color.blueComponent * 255).rounded()))
}

func sourceRow(_ item: EKCalendar) -> [String: String] {
    var row = ["id": item.calendarIdentifier, "name": item.title]
    row["color"] = item.cgColor.flatMap(colorHex)
    return row
}

if eventsAuthorized, let start = calendar.date(byAdding: .day, value: -7, to: today),
   let end = calendar.date(byAdding: .day, value: 31, to: today) {
    let sources = store.calendars(for: .event)
    eventSources = sources.map(sourceRow)
    let predicate = store.predicateForEvents(withStart: start, end: end, calendars: sources)
    var sourceColors: [String: String] = [:]
    for source in sources { sourceColors[source.calendarIdentifier] = source.cgColor.flatMap(colorHex) }
    events = store.events(matching: predicate).compactMap { event in
        guard event.status != .canceled, let eventStart = event.startDate, let eventEnd = event.endDate else { return nil }
        let source = event.calendar.calendarIdentifier
        var row: [String: Any] = [
            "id": event.eventIdentifier ?? event.calendarItemIdentifier,
            "source": source, "title": event.title ?? "Event",
            "start": iso.string(from: eventStart), "end": iso.string(from: eventEnd),
            "allDay": event.isAllDay,
            "declined": event.attendees?.contains(where: { $0.isCurrentUser && $0.participantStatus == .declined }) ?? false
        ]
        if let color = sourceColors[source] { row["color"] = color }
        return row
    }
    eventsState = "ready"
}

func reminderRow(_ reminder: EKReminder) -> [String: Any] {
    var row: [String: Any] = ["id": reminder.calendarItemIdentifier,
                              "source": reminder.calendar.calendarIdentifier, "title": reminder.title ?? "Reminder"]
    if let components = reminder.dueDateComponents {
        var dueCalendar = components.calendar ?? calendar
        if let zone = components.timeZone { dueCalendar.timeZone = zone }
        if let due = dueCalendar.date(from: components) { row["due"] = iso.string(from: due) }
        row["dueAllDay"] = components.hour == nil && components.minute == nil
    }
    if let completed = reminder.completionDate { row["completed"] = iso.string(from: completed) }
    return row
}

enum ReminderResult { case items([EKReminder]), failed }
func fetch(_ predicate: NSPredicate) -> (String, [EKReminder]) {
    let reply = Reply<ReminderResult>()
    let token = store.fetchReminders(matching: predicate) { rows in
        reply.give(rows.map(ReminderResult.items) ?? .failed)
    }
    switch reply.wait(seconds: 6) {
    case .items(let rows)?: return ("ready", rows)
    case .failed?: return ("failed", [])
    case nil:
        store.cancelFetchRequest(token)
        return ("timeout", [])
    }
}

if remindersAuthorized, let tomorrow = calendar.date(byAdding: .day, value: 1, to: today) {
    let sources = store.calendars(for: .reminder)
    reminderSources = sources.map(sourceRow)
    let incomplete: (String, [EKReminder]) = sources.isEmpty ? ("ready", []) : fetch(store.predicateForIncompleteReminders(withDueDateStarting: nil, ending: nil, calendars: sources))
    remindersState = incomplete.0
    reminders = incomplete.1.filter { !$0.isCompleted }.map(reminderRow)
    let finished: (String, [EKReminder]) = sources.isEmpty ? ("ready", []) : fetch(store.predicateForCompletedReminders(withCompletionDateStarting: today, ending: tomorrow, calendars: sources))
    completedState = finished.0
    completedReminders = finished.1.filter(\.isCompleted).map(reminderRow)
}

var snapshot: [String: Any] = [
    "eventsAuthorized": eventsAuthorized, "remindersAuthorized": remindersAuthorized,
    "eventsState": eventsState, "remindersState": remindersState, "completedState": completedState,
    "eventSources": eventSources, "reminderSources": reminderSources,
    "events": events, "reminders": reminders, "completedReminders": completedReminders
]
if let permissionResult { snapshot["permissionResult"] = permissionResult }
do {
    let data = try JSONSerialization.data(withJSONObject: snapshot, options: [.sortedKeys])
    guard let json = String(data: data, encoding: .utf8) else { exit(1) }
    print(json)
} catch {
    fputs("Cannot encode Calendar snapshot\n", stderr)
    exit(1)
}
