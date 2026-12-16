import Darwin
import Foundation
import SystemConfiguration

if let store = SCDynamicStoreCreate(nil, "FIFINEResearch" as CFString, nil, nil),
   let global = SCDynamicStoreCopyValue(store, "State:/Network/Global/IPv4" as CFString) as? [String: Any] {
    print("Primary interface", global["PrimaryInterface"] ?? "?")
}

var cpu = host_cpu_load_info()
var cpuCount = mach_msg_type_number_t(MemoryLayout<host_cpu_load_info>.size / MemoryLayout<integer_t>.size)
let cpuResult = withUnsafeMutablePointer(to: &cpu) { pointer in
    pointer.withMemoryRebound(to: integer_t.self, capacity: Int(cpuCount)) {
        host_statistics(mach_host_self(), HOST_CPU_LOAD_INFO, $0, &cpuCount)
    }
}
print("CPU", cpuResult, cpu.cpu_ticks)

var memory = vm_statistics64()
var memoryCount = mach_msg_type_number_t(MemoryLayout<vm_statistics64>.size / MemoryLayout<integer_t>.size)
let memoryResult = withUnsafeMutablePointer(to: &memory) { pointer in
    pointer.withMemoryRebound(to: integer_t.self, capacity: Int(memoryCount)) {
        host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &memoryCount)
    }
}
print("Memory", memoryResult, memory.free_count, memory.active_count, memory.inactive_count,
      memory.wire_count, ProcessInfo.processInfo.physicalMemory)

if let attributes = try? FileManager.default.attributesOfFileSystem(forPath: "/") {
    print("Disk", attributes[.systemSize] ?? "?", attributes[.systemFreeSize] ?? "?")
}

var first: UnsafeMutablePointer<ifaddrs>?
if getifaddrs(&first) == 0 {
    defer { freeifaddrs(first) }
    var cursor = first
    while let item = cursor {
        let address = item.pointee.ifa_addr
        if address?.pointee.sa_family == UInt8(AF_LINK), let data = item.pointee.ifa_data {
            let counters = data.assumingMemoryBound(to: if_data.self).pointee
            print("Network", String(cString: item.pointee.ifa_name), counters.ifi_ibytes, counters.ifi_obytes)
        }
        cursor = item.pointee.ifa_next
    }
}
