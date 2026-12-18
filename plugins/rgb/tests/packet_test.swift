import Foundation

@main struct PacketTest {
static func main() {
for active in [true, false] {
    assert(RGBPowerCommand.turnsOn(mode: "toggle", active: active) == !active)
    assert(RGBPowerCommand.turnsOn(mode: "on", active: active))
    assert(!RGBPowerCommand.turnsOn(mode: "off", active: active))
}
let black = RGBEffects.frame(effect: "off", color: (255, 100, 30), brightness: 100, phase: 0)
assert(black.count == 23 && black.allSatisfy { $0 == (0, 0, 0) })
let solid = RGBEffects.frame(effect: "solid", color: (255, 100, 30), brightness: 50, phase: 0)
assert(solid.first! == (128, 50, 15))
assert(RGBEffects.phasesPerSecond(100) / RGBEffects.phasesPerSecond(1) > 6.9)
assert(zip(1..<100, 2...100).allSatisfy { RGBEffects.phasesPerSecond($0.0) < RGBEffects.phasesPerSecond($0.1) })
for effect in ["wave", "pulse", "meteor", "circle", "rainbow", "breathe"] {
    let frames = (0..<20).map { RGBEffects.frame(effect: effect, color: (255,100,40), brightness: 70, phase: Double($0)) }
    assert(frames.allSatisfy { $0.count == 23 })
    assert(frames.contains { $0[0] != frames.first![0] })
}
let rainbow = RGBEffects.frame(effect: "rainbow", color: (0, 0, 0), brightness: 100, phase: 3)
assert(rainbow.count == 23 && rainbow[0] != rainbow[1])
assert(RGBEffects.hex("#12ABef")! == (18, 171, 239))
assert(RGBEffects.hex("garbage") == nil)
guard let report = RGBHID.packet(solid) else { fatalError("Packet missing") }
assert(report.count == 1024)
assert(Array(report.prefix(6)) == [0x43, 0x52, 0x54, 0x41, 0x64, 0x12])
assert(Array(report[6..<9]) == [128, 50, 15])
assert(Array(report[72..<75]) == [128, 50, 15])
assert(report[75...].allSatisfy { $0 == 0 })
assert(RGBHID.packet(Array(solid.dropLast())) == nil)
print("RGB power commands, packets and effects passed")
}
}
