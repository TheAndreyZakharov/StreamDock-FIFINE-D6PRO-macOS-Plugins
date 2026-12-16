import AppKit
import EventKit
import Foundation

let store = EKEventStore()
let args = ProcessInfo.processInfo.arguments
print("bundle=\(Bundle.main.bundleIdentifier ?? "none")")
print("eventsStatus=\(EKEventStore.authorizationStatus(for: .event).rawValue)")
print("remindersStatus=\(EKEventStore.authorizationStatus(for: .reminder).rawValue)")

if args.contains("--request-events") {
    let app = NSApplication.shared
    app.setActivationPolicy(.accessory)
    var finished = false
    store.requestFullAccessToEvents { granted, error in
        print("eventsGranted=\(granted) error=\(error?.localizedDescription ?? "none")")
        finished = true
    }
    while !finished { RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.1)) }
}
if args.contains("--request-reminders") {
    let app = NSApplication.shared
    app.setActivationPolicy(.accessory)
    var finished = false
    store.requestFullAccessToReminders { granted, error in
        print("remindersGranted=\(granted) error=\(error?.localizedDescription ?? "none")")
        finished = true
    }
    while !finished { RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.1)) }
}

if args.contains("--counts") {
    if EKEventStore.authorizationStatus(for: .event) == .fullAccess {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: Date())
        let end = calendar.date(byAdding: .day, value: 2, to: start)!
        let sources = store.calendars(for: .event)
        let events = store.events(matching: store.predicateForEvents(withStart: start, end: end, calendars: sources))
        print("calendarCount=\(sources.count) eventCount=\(events.count)")
    }
    if EKEventStore.authorizationStatus(for: .reminder) == .fullAccess {
        print("reminderListCount=\(store.calendars(for: .reminder).count)")
    }
}
