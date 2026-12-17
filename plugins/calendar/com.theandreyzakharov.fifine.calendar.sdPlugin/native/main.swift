import AppKit
import CoreText
import Foundation

private let prefix = "com.theandreyzakharov.fifine.calendar."
private let actions: Set<String> = ["today", "tomorrow", "next", "reminders", "overview"]

struct CalendarKey {
    var action: String
    var settings: [String: Any]
}

final class CalendarPlugin: NSObject, URLSessionWebSocketDelegate {
    private let uuid: String
    private let registerEvent: String
    private let helper: URL
    private var session: URLSession!
    private var socket: URLSessionWebSocketTask!
    private let frames = FrameQueue()
    private lazy var motion = KeyMotion(frames, socket)
    private var style = KeyStyle()
    private var contexts: [String: CalendarKey] = [:]
    private var snapshot: [String: Any] = [:]
    private var refreshing = false
    private var pendingPermissions: [String] = []
    private var pendingRefresh = false
    private var dayStamp = Calendar.current.startOfDay(for: Date())
    private var zoneStamp = TimeZone.current.identifier

    init(port: String, uuid: String, registerEvent: String) {
        self.uuid = uuid
        self.registerEvent = registerEvent
        helper = URL(fileURLWithPath: ProcessInfo.processInfo.arguments[0]).deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("helper/FIFINE Calendar Helper.app/Contents/MacOS/CalendarHelper")
        super.init()
        session = URLSession(configuration: .default, delegate: self, delegateQueue: nil)
        socket = session.webSocketTask(with: URL(string: "ws://127.0.0.1:\(port)")!)
        socket.resume()
        receive()
        Timer.scheduledTimer(withTimeInterval: 120, repeats: true) { [weak self] _ in if self?.contexts.isEmpty == false { self?.refresh() } }
        Timer.scheduledTimer(withTimeInterval: 15, repeats: true) { [weak self] _ in
            guard let self else { return }
            let day = Calendar.current.startOfDay(for: Date())
            let zone = TimeZone.current.identifier
            if day != self.dayStamp || zone != self.zoneStamp {
                self.dayStamp = day
                self.zoneStamp = zone
                if !self.contexts.isEmpty { self.refresh() }
            }
            self.drawAll()
        }
        NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in
            guard let self, !self.contexts.isEmpty else { return }
            self.refresh()
        }
    }

    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask,
                    didOpenWithProtocol protocol: String?) { send(["event": registerEvent, "uuid": uuid]) }

    private func send(_ object: [String: Any]) {
        guard let data = try? JSONSerialization.data(withJSONObject: object),
              let value = String(data: data, encoding: .utf8) else { return }
        socket.send(.string(value)) { error in
            if let error { fputs("Calendar send: \(error)\n", stderr) }
        }
    }

    private func receive() {
        socket.receive { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let message):
                if case .string(let text) = message, let data = text.data(using: .utf8),
                   let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    DispatchQueue.main.async { self.handle(object) }
                }
                self.receive()
            case .failure:
                // The host owns our lifetime; do not leave timers or HID writes running.
                DispatchQueue.main.async { exit(0) }
            }
        }
    }

    private func handle(_ message: [String: Any]) {
        guard let event = message["event"] as? String,
              let context = message["context"] as? String else { return }
        let action = (message["action"] as? String)?.replacingOccurrences(of: prefix, with: "") ?? ""
        let payload = message["payload"] as? [String: Any] ?? [:]
        if event == "willDisappear" { motion.forget(context) }
        if event == "sendToPlugin", payload["requestPreview"] as? Bool == true {
            guard let key = contexts[context], let image = render(key)?.png(0) else { return }
            send(["event": "sendToPropertyInspector", "context": context, "action": prefix + key.action,
                  "payload": ["keyPreview": "data:image/png;base64,\(image.base64EncodedString())"]])
            return
        }
        switch event {
        case "willAppear":
            guard actions.contains(action) else { return }
            if contexts.isEmpty { refresh() }
            contexts[context] = CalendarKey(action: action, settings: payload["settings"] as? [String: Any] ?? [:])
            draw(context)
        case "willDisappear": contexts.removeValue(forKey: context)
        case "didReceiveSettings":
            guard var key = contexts[context] else { return }
            key.settings = payload["settings"] as? [String: Any] ?? [:]
            contexts[context] = key
            draw(context)
        case "keyUp":
            if var key = contexts[context], key.settings["cycleOnPress"] as? Bool == true {
                let modes: [String: (String, [String])] = [
                    "today": ("todayMode", ["remaining", "total", "current", "elapsed"]),
                    "tomorrow": ("tomorrowDisplay", ["count", "split", "schedule"]),
                    "reminders": ("reminderMode", ["today", "tomorrow", "all", "completed", "overdue", "next"]),
                    "overview": ("overviewMode", ["days", "week", "weekLeft", "nextWeek", "deadline", "custom"])
                ]
                if let (field, values) = modes[key.action] {
                    let index = values.firstIndex(of: key.settings[field] as? String ?? "") ?? 0
                    key.settings[field] = values[(index + 1) % values.count]
                    contexts[context] = key
                    send(["event": "setSettings", "context": context, "payload": key.settings])
                    draw(context)
                }
            }
            refresh()
        case "sendToPlugin":
            guard var key = contexts[context] else { return }
            if let settings = payload["settings"] as? [String: Any] {
                key.settings.merge(settings) { _, new in new }
                contexts[context] = key
                send(["event": "setSettings", "context": context, "payload": key.settings])
                draw(context)
            }
            if payload["requestEvents"] as? Bool == true { refresh(request: "--request-events") }
            else if payload["requestReminders"] as? Bool == true { refresh(request: "--request-reminders") }
            else if payload["refresh"] as? Bool == true { refresh() }
            sendSources(context)
        default: break
        }
    }

    private func runHelper(_ argument: String?) -> [String: Any]? {
        if DeckRuntime.isolated != nil {
            guard argument == nil, let data = try? Data(contentsOf: DeckRuntime.home.appendingPathComponent("calendar-fixture.json"))
            else { return nil }
            return (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
        }
        let process = Process()
        process.executableURL = helper
        process.arguments = argument.map { [$0] } ?? []
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = FileHandle.nullDevice
        do {
            try process.run()
            let deadline = DispatchWorkItem { if process.isRunning { process.terminate() } }
            DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + (argument == nil ? 20 : 95), execute: deadline)
            defer { deadline.cancel() }
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()
            guard process.terminationStatus == 0 else { return nil }
            return try JSONSerialization.jsonObject(with: data) as? [String: Any]
        } catch { return nil }
    }

    private func refresh(request: String? = nil) {
        if refreshing {
            if let request {
                if !pendingPermissions.contains(request) { pendingPermissions.append(request) }
            } else { pendingRefresh = true }
            return
        }
        refreshing = true
        DispatchQueue.global(qos: .utility).async { [weak self] in
            guard let self else { return }
            let result = self.runHelper(request)
            DispatchQueue.main.async {
                self.snapshot = result ?? ["error": true]
                self.refreshing = false
                self.drawAll()
                for context in self.contexts.keys { self.sendSources(context) }
                if !self.pendingPermissions.isEmpty { self.refresh(request: self.pendingPermissions.removeFirst()) }
                else if self.pendingRefresh {
                    self.pendingRefresh = false
                    self.refresh()
                }
            }
        }
    }

    private func sendSources(_ context: String) {
        guard let key = contexts[context] else { return }
        send(["event": "sendToPropertyInspector", "context": context,
              "action": prefix + key.action,
              "payload": ["error": snapshot["error"] ?? false, "eventsAuthorized": snapshot["eventsAuthorized"] ?? false,
                          "remindersAuthorized": snapshot["remindersAuthorized"] ?? false,
                          "eventsState": snapshot["eventsState"] ?? "unknown", "remindersState": snapshot["remindersState"] ?? "unknown",
                          "completedState": snapshot["completedState"] ?? "unknown",
                          "permissionResult": snapshot["permissionResult"] ?? "",
                          "eventSources": snapshot["eventSources"] ?? [],
                          "reminderSources": snapshot["reminderSources"] ?? []]])
    }

    private func drawAll() { for context in contexts.keys { draw(context) } }
    private func draw(_ context: String) {
        guard let key = contexts[context], let face = render(key) else { return }
        motion.show(face, on: context)
    }

    private func drawSourceBorder(_ bitmap: CGContext, _ segments: [(hex: String, count: Int)]) {
        guard !segments.isEmpty else { return }
        let outline = CGPath(roundedRect: CGRect(x: 5, y: 5, width: 116, height: 116),
                             cornerWidth: 12, cornerHeight: 12, transform: nil)
        let ring = outline.copy(strokingWithWidth: 3.5, lineCap: .round, lineJoin: .round, miterLimit: 2)
        bitmap.saveGState()
        defer { bitmap.restoreGState() }
        bitmap.addPath(ring)
        bitmap.clip()
        let total = Double(segments.reduce(0) { $0 + $1.count })
        var angle = Double.pi / 2
        for segment in segments {
            guard let rgb = UInt32(segment.hex.dropFirst(), radix: 16) else { continue }
            let color = NSColor(srgbRed: CGFloat((rgb >> 16) & 255) / 255,
                                green: CGFloat((rgb >> 8) & 255) / 255, blue: CGFloat(rgb & 255) / 255, alpha: 1)
            bitmap.setFillColor(color.cgColor)
            if segments.count == 1 {
                bitmap.fill(CGRect(x: 0, y: 0, width: 126, height: 126))
                return
            }
            let share = 0.55 * Double(segment.count) / total + 0.45 / Double(segments.count)
            let next = angle - 2 * Double.pi * share
            let wedge = CGMutablePath()
            wedge.move(to: CGPoint(x: 63, y: 63))
            let steps = max(2, Int(ceil(share * 144)))
            for step in 0...steps {
                let t = angle + (next - angle) * Double(step) / Double(steps)
                wedge.addLine(to: CGPoint(x: 63 + 100 * cos(t), y: 63 + 100 * sin(t)))
            }
            wedge.closeSubpath()
            bitmap.addPath(wedge)
            bitmap.fillPath()
            angle = next
        }
    }

    private func render(_ key: CalendarKey) -> KeyFace? {
        style = KeyStyle(key.settings)
        guard let bitmap = CGContext(data: nil, width: 126, height: 126, bitsPerComponent: 8,
                                     bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                     bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        bitmap.setFillColor(style.background.cgColor)
        bitmap.fill(CGRect(x: 0, y: 0, width: 126, height: 126))
        let expanded = !style.showTitle
        let accent = style.accent ?? NSColor(srgbRed: 1, green: 0.48, blue: 0.44, alpha: 1)
        let now = Date()
        let model = CalendarStats(snapshot: snapshot, settings: key.settings, now: now, calendar: .current)
        var borderEvents: [CalendarStats.Event] = []
        var borderTasks: [CalendarStats.Task] = []
        let content = key.settings["content"] as? String ?? "both"
        let useEvents = content != "tasks"
        let useTasks = content != "events"
        let partial = (useEvents && !model.eventsReady) || (useTasks && !model.remindersReady)
        let overdue = key.settings["includeOverdue"] as? Bool != false
        let nextOngoing = key.settings["includeOngoing"] as? Bool == true
        let todayOngoing = key.settings["includeOngoing"] as? Bool != false
        let todayMode = key.settings["todayMode"] as? String ?? (key.settings["includePast"] as? Bool == true ? "total" : "remaining")

        func expandedLabel(_ text: String, x: CGFloat = 63, y: CGFloat, size: CGFloat,
                           color: NSColor = .white, width: CGFloat = 108) {
            // Fit the entire status or value before the shared label's
            // truncation step, with a margin for rounded font metrics.
            let available = min(width, min(x, 126 - x) * 2 - (x == 63 ? 10 : 17)) - 4
            let ink = text.replacingOccurrences(of: "\n", with: " ")
            let font = NSFont.monospacedDigitSystemFont(ofSize: size * style.scale, weight: .semibold)
            let line = CTLineCreateWithAttributedString(NSAttributedString(string: ink, attributes: [.font: font]))
            let measured = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
            let fitted = measured > available ? size * available / measured : size
            style.label(bitmap, text, x: x, y: y, size: fitted, color: color, maxWidth: width)
        }
        func label(_ text: String, _ y: CGFloat, _ size: CGFloat, _ color: NSColor = .white,
                   off: (y: CGFloat, size: CGFloat)? = nil) {
            if expanded {
                let placement = off ?? (y, size)
                expandedLabel(text, y: placement.0, size: placement.1, color: color)
            } else {
                style.label(bitmap, text, y: y, size: size, color: color)
            }
        }
        func footer(_ text: String) { label(text, 9, 9, accent, off: (13, 11)) }
        func count(_ value: Int) { label(String(value), 37, 28, off: (47, 37)) }
        func daysLabel(_ value: Date, date: Bool = false) -> String {
            let fmt = DateFormatter()
            fmt.dateFormat = date ? "EEE HH:mm" : "HH:mm"
            return fmt.string(from: value)
        }
        func duration(_ minutes: Int) -> String {
            if minutes < 60 { return "\(minutes)M" }
            if minutes < 24 * 60 { return "\(minutes / 60)H \(minutes % 60)M" }
            return "\(minutes / 1440)D \((minutes / 60) % 24)H"
        }
        func unavailable(_ forEvents: Bool, _ forTasks: Bool) {
            let relevant = [(forEvents, "eventsState"), (forTasks, "remindersState")].filter { $0.0 }.map { snapshot[$0.1] as? String ?? "denied" }
            if relevant.contains("timeout") { label("TIMED OUT", 37, 15, off: (51, 21)); footer("PRESS TO RETRY") }
            else if relevant.contains("failed") { label("UNAVAILABLE", 37, 13, off: (51, 20)); footer("PRESS TO RETRY") }
            else { label("ALLOW", 37, 22, off: (48, 29)); footer("OPEN SETTINGS") }
        }
        func dailyCounts(_ day: DateInterval?, eventMode: String = "total", pastDue: Bool = false) -> (Int?, Int?) {
            let e = useEvents && model.eventsReady ? model.events(in: day, mode: eventMode, includeOngoing: todayOngoing).count : nil
            let t = useTasks && model.remindersReady ? model.tasks(in: day, overdue: pastDue).count : nil
            return (e, t)
        }
        func expandedRow(_ title: String, _ value: String, y: CGFloat) {
            // Give the number an independent column so a long label never
            // pushes it off the key, even at the 120% text setting.
            expandedLabel(title, x: 44, y: y + 3, size: 11, width: 68)
            expandedLabel(value, x: 94, y: y, size: 22, width: 43)
        }
        func showCounts(_ pair: (Int?, Int?), split: Bool) {
            if split && useEvents && useTasks {
                let events = pair.0.map(String.init) ?? "—"
                let tasks = pair.1.map(String.init) ?? "—"
                if expanded {
                    expandedRow("EVENTS", events, y: 61)
                    expandedRow("TASKS", tasks, y: 34)
                } else {
                    label("EVENTS  " + events, 56, 15)
                    label("TASKS   " + tasks, 34, 15)
                }
            } else {
                count((pair.0 ?? 0) + (pair.1 ?? 0))
            }
        }
        func partialFooter() -> String {
            if useEvents && useTasks && snapshot["eventsState"] as? String != "denied" && snapshot["remindersState"] as? String != "denied" { return "PARTIAL DATA" }
            return model.eventsReady ? "EVENTS ONLY" : "TASKS ONLY"
        }

        if !expanded { label(key.action.uppercased(), 105, 11, accent) }
        if snapshot.isEmpty {
            label("LOADING", 40, 14, off: (53, 21))
        } else if snapshot["error"] as? Bool == true {
            label("HELPER ERROR", 40, 12, off: (52, 19))
            footer("PRESS TO RETRY")
        } else {
            switch key.action {
            case "today":
                let daily = dailyCounts(model.today, eventMode: todayMode, pastDue: overdue)
                let eventOnly = useEvents && (todayMode == "current" || todayMode == "elapsed")
                let pair = eventOnly ? (daily.0, nil) : daily
                if useEvents { borderEvents = model.events(in: model.today, mode: todayMode, includeOngoing: todayOngoing) }
                if useTasks && !eventOnly { borderTasks = model.tasks(in: model.today, overdue: overdue) }
                if pair.0 == nil && pair.1 == nil { unavailable(useEvents, useTasks && !eventOnly); break }
                let display = key.settings["todayDisplay"] as? String ?? "count"
                if !eventOnly && display == "progress" && useTasks && model.remindersReady && model.completedReady {
                    borderEvents = []
                    borderTasks = model.tasks(in: model.today) + model.completed
                    let done = model.completedToday
                    let total = done + model.tasks(in: model.today).count
                    label("\(done)/\(total)", 39, 25, off: (52, 32))
                    footer("TODAY TASKS DONE")
                    if total > 0 {
                        let track = CGRect(x: expanded ? 10 : 13, y: expanded ? 32 : 26,
                                           width: expanded ? 106 : 100, height: expanded ? 6 : 4)
                        bitmap.setFillColor(accent.withAlphaComponent(0.22).cgColor)
                        bitmap.fill(track)
                        bitmap.setFillColor(accent.cgColor)
                        bitmap.fill(CGRect(x: track.minX, y: track.minY,
                                           width: track.width * CGFloat(done) / CGFloat(total), height: track.height))
                    }
                } else {
                    showCounts(pair, split: !eventOnly && display == "split")
                    if eventOnly { footer(todayMode == "current" ? "CURRENT EVENTS" : "ELAPSED EVENTS") }
                    else if partial { footer(partialFooter()) }
                    else if display == "progress" { footer("PROGRESS UNAVAILABLE") }
                    else if useTasks && model.completedReady && key.settings["showCompleted"] as? Bool == true { footer("\(model.completedToday) TASKS DONE") }
                    else { footer(["remaining": "LEFT TODAY", "total": "TODAY TOTAL", "current": "CURRENT EVENTS", "elapsed": "ELAPSED EVENTS"][todayMode] ?? "TODAY") }
                }
            case "tomorrow":
                let pair = dailyCounts(model.tomorrow)
                if pair.0 == nil && pair.1 == nil { unavailable(useEvents, useTasks); break }
                let display = key.settings["tomorrowDisplay"] as? String ?? "count"
                let first = useEvents ? model.firstMeeting(in: model.tomorrow) : nil
                let firstOn = key.settings["showFirstTime"] as? Bool != false
                let titleOn = key.settings["showFirstTitle"] as? Bool == true
                if useEvents { borderEvents = model.events(in: model.tomorrow) }
                if useTasks && display != "schedule" { borderTasks = model.tasks(in: model.tomorrow) }
                if display == "schedule", model.eventsReady, useEvents {
                    label(first.map { daysLabel($0.start) } ?? "—", 60, 20, off: (62, 24))
                    if titleOn, let first { label(String(first.title.prefix(18)), 42, 9, off: (43, 11)) }
                    if let last = model.lastMeeting(in: model.tomorrow) { label("LAST " + daysLabel(last.start), 26, 10, accent, off: (28, 12)) }
                    footer(first == nil ? "NO TIMED EVENTS" : "BUSY " + duration(model.busyMinutes(in: model.tomorrow)))
                } else {
                    showCounts(pair, split: display == "split")
                    if titleOn, let first { label(String(first.title.prefix(19)), 23, 9, off: (26, 10)) }
                    if let first, firstOn {
                        if partial && !expanded { label("PARTIAL", 89, 8, accent) }
                        footer("FIRST " + daysLabel(first.start) + (partial && expanded ? " · PARTIAL" : ""))
                    } else if partial { footer(partialFooter()) }
                    else { footer((pair.0 ?? 0) + (pair.1 ?? 0) == 0 ? (useEvents && useTasks ? "FREE DAY" : (useEvents ? "NO EVENTS" : "NO TASKS")) : "TOMORROW") }
                }
            case "next":
                guard model.eventsReady else { unavailable(true, false); break }
                let horizon = min(max(key.settings["nextDays"] as? Int ?? 14, 1), 30)
                guard let result = model.nextEvent(includeOngoing: nextOngoing, days: horizon) else {
                    label("—", 39, 25, off: (49, 32)); footer("NONE IN \(horizon)D"); break
                }
                let event = result.event
                let instant = result.ongoing ? event.end : event.start
                borderEvents = [event]
                let minutes = Int(ceil(max(0, instant.timeIntervalSince(now)) / 60))
                let mode = key.settings["nextDisplay"] as? String ?? "both"
                if event.allDay {
                    label("ALL DAY", 55, 17, off: (62, 22))
                } else if mode == "countdown" {
                    label(duration(minutes), 54, 19, off: (61, 23))
                } else {
                    label(daysLabel(instant, date: !Calendar.current.isDate(instant, inSameDayAs: now)), 54, 17, off: (61, 21))
                }
                if key.settings["privateTitle"] as? Bool != true { label(String(event.title.prefix(18)), 31, 10, off: (34, 13)) }
                if event.allDay { footer(daysLabel(instant, date: true).components(separatedBy: " ").first ?? "ALL DAY") }
                else if mode == "time" { footer(result.ongoing ? "ENDS" : "STARTS") }
                else { footer((result.ongoing ? "ENDS IN " : "IN ") + duration(minutes)) }
            case "reminders":
                let mode = key.settings["reminderMode"] as? String ?? "today"
                if mode == "completed" {
                    if model.completedReady { borderTasks = model.completed; count(model.completedToday); footer("COMPLETED TODAY") }
                    else if snapshot["completedState"] as? String == "timeout" { label("TIMED OUT", 37, 15, off: (51, 21)); footer("PRESS TO RETRY") }
                    else if snapshot["remindersAuthorized"] as? Bool == true { label("UNAVAILABLE", 37, 13, off: (51, 20)); footer("PRESS TO RETRY") }
                    else { unavailable(false, true) }
                    break
                }
                guard model.remindersReady else { unavailable(false, true); break }
                switch mode {
                case "tomorrow": borderTasks = model.tasks(in: model.tomorrow); count(borderTasks.count); footer("DUE TOMORROW")
                case "all": borderTasks = model.tasks; count(borderTasks.count); footer("\(model.undated) WITHOUT DATE")
                case "overdue": borderTasks = model.overdue; count(borderTasks.count); footer("OVERDUE")
                case "next":
                    if let task = model.nextTask, let due = task.due {
                        borderTasks = [task]
                        label(task.dueAllDay ? "ALL DAY" : daysLabel(due, date: true), 42, 16, off: (50, 21))
                        footer("NEXT DEADLINE")
                    } else { label("—", 42, 24, off: (49, 32)); footer("NO NEXT DEADLINE") }
                default: borderTasks = model.tasks(in: model.today, overdue: overdue); count(borderTasks.count); footer("\(model.overdue.count) OVERDUE")
                }
            default:
                let mode = key.settings["overviewMode"] as? String ?? "days"
                if !(useEvents && model.eventsReady) && !(useTasks && model.remindersReady) { unavailable(useEvents, useTasks); break }
                if mode == "days" {
                    let today = dailyCounts(model.today, eventMode: todayMode, pastDue: overdue)
                    let tomorrow = dailyCounts(model.tomorrow)
                    if useEvents { borderEvents = model.events(in: model.today, mode: todayMode, includeOngoing: todayOngoing) + model.events(in: model.tomorrow) }
                    if useTasks { borderTasks = model.tasks(in: model.today, overdue: overdue) + model.tasks(in: model.tomorrow) }
                    let todayTotal = (today.0 ?? 0) + (today.1 ?? 0)
                    let tomorrowTotal = (tomorrow.0 ?? 0) + (tomorrow.1 ?? 0)
                    if expanded {
                        expandedRow("TODAY", String(todayTotal), y: 61)
                        expandedRow("TOMORROW", String(tomorrowTotal), y: 34)
                    } else {
                        label("TODAY  \(todayTotal)", 60, 16)
                        label("TOMORROW  \(tomorrowTotal)", 37, 14)
                    }
                    if partial { footer(partialFooter()) }
                    else if useEvents, let first = model.firstMeeting(in: model.tomorrow) { footer("FIRST " + daysLabel(first.start)) }
                    else { footer("EVENTS / TASKS") }
                } else if mode == "deadline" {
                    guard model.remindersReady, useTasks else { unavailable(false, true); break }
                    if let task = model.nextTask, let due = task.due {
                        borderTasks = [task]
                        label(daysLabel(due, date: true), 43, 17, off: (50, 22)); footer(task.dueAllDay ? "DATE ONLY" : "NEXT DEADLINE")
                    } else { label("—", 43, 24, off: (49, 32)); footer("NO NEXT DEADLINE") }
                } else {
                    let interval = mode == "custom" ? model.customDay(key.settings["customDate"] as? String) : model.week(mode == "nextWeek" ? 1 : 0)
                    guard let interval else { label("CHOOSE DATE", 40, 13, off: (52, 20)); footer("OPEN SETTINGS"); break }
                    if useEvents { borderEvents = model.events(in: interval, mode: mode == "weekLeft" ? "remaining" : "total") }
                    let e = useEvents && model.eventsReady ? borderEvents.count : nil
                    let t: Int?
                    if useTasks && model.remindersReady {
                        borderTasks = model.tasks(in: interval).filter { task in mode != "weekLeft" || task.due.map { $0 >= (model.today?.start ?? now) } == true }
                        t = borderTasks.count
                    } else { t = nil }
                    showCounts((e,t), split: true)
                    footer(partial ? partialFooter() : (["custom": "SELECTED DATE", "weekLeft": "LEFT THIS WEEK", "nextWeek": "NEXT WEEK"][mode] ?? "THIS WEEK"))
                }
            }
        }
        if key.settings["showCalendarColor"] as? Bool != false {
            drawSourceBorder(bitmap, model.sourceSegments(events: borderEvents, tasks: borderTasks))
        }
        guard let image = bitmap.makeImage() else { return nil }
        // Shift the icon into the vacated title area; leave the new larger
        // text and the existing source-colored frame on their own rows.
        let glyph = expanded ? CGAffineTransform(a: 0.90, b: 0, c: 0, d: 0.90, tx: 0, ty: 17) : .identity
        return KeyFace(base: image, family: .calendar, action: key.action, style: style, glyphTransform: glyph)
    }


}

let arguments = ProcessInfo.processInfo.arguments
func argument(_ name: String) -> String? {
    guard let index = arguments.firstIndex(of: name), arguments.indices.contains(index + 1) else { return nil }
    return arguments[index + 1]
}
guard let port = argument("-port"), let number = UInt16(port), number > 0, let uuid = argument("-pluginUUID"),
      let event = argument("-registerEvent") else {
    fputs("Missing StreamDock launch arguments\n", stderr)
    exit(2)
}
let plugin = CalendarPlugin(port: port, uuid: uuid, registerEvent: event)
RunLoop.main.run()
withExtendedLifetime(plugin) {}
