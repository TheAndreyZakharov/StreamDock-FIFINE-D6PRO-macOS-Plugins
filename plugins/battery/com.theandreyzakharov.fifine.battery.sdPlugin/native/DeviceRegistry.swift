import Foundation

struct BatteryDevice: Codable {
    var id: String
    var name: String
    var level: Int?
    var charging: Bool
    var connected: Bool
    var lastSeen: Date
    var stale: Bool?
    var source: String?
    var aliases: [String]?
    var kind: String?

    var hasReading: Bool { level.map { (0...100).contains($0) } ?? false }

    func label(limit:Int) -> String {
        guard name.count > limit else { return name }
        for suffix in [" · L"," · R"," · Case"] where name.hasSuffix(suffix) {
            let part = " " + suffix.dropFirst(3)
            return String(name.prefix(max(0,limit-part.count-1))) + "…" + part
        }
        return String(name.prefix(limit))
    }
}

enum DeviceRegistry {
    static func identifier(_ value: Any?) -> String? {
        var text: String
        if let bytes = value as? Data, bytes.count == 6 {
            text = bytes.map { String(format: "%02x", $0) }.joined()
        } else if let raw = value as? String {
            text = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        } else { return nil }
        let compact = text.filter { !":- ".contains($0) }
        if compact.count == 12, compact.allSatisfy(\.isHexDigit) { text = compact }
        guard !text.isEmpty, text.count < 160, text.contains(where: { $0 != "0" }),
              !["unknown","n/a","(null)","ffffffffffff"].contains(text) else { return nil }
        return text
    }

    static func capacity(current: Int?, maximum: Int?) -> Int? {
        guard let current, let maximum, maximum > 0, (0...maximum).contains(current) else { return nil }
        return Int((100 * Double(current) / Double(maximum)).rounded())
    }

    static func kind(_ name: String, hint: String = "") -> String? {
        let text = (name + " " + hint).lowercased()
        for (kind, matches) in [
            ("trackpad",["trackpad","трекпад","touchpad"]),
            ("keyboard",["keyboard","клавиатур"]),
            ("mouse",["mouse","мышь","мышк"]),
            ("headphones",["airpods","headphon","headset","earbud","наушник","гарнитур","beats","wh-1000","wf-1000"]),
            ("speaker",["speaker","колонк","динамик"]),
            ("controller",["gamepad","game controller","wireless controller","геймпад","dualsense","xbox"]),
            ("laptop",["macbook"])
        ] where matches.contains(where: text.contains) { return kind }
        return nil
    }

    static func resolve(_ id: String, in known: [String:BatteryDevice]) -> BatteryDevice? {
        if let device = known[id] { return device }
        guard let suffix = id.split(separator:":",maxSplits:1).last,
              let alias = identifier(String(suffix)) else { return nil }
        return known.values.first { $0.aliases?.contains(alias) == true }
    }

    // Never use a display name as identity. A source can publish both serial
    // and MAC address. Reuse the saved binding across provider changes.
    static func merge(known: [String: BatteryDevice], hid: [BatteryDevice],
                      power: [BatteryDevice], bluetooth: [BatteryDevice] = []) -> [String: BatteryDevice] {
        func keys(_ source: BatteryDevice) -> [String] {
            let key = source.id.split(separator:":",maxSplits:1).last.map(String.init)
            return ([key].compactMap { $0 } + (source.aliases ?? [])).compactMap(identifier)
        }
        // Connect all aliases first. A later HID sample can prove that two
        // earlier, apparently separate serial and MAC records are identical.
        let sources = bluetooth + hid + power
        let saved = known.values.sorted { $0.id < $1.id }
        var groups: [String:Set<String>] = [:]
        for source in saved + sources {
            var group = Set(keys(source))
            for key in keys(source) { group.formUnion(groups[key] ?? []) }
            for key in group { groups[key] = group }
        }
        var ids: [String:String] = [:]
        for source in saved + sources {
            guard let key = keys(source).first, ids[key] == nil else { continue }
            for alias in groups[key] ?? [] { ids[alias] = source.id }
        }
        var next: [String:BatteryDevice] = [:]
        for var offline in saved {
            guard let key = keys(offline).first, let id = ids[key] else { continue }
            if let existing = next[id], existing.level != nil,
               offline.level == nil || existing.lastSeen >= offline.lastSeen { continue }
            offline.id = id
            offline.aliases = groups[key]?.sorted()
            offline.connected = false
            offline.charging = false
            offline.stale = true
            next[id] = offline
        }
        // Current Power Sources readings win ties over HID and Bluetooth.
        for var source in sources {
            let aliases = keys(source)
            guard let key = aliases.first, let id = ids[key] else { continue }
            let previous = next[id]
            source.id = id
            source.aliases = groups[key]?.sorted()
            source.kind = source.kind ?? previous?.kind ?? kind(source.name)
            if !source.connected || source.level.map({ !(0...100).contains($0) }) ?? true {
                if previous?.connected == true && (previous?.stale != true || !source.connected) {
                    next[id]?.aliases = source.aliases
                    continue
                }
                source.level = previous?.level
                source.lastSeen = previous?.lastSeen ?? source.lastSeen
                source.charging = false
                source.stale = true
                if source.level != nil { source.source = previous?.source }
            } else { source.stale = false }
            next[id] = source
        }
        return next
    }
}

