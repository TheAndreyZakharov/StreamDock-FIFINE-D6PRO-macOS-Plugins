import Foundation

@main struct RGBVisualTest {
    static func main() {
        let hid = RGBHID()
        guard hid.open() else {
            fputs("D6 Pro RGB HID unavailable\n", stderr)
            exit(1)
        }
        defer { hid.close() }
        // One low-brightness cyan report; no animation and no state assumption.
        let frame = RGBEffects.frame(effect: "solid", color: (0, 180, 255), brightness: 15, phase: 0)
        guard hid.send(frame) else {
            fputs("HID report failed\n", stderr)
            exit(1)
        }
        print("One cyan HID report accepted for \(hid.info?.product ?? "D6 Pro"); inspect the physical LED ring")
    }
}
