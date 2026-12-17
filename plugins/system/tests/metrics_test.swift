import Foundation

@main struct MetricsTest {
    static func main() {
        let sensors = TemperatureValues.summarize([
            ("pACC MTR Temp Sensor0",75), ("eACC MTR Temp Sensor1",45),
            ("GPU MTR Temp Sensor3",52), ("GPU MTR Temp Sensor4",0),
            ("pACC MTR Temp Sensor2",Double.nan), ("Battery",32), ("SoC",101)
        ])
        precondition(sensors == ["cpuTemp":60,"cpuPeak":75,"gpuTemp":52,"gpuPeak":52])
        precondition(TemperatureValues.summarize([("Battery",36), ("GPU MTR Temp",300)]).isEmpty)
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
        precondition(values["cpuTemp"] == nil && values["gpuTemp"] == nil)
        precondition(abs(values["ramAvailable"]! + values["ramUsed"]! - values["ramTotal"]!) < 0.01)
        if let total = values["swapTotal"] {
            precondition(abs(total - values["swapFree"]! - values["swap"]!) < 0.01)
        }
        if let current = values["current"], let voltage = values["voltage"] {
            precondition(values["power"] == current * voltage)
        }
        print("System metric keys:", values.keys.filter { !$0.contains(".") }.sorted().joined(separator: ", "))
    }
}
