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

        let pair = OutputPair(["headphonesUID":"Desk DAC","speakersUID":"Same Model"])
        let headphones = AudioDeviceInfo(uid:"Desk DAC", name:"Dock", input:false, output:true, transport:0,
            isDefaultInput:false, isDefaultOutput:true, isDefaultSystemOutput:false, outputTerminal:kAudioStreamTerminalTypeSpeaker)
        let speaker = AudioDeviceInfo(uid:"Same Model", name:"Dock", input:false, output:true, transport:0,
            isDefaultInput:false, isDefaultOutput:false, isDefaultSystemOutput:true, outputTerminal:kAudioStreamTerminalTypeHeadphones)
        precondition(pair.destination(in:[headphones,speaker]) == .output("Same Model"))
        precondition(pair.destination(in:[headphones]) == .unavailable)
        precondition(pair.destination(in:[speaker]) == .output("Same Model"))
        precondition(pair.destination(in:[]) == .unavailable)
        precondition(OutputPair(["headphonesUID":"A","speakersUID":"A"]).destination(in:[speaker]) == .unconfigured)
        precondition(pair.glyph(for:headphones) == .headphones && pair.glyph(for:speaker) == .speaker)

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
