import Foundation

enum RGBPowerCommand {
    // The LCD shows what the next press requests, not a hardware readback.
    static func turnsOn(mode: String, active: Bool) -> Bool {
        switch mode {
        case "on": return true
        case "off": return false
        default: return !active
        }
    }
}

enum RGBEffects {
    static let count = 23
    static let animated: Set<String> = ["rainbow", "breathe", "meteor", "circle", "wave", "pulse"]
    static let modes = animated.union(["solid", "off"])

    // Host-side speed control. Preserve the previous slow/fast endpoints
    // without snapping the slider to a handful of timer-divisor buckets.
    static func phasesPerSecond(_ speed: Int) -> Double {
        let fraction = Double(min(100, max(1, speed)) - 1) / 99
        return (1 / 0.84) * pow(7, fraction)
    }

    static func hex(_ value: String) -> (UInt8, UInt8, UInt8)? {
        let text = value.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "#", with: "")
        guard text.count == 6, let number = UInt32(text, radix: 16) else { return nil }
        return (UInt8((number >> 16) & 255), UInt8((number >> 8) & 255), UInt8(number & 255))
    }

    static func frame(effect: String, color: (UInt8, UInt8, UInt8), brightness: Int,
                      phase: Double) -> [(UInt8, UInt8, UInt8)] {
        let level = Double(max(0, min(100, brightness))) / 100
        func wrap(_ value: Double, _ period: Double) -> Double {
            let remainder = value.truncatingRemainder(dividingBy: period)
            return remainder < 0 ? remainder + period : remainder
        }
        return (0..<count).map { index in
            let factor: Double
            switch effect {
            case "off": factor = 0
            case "breathe": factor = (1 + sin(phase * 0.23)) / 2
            case "wave": factor = 0.55 + 0.45 * cos((Double(index) - phase) * 2 * .pi / Double(count))
            case "pulse": factor = max(0.08, pow((1 + sin(phase * 0.37)) / 2, 3))
            case "meteor":
                let distance = wrap(floor(phase) - Double(index), Double(count))
                let blend = phase - floor(phase)
                let leading = distance == Double(count - 1) ? 1.0 : max(0, 1 - (distance + 1) / 8)
                factor = (1 - blend) * max(0, 1 - distance / 8) + blend * leading
            case "circle":
                let distance = wrap(abs(Double(index) - wrap(phase, Double(count))), Double(count))
                factor = 0.08 + 0.92 * max(0, 1 - min(distance, Double(count) - distance))
            case "rainbow": factor = 1
            default: factor = 1
            }
            if effect == "rainbow" {
                let hue = wrap(Double(index * 11) + phase * 4, 256) / 256
                let h = hue * 6
                let x = 1 - abs(h.truncatingRemainder(dividingBy: 2) - 1)
                let rgb: (Double, Double, Double)
                switch Int(h) {
                case 0: rgb = (1, x, 0)
                case 1: rgb = (x, 1, 0)
                case 2: rgb = (0, 1, x)
                case 3: rgb = (0, x, 1)
                case 4: rgb = (x, 0, 1)
                default: rgb = (1, 0, x)
                }
                return (UInt8((rgb.0 * level * 255).rounded()), UInt8((rgb.1 * level * 255).rounded()), UInt8((rgb.2 * level * 255).rounded()))
            }
            return (UInt8((Double(color.0) * factor * level).rounded()),
                    UInt8((Double(color.1) * factor * level).rounded()),
                    UInt8((Double(color.2) * factor * level).rounded()))
        }
    }
}
