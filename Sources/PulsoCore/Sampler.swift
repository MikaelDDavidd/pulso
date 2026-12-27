import Foundation

public struct Snapshot: Sendable {
    public let cpu: Double
    public let memory: MemoryUsage
    public let gpu: Double?
    public let disk: DiskSpace?
    public let readPerSecond, writtenPerSecond: Double
    public let apps: [AppGroup]
    /// Só em ordem de CPU; vazio na primeira leitura.
    public let system: [SystemProcess]
}

/// Guarda a leitura anterior para calcular taxas. Só existe enquanto o painel está aberto.
public actor Sampler {
    private var ticks = SystemProbe.cpuTicks()
    private var traffic = HardwareProbe.diskTraffic()
    private var baseline: CPUBaseline
    private var others: [pid_t: Double]?
    private var instant = ContinuousClock.now

    public init() {
        baseline = CPUBaseline(ProcessProbe.sample())
    }

    public func next(order: GroupOrder) -> Snapshot? {
        guard let memory = SystemProbe.memory(), let now = SystemProbe.cpuTicks() else { return nil }
        let clock = ContinuousClock.now
        let elapsed = (clock - instant) / .seconds(1)
        let samples = ProcessProbe.sample()
        let disk = HardwareProbe.diskTraffic()
        let cores = Double(ProcessInfo.processInfo.activeProcessorCount)
        let shares = baseline.cpu(of: samples, elapsed: elapsed).mapValues { $0 / cores }
        let snapshot = Snapshot(
            cpu: ticks.map { now.usage(since: $0) } ?? 0,
            memory: memory,
            gpu: HardwareProbe.gpuUsage(),
            disk: HardwareProbe.diskSpace(),
            readPerSecond: rate(disk.read, since: traffic.read, over: elapsed),
            writtenPerSecond: rate(disk.written, since: traffic.written, over: elapsed),
            apps: AppGrouper.group(samples, cpu: shares, by: order),
            system: system(order == .cpu ? samples : nil, seconds: elapsed * cores)
        )
        (ticks, traffic, baseline, instant) = (now, disk, CPUBaseline(samples), clock)
        return snapshot
    }

    private func rate(_ value: UInt64, since before: UInt64, over elapsed: Double) -> Double {
        value >= before && elapsed > 0 ? Double(value - before) / elapsed : 0
    }

    /// `mine` são os processos já contados nos apps; sem eles (ordem de memória) o `ps` nem roda.
    private func system(_ mine: [ProcessSample]?, seconds: Double) -> [SystemProcess] {
        guard let mine else {
            others = nil
            return []
        }
        let readings = OtherProcesses.read()
        let before = others
        others = Dictionary(readings.map { ($0.pid, $0.seconds) }) { first, _ in first }
        guard let before else { return [] }
        return OtherProcesses.usage(of: readings, since: before, scale: (Set(mine.map(\.identity.pid)), seconds))
    }
}
