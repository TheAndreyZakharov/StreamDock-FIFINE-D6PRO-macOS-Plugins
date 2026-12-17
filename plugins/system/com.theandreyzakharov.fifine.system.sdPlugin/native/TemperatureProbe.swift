import Foundation
import IOKit

// The undocumented IOKit temperature-event entry points run ONLY in a
// disposable process, never in the host event loop. No client is scheduled
// for input events; no service is opened for writing or asked for access.
enum TemperatureProbe {
    static let metrics: Set<String> = ["cpuTemp", "cpuPeak", "gpuTemp", "gpuPeak"]

    static func read() -> [String:Double] {
        typealias Create = @convention(c) (CFAllocator?) -> Unmanaged<CFTypeRef>?
        typealias Match = @convention(c) (CFTypeRef, CFDictionary) -> Int32
        typealias Services = @convention(c) (CFTypeRef) -> Unmanaged<CFArray>?
        typealias Property = @convention(c) (CFTypeRef, CFString) -> Unmanaged<CFTypeRef>?
        typealias Event = @convention(c) (CFTypeRef, Int64, Int32, Int64) -> Unmanaged<CFTypeRef>?
        typealias FloatField = @convention(c) (CFTypeRef, Int32) -> Double
        guard let kit = dlopen("/System/Library/Frameworks/IOKit.framework/IOKit", RTLD_LAZY) else { return [:] }
        defer { dlclose(kit) }
        func symbol<T>(_ name: String, _ type: T.Type) -> T? {
            dlsym(kit,name).map { unsafeBitCast($0,to:type) }
        }
        guard let create = symbol("IOHIDEventSystemClientCreate", Create.self),
              let match = symbol("IOHIDEventSystemClientSetMatching", Match.self),
              let services = symbol("IOHIDEventSystemClientCopyServices", Services.self),
              let property = symbol("IOHIDServiceClientCopyProperty", Property.self),
              let event = symbol("IOHIDServiceClientCopyEvent", Event.self),
              let value = symbol("IOHIDEventGetFloatValue", FloatField.self),
              let client = create(kCFAllocatorDefault)?.takeRetainedValue() else { return [:] }
        _ = match(client, ["PrimaryUsagePage":0xff00, "PrimaryUsage":5] as CFDictionary)
        guard let list = services(client)?.takeRetainedValue() as? [AnyObject] else { return [:] }
        var readings: [(String, Double)] = []
        for service in list {
            guard let name = property(service, "Product" as CFString)?.takeRetainedValue() as? String,
                  let temperature = event(service,15,0,0)?.takeRetainedValue() else { continue }
            readings.append((name, value(temperature,15 << 16)))
        }
        return TemperatureValues.summarize(readings)
    }

    static func request(_ completion: @escaping ([String:Double]) -> Void) {
        guard DeckRuntime.isolated == nil else { completion([:]); return }
        let task = Process()
        task.executableURL = URL(fileURLWithPath:ProcessInfo.processInfo.arguments[0])
        task.arguments = ["--temperatures"]
        let pipe = Pipe()
        task.standardOutput = pipe
        task.standardError = FileHandle.nullDevice
        task.terminationHandler = { process in
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            let values = process.terminationStatus == 0
                ? (try? JSONDecoder().decode([String:Double].self, from:data)) ?? [:] : [:]
            DispatchQueue.main.async { completion(values) }
        }
        do { try task.run() } catch { completion([:]); return }
        DispatchQueue.main.asyncAfter(deadline:.now()+2) {
            if task.isRunning { task.terminate() }
        }
    }
}
