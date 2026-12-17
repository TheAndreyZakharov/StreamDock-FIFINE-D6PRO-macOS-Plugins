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

/// Two distinct, explicitly assigned output roles. CoreAudio—not the last
/// keypress—determines which role is active.
struct OutputPair: Equatable {
    let headphones: String
    let speakers: String

    init(_ settings: [String: Any]) {
        headphones = settings["headphonesUID"] as? String ?? ""
        speakers = settings["speakersUID"] as? String ?? ""
    }

    var configured: Bool { !headphones.isEmpty && !speakers.isEmpty && headphones != speakers }

    func glyph(for device: AudioDeviceInfo?) -> EquipmentGlyph? {
        guard let device else { return nil }
        guard configured else { return device.outputGlyph(override:nil) }
        if device.uid == headphones { return .headphones }
        if device.uid == speakers { return .speaker }
        return device.outputGlyph(override:nil)
    }

    enum Destination: Equatable {
        case unconfigured, unavailable, output(String)
    }

    func destination(in devices: [AudioDeviceInfo]) -> Destination {
        guard configured else { return .unconfigured }
        let currentUID = devices.first { $0.isDefaultOutput && $0.output }?.uid
        let available = Set(devices.filter(\.output).map(\.uid))
        if currentUID == headphones { return available.contains(speakers) ? .output(speakers) : .unavailable }
        if currentUID == speakers { return available.contains(headphones) ? .output(headphones) : .unavailable }
        if available.contains(headphones) { return .output(headphones) }
        if available.contains(speakers) { return .output(speakers) }
        return .unavailable
    }
}
