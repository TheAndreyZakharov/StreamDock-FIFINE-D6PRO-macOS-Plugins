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
        precondition(DeviceRegistry.capacity(current:-1,maximum:100) == nil)
        precondition(DeviceRegistry.capacity(current:101,maximum:100) == nil)
        precondition(DeviceRegistry.capacity(current:0,maximum:100) == 0)
        precondition(DeviceRegistry.identifier("0") == nil)
        precondition(BluetoothReport.percentage(true) == nil)
        let fixture = """
        {"SPBluetoothDataType":[{"device_connected":[
          {"AirPods":{"device_address":"AA:BB:CC:DD:EE:FF","device_batteryLevelLeft":"71%",
            "device_batteryLevelRight":"0 %","device_batteryLevelCase":91}},
          {"Mouse":{"device_address":"11-22-33-44-55-66","device_batteryLevelMain":"81%"}},
          {"Mouse":{"device_address":"11-22-33-44-55-67","device_batteryLevelMain":"101%"}},
          {"Keyboard":{"device_address":"11-22-33-44-55-68"}}],
          "device_not_connected":[{"Ghost":{"device_address":"11-22-33-44-55-69","device_batteryLevelMain":"99%"}}]}]}
        """
        let discovered = BluetoothReport.parse(Data(fixture.utf8))
        precondition(discovered.count == 6)
        precondition(discovered.filter { $0.level == nil }.count == 2)
        precondition(discovered.first { $0.id.hasSuffix("/right") }?.level == 0)
        precondition(discovered.first { $0.id.hasSuffix("/case") }?.kind == "case")
        let alternate = BluetoothReport.parse(Data("""
        {"SPBluetoothDataType":[{"device_connected":{
          "Audio":{"device_identifier":"11111111-2222-3333-4444-555555555555","device_batteryLevel_main":"52%"},
          "Buds":{"device_address":"01:23:45:67:89:AB","device_batteryLevel_left":"21%","device_batteryLevel_right":"42%"}},
          "device_not_connected":{"Hidden":{"device_address":"12:34:56:78:90:AB","device_batteryLevel":"99%"}}}]}
        """.utf8))
        precondition(alternate.compactMap(\.level).sorted() == [21,42,52])
        let accessory: [String:Any] = ["Type":"Accessory Source","Transport Type":"Bluetooth LE",
            "Accessory Identifier":"11:22:33:44:55:66","Name":"Fixture Keyboard",
            "Current Capacity":9,"Max Capacity":10,"Is Charging":true]
        func xml(_ fields: [String:Any]) -> Data {
            try! PropertyListSerialization.data(fromPropertyList:fields,format:.xml,options:0)
        }
        let accessoryReport = xml(["Type":"InternalBattery","Transport Type":"Internal"]) + xml(accessory)
            + xml(accessory.merging(["Is Present":false]) { _,right in right })
        let accessories = AccessoryPower.parse(accessoryReport)
        precondition(accessories.count == 1 && accessories.first?.level == 90 && accessories.first?.charging == true)
        let merged = DeviceRegistry.merge(known:[:],hid:[],power:accessories,bluetooth:discovered)
        precondition(merged.count == discovered.count && merged["bt:112233445566"]?.level == 90)
        let physical = "12345678-0000-0000-0000-123456789abc"
        let legacy = BatteryDevice(id:"hid:aabbccddeeff",name:"Same model",level:nil,charging:false,
            connected:true,lastSeen:Date(),source:"HID")
        var observation = legacy
        observation.aliases = [physical]
        let other = BatteryDevice(id:"hid:aabbccddee11",name:legacy.name,level:nil,charging:false,
            connected:true,lastSeen:Date(),source:"HID")
        let reading = BatteryDevice(id:"bt:" + physical,name:legacy.name,level:93,charging:false,
            connected:true,lastSeen:Date(),source:"Power Sources")
        let reconciled = DeviceRegistry.merge(known:[legacy.id:legacy,reading.id:reading],hid:[observation,other],power:[reading])
        precondition(reconciled.count == 2 && reconciled[other.id]?.level == nil)
        precondition(DeviceRegistry.resolve(legacy.id,in:reconciled)?.level == 93)
        precondition(DeviceRegistry.resolve(reading.id,in:reconciled)?.level == 93)
        var bridge = hid
        bridge.id = "hid:SERIAL"
        bridge.aliases = ["serial", "11:22:33:44:55:66"]
        bridge.source = "HID"
        let saved = [bridge.id:bridge]
        let found = DeviceRegistry.merge(known:saved,hid:[bridge],power:[],bluetooth:discovered)
        precondition(found.count == 6 && found[bridge.id]?.level == 42)
        precondition(found[bridge.id]?.source == "HID")
        let changed = DeviceRegistry.merge(known:found,hid:[],power:[],bluetooth:discovered)
        precondition(changed.count == 6 && changed[bridge.id]?.level == 81)
        precondition(changed[bridge.id]?.source == "Bluetooth")
        let offline = DeviceRegistry.merge(known:changed,hid:[],power:[])
        precondition(offline.values.allSatisfy { !$0.connected && !$0.charging && $0.stale == true })
        var long = discovered.first { $0.id.hasSuffix("/case") }!
        long.name = "Long Device Name · Case"
        precondition(long.label(limit:8).hasSuffix(" Case") && long.label(limit:15).count == 15)
        let oldBT = discovered.first { $0.id == "bt:112233445566" }!
        var oldHID = bridge
        oldHID.aliases = nil
        let duplicates = [oldBT.id:oldBT, oldHID.id:oldHID]
        let joined = DeviceRegistry.merge(known:duplicates,hid:[bridge],power:[])
        precondition(joined.count == 1)
        let restored = DeviceRegistry.merge(known:joined,hid:[],power:[],bluetooth:[oldBT])
        precondition(restored.count == 1)
        for id in duplicates.keys {
            precondition(DeviceRegistry.resolve(id,in:restored)?.level == 81)
        }
        print("Battery provider, component, identity and stale transitions passed.")
    }
}
