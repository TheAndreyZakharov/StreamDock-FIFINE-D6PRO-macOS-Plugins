import Foundation

struct BatteryDevice: Codable {
    var id: String
    var name: String
    var level: Int?
    var charging: Bool
    var connected: Bool
    var lastSeen: Date
    var stale: Bool?
}

// The same serial may move between providers, e.g. after reconnecting.
// Keep the first persistent ID so StreamDock settings continue to resolve.
enum DeviceRegistry {
    static func merge(known: [String: BatteryDevice], hid: [BatteryDevice],
                      power: [BatteryDevice]) -> [String: BatteryDevice] {
        var next = known.mapValues { value in
            var offline = value
            offline.connected = false
            return offline
        }
        func serial(_ id: String) -> String {
            String(id.split(separator: ":", maxSplits: 1).last ?? "").lowercased()
        }
        var ids: [String: String] = [:]
        for id in known.keys.sorted() { ids[serial(id)] = id }
        // A valid power source wins a tie. An absent or empty reading must
        // not displace a current HID reading or erase our last known charge.
        for var source in hid + power {
            let key = serial(source.id)
            let id = ids[key] ?? source.id
            ids[key] = id
            source.id = id
            if !source.connected || source.level == nil {
                if next[id]?.connected == true { continue }
                source.level = known[id]?.level
                source.lastSeen = known[id]?.lastSeen ?? source.lastSeen
                source.stale = true
            }
            next[id] = source
        }
        return next
    }
}
