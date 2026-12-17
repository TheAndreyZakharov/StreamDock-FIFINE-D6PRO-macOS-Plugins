import Foundation

@main struct MetricsTest {
    static func main() {
        let collector = MetricsCollector()
        collector.collect()
        Thread.sleep(forTimeInterval: 0.3)
        collector.collect()
        let values = collector.latest.values
        precondition(values.values.allSatisfy(\.isFinite))
        precondition(values["cores"]! >= 1 && values["ramTotal"]! > 0)
        for key in ["cpu", "ram", "gpu", "idleCPU", "kernelCPU", "userCPU", "charge"] {
            if let value = values[key] { precondition((0...100).contains(value)) }
        }
        if let current = values["current"], let voltage = values["voltage"] {
            precondition(values["power"] == current * voltage)
        }
        print("System metric keys:", values.keys.filter { !$0.contains(".") }.sorted().joined(separator: ", "))
    }
}
