import Darwin
import Foundation
import IOKit

// IORegistry values are optional, vendor-specific capabilities, not a promise of
// temperature or power telemetry for every Mac. Never turn a missing value into zero.
enum TemperatureValues {
    // Only product names explicitly representing CPU/GPU die temperature.
    // Do not promote an enclosure, battery or anonymous SoC reading.
    static func summarize(_ readings: [(String, Double)]) -> [String: Double] {
        var groups: [String:[Double]] = [:]
        for (name, value) in readings where value.isFinite && value > 0 && value <= 125 {
            let text = name.lowercased()
            if text.hasPrefix("pacc mtr temp") || text.hasPrefix("eacc mtr temp") {
                groups["cpu",default:[]].append(value)
            } else if text.hasPrefix("gpu mtr temp") {
                groups["gpu",default:[]].append(value)
            }
        }
        var result: [String:Double] = [:]
        for (group, values) in groups {
            result[group + "Temp"] = values.reduce(0,+) / Double(values.count)
            result[group + "Peak"] = values.max()
        }
        return result
    }
}

enum HardwareMetrics {
    static func read() -> [String: Double] {
        var result: [String: Double] = [:]
        let process = ProcessInfo.processInfo
        result["thermal"] = Double(process.thermalState.rawValue)
        result["lowPower"] = process.isLowPowerModeEnabled ? 1 : 0
        let gpu = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("IOAccelerator"))
        if gpu != 0 {
            defer { IOObjectRelease(gpu) }
            if let stats = IORegistryEntryCreateCFProperty(gpu, "PerformanceStatistics" as CFString,
                                                           kCFAllocatorDefault, 0)?.takeRetainedValue() as? [String: Any],
               let percent = (stats["Device Utilization %"] as? NSNumber)?.doubleValue, (0...100).contains(percent) {
                result["gpu"] = percent
            }
        }
        let battery = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSmartBattery"))
        guard battery != 0 else { return result }
        defer { IOObjectRelease(battery) }
        func number(_ key: String) -> NSNumber? {
            IORegistryEntryCreateCFProperty(battery, key as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() as? NSNumber
        }
        if let temp = number("Temperature")?.doubleValue, (1...9000).contains(temp) { result["temperature"] = temp / 100 }
        if let charging = number("IsCharging") { result["charging"] = charging.boolValue ? 1 : 0 }
        if let count = number("CycleCount")?.doubleValue, count >= 0 { result["cycles"] = count }
        if let capacity = number("CurrentCapacity")?.doubleValue, let max = number("MaxCapacity")?.doubleValue,
           max > 0, (0...max).contains(capacity) { result["charge"] = capacity * 100 / max }
        if let max = number("AppleRawMaxCapacity")?.doubleValue, let design = number("DesignCapacity")?.doubleValue,
           max > 0, design > 0, max <= 1.25 * design { result["health"] = max * 100 / design }
        if let mv = number("Voltage")?.doubleValue, (1...50000).contains(mv) { result["voltage"] = mv / 1000 }
        if let ma = number("Amperage")?.int32Value, (-30000...30000).contains(ma) {
            let current = Double(ma) / 1000
            result["current"] = current
            if let voltage = result["voltage"] { result["power"] = voltage * current }
        }
        return result
    }
}

struct MetricSample {
    var values: [String: Double]
    var interfaces: [String]
}

final class MetricsCollector {
    private let host = mach_host_self()
    deinit { mach_port_deallocate(mach_task_self_, host) }

    private var previousCPU: [UInt32]?
    private var previousNetwork: [String: (received: UInt32, sent: UInt32, time: Date)] = [:]
    private(set) var latest = MetricSample(values: [:], interfaces: [])
    private(set) var history: [String: [Double]] = [:]
    private(set) var observed = Set<String>()
    private(set) var collectedIntervals = 0

    private var hardware: [String: Double] = [:]
    private var nextHardware = Date.distantPast
    private var sensorValues: [String:Double] = [:]
    private var sensorExpiry = Date.distantPast

    #if FIFINE_SYSTEM_TITLE_TEST
    // Only the explicitly isolated plugin loads fixture data.
    func acceptFixture(_ series: [String:[Double]]) {
        history = series.mapValues { Array($0.filter(\.isFinite).suffix(60)) }
        let interfaces = Set(history.keys.filter { $0.hasPrefix("download.en") || $0.hasPrefix("upload.en") }
            .compactMap { $0.split(separator: ".").last.map(String.init) })
        acceptSample(MetricSample(values:history.compactMapValues(\.last),interfaces:interfaces.sorted()))
    }
    #endif

    private func acceptSample(_ sample: MetricSample) {
        latest = sample
        observed.formUnion(sample.values.keys)
        collectedIntervals = min(2, collectedIntervals + 1)
    }

    func acceptTemperatures(_ values: [String:Double]) {
        sensorValues = values
        sensorExpiry = Date().addingTimeInterval(10)
    }

