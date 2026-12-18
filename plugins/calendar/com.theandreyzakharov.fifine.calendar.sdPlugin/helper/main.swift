import AppKit
import EventKit
import Foundation

let args = ProcessInfo.processInfo.arguments
// No EventKit store or permission dialog for an unauthenticated caller.
guard let flag = args.firstIndex(of: "--reply-socket"), args.indices.contains(flag + 1),
      let caller = try? CalendarReplySocket.Client(path: args[flag + 1], verify: CalendarPeerIdentity.isPlugin)
else { exit(1) }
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

var authorization: (String, String)?
func reportAuthorization() {
    let rights = (access(.event), access(.reminder))
    if authorization?.0 == rights.0 && authorization?.1 == rights.1 { return }
    authorization = rights
    guard caller.publish(["type":"auth", "events":rights.0, "reminders":rights.1]) else { exit(1) }
}

// Publish the authoritative decision before constructing or querying a
// potentially slow EventKit store, so revocation is not held behind reads.
reportAuthorization()
let store = EKEventStore()

/// EventKit may complete off the main thread while AppKit presents the prompt.
final class Reply<T>: @unchecked Sendable {
    private let lock = NSLock()
    private var result: T?
    func give(_ value: T) { lock.withLock { result = value } }
    var current: T? { lock.withLock { result } }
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
reportAuthorization()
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

func report(_ type: String, _ state: String, sources: [[String: String]] = [], rows: [[String: Any]] = [], titles: Bool = false) {
    reportAuthorization()
    let access = authorization.map { type == "events" ? $0.0 : $0.1 } ?? "unknown"
    guard caller.publish(["type":type, "state":access == "fullAccess" ? state : access,
                          "sources":access == "fullAccess" ? sources : [],
                          "rows":access == "fullAccess" ? rows : [], "titles":titles]) else { exit(1) }
}

func readEvents() {
    let includeTitles = args.contains("--include-event-titles")
    guard access(.event) == "fullAccess",
          let start = calendar.date(byAdding: .day, value: -7, to: today),
          let end = calendar.date(byAdding: .day, value: 31, to: today) else {
        report("events", "failed")
        return
    }
    func fetchEvents() -> ([[String: Any]], [[String: String]]) {
        let predicate = store.predicateForEvents(withStart: start, end: end, calendars: nil)
        var observed: [String:[String:String]] = [:]
        let rows: [[String:Any]] = store.events(matching: predicate).compactMap { event in
            guard event.status != .canceled, let eventStart = event.startDate, let eventEnd = event.endDate,
                  let source = event.calendar else { return nil }
            let id = source.calendarIdentifier
            if observed[id] == nil { observed[id] = sourceRow(source) }
            var row: [String: Any] = [
                "id": event.eventIdentifier ?? event.calendarItemIdentifier,
                "source": id, "start": iso.string(from: eventStart), "end": iso.string(from: eventEnd),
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
        store.reset()
        sources = store.calendars(for: .event)
        read = fetchEvents()
    }
    let enumerated = Set(sources.map(\.calendarIdentifier))
    let visible = sources.map(sourceRow) + read.1.filter { !enumerated.contains($0["id", default: ""]) }
    report("events", visible.isEmpty ? "noSources" : "ready", sources: visible, rows: read.0, titles: includeTitles)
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
func readReminders() {
    guard access(.reminder) == "fullAccess",
          let tomorrow = calendar.date(byAdding: .day, value: 1, to: today) else {
        report("reminders", "failed")
        report("completed", "failed")
        return
    }
    let sources = store.calendars(for: .reminder)
    guard !sources.isEmpty else {
        report("reminders", "noSources")
        report("completed", "noSources")
        return
    }
    let inventory = sources.map(sourceRow)
    let checks = [
        ("reminders", store.predicateForIncompleteReminders(withDueDateStarting: nil, ending: nil, calendars: sources)),
        ("completed", store.predicateForCompletedReminders(withCompletionDateStarting: today, ending: tomorrow, calendars: sources))
    ]
    // The two queries already have asynchronous EventKit callbacks. Let
    // them share one deadline rather than blocking for two full timeouts.
    var pending = checks.map { (kind, predicate) in
        let reply = Reply<ReminderResult>()
        let token = store.fetchReminders(matching: predicate) { rows in reply.give(rows.map(ReminderResult.items) ?? .failed) }
        return (kind, reply, token)
    }
    let deadline = ProcessInfo.processInfo.systemUptime + 6
    while !pending.isEmpty && ProcessInfo.processInfo.systemUptime < deadline {
        pending = pending.filter { kind, reply, _ in
            guard let result = reply.current else { return true }
            switch result {
            case .items(let rows):
                report(kind, "ready", sources: inventory,
                       rows: rows.filter { $0.isCompleted == (kind == "completed") }.compactMap(reminderRow))
            case .failed: report(kind, "failed")
            }
            return false
        }
        if !pending.isEmpty && !RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.05)) {
            Thread.sleep(forTimeInterval: 0.01)
        }
    }
    for (kind, _, token) in pending {
        store.cancelFetchRequest(token)
        report(kind, "timeout")
    }
}

if args.contains("--reminders-first") { readReminders(); readEvents() }
else { readEvents(); readReminders() }
reportAuthorization()
var completion: [String: Any] = ["type":"complete"]
if let permissionResult, let permissionKind {
    completion["permissionResult"] = permissionResult
    completion["permissionKind"] = permissionKind
}
guard caller.publish(completion) else { exit(1) }
