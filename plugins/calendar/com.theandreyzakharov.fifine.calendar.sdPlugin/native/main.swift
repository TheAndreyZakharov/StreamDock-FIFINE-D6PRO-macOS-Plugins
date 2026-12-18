import AppKit
import CoreText
import Darwin
import Foundation
import os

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
    private var cache = CalendarSnapshotCache()
    private var plan = CalendarRefreshPlan()
    private var titlesInFlight: Bool?
    private var pendingPermissions: [String] = []
    private var activePermission: String?
    private var activeManual = false
    private var retryRemindersFirst: Bool?
    private let diagnostics = Logger(subsystem: "com.theandreyzakharov.fifine.calendar", category: "snapshot")
    private var wantsEventTitles: Bool {
        contexts.values.contains { key in
            (key.action == "next" && key.settings["privateTitle"] as? Bool != true) ||
                (key.action == "tomorrow" && key.settings["showFirstTitle"] as? Bool == true)
        }
    }
    private var needsTitleRefresh: Bool {
        // Prefer the request under way: the last snapshot may still be
        // absent or contain titles the new request will not return.
        (titlesInFlight ?? (snapshot["eventTitlesIncluded"] as? Bool)) == false
    }
    private var pendingRefresh = false
    private var dayStamp = Calendar.current.startOfDay(for: Date())
    private var zoneStamp = TimeZone.current.identifier

    init(port: String, uuid: String, registerEvent: String) {
        self.uuid = uuid
        self.registerEvent = registerEvent
        helper = URL(fileURLWithPath: ProcessInfo.processInfo.arguments[0]).deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("helper/FIFINE Calendar Helper.app", isDirectory: true)
        super.init()
        if DeckRuntime.isolated != nil,
           let input = ProcessInfo.processInfo.environment["FIFINE_CALENDAR_TEST_INTERVAL"],
           let seconds = Double(input), (1...30).contains(seconds) {
            plan = CalendarRefreshPlan(period: seconds, retries: [1, 2, 4, 8])
        }
        session = URLSession(configuration: .default, delegate: self, delegateQueue: nil)
        socket = session.webSocketTask(with: URL(string: "ws://127.0.0.1:\(port)")!)
        socket.resume()
        receive()
        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in self?.tick() }
        Timer.scheduledTimer(withTimeInterval: 15, repeats: true) { [weak self] _ in self?.drawAll() }
        NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) {
            [weak self] _ in self?.reanchor()
        }
        for event in [NSNotification.Name.NSSystemTimeZoneDidChange, .NSCalendarDayChanged] {
            NotificationCenter.default.addObserver(forName: event, object: nil, queue: .main) { [weak self] _ in self?.reanchor() }
        }
    }

    private func reanchor() {
        guard !contexts.isEmpty else { return }
        let now = Date()
        dayStamp = Calendar.current.startOfDay(for: now)
        zoneStamp = TimeZone.current.identifier
        publish(now: now, forceDraw: true)
        if plan.ready(now: now) { refresh() }
    }

    private func tick() {
        let now = Date()
        cache.discardOldReads(now: now, calendar: .current)
        guard !contexts.isEmpty else { return }
        if Calendar.current.startOfDay(for: now) != dayStamp || TimeZone.current.identifier != zoneStamp {
            reanchor()
            return
        }
        if titlesInFlight == nil {
            publish(now: now)
            if plan.ready(now: now) { refresh() }
        }
    }

    private func publish(now: Date, forceDraw: Bool = false, forceStatus: Bool = false, notify: Bool = true) {
        cache.discardOldReads(now: now, calendar: .current)
        let next = cache.snapshot(now: now)
        let changed = !NSDictionary(dictionary: snapshot).isEqual(to: next)
        if changed {
            let timestamp = { (key: String) -> Bool in key.hasSuffix("ReadAt") }
            let oldFace = snapshot.filter { !timestamp($0.key) }
            let newFace = next.filter { !timestamp($0.key) }
            snapshot = next
            if forceDraw || !NSDictionary(dictionary: oldFace).isEqual(to: newFace) { drawAll() }
        } else if forceDraw {
            drawAll()
        }
        if notify && (changed || forceStatus) { for context in contexts.keys { sendSources(context) } }
    }

    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask,
                    didOpenWithProtocol protocol: String?) { send(["event": registerEvent, "uuid": uuid]) }

    // The host owns this process. CFNetwork can surface a peer's close
    // through receive, send, or task completion depending on what is queued.
    private func hostEnded() {
        DispatchQueue.main.async { Darwin._exit(0) }
    }

    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask,
                    didCloseWith closeCode: URLSessionWebSocketTask.CloseCode, reason: Data?) { hostEnded() }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        if task === socket { hostEnded() }
    }

    private func send(_ object: [String: Any]) {
        guard let data = try? JSONSerialization.data(withJSONObject: object),
              let value = String(data: data, encoding: .utf8) else { return }
        socket.send(.string(value)) { [weak self] error in
            if error != nil { self?.hostEnded() }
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
                self.hostEnded()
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
            let first = contexts.isEmpty
            let neededTitles = wantsEventTitles
            contexts[context] = CalendarKey(action: action, settings: payload["settings"] as? [String: Any] ?? [:])
            if first {
                publish(now: Date())
                if snapshot.isEmpty || plan.ready(now: Date()) { refresh() }
            }
            if !neededTitles && wantsEventTitles && needsTitleRefresh { refresh(force: true) }
            draw(context)
        case "willDisappear":
            contexts.removeValue(forKey: context)
            if contexts.isEmpty {
                pendingPermissions.removeAll()
                pendingRefresh = false
            }
            if !wantsEventTitles {
                cache.dropEventTitles()
                publish(now: Date())
            }
        case "didReceiveSettings":
            guard var key = contexts[context] else { return }
            let neededTitles = wantsEventTitles
            key.settings = payload["settings"] as? [String: Any] ?? [:]
            contexts[context] = key
            if !neededTitles && wantsEventTitles && needsTitleRefresh { refresh(force: true) }
            if neededTitles && !wantsEventTitles { cache.dropEventTitles(); publish(now: Date()) }
            draw(context)
            sendSources(context)
        case "keyUp":
            if var key = contexts[context], key.settings["cycleOnPress"] as? Bool == true {
                let modes: [String: (String, [String])] = [
                    "today": ("todayMode", ["remaining", "total", "current", "elapsed"]),
                    "tomorrow": ("tomorrowDisplay", ["count", "split", "schedule"]),
                    "reminders": ("reminderMode", ["today", "tomorrow", "all", "completed", "overdue", "next"]),
                    "overview": ("overviewMode", ["days", "week", "weekLeft", "nextWeek", "deadline", "custom", "timeline"])
                ]
                if let (field, values) = modes[key.action] {
                    let index = values.firstIndex(of: key.settings[field] as? String ?? "") ?? 0
                    key.settings[field] = values[(index + 1) % values.count]
                    contexts[context] = key
                    send(["event": "setSettings", "context": context, "payload": key.settings])
                    draw(context)
                }
            }
            refresh(force: true)
        case "sendToPlugin":
            guard var key = contexts[context] else { return }
            if let settings = payload["settings"] as? [String: Any] {
                let neededTitles = wantsEventTitles
                key.settings.merge(settings) { _, new in new }
                contexts[context] = key
                if !neededTitles && wantsEventTitles && needsTitleRefresh { refresh(force: true) }
                if neededTitles && !wantsEventTitles { cache.dropEventTitles(); publish(now: Date()) }
                send(["event": "setSettings", "context": context, "payload": key.settings])
                draw(context)
            }
            if payload["requestEvents"] as? Bool == true { refresh(request: "--request-events") }
            else if payload["requestReminders"] as? Bool == true { refresh(request: "--request-reminders") }
            else if payload["refresh"] as? Bool == true { refresh(force: true) }
            sendSources(context)
        default: break
        }
    }

    private func runHelper(_ argument: String?, withTitles: Bool, remindersFirst: Bool,
                           record: ([String: Any]) -> Void) -> (failure: String?, phase: String?) {
        if DeckRuntime.isolated != nil {
            guard argument == nil, let data = try? Data(contentsOf: DeckRuntime.home.appendingPathComponent("calendar-fixture.json")),
                  let value = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
            else { return ("invalid", nil) }
            if let delay = value["_testDelay"] as? Double, delay > 0 && delay <= 2 { Thread.sleep(forTimeInterval: delay) }
            let fail = value["_testFailure"] as? String
            if let frames = value["_testFrames"] as? [[String: Any]] {
                frames.forEach(record)
            } else if fail == nil && value["error"] as? Bool != true {
                CalendarSnapshotCache.fixtureRecords(value).forEach(record)
            }
            return (fail ?? (value["error"] as? Bool == true ? "launch" : nil), value["_testPhase"] as? String)
        }
        do {
            let flags = (argument.map { [$0] } ?? []) + (withTitles ? ["--include-event-titles"] : [])
                + (remindersFirst ? ["--reminders-first"] : [])
            try CalendarHelperLaunch.snapshot(app: helper, flags: flags, interactive: argument != nil,
                                              readSeconds: argument == nil ? 20 : 90, record: record)
            return (nil, nil)
        } catch CalendarReplySocket.Failure.launchTimeout {
            return ("timeout", "launch")
        } catch CalendarReplySocket.Failure.timeout {
            return ("timeout", "read")
        } catch CalendarReplySocket.Failure.invalid {
            return ("invalid", "reply")
        } catch {
            return ("launch", "launch")
        }
    }

    private func refresh(request: String? = nil, force: Bool = false) {
        if titlesInFlight != nil {
            if let request {
                if activePermission != request && !pendingPermissions.contains(request) { pendingPermissions.append(request) }
            } else if force && (!activeManual || wantsEventTitles && titlesInFlight == false) {
                pendingRefresh = true
            }
            return
        }
        guard !contexts.isEmpty else { return }
        let withTitles = wantsEventTitles
        let remindersFirst = retryRemindersFirst ?? cache.preferReminders
        let started = ProcessInfo.processInfo.systemUptime
        cache.begin()
        titlesInFlight = withTitles
        activePermission = request
        activeManual = force
        if request != nil { for context in contexts.keys { sendSources(context) } }
        DispatchQueue.global(qos: .utility).async { [weak self] in
            guard let self else { return }
            let outcome = self.runHelper(request, withTitles: withTitles, remindersFirst: remindersFirst) { frame in
                DispatchQueue.main.async {
                    let now = Date()
                    let hadEvents = self.snapshot["eventsAuthorized"] as? Bool == true
                    let hadReminders = self.snapshot["remindersAuthorized"] as? Bool == true
                    self.cache.receive(frame, now: now, allowTitles: self.wantsEventTitles)
                    let revoked = frame["type"] as? String == "auth" &&
                        ((hadEvents && CalendarSnapshotCache.revoked.contains(frame["events"] as? String ?? "")) ||
                         (hadReminders && CalendarSnapshotCache.revoked.contains(frame["reminders"] as? String ?? "")))
                    // Incomplete records can paint their own data immediately;
                    // only explicit revocations need an early inspector update.
                    self.publish(now: now, notify: revoked)
                }
            }
            DispatchQueue.main.async {
                self.titlesInFlight = nil
                self.activePermission = nil
                self.activeManual = false
                self.cache.finish(failure: outcome.failure, phase: outcome.phase)
                let now = Date()
                self.plan.checked(now: now, transient: self.cache.retrySuggested)
                self.retryRemindersFirst = outcome.phase == "read" ? !remindersFirst : nil
                let elapsed = Int((ProcessInfo.processInfo.systemUptime-started)*1000)
                self.diagnostics.notice("check result=\(outcome.failure ?? "response", privacy: .public) phase=\(outcome.phase ?? "done", privacy: .public) duration_ms=\(elapsed, privacy: .public)")
                self.publish(now: now, forceStatus: true)
                if !self.pendingPermissions.isEmpty { self.refresh(request: self.pendingPermissions.removeFirst()) }
                else if self.pendingRefresh {
                    self.pendingRefresh = false
                    self.refresh(force: true)
                }
            }
        }
    }

    private func sendSources(_ context: String) {
        guard let key = contexts[context] else { return }
        let eventFeed = CalendarStats.Feed(snapshot: snapshot, settings: key.settings, stateKey: "eventsState",
                                           authorization: "eventsAuthorized", sourceKey: "eventSources")
        let completed = key.action == "reminders" && key.settings["reminderMode"] as? String == "completed"
        let reminderScope = completed ? "completed" : "reminders"
        let reminderFeed = CalendarStats.Feed(snapshot: snapshot, settings: key.settings, stateKey: reminderScope + "State",
                                              authorization: "remindersAuthorized", sourceKey: "reminderSources")
        send(["event": "sendToPropertyInspector", "context": context,
              "action": prefix + key.action,
              "payload": ["error": snapshot["error"] ?? false, "helperState": snapshot["helperState"] ?? "",
                          "helperPhase": snapshot["helperPhase"] ?? "",
                          "eventsStale": snapshot["eventsStale"] ?? false,
                          "remindersStale": snapshot[reminderScope + "Stale"] ?? false,
                          "eventsReadAt": snapshot["eventsReadAt"] ?? 0,
                          "remindersReadAt": snapshot[reminderScope + "ReadAt"] ?? 0,
                          "permissionPending": activePermission ?? "",
                          "eventScope": eventFeed.state, "reminderScope": reminderFeed.state,
                          "missingCalendars": eventFeed.missingCount, "missingReminderLists": reminderFeed.missingCount,
                          "eventWindowEmpty": (snapshot["events"] as? [[String: Any]])?.isEmpty == true, "eventsAuthorized": snapshot["eventsAuthorized"] ?? false,
                          "remindersAuthorized": snapshot["remindersAuthorized"] ?? false,
                          "eventsState": snapshot["eventsState"] ?? "unknown", "remindersState": snapshot["remindersState"] ?? "unknown",
                          "completedState": snapshot["completedState"] ?? "unknown",
                          "permissionResult": snapshot["permissionResult"] ?? "",
                          "permissionKind": snapshot["permissionKind"] ?? "",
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
        let decoration = style.showDecoration
        let titleless = !style.showTitle
        let expanded = titleless || !decoration
        let timelineRequested = key.action == "overview" && key.settings["overviewMode"] as? String == "timeline"
        let accent = style.accent ?? NSColor(srgbRed: 1, green: 0.48, blue: 0.44, alpha: 1)
        let now = Date()
        var modelSettings = key.settings
        if modelSettings["allDay"] == nil { modelSettings["allDay"] = key.action != "next" }
        let model = CalendarStats(snapshot: snapshot, settings: modelSettings, now: now, calendar: .current)
        var timelineDrawn = false
        var borderEvents: [CalendarStats.Event] = []
        var borderTasks: [CalendarStats.Task] = []
        let content = key.settings["content"] as? String ?? "both"
        let useEvents = content != "tasks"
        let useTasks = content != "events"
        let partial = (useEvents && !model.eventFeed.complete) || (useTasks && !model.reminderFeed.complete)
        let overdue = key.settings["includeOverdue"] as? Bool != false
        let nextOngoing = key.settings["includeOngoing"] as? Bool == true
        let todayOngoing = key.settings["includeOngoing"] as? Bool != false
        let todayMode = key.settings["todayMode"] as? String
            ?? (key.settings["includePast"] as? Bool).map { $0 ? "total" : "remaining" } ?? "total"
        let overviewMode = key.settings["overviewMode"] as? String ?? "days"
        let eventOnlyToday = key.action == "today" && useEvents && ["current", "elapsed"].contains(todayMode)
        let eventsMatter = key.action == "next" || timelineRequested ||
            (useEvents && key.action != "reminders" && !(key.action == "overview" && overviewMode == "deadline"))
        let tasksMatter = (key.action == "reminders" && key.settings["reminderMode"] as? String != "completed") ||
            (useTasks && !timelineRequested && key.action != "next" && key.action != "reminders" && !eventOnlyToday)
        let completedMatter = (key.action == "reminders" && key.settings["reminderMode"] as? String == "completed") ||
            (key.action == "today" && useTasks && !eventOnlyToday &&
             (key.settings["todayDisplay"] as? String == "progress" || key.settings["showCompleted"] as? Bool == true))
        let stale = (eventsMatter && model.eventsReady && snapshot["eventsStale"] as? Bool == true) ||
            (tasksMatter && model.remindersReady && snapshot["remindersStale"] as? Bool == true) ||
            (completedMatter && model.completedReady && snapshot["completedStale"] as? Bool == true)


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
                let lift: CGFloat = !decoration && placement.0 >= 37 ? (titleless ? 10 : 7) : 0
                let extra: CGFloat = lift > 0 && placement.1 > 12 ? 2 : 0
                expandedLabel(text, y: placement.0 + lift, size: placement.1 + extra, color: color)
            } else {
                style.label(bitmap, text, y: y, size: size, color: color)
            }
        }
        func footer(_ text: String) { label(text, 9, 9, accent, off: (13, 11)) }
        func count(_ value: String) { label(value, 37, 28, off: (47, 37)) }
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
        func unavailable(_ forEvents: Bool, _ forTasks: Bool, completed: Bool = false) {
            let relevant = [(forEvents, model.eventFeed.state),
                            (forTasks, completed ? model.completedFeed.state : model.reminderFeed.state)]
                .filter { $0.0 }.map { $0.1 }
            let status: (String, String)
            if relevant.contains("timeout") { status = ("TIMED OUT", "PRESS TO RETRY") }
            else if relevant.contains("failed") { status = ("UNAVAILABLE", "PRESS TO RETRY") }
            else if relevant.contains("writeOnly") { status = ("FULL ACCESS", "SYSTEM SETTINGS") }
            else if relevant.contains("restricted") { status = ("RESTRICTED", "SYSTEM SETTINGS") }
            else if relevant.contains("denied") { status = ("ACCESS DENIED", "SYSTEM SETTINGS") }
            else if relevant.contains("selectionMissing") { status = ("SOURCES MISSING", "OPEN INSPECTOR") }
            else if relevant.contains("noneSelected") { status = ("NO SELECTION", "OPEN INSPECTOR") }
            else if relevant.contains("noSources") { status = (forEvents ? "NO CALENDARS" : "NO LISTS", "CHECK MACOS APPS") }
            else if relevant.contains("notDetermined") { status = ("ALLOW ACCESS", "OPEN INSPECTOR") }
            else { status = ("UNAVAILABLE", "OPEN INSPECTOR") }
            label(status.0, 37, 15, off: (51, 20))
            footer(status.1)
        }
        func dailyCounts(_ day: DateInterval?, eventMode: String = "total", pastDue: Bool = false) -> (Int?, Int?) {
            let e = useEvents && model.eventsReady ? model.events(in: day, mode: eventMode, includeOngoing: todayOngoing).count : nil
            let t = useTasks && model.remindersReady ? model.tasks(in: day, overdue: pastDue).count : nil
            return (e, t)
        }
        func expandedRow(_ title: String, _ value: String, y: CGFloat) {
            // Give the number an independent column so a long label never
            // pushes it off the key, even at the 120% text setting.
            let lift: CGFloat = decoration ? 0 : y > 45 ? (titleless ? 12 : 8) : 4
            expandedLabel(title, x: 44, y: y + lift + 3, size: decoration ? 11 : 13, width: 68)
            expandedLabel(value, x: 94, y: y + lift, size: decoration ? 22 : 25, width: 43)
        }
        func totalReading(_ pair: (Int?, Int?)) -> String {
            if !useTasks { return model.eventFeed.reading(pair.0) }
            if !useEvents { return model.reminderFeed.reading(pair.1) }
            let total = (pair.0 ?? 0) + (pair.1 ?? 0)
            if pair.0 == nil || pair.1 == nil || partial { return total > 0 ? "\(total)+" : "—" }
            return String(total)
        }
        func showCounts(_ pair: (Int?, Int?), split: Bool, eventsOnly: Bool = false) {
            if eventsOnly {
                count(model.eventFeed.reading(pair.0))
            } else if (split || partial) && useEvents && useTasks {
                let events = model.eventFeed.reading(pair.0)
                let tasks = model.reminderFeed.reading(pair.1)
                if expanded {
                    expandedRow("EVENTS", events, y: 61)
                    expandedRow("TASKS", tasks, y: 34)
                } else {
                    label("EVENTS  " + events, 56, 15)
                    label("TASKS   " + tasks, 34, 15)
                }
            } else {
                count(totalReading(pair))
            }
        }
        func partialFooter() -> String {
            if useEvents && useTasks {
                if model.eventFeed.complete && !model.remindersReady { return "EVENTS ONLY" }
                if model.reminderFeed.complete && !model.eventsReady { return "TASKS ONLY" }
            }
            return "PARTIAL DATA"
        }

        if style.showTitle && !(timelineRequested && model.eventsReady && snapshot["error"] as? Bool != true) {
            style.label(bitmap, timelineRequested ? "MICRO CALENDAR" : key.action.uppercased(), y: 105, size: 11, color: accent)
        }
        if snapshot.isEmpty {
            label("LOADING", 40, 14, off: (53, 21))
        } else if snapshot["error"] as? Bool == true {
            label(snapshot["helperState"] as? String == "timeout" ? "HELPER TIMEOUT" : "HELPER ERROR",
                  40, 12, off: (52, 19))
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
                if !eventOnly && display == "progress" && useTasks && model.reminderFeed.complete && model.completedFeed.complete {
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
                    showCounts(pair, split: display == "split", eventsOnly: eventOnly)
                    if eventOnly { footer(model.eventFeed.complete ? (todayMode == "current" ? "CURRENT EVENTS" : "ELAPSED EVENTS") : "PARTIAL DATA") }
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
                    if titleOn, let title = first?.title, !title.isEmpty { label(String(title.prefix(18)), 42, 9, off: (43, 11)) }
                    if let last = model.lastMeeting(in: model.tomorrow) { label("LAST " + daysLabel(last.start), 26, 10, accent, off: (28, 12)) }
                    footer(!model.eventFeed.complete ? "PARTIAL DATA" : (first == nil ? "NO TIMED EVENTS" : "BUSY " + duration(model.busyMinutes(in: model.tomorrow))))
                } else {
                    showCounts(pair, split: display == "split")
                    if titleOn, let title = first?.title, !title.isEmpty { label(String(title.prefix(19)), 23, 9, off: (26, 10)) }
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
                    label("—", 39, 25, off: (49, 32)); footer(model.eventFeed.complete ? "NONE IN \(horizon)D" : "PARTIAL DATA"); break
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
                if key.settings["privateTitle"] as? Bool != true, !event.title.isEmpty { label(String(event.title.prefix(18)), 31, 10, off: (34, 13)) }
                if !model.eventFeed.complete { footer("PARTIAL DATA") }
                else if event.allDay { footer(daysLabel(instant, date: true).components(separatedBy: " ").first ?? "ALL DAY") }
                else if mode == "time" { footer(result.ongoing ? "ENDS" : "STARTS") }
                else { footer((result.ongoing ? "ENDS IN " : "IN ") + duration(minutes)) }
            case "reminders":
                let mode = key.settings["reminderMode"] as? String ?? "today"
                if mode == "completed" {
                    if model.completedReady {
                        borderTasks = model.completed
                        count(model.completedFeed.reading(model.completedToday))
                        footer(model.completedFeed.complete ? "COMPLETED TODAY" : "PARTIAL DATA")
                    } else { unavailable(false, true, completed: true) }
                    break
                }
                guard model.remindersReady else { unavailable(false, true); break }
                func taskCount(_ value: Int, _ caption: String) {
                    count(model.reminderFeed.reading(value))
                    footer(model.reminderFeed.complete ? caption : "PARTIAL DATA")
                }
                switch mode {
                case "tomorrow": borderTasks = model.tasks(in: model.tomorrow); taskCount(borderTasks.count, "DUE TOMORROW")
                case "all": borderTasks = model.tasks; taskCount(borderTasks.count, "\(model.undated) WITHOUT DATE")
                case "overdue": borderTasks = model.overdue; taskCount(borderTasks.count, "OVERDUE")
                case "next":
                    if let task = model.nextTask, let due = task.due {
                        borderTasks = [task]
                        label(task.dueAllDay ? "ALL DAY" : daysLabel(due, date: true), 42, 16, off: (50, 21))
                        footer(model.reminderFeed.complete ? "NEXT DEADLINE" : "PARTIAL DATA")
                    } else { label("—", 42, 24, off: (49, 32)); footer(model.reminderFeed.complete ? "NO NEXT DEADLINE" : "PARTIAL DATA") }
                default: borderTasks = model.tasks(in: model.today, overdue: overdue); taskCount(borderTasks.count, "\(model.overdue.count) OVERDUE")
                }
            default:
                let mode = key.settings["overviewMode"] as? String ?? "days"
                if mode == "timeline" {
                    guard model.eventsReady else { unavailable(true, false); break }
                    let range = CalendarTimeline.Range(rawValue: key.settings["timelineRange"] as? String ?? "") ?? .twoDays
                    TimelineFace.draw(model, range: range, on: bitmap, style: style, stale: stale)
                    timelineDrawn = true
                    break
                }
                if !(useEvents && model.eventsReady) && !(useTasks && model.remindersReady) { unavailable(useEvents, useTasks); break }
                if mode == "days" {
                    let today = dailyCounts(model.today, eventMode: todayMode, pastDue: overdue)
                    let tomorrow = dailyCounts(model.tomorrow)
                    if useEvents { borderEvents = model.events(in: model.today, mode: todayMode, includeOngoing: todayOngoing) + model.events(in: model.tomorrow) }
                    if useTasks { borderTasks = model.tasks(in: model.today, overdue: overdue) + model.tasks(in: model.tomorrow) }
                    let todayTotal = totalReading(today)
                    let tomorrowTotal = totalReading(tomorrow)
                    if expanded {
                        expandedRow("TODAY", todayTotal, y: 61)
                        expandedRow("TOMORROW", tomorrowTotal, y: 34)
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
                        label(daysLabel(due, date: true), 43, 17, off: (50, 22))
                        footer(model.reminderFeed.complete ? (task.dueAllDay ? "DATE ONLY" : "NEXT DEADLINE") : "PARTIAL DATA")
                    } else { label("—", 43, 24, off: (49, 32)); footer(model.reminderFeed.complete ? "NO NEXT DEADLINE" : "PARTIAL DATA") }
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
        if !timelineDrawn && key.settings["showCalendarColor"] as? Bool != false {
            drawSourceBorder(bitmap, model.sourceSegments(events: borderEvents, tasks: borderTasks))
        }
        if stale && !timelineDrawn {
            style.label(bitmap, "STALE", x: 101, y: 115, size: 6, color: .systemOrange)
        }
        guard let image = bitmap.makeImage() else { return nil }
        // Shift the icon into the vacated title area; leave the new larger
        // text and the existing source-colored frame on their own rows.
        let glyph = titleless ? CGAffineTransform(a: 0.90, b: 0, c: 0, d: 0.90, tx: 0, ty: 17) : .identity
        return KeyFace(base: image, family: .calendar, action: key.action, style: style,
                       drawsGlyph: decoration && !timelineDrawn, glyphTransform: glyph)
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
