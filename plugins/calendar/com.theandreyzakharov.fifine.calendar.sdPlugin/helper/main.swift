import AppKit
import EventKit
import Foundation

let args = ProcessInfo.processInfo.arguments
// No EventKit store or permission dialog for an unauthenticated caller.
guard let flag = args.firstIndex(of: "--reply-socket"), args.indices.contains(flag + 1),
      let caller = try? CalendarReplySocket.Client(path: args[flag + 1], verify: CalendarPeerIdentity.isPlugin)
else { exit(1) }
let store = EKEventStore()
let calendar = Calendar.current
let iso = ISO8601DateFormatter()

func access(_ entity: EKEntityType) -> String {
    switch EKEventStore.authorizationStatus(for: entity) {
    case .fullAccess: return "fullAccess"
    case .writeOnly: return "writeOnly"
    case .notDetermined: return "notDetermined"
    case .restricted: return "restricted"
    case .denied: return "denied"
    @unknown default: return "unknown"
    }
}

if args.contains("--watch-eventkit") {
    // Watch mode only transmits fixed signals. No event/reminder objects,
    // titles, or permissions requests travel over the notification stream.
    let granted = { (access(.event) == "fullAccess", access(.reminder) == "fullAccess") }
    var previous = granted()
    guard previous.0 || previous.1 else { exit(1) }
    final class Notifications: @unchecked Sendable {
        private let lock = NSLock()
        private var pending = false
        func signal() { lock.withLock { pending = true } }
        func take() -> Bool { lock.withLock { defer { pending = false }; return pending } }
    }
    let changes = Notifications()
    let observation = NotificationCenter.default.addObserver(forName: .EKEventStoreChanged, object: store, queue: nil) {
        _ in changes.signal()
    }
    let clock = { ProcessInfo.processInfo.systemUptime }
    let end = clock() + 175
    var heartbeat = clock() + 5
    var signalAfter = clock()
    var pending = false
    // Subscribe before acknowledging, so changes aren't lost during setup.
    if caller.send(.ready) {
        while clock() < end && !caller.stopped {
            let now = clock()
            if now >= heartbeat {
                heartbeat = now + 5
                let current = granted()
                if current != previous {
                    previous = current
                    pending = true
                }
                if !caller.send(.heartbeat) { break }
            }
            if changes.take() { pending = true }
            if pending && now >= signalAfter {
                if !caller.send(.changed) { break }
                if !previous.0 && !previous.1 { break }
                signalAfter = now + 0.22
                pending = false
            }
            if !RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.13)) {
                Thread.sleep(forTimeInterval: 0.045)
            }
        }
    }
    NotificationCenter.default.removeObserver(observation)
    exit(0)
}

/// EventKit may complete off the main thread while AppKit presents the prompt.
final class Reply<T>: @unchecked Sendable {
    private let lock = NSLock()
    private var result: T?
    func give(_ value: T) { lock.withLock { result = value } }
    func wait(seconds: Double) -> T? {
        let stop = ProcessInfo.processInfo.systemUptime + seconds
        repeat {
            if let value = lock.withLock({ result }) { return value }
            if !RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.05)) {
                Thread.sleep(forTimeInterval: 0.01)
            }
        } while ProcessInfo.processInfo.systemUptime < stop
        return nil
    }
}

func request(_ entity: EKEntityType) -> String {
    switch access(entity) {
    case "fullAccess": return "granted"
    case "denied", "restricted": return "settings"
    default: break
    }
    let app = NSApplication.shared
    app.setActivationPolicy(.accessory)
    app.finishLaunching()
    let reply = Reply<String>()
    let completion: (Bool, Error?) -> Void = { granted, error in
        reply.give(error != nil && !granted ? "failed" : granted ? "granted" : "denied")
    }
    if entity == .event { store.requestFullAccessToEvents(completion: completion) }
    else { store.requestFullAccessToReminders(completion: completion) }
    let result = reply.wait(seconds: 72) ?? "timeout"
    if result == "granted" { store.reset() }
    return result
}

let permissionKind = args.contains("--request-events") ? "events" : args.contains("--request-reminders") ? "reminders" : nil
let permissionResult = permissionKind.map { request($0 == "events" ? .event : .reminder) }
let today = calendar.startOfDay(for: Date())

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

var eventSources: [[String: String]] = []
var reminderSources: [[String: String]] = []
var events: [[String: Any]] = []
var reminders: [[String: Any]] = []
var completedReminders: [[String: Any]] = []
var eventsState = access(.event)
var remindersState = access(.reminder)
var completedState = remindersState

