import Foundation
import IOKit.hid

struct RGBDeviceInfo {
    let serial: String
    let product: String
    let outputReportSize: Int
}

protocol RGBOutput {
    var info: RGBDeviceInfo? { get }
    func open() -> Bool
    func close()
    func send(_ colors: [(UInt8, UInt8, UInt8)]) -> Bool
}

final class RGBHID: RGBOutput {
    private let manager: IOHIDManager
    private var device: IOHIDDevice?
    private(set) var info: RGBDeviceInfo?

    init() {
        manager = IOHIDManagerCreate(kCFAllocatorDefault, IOOptionBits(kIOHIDOptionsTypeNone))
        let matching: [String: Any] = [
            kIOHIDVendorIDKey as String: 0x3142,
            kIOHIDProductIDKey as String: 0x0060
        ]
        IOHIDManagerSetDeviceMatching(manager, matching as CFDictionary)
    }

    deinit { close() }

    func open() -> Bool {
        if device != nil { return true }
        guard IOHIDManagerOpen(manager, IOOptionBits(kIOHIDOptionsTypeNone)) == kIOReturnSuccess,
              let found = IOHIDManagerCopyDevices(manager) as? Set<IOHIDDevice> else { return false }
        for candidate in found {
            let usage = (IOHIDDeviceGetProperty(candidate, kIOHIDPrimaryUsagePageKey as CFString) as? NSNumber)?.intValue
            guard let size = (IOHIDDeviceGetProperty(candidate, kIOHIDMaxOutputReportSizeKey as CFString) as? NSNumber)?.intValue,
                  usage == 0xFFA0, size == 1024 else { continue }
            guard IOHIDDeviceOpen(candidate, IOOptionBits(kIOHIDOptionsTypeNone)) == kIOReturnSuccess else { continue }
            let serial = IOHIDDeviceGetProperty(candidate, kIOHIDSerialNumberKey as CFString) as? String ?? ""
            let product = IOHIDDeviceGetProperty(candidate, kIOHIDProductKey as CFString) as? String ?? ""
            device = candidate
            info = RGBDeviceInfo(serial: serial, product: product, outputReportSize: size)
            return true
        }
        return false
    }

    func close() {
        if let device { IOHIDDeviceClose(device, IOOptionBits(kIOHIDOptionsTypeNone)) }
        device = nil
        info = nil
        IOHIDManagerClose(manager, IOOptionBits(kIOHIDOptionsTypeNone))
    }

    func send(_ colors: [(UInt8, UInt8, UInt8)]) -> Bool {
        guard let report = Self.packet(colors), let device else { return false }
        return report.withUnsafeBufferPointer { bytes in
            IOHIDDeviceSetReport(device, kIOHIDReportTypeOutput, 0, bytes.baseAddress!, report.count)
        } == kIOReturnSuccess
    }

    static func packet(_ colors: [(UInt8, UInt8, UInt8)]) -> [UInt8]? {
        guard colors.count == 23 else { return nil }
        var report = [UInt8](repeating: 0, count: 1024)
        report[0...5] = [0x43, 0x52, 0x54, 0x41, 0x64, 0x12]
        for (index, color) in colors.enumerated() {
            report[6 + index * 3] = color.0
            report[7 + index * 3] = color.1
            report[8 + index * 3] = color.2
        }
        return report
    }
}
