import Darwin
import Foundation

struct MetricSample {
    var values: [String: Double]
    var interfaces: [String]
}

final class MetricsCollector {
    private var previousCPU: [UInt32]?
    private var previousNetwork: [String: (received: UInt32, sent: UInt32, time: Date)] = [:]
    private(set) var latest = MetricSample(values: [:], interfaces: [])
    private(set) var history: [String: [Double]] = [:]

    func collect() {
        var values: [String: Double] = [:]
        var cpu = host_cpu_load_info()
        var count = mach_msg_type_number_t(MemoryLayout<host_cpu_load_info>.size / MemoryLayout<integer_t>.size)
        let cpuStatus = withUnsafeMutablePointer(to: &cpu) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics(mach_host_self(), HOST_CPU_LOAD_INFO, $0, &count)
            }
        }
        if cpuStatus == KERN_SUCCESS {
            let ticks = [cpu.cpu_ticks.0, cpu.cpu_ticks.1, cpu.cpu_ticks.2, cpu.cpu_ticks.3]
            if let old = previousCPU {
                let changes = zip(ticks, old).map { Double($0 &- $1) }
                let total = changes.reduce(0, +)
                if total > 0 { values["cpu"] = 100 * (changes[0] + changes[1] + changes[3]) / total }
            }
            previousCPU = ticks
        }

        var vm = vm_statistics64()
        var vmCount = mach_msg_type_number_t(MemoryLayout<vm_statistics64>.size / MemoryLayout<integer_t>.size)
        let vmStatus = withUnsafeMutablePointer(to: &vm) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(vmCount)) {
                host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &vmCount)
            }
        }
        if vmStatus == KERN_SUCCESS {
            let total = Double(ProcessInfo.processInfo.physicalMemory)
            let page = Double(vm_kernel_page_size)
            let available = Double(vm.free_count + vm.inactive_count + vm.speculative_count) * page
            values["ram"] = min(100, max(0, 100 * (total - available) / total))
            values["ramUsed"] = max(0, (total - available) / 1_073_741_824)
        }

        if let disk = try? FileManager.default.attributesOfFileSystem(forPath: "/"),
           let total = disk[.systemSize] as? NSNumber, let free = disk[.systemFreeSize] as? NSNumber {
            values["diskFree"] = free.doubleValue / 1_073_741_824
            values["diskUsed"] = max(0, 100 * (total.doubleValue - free.doubleValue) / total.doubleValue)
        }
        var loads = [Double](repeating: 0, count: 3)
        if getloadavg(&loads, 3) > 0 { values["load"] = loads[0] }
        values["uptime"] = ProcessInfo.processInfo.systemUptime / 3600

        var interfaces: [String] = []
        var first: UnsafeMutablePointer<ifaddrs>?
        if getifaddrs(&first) == 0 {
            defer { freeifaddrs(first) }
            var cursor = first
            let now = Date()
            while let item = cursor {
                let name = String(cString: item.pointee.ifa_name)
                if name.hasPrefix("en"), item.pointee.ifa_addr?.pointee.sa_family == UInt8(AF_LINK),
                   let data = item.pointee.ifa_data {
                    let counters = data.assumingMemoryBound(to: if_data.self).pointee
                    interfaces.append(name)
                    if let old = previousNetwork[name] {
                        let elapsed = now.timeIntervalSince(old.time)
                        if elapsed > 0, counters.ifi_ibytes >= old.received, counters.ifi_obytes >= old.sent {
                            values["download.\(name)"] = Double(counters.ifi_ibytes - old.received) / elapsed
                            values["upload.\(name)"] = Double(counters.ifi_obytes - old.sent) / elapsed
                        }
                    }
                    previousNetwork[name] = (counters.ifi_ibytes, counters.ifi_obytes, now)
                }
                cursor = item.pointee.ifa_next
            }
        }
        latest = MetricSample(values: values, interfaces: interfaces.sorted())
        for (key, value) in values {
            history[key, default: []].append(value)
            if history[key]!.count > 60 { history[key]!.removeFirst() }
        }
    }
}
