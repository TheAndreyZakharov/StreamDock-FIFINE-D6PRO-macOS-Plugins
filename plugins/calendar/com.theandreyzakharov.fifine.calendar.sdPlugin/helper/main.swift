import AppKit
import EventKit
import Foundation

let store = EKEventStore()
let args = ProcessInfo.processInfo.arguments

func authorized(_ entity: EKEntityType) -> Bool {
    let status = EKEventStore.authorizationStatus(for: entity)
    if #available(macOS 14.0, *) { return status == .fullAccess }
    return status == .authorized
}

func request(_ entity: EKEntityType) {
    fputs("EventKit status before request: \(EKEventStore.authorizationStatus(for: entity).rawValue)\n", stderr)
    let app = NSApplication.shared
    app.setActivationPolicy(.accessory)
    app.finishLaunching()
    let semaphore = DispatchSemaphore(value: 0)
    let completion: (Bool, Error?) -> Void = { granted, error in
        if let error { fputs("EventKit request failed: \(error)\n", stderr) }
        fputs("EventKit request \(entity == .event ? "events" : "reminders"): granted=\(granted)\n", stderr)
        semaphore.signal()
    }
    if entity == .event { store.requestFullAccessToEvents(completion: completion) }
    else { store.requestFullAccessToReminders(completion: completion) }
    while semaphore.wait(timeout: .now()) == .timedOut {
        RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.1))
    }
    fputs("EventKit status after request: \(EKEventStore.authorizationStatus(for: entity).rawValue)\n", stderr)
}

if args.contains("--request-events") { request(.event) }
if args.contains("--request-reminders") { request(.reminder) }

let eventsAuthorized = authorized(.event)
let remindersAuthorized = authorized(.reminder)
let date = ISO8601DateFormatter()
var eventSources: [[String: String]] = []
var reminderSources: [[String: String]] = []
var events: [[String: Any]] = []
var reminders: [[String: Any]] = []

if eventsAuthorized {
    let sources = store.calendars(for: .event)
    eventSources = sources.map { ["id": $0.calendarIdentifier, "name": $0.title] }
    let start = Calendar.current.startOfDay(for: Date())
    let end = Calendar.current.date(byAdding: .day, value: 2, to: start)!
    for event in store.events(matching: store.predicateForEvents(withStart: start, end: end, calendars: sources)) {
        events.append([
            "id": event.eventIdentifier ?? UUID().uuidString,
            "source": event.calendar.calendarIdentifier,
            "title": event.title ?? "Event",
            "start": date.string(from: event.startDate),
            "end": date.string(from: event.endDate),
            "allDay": event.isAllDay
        ])
    }
}

if remindersAuthorized {
    let sources = store.calendars(for: .reminder)
    reminderSources = sources.map { ["id": $0.calendarIdentifier, "name": $0.title] }
    let predicate = store.predicateForIncompleteReminders(withDueDateStarting: nil, ending: nil, calendars: sources)
    var loaded: [EKReminder]?
    store.fetchReminders(matching: predicate) { loaded = $0 }
    let deadline = Date().addingTimeInterval(10)
    while loaded == nil && Date() < deadline {
        RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.1))
    }
    for reminder in loaded ?? [] {
        var item: [String: Any] = [
            "id": reminder.calendarItemIdentifier,
            "source": reminder.calendar.calendarIdentifier,
            "title": reminder.title ?? "Reminder"
        ]
        if let due = reminder.dueDateComponents.flatMap({ Calendar.current.date(from: $0) }) {
            item["due"] = date.string(from: due)
        }
        reminders.append(item)
    }
}

let snapshot: [String: Any] = [
    "eventsAuthorized": eventsAuthorized,
    "remindersAuthorized": remindersAuthorized,
    "eventSources": eventSources,
    "reminderSources": reminderSources,
    "events": events,
    "reminders": reminders
]
if let data = try? JSONSerialization.data(withJSONObject: snapshot, options: [.sortedKeys]),
   let string = String(data: data, encoding: .utf8) { print(string) }
