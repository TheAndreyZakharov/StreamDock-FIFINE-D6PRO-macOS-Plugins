import CoreAudio
import Foundation

struct AudioDeviceInfo: Codable {
    let uid: String
    let name: String
    let input: Bool
    let output: Bool
    let transport: UInt32
    let isDefaultInput: Bool
    let isDefaultOutput: Bool
    let isDefaultSystemOutput: Bool
    var outputTerminal: UInt32?
}

enum AudioDevices {
    static let system = AudioObjectID(kAudioObjectSystemObject)

    private static func address(_ selector: AudioObjectPropertySelector,
                                scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeGlobal) -> AudioObjectPropertyAddress {
        AudioObjectPropertyAddress(mSelector: selector, mScope: scope,
                                   mElement: kAudioObjectPropertyElementMain)
    }

    private static func uint32(_ object: AudioObjectID, _ selector: AudioObjectPropertySelector,
                               scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeGlobal) -> UInt32? {
        var value: UInt32 = 0
        var size = UInt32(MemoryLayout<UInt32>.size)
        var property = address(selector, scope: scope)
        guard AudioObjectGetPropertyData(object, &property, 0, nil, &size, &value) == noErr else { return nil }
        return value
    }

    private static func string(_ object: AudioObjectID, _ selector: AudioObjectPropertySelector) -> String? {
        var value: Unmanaged<CFString>?
        var size = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
        var property = address(selector)
        guard AudioObjectGetPropertyData(object, &property, 0, nil, &size, &value) == noErr,
              let value else { return nil }
        return value.takeRetainedValue() as String
    }

    private static func channels(_ object: AudioObjectID, scope: AudioObjectPropertyScope) -> Bool {
        var property = address(kAudioDevicePropertyStreamConfiguration, scope: scope)
        var size: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(object, &property, 0, nil, &size) == noErr,
              size >= MemoryLayout<AudioBufferList>.size else { return false }
        let memory = UnsafeMutableRawPointer.allocate(byteCount: Int(size), alignment: MemoryLayout<AudioBufferList>.alignment)
        defer { memory.deallocate() }
        guard AudioObjectGetPropertyData(object, &property, 0, nil, &size, memory) == noErr else { return false }
        let list = memory.assumingMemoryBound(to: AudioBufferList.self)
        return UnsafeMutableAudioBufferListPointer(list).contains { $0.mNumberChannels > 0 }
    }

    // An output stream's physical terminal is more specific than a transport.
    // Bluetooth by itself could mean either headphones or a loudspeaker.
    private static func terminal(_ object: AudioObjectID) -> UInt32? {
        var property = address(kAudioDevicePropertyStreams, scope: kAudioDevicePropertyScopeOutput)
        var size: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(object, &property, 0, nil, &size) == noErr,
              size >= MemoryLayout<AudioStreamID>.size else { return nil }
        var streams = [AudioStreamID](repeating: 0, count: Int(size) / MemoryLayout<AudioStreamID>.size)
        guard AudioObjectGetPropertyData(object, &property, 0, nil, &size, &streams) == noErr else { return nil }
        return streams.lazy.compactMap { uint32($0, kAudioStreamPropertyTerminalType) }.first
    }

