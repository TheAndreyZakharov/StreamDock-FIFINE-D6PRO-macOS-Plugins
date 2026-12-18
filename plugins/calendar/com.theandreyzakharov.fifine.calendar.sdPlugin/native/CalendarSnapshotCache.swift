import Foundation

// Each category keeps its own last fully authorized result. A failed read
// does not mean empty. A confirmed loss of access or sources invalidates it.
struct CalendarSnapshotCache {
    enum Scope: String, CaseIterable {
        case events, reminders, completed
        var sourceField: String { self == .events ? "eventSources" : "reminderSources" }
        var rowField: String { self == .completed ? "completedReminders" : rawValue }
        var stateField: String { rawValue + "State" }
    }

    struct Read {
        var rows: [[String: Any]]
        var sources: [[String: String]]
        let at: Date
        var includesTitles: Bool
    }

    static let revoked: Set<String> = ["denied", "restricted", "notDetermined", "writeOnly"]
    static let cacheLimit: TimeInterval = 24 * 60 * 60
    static let freshFor: TimeInterval = 12 * 60
    private var reads: [Scope: Read] = [:]
    private var latest: [Scope: String] = [:]
    private var grants: [Scope: String] = [:]
    private var measured: Set<Scope> = []
    private var began = false
    private(set) var helperFailure: String?
    private var helperPhase: String?
    private var permissionResult = ""
    private var permissionKind = ""

    var preferReminders: Bool { reads[.events] != nil && reads[.reminders] == nil || latest[.events] == "timeout" }
    var retrySuggested: Bool {
        helperFailure != nil || latest.values.contains(where: { ["timeout", "failed", "busy", "unknown"].contains($0) })
    }

    mutating func begin() {
        began = true
        measured.removeAll()
        permissionResult = ""
        permissionKind = ""
    }

    mutating func receive(_ message: [String: Any], now: Date, allowTitles: Bool) {
        guard let type = message["type"] as? String else { return }
        switch type {
        case "auth":
            applyAccess(message["events"] as? String, scopes: [.events])
            applyAccess(message["reminders"] as? String, scopes: [.reminders, .completed])
        case "complete":
            permissionResult = message["permissionResult"] as? String ?? ""
            permissionKind = message["permissionKind"] as? String ?? ""
        default:
            guard let scope = Scope(rawValue: type),
                  let raw = message["state"] as? String else { return }
            measured.insert(scope)
            if let prior = grants[scope], Self.revoked.contains(prior), !Self.revoked.contains(raw) {
                latest[scope] = prior
                return
            }
            latest[scope] = raw
            if Self.revoked.contains(raw) {
                applyAccess(raw, scopes: scope == .events ? [.events] : [.reminders, .completed])
            } else if raw == "noSources" {
                let related: [Scope] = scope == .events ? [.events] : [.reminders, .completed]
                for item in related { reads[item] = nil; latest[item] = "noSources" }
            } else if raw == "ready", grants[scope] == "fullAccess",
                      let sources = message["sources"] as? [[String: String]],
                      let rows = message["rows"] as? [[String: Any]],
                      !sources.isEmpty {
                let ids = Set(sources.compactMap { $0["id"] })
                let titles = scope == .events && allowTitles && message["titles"] as? Bool == true
                reads[scope] = Read(rows: rows.filter { ($0["source"] as? String).map(ids.contains) ?? false },
                                    sources: sources, at: now, includesTitles: titles)
                if !titles && scope == .events { dropEventTitles() }
                // When a newly-read list inventory changes, no sibling cache
                // may retain rows from a now missing reminder list.
                if scope != .events {
                    let other: Scope = scope == .reminders ? .completed : .reminders
                    if var cached = reads[other] {
                        cached.sources = cached.sources.filter { $0["id"].map(ids.contains) ?? false }
                        cached.rows = cached.rows.filter { ($0["source"] as? String).map(ids.contains) ?? false }
                        reads[other] = cached.sources.isEmpty ? nil : cached
                    }
                }
            } else if raw == "ready" {
                latest[scope] = "failed"
            }
        }
    }

    private mutating func applyAccess(_ value: String?, scopes: [Scope]) {
        guard let value else { return }
        for scope in scopes {
            if Self.revoked.contains(value) {
                grants[scope] = value
                latest[scope] = value
                reads[scope] = nil
                measured.insert(scope)
            } else if value == "fullAccess" {
                if grants[scope] != "fullAccess" { latest[scope] = "unknown" }
                grants[scope] = value
            }
            // Unknown is not authoritative revocation.
        }
    }

