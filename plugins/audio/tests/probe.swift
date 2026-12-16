import Foundation

@main struct AudioProbe {
    static func main() throws {
        let devices = AudioDevices.list()
        let data = try JSONEncoder().encode(devices)
        print(String(decoding: data, as: UTF8.self))
    }
}
