import CoreAudio
import AppKit

@main struct RouteTests {
    static func main() {
        func device(_ name: String, _ terminal: UInt32? = nil) -> AudioDeviceInfo {
            AudioDeviceInfo(uid:name, name:name, input:false, output:true,
                            transport:kAudioDeviceTransportTypeBluetooth,
                            isDefaultInput:false, isDefaultOutput:false,
                            isDefaultSystemOutput:false, outputTerminal:terminal)
        }
        precondition(device("AirPods Pro").outputGlyph(override:nil) == .headphones)
        precondition(device("AirPods", kAudioStreamTerminalTypeSpeaker).outputGlyph(override:nil) == .speaker)
        precondition(device("DAC", kAudioStreamTerminalTypeHeadphones).outputGlyph(override:nil) == .headphones)
        precondition(device("Динамики Mac").outputGlyph(override:nil) == .speaker)
        precondition(device("HDMI").outputGlyph(override:nil) == .display)
        precondition(device("DAC").outputGlyph(override:nil) == .other)
        precondition(device("AirPods").outputGlyph(override:"speaker") == .speaker)

        let ctx = CGContext(data:nil, width:126, height:126, bitsPerComponent:8, bytesPerRow:0,
                            space:CGColorSpaceCreateDeviceRGB(),
                            bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
        let base = ctx.makeImage()!
        let shots = [EquipmentGlyph.headphones, .speaker, .display, .other, .microphone].map {
            let face = KeyFace(base:base, family:.audio, action:"cycleOutput", style:KeyStyle(), equipment:$0)
            precondition(face.png(0) != face.png(0.65))
            return face.png(0)!
        }
        precondition(Set(shots).count == 5)
        print("CoreAudio route classification and five distinct animated glyphs passed.")
    }
}