    mutating func finish(failure: String?, phase: String? = nil) {
        helperFailure = failure
        helperPhase = phase
        for scope in Scope.allCases where !measured.contains(scope) {
            if let allowed = grants[scope], Self.revoked.contains(allowed) { continue }
            latest[scope] = failure == "timeout" ? "timeout" : "failed"
        }
    }

    mutating func dropEventTitles() {
        guard var events = reads[.events] else { return }
        events.rows = events.rows.map {
            var row = $0; row.removeValue(forKey: "title"); return row
        }
        events.includesTitles = false
        reads[.events] = events
    }

    mutating func discardOldReads(now: Date, calendar: Calendar) {
        for (scope, read) in reads where now.timeIntervalSince(read.at) > Self.cacheLimit ||
            (scope == .completed && !calendar.isDate(read.at, inSameDayAs: now)) {
            reads[scope] = nil
            if latest[scope] == "ready" { latest[scope] = "unknown" }
        }
    }

    func snapshot(now: Date) -> [String: Any] {
        guard began else { return [:] }
        var result: [String: Any] = [
            "error": helperFailure != nil && reads.isEmpty && grants.isEmpty,
            "helperState": helperFailure ?? "", "helperPhase": helperPhase ?? "",
            "eventsAuthorized": grants[.events] == "fullAccess",
            "remindersAuthorized": grants[.reminders] == "fullAccess",
            "eventTitlesIncluded": reads[.events]?.includesTitles ?? false,
            "permissionResult": permissionResult, "permissionKind": permissionKind
        ]
        for scope in Scope.allCases {
            let state = latest[scope] ?? "unknown"
            let read = reads[scope]
            result[scope.rowField] = read?.rows ?? []
            result[scope.stateField] = read == nil ? state : "ready"
            result[scope.rawValue + "RefreshState"] = state
            result[scope.rawValue + "Stale"] = read.map { state != "ready" || now.timeIntervalSince($0.at) > Self.freshFor } ?? false
            result[scope.rawValue + "ReadAt"] = read?.at.timeIntervalSince1970 ?? 0
        }
        result["eventSources"] = reads[.events]?.sources ?? []
        result["reminderSources"] = reads[.reminders]?.sources ?? reads[.completed]?.sources ?? []
        return result
    }

    // The existing isolated SDK fixtures use aggregate snapshots. Convert
    // them to the same records the authenticated production helper sends.
    static func fixtureRecords(_ source: [String: Any]) -> [[String: Any]] {
        func auth(_ scope: Scope, key: String) -> String {
            let state = source[scope.stateField] as? String ?? "unknown"
            return revoked.contains(state) ? state : source[key] as? Bool == true ? "fullAccess" : "unknown"
        }
        var frames: [[String: Any]] = [["type":"auth", "events":auth(.events, key:"eventsAuthorized"),
                                        "reminders":auth(.reminders, key:"remindersAuthorized")]]
        for scope in Scope.allCases {
            frames.append(["type":scope.rawValue, "state":source[scope.stateField] ?? "unknown",
                           "sources":source[scope.sourceField] ?? [], "rows":source[scope.rowField] ?? [],
                           "titles":source["eventTitlesIncluded"] ?? true])
        }
        frames.append(["type":"complete"])
        return frames
    }
}

struct CalendarRefreshPlan {
    static let nominal: TimeInterval = 600
    static let retry: [TimeInterval] = [4, 12, 30, 90, 240, 600]
    let period: TimeInterval
    let retries: [TimeInterval]
    private(set) var due: Date = .distantPast
    private(set) var failures = 0

    init(period: TimeInterval = Self.nominal, retries: [TimeInterval] = Self.retry) {
        self.period = period
        self.retries = retries
    }

    mutating func checked(now: Date, transient: Bool) {
        if transient {
            let delay = retries[min(failures, retries.count-1)]
            failures = min(failures+1, retries.count)
            due = now.addingTimeInterval(delay)
        } else {
            failures = 0
            due = now.addingTimeInterval(period)
        }
    }

    func ready(now: Date) -> Bool { now >= due }
}
