import Foundation

@main
struct RegistryTests {
    static func main() {
        let hid = BatteryDevice(id: "hid:aa:bb", name: "Mouse", level: 42,
                                charging: false, connected: true, lastSeen: Date())
        var power = BatteryDevice(id: "iops:AA:BB", name: "Mouse", level: 84,
                                  charging: true, connected: true, lastSeen: Date())
        let previous = [power.id: power]
        var scan = DeviceRegistry.merge(known: previous, hid: [hid], power: [])
        precondition(scan.count == 1 && scan[power.id]?.level == 42)
        scan = DeviceRegistry.merge(known: [hid.id: hid], hid: [], power: [power])
        precondition(scan.count == 1 && scan[hid.id]?.level == 84)
        power.connected = false
        scan = DeviceRegistry.merge(known: previous, hid: [hid], power: [power])
        precondition(scan[power.id]?.connected == true && scan[power.id]?.level == 42)
        power.connected = true
        power.level = nil
        scan = DeviceRegistry.merge(known: previous, hid: [hid], power: [power])
        precondition(scan[power.id]?.level == 42)
        scan = DeviceRegistry.merge(known: previous, hid: [], power: [power])
        precondition(scan[power.id]?.stale == true && scan[power.id]?.level == 84)
        print("Battery registry transitions passed.")
    }
}
