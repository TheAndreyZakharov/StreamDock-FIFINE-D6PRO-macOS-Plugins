import Foundation

@main struct RGBProbe {
    static func main() {
        let hid = RGBHID()
        guard hid.open(), let info = hid.info else {
            fputs("RGB HID interface unavailable\n", stderr)
            exit(1)
        }
        print("RGB HID shared open: \(info.product), output report \(info.outputReportSize), serial \(info.serial)")
    }
}
