import CoreAudio
import Foundation

extension AudioDeviceInfo {
    func outputGlyph(override: String?) -> EquipmentGlyph {
        if let override, let choice = EquipmentGlyph(rawValue: override),
           [.headphones, .speaker, .display, .other].contains(choice) { return choice }
        switch outputTerminal {
        case kAudioStreamTerminalTypeHeadphones: return .headphones
        case kAudioStreamTerminalTypeSpeaker: return .speaker
        default: break
        }
        let text = name.lowercased()
        if ["headphone", "headset", "earphone", "earbud", "airpods", "earpods", "наушник",
            "гарнитур", "wh-1000", "wf-1000", "beats studio", "quietcomfort"].contains(where: text.contains) {
            return .headphones
        }
        if ["speaker", "homepod", "soundbar", "колонк", "динамик"].contains(where: text.contains) {
            return .speaker
        }
        if [kAudioDeviceTransportTypeHDMI, kAudioDeviceTransportTypeDisplayPort].contains(transport)
            || text.contains("display") || text.contains("hdmi") { return .display }
        return .other
    }
}
