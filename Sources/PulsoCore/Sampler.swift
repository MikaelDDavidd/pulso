import Foundation

public struct Snapshot: Sendable {
    public let cpu: Double
    public let memory: MemoryUsage
    public let gpu: Double?
    public let disk: DiskSpace?
    public let readPerSecond, writtenPerSecond: Double
    public let apps: [AppGroup]
}

/// Guarda a leitura anterior para calcular taxas. Só existe enquanto o painel está aberto.
public actor Sampler {
    private var ticks = SystemProbe.cpuTicks()
    private var traffic = HardwareProbe.diskTraffic()
    private var cpuTimes: [ProcessIdentity: UInt64] = [:]
    private var instant = ContinuousClock.now

    public init() {
        cpuTimes = Self.times(ProcessProbe.sample())
    }

    public func next(order: GroupOrder) -> Snapshot? {
        guard let memory = SystemProbe.memory(), let now = SystemProbe.cpuTicks() else { return nil }
        let clock = ContinuousClock.now
        let elapsed = (clock - instant) / .seconds(1)
        let samples = ProcessProbe.sample()
        let disk = HardwareProbe.diskTraffic()
        let cores = Double(ProcessInfo.processInfo.activeProcessorCount)
        let shares = AppGrouper.cpu(of: samples, since: cpuTimes, elapsed: elapsed).mapValues { $0 / cores }
        let snapshot = Snapshot(
            cpu: ticks.map { now.usage(since: $0) } ?? 0,
            memory: memory,
            gpu: HardwareProbe.gpuUsage(),
            disk: HardwareProbe.diskSpace(),
            readPerSecond: rate(disk.read, since: traffic.read, over: elapsed),
            writtenPerSecond: rate(disk.written, since: traffic.written, over: elapsed),
            apps: AppGrouper.group(samples, cpu: shares, by: order)
        )
        (ticks, traffic, cpuTimes, instant) = (now, disk, Self.times(samples), clock)
        return snapshot
    }

    private func rate(_ value: UInt64, since before: UInt64, over elapsed: Double) -> Double {
        value >= before && elapsed > 0 ? Double(value - before) / elapsed : 0
    }

    private static func times(_ samples: [ProcessSample]) -> [ProcessIdentity: UInt64] {
        Dictionary(samples.map { ($0.identity, $0.cpuTime) }) { first, _ in first }
    }
}
