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

    static func hex(_ value: String) -> (UInt8, UInt8, UInt8)? {
        let text = value.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "#", with: "")
        guard text.count == 6, let number = UInt32(text, radix: 16) else { return nil }
        return (UInt8((number >> 16) & 255), UInt8((number >> 8) & 255), UInt8(number & 255))
    }

    static func frame(effect: String, color: (UInt8, UInt8, UInt8), brightness: Int,
                      phase: Int) -> [(UInt8, UInt8, UInt8)] {
        let level = Double(max(0, min(100, brightness))) / 100
        return (0..<count).map { index in
            let factor: Double
            switch effect {
            case "off": factor = 0
            case "breathe": factor = (1 + sin(Double(phase) * 0.23)) / 2
            case "wave": factor = 0.55 + 0.45 * cos(Double(index - phase) * 2 * .pi / Double(count))
            case "pulse": factor = max(0.08, pow((1 + sin(Double(phase) * 0.37)) / 2, 3))
            case "meteor":
                let distance = (phase - index + count * 100) % count
                factor = distance < 8 ? max(0, 1 - Double(distance) / 8) : 0
            case "circle": factor = index == phase % count ? 1 : 0.08
            case "rainbow": factor = 1
            default: factor = 1
            }
            if effect == "rainbow" {
                let hue = Double((index * 11 + phase * 4) % 256) / 256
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