if eventsState == "fullAccess", let start = calendar.date(byAdding: .day, value: -7, to: today),
   let end = calendar.date(byAdding: .day, value: 31, to: today) {
    let includeTitles = args.contains("--include-event-titles")
    func fetchEvents() -> ([[String: Any]], [[String: String]]) {
        // All calendars from this store, including subscribed and shared
        // calendars; explicit source choices are then applied per key.
        let predicate = store.predicateForEvents(withStart: start, end: end, calendars: nil)
        var observed: [String:[String:String]] = [:]
        let rows: [[String:Any]] = store.events(matching: predicate).compactMap { event in
            guard event.status != .canceled, let eventStart = event.startDate, let eventEnd = event.endDate,
                  let source = event.calendar else { return nil }
            let id = source.calendarIdentifier
            if observed[id] == nil { observed[id] = sourceRow(source) }
            var row: [String: Any] = [
                "id": event.eventIdentifier ?? event.calendarItemIdentifier,
                "source": source.calendarIdentifier,
                "start": iso.string(from: eventStart), "end": iso.string(from: eventEnd),
                "allDay": event.isAllDay,
                "declined": event.attendees?.contains(where: { $0.isCurrentUser && $0.participantStatus == .declined }) ?? false
            ]
            if includeTitles { row["title"] = event.title }
            if let color = source.cgColor.flatMap(colorHex) { row["color"] = color }
            return row
        }
        return (rows, observed.values.sorted { $0["id", default: ""] < $1["id", default: ""] })
    }
    var sources = store.calendars(for: .event)
    var read = fetchEvents()
    if read.0.isEmpty {
        // A waking or just-authorized store can be empty on its first query.
        store.reset()
        sources = store.calendars(for: .event)
        read = fetchEvents()
    }
    events = read.0
    let enumerated = Set(sources.map(\.calendarIdentifier))
    eventSources = sources.map(sourceRow) + read.1.filter { !enumerated.contains($0["id", default: ""]) }
    eventsState = eventSources.isEmpty ? "noSources" : "ready"
} else if eventsState == "fullAccess" {
    eventsState = "failed"
}

func reminderRow(_ reminder: EKReminder) -> [String: Any]? {
    guard let source = reminder.calendar else { return nil }
    var row: [String: Any] = ["id": reminder.calendarItemIdentifier, "source": source.calendarIdentifier]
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
    let token = store.fetchReminders(matching: predicate) { rows in reply.give(rows.map(ReminderResult.items) ?? .failed) }
    switch reply.wait(seconds: 6) {
    case .items(let rows)?: return ("ready", rows)
    case .failed?: return ("failed", [])
    case nil:
        store.cancelFetchRequest(token)
        return ("timeout", [])
    }
}

if remindersState == "fullAccess", let tomorrow = calendar.date(byAdding: .day, value: 1, to: today) {
    let sources = store.calendars(for: .reminder)
    reminderSources = sources.map(sourceRow)
    if sources.isEmpty {
        remindersState = "noSources"
        completedState = "noSources"
    } else {
        let incomplete = fetch(store.predicateForIncompleteReminders(withDueDateStarting: nil, ending: nil, calendars: sources))
        remindersState = incomplete.0
        reminders = incomplete.1.filter { !$0.isCompleted }.compactMap(reminderRow)
        let finished = fetch(store.predicateForCompletedReminders(withCompletionDateStarting: today, ending: tomorrow, calendars: sources))
        completedState = finished.0
        completedReminders = finished.1.filter(\.isCompleted).compactMap(reminderRow)
    }
} else if remindersState == "fullAccess" {
    remindersState = "failed"
    completedState = "failed"
}

// Access may be revoked during a read. Do not disclose old rows or sources.
let eventsAuthorized = access(.event) == "fullAccess"
let remindersAuthorized = access(.reminder) == "fullAccess"
if !eventsAuthorized { eventsState = access(.event); eventSources = []; events = [] }
if !remindersAuthorized {
    remindersState = access(.reminder); completedState = remindersState
    reminderSources = []; reminders = []; completedReminders = []
}

var snapshot: [String: Any] = [
    "eventsAuthorized": eventsAuthorized, "remindersAuthorized": remindersAuthorized,
    "eventsState": eventsState, "remindersState": remindersState, "completedState": completedState,
    "eventSources": eventSources, "reminderSources": reminderSources,
    "events": events, "reminders": reminders, "completedReminders": completedReminders,
    "eventTitlesIncluded": args.contains("--include-event-titles")
]
if let permissionResult, let permissionKind {
    snapshot["permissionResult"] = permissionResult
    snapshot["permissionKind"] = permissionKind
}
guard let json = try? JSONSerialization.data(withJSONObject: snapshot),
      caller.send(json) else { exit(1) }