enum BluetoothReport {
    static func percentage(_ raw: Any?) -> Int? {
        if let number = raw as? NSNumber, CFGetTypeID(number) != CFBooleanGetTypeID(),
           number.doubleValue == Double(number.intValue), (0...100).contains(number.intValue) {
            return number.intValue
        }
        guard var text = raw as? String else { return nil }
        text = text.trimmingCharacters(in:.whitespacesAndNewlines)
        if text.hasSuffix("%") { text.removeLast() }
        guard let value = Int(text.trimmingCharacters(in:.whitespacesAndNewlines)),
              (0...100).contains(value) else { return nil }
        return value
    }

    static func parse(_ data: Data, now: Date = Date()) -> [BatteryDevice] {
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String:Any],
              let profiles = root["SPBluetoothDataType"] as? [[String:Any]] else { return [] }
        var result: [BatteryDevice] = []
        for profile in profiles {
            let connected = profile["device_connected"]
            let entries = connected as? [[String:Any]] ?? (connected as? [String:Any]).map { [$0] } ?? []
            for item in entries {
                for (name, raw) in item {
                    guard let device = raw as? [String:Any] else { continue }
                    let keys = ["device_address","device_serialNumber","device_serial_number","device_identifier"]
                        .compactMap { DeviceRegistry.identifier(device[$0]) }
                    guard let first = keys.first else { continue }
                    let hint = ["device_minorType","device_minorClass","device_classOfDevice"]
                        .compactMap { device[$0] as? String }.joined(separator:" ")
                    let kind = DeviceRegistry.kind(name,hint:hint)
                    func add(_ suffix: String, _ label: String, _ value: Int?) {
                        let ids = keys.map { $0 + suffix }
                        result.append(BatteryDevice(id:"bt:" + first + suffix, name:name + label, level:value,
                            charging:false, connected:true, lastSeen:now, stale:value == nil,
                            source:"Bluetooth", aliases:ids, kind:suffix == "/case" ? "case" : kind))
                    }
                    var components = false
                    for (part, label) in [("Left"," · L"),("Right"," · R"),("Case"," · Case")] {
                        let key = "device_batteryLevel" + part
                        if let rawLevel = device[key] ?? device["device_batteryLevel_" + part.lowercased()] {
                            add("/" + part.lowercased(),label,percentage(rawLevel))
                            components = true
                        }
                    }
                    let main = ["Main","Combined","Single",""].compactMap {
                        percentage(device["device_batteryLevel" + $0])
                    }.first ?? percentage(device["device_batteryLevel_main"])
                    // A connected device that withholds its battery is still
                    // selectable. Never average two buds to invent a main level.
                    if main != nil || !components { add("","",main) }
                }
            }
        }
        return result
    }

    static func connected() -> [BatteryDevice] {
        let process = Process()
        process.executableURL = URL(fileURLWithPath:"/usr/sbin/system_profiler")
        process.arguments = ["SPBluetoothDataType", "-json", "-timeout", "6"]
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = FileHandle.nullDevice
        do { try process.run() } catch { return [] }
        let deadline = DispatchWorkItem { if process.isRunning { process.terminate() } }
        DispatchQueue.global().asyncAfter(deadline:.now()+9, execute:deadline)
        defer { deadline.cancel() }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        guard process.terminationStatus == 0, data.count <= 4_000_000 else { return [] }
        return parse(data)
    }
}

// Apple's pmset uses the all-sources query for accps. The usual
// IOPSCopyPowerSourcesInfo query does not include accessory sources.
enum AccessoryPower {
    static func parse(_ data: Data, now: Date = Date()) -> [BatteryDevice] {
        guard data.count <= 1_000_000, let text = String(data:data,encoding:.utf8) else { return [] }
        // pmset emits one XML plist per source, not a single plist array.
        var remaining = text[...]
        var result: [BatteryDevice] = []
        while let start = remaining.range(of:"<?xml"),
              let end = remaining[start.upperBound...].range(of:"</plist>") {
            let plist = Data(remaining[start.lowerBound..<end.upperBound].utf8)
            remaining = remaining[end.upperBound...]
            guard let fields = (try? PropertyListSerialization.propertyList(from:plist,format:nil)) as? [String:Any],
                  fields["Type"] as? String == "Accessory Source",
                  (fields["Transport Type"] as? String)?.lowercased().contains("bluetooth") == true,
                  fields["Is Present"] as? Bool != false,
                  let name = fields["Name"] as? String, !name.isEmpty else { continue }
            let aliases = ["Accessory Identifier","Hardware Serial Number","Bluetooth Address"]
                .compactMap { DeviceRegistry.identifier(fields[$0]) }
            guard let id = aliases.first else { continue }
            let level = DeviceRegistry.capacity(current:fields["Current Capacity"] as? Int,
                                                maximum:fields["Max Capacity"] as? Int)
            result.append(BatteryDevice(id:"bt:" + id, name:name, level:level,
                charging:fields["Is Charging"] as? Bool == true, connected:true, lastSeen:now,
                stale:level == nil, source:"Power Sources", aliases:aliases, kind:DeviceRegistry.kind(name)))
        }
        return result
    }

    static func connected() -> [BatteryDevice] {
        let task = Process(), pipe = Pipe()
        task.executableURL = URL(fileURLWithPath:"/usr/bin/pmset")
        task.arguments = ["-g","accps","-xml"]
        task.standardOutput = pipe
        task.standardError = FileHandle.nullDevice
        do { try task.run() } catch { return [] }
        let timeout = DispatchWorkItem { if task.isRunning { task.terminate() } }
        DispatchQueue.global().asyncAfter(deadline:.now()+5,execute:timeout)
        defer { timeout.cancel() }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        task.waitUntilExit()
        return task.terminationStatus == 0 ? parse(data) : []
    }
}
