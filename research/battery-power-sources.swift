import Foundation
import IOKit.ps

guard let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
      let sources = IOPSCopyPowerSourcesList(info)?.takeRetainedValue() as? [CFTypeRef] else {
    fputs("Could not read IOKit power sources\n", stderr)
    exit(1)
}

for source in sources {
    guard let data = IOPSGetPowerSourceDescription(info, source)?.takeUnretainedValue() as? [String: Any] else { continue }
    let keys = [
        kIOPSNameKey, kIOPSTypeKey, kIOPSCurrentCapacityKey, kIOPSMaxCapacityKey,
        kIOPSIsChargingKey, kIOPSIsPresentKey, kIOPSPowerSourceStateKey,
        kIOPSHardwareSerialNumberKey, kIOPSTransportTypeKey
    ]
    var selected: [String: Any] = [:]
    for key in keys {
        if let value = data[key] { selected[key] = value }
    }
    if let json = try? JSONSerialization.data(withJSONObject: selected, options: [.prettyPrinted, .sortedKeys]),
       let text = String(data: json, encoding: .utf8) { print(text) }
}
