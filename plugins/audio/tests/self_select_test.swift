import Foundation

@main struct SelfSelectTest {
    static func main() {
        let before = AudioDevices.list()
        guard let input = before.first(where: { $0.isDefaultInput }),
              let output = before.first(where: { $0.isDefaultOutput }) else {
            fatalError("Default audio devices unavailable")
        }
        precondition(AudioDevices.select(uid: input.uid, kind: "input"), "default input write")
        precondition(AudioDevices.select(uid: output.uid, kind: "output"), "default output write")
        let after = AudioDevices.list()
        precondition(after.first(where: { $0.isDefaultInput })?.uid == input.uid, "input changed")
        precondition(after.first(where: { $0.isDefaultOutput })?.uid == output.uid, "output changed")
        precondition(!AudioDevices.select(uid: "missing-device-uid", kind: "input"), "offline device accepted")
        print("CoreAudio selects current defaults and rejects offline UID: ok")
    }
}