    static func list() -> [AudioDeviceInfo] {
        var property = address(kAudioHardwarePropertyDevices)
        var size: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(system, &property, 0, nil, &size) == noErr, size > 0 else { return [] }
        var ids = [AudioObjectID](repeating: 0, count: Int(size) / MemoryLayout<AudioObjectID>.size)
        guard AudioObjectGetPropertyData(system, &property, 0, nil, &size, &ids) == noErr else { return [] }
        let input = uint32(system, kAudioHardwarePropertyDefaultInputDevice)
        let output = uint32(system, kAudioHardwarePropertyDefaultOutputDevice)
        let systemOutput = uint32(system, kAudioHardwarePropertyDefaultSystemOutputDevice)
        return ids.compactMap { id in
            guard let uid = string(id, kAudioDevicePropertyDeviceUID), !uid.isEmpty,
                  let name = string(id, kAudioObjectPropertyName) else { return nil }
            return AudioDeviceInfo(uid: uid, name: name,
                                   input: channels(id, scope: kAudioDevicePropertyScopeInput),
                                   output: channels(id, scope: kAudioDevicePropertyScopeOutput),
                                   transport: uint32(id, kAudioDevicePropertyTransportType) ?? 0,
                                   isDefaultInput: id == input, isDefaultOutput: id == output,
                                   isDefaultSystemOutput: id == systemOutput, outputTerminal: terminal(id))
        }.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    static func select(uid: String, kind: String) -> Bool {
        let selector: AudioObjectPropertySelector
        switch kind {
        case "input": selector = kAudioHardwarePropertyDefaultInputDevice
        case "output": selector = kAudioHardwarePropertyDefaultOutputDevice
        case "systemOutput": selector = kAudioHardwarePropertyDefaultSystemOutputDevice
        default: return false
        }
        guard let info = list().first(where: { $0.uid == uid }),
              (kind == "input" ? info.input : info.output),
              let id = deviceID(uid: uid) else { return false }
        var property = address(selector)
        var target = id
        var settable = DarwinBoolean(false)
        guard AudioObjectIsPropertySettable(system, &property, &settable) == noErr, settable.boolValue,
              AudioObjectSetPropertyData(system, &property, 0, nil, UInt32(MemoryLayout<AudioObjectID>.size), &target) == noErr else { return false }
        // The HAL can update defaults asynchronously; callers should refresh the state.
        return true
    }

    static func outputVolume(uid: String) -> Int? {
        guard let id = deviceID(uid: uid) else { return nil }
        var property = address(kAudioDevicePropertyVolumeScalar, scope: kAudioDevicePropertyScopeOutput)
        guard AudioObjectHasProperty(id, &property) else { return nil }
        var scalar: Float32 = 0
        var size = UInt32(MemoryLayout<Float32>.size)
        guard AudioObjectGetPropertyData(id, &property, 0, nil, &size, &scalar) == noErr,
              scalar.isFinite else { return nil }
        return Int((max(0, min(1, scalar)) * 100).rounded())
    }

    static func setOutputVolume(uid: String, percent: Int) -> Bool {
        guard let id = deviceID(uid: uid) else { return false }
        var property = address(kAudioDevicePropertyVolumeScalar, scope: kAudioDevicePropertyScopeOutput)
        var settable = DarwinBoolean(false)
        guard AudioObjectIsPropertySettable(id, &property, &settable) == noErr,
              settable.boolValue else { return false }
        var scalar = Float32(max(0, min(100, percent))) / 100
        return AudioObjectSetPropertyData(id, &property, 0, nil,
            UInt32(MemoryLayout<Float32>.size), &scalar) == noErr
    }

    private static func deviceID(uid: String) -> AudioObjectID? {
        var property = address(kAudioHardwarePropertyDevices)
        var size: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(system, &property, 0, nil, &size) == noErr else { return nil }
        var ids = [AudioObjectID](repeating: 0, count: Int(size) / MemoryLayout<AudioObjectID>.size)
        guard AudioObjectGetPropertyData(system, &property, 0, nil, &size, &ids) == noErr else { return nil }
        return ids.first { string($0, kAudioDevicePropertyDeviceUID) == uid }
    }
}

final class AudioDeviceObserver {
    private let queue = DispatchQueue.main
    private var listeners: [(AudioObjectPropertyAddress, AudioObjectPropertyListenerBlock)] = []

    init(onChange: @escaping () -> Void) {
        for selector in [kAudioHardwarePropertyDevices,
                         kAudioHardwarePropertyDefaultInputDevice,
                         kAudioHardwarePropertyDefaultOutputDevice,
                         kAudioHardwarePropertyDefaultSystemOutputDevice] {
            var property = AudioObjectPropertyAddress(mSelector: selector,
                mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain)
            let block: AudioObjectPropertyListenerBlock = { _, _ in onChange() }
            if AudioObjectAddPropertyListenerBlock(AudioDevices.system, &property, queue, block) == noErr {
                listeners.append((property, block))
            }
        }
    }

    deinit {
        for (saved, block) in listeners {
            var property = saved
            _ = AudioObjectRemovePropertyListenerBlock(AudioDevices.system, &property, queue, block)
        }
    }
}