    func collect() {
        if Date() >= nextHardware {
            hardware = HardwareMetrics.read()
            nextHardware = Date().addingTimeInterval(6)
        }
        var values = hardware
        if Date() < sensorExpiry { values.merge(sensorValues) { _, new in new } }
        values["cores"] = Double(ProcessInfo.processInfo.activeProcessorCount)
        var cpu = host_cpu_load_info()
        var count = mach_msg_type_number_t(MemoryLayout<host_cpu_load_info>.size / MemoryLayout<integer_t>.size)
        let cpuStatus = withUnsafeMutablePointer(to: &cpu) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics(host, HOST_CPU_LOAD_INFO, $0, &count)
            }
        }
        if cpuStatus == KERN_SUCCESS {
            let ticks = [cpu.cpu_ticks.0, cpu.cpu_ticks.1, cpu.cpu_ticks.2, cpu.cpu_ticks.3]
            if let old = previousCPU {
                let changes = zip(ticks, old).map { Double($0 &- $1) }
                let total = changes.reduce(0, +)
                if total > 0 {
                    values["cpu"] = 100 * (changes[0] + changes[1] + changes[3]) / total
                    values["userCPU"] = 100 * (changes[0] + changes[3]) / total
                    values["kernelCPU"] = 100 * changes[1] / total
                    values["idleCPU"] = 100 * changes[2] / total
                }
            }
            previousCPU = ticks
        }

        var vm = vm_statistics64()
        var vmCount = mach_msg_type_number_t(MemoryLayout<vm_statistics64>.size / MemoryLayout<integer_t>.size)
        let vmStatus = withUnsafeMutablePointer(to: &vm) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(vmCount)) {
                host_statistics64(host, HOST_VM_INFO64, $0, &vmCount)
            }
        }
        if vmStatus == KERN_SUCCESS {
            let total = Double(ProcessInfo.processInfo.physicalMemory)
            let page = Double(vm_kernel_page_size)
            // The free page count already includes speculative pages.
            let available = (Double(vm.free_count) + Double(vm.inactive_count)) * page
            values["ramTotal"] = total / 1_073_741_824
            let gib = page / 1_073_741_824
            values["ramAvailable"] = min(total, available) / 1_073_741_824
            values["ramActive"] = Double(vm.active_count) * gib
            values["ramInactive"] = Double(vm.inactive_count) * gib
            values["ramPurgeable"] = Double(vm.purgeable_count) * gib
            values["ramFree"] = Double(vm.free_count) * page / 1_073_741_824
            values["ramWired"] = Double(vm.wire_count) * page / 1_073_741_824
            values["compressed"] = Double(vm.compressor_page_count) * page / 1_073_741_824
            values["ram"] = min(100, max(0, 100 * (total - available) / total))
            values["ramUsed"] = max(0, (total - available) / 1_073_741_824)
        }

        var swap = xsw_usage()
        var length = MemoryLayout<xsw_usage>.size
        if sysctlbyname("vm.swapusage", &swap, &length, nil, 0) == 0 {
            values["swapFree"] = Double(swap.xsu_avail) / 1_073_741_824
            values["swapTotal"] = Double(swap.xsu_total) / 1_073_741_824
            values["swap"] = Double(swap.xsu_used) / 1_073_741_824
        }
        if let disk = try? FileManager.default.attributesOfFileSystem(forPath: "/"),
           let total = disk[.systemSize] as? NSNumber, let free = disk[.systemFreeSize] as? NSNumber,
           total.doubleValue > 0, (0...total.doubleValue).contains(free.doubleValue) {
            values["diskOccupied"] = (total.doubleValue - free.doubleValue) / 1_073_741_824
            values["diskTotal"] = total.doubleValue / 1_073_741_824
            values["diskFree"] = free.doubleValue / 1_073_741_824
            values["diskUsed"] = max(0, 100 * (total.doubleValue - free.doubleValue) / total.doubleValue)
        }
        var loads = [Double](repeating: 0, count: 3)
        let countLoads = getloadavg(&loads, 3)
        for (index, key) in ["load", "load5", "load15"].enumerated() where index < countLoads {
            values[key] = loads[index]
        }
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
                        if elapsed > 0, elapsed < 10, counters.ifi_ibytes >= old.received, counters.ifi_obytes >= old.sent {
                            values["download.\(name)"] = Double(counters.ifi_ibytes - old.received) / elapsed
                            values["upload.\(name)"] = Double(counters.ifi_obytes - old.sent) / elapsed
                        }
                    }
                    previousNetwork[name] = (counters.ifi_ibytes, counters.ifi_obytes, now)
                }
                cursor = item.pointee.ifa_next
            }
        }
        previousNetwork = previousNetwork.filter { interfaces.contains($0.key) }
        history = history.filter { values[$0.key] != nil }
        acceptSample(MetricSample(values: values, interfaces: interfaces.sorted()))
        for (key, value) in values {
            history[key, default: []].append(value)
            if history[key]!.count > 60 { history[key]!.removeFirst() }
        }
    }
}
