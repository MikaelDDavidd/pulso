import Darwin
import Foundation

/// Contadores de CPU desde o boot. A conta usa a diferença entre duas leituras.
public struct CPUTicks: Sendable, Equatable {
    public let user, system, idle, nice: UInt32

    public init(user: UInt32, system: UInt32, idle: UInt32, nice: UInt32) {
        (self.user, self.system, self.idle, self.nice) = (user, system, idle, nice)
    }

    /// Fração ocupada entre `previous` e esta leitura, de 0 a 1.
    public func usage(since previous: CPUTicks) -> Double {
        let busy = UInt64(user &- previous.user) + UInt64(system &- previous.system) + UInt64(nice &- previous.nice)
        let total = busy + UInt64(idle &- previous.idle)
        return total == 0 ? 0 : Double(busy) / Double(total)
    }
}

public enum MemoryPressure: Int32, Sendable {
    case normal = 1
    case warning = 2
    case critical = 4
}

public struct MemoryUsage: Sendable, Equatable {
    public let used, total, compressed, swapUsed: UInt64
    public let pressure: MemoryPressure

    public var fraction: Double { total == 0 ? 0 : Double(used) / Double(total) }
}

public enum SystemProbe {
    private static let host = mach_host_self()

    public static func cpuTicks() -> CPUTicks? {
        var info = host_cpu_load_info()
        var count = mach_msg_type_number_t(MemoryLayout<host_cpu_load_info>.size / MemoryLayout<integer_t>.size)
        let result = withUnsafeMutablePointer(to: &info) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics(host, HOST_CPU_LOAD_INFO, $0, &count)
            }
        }
        guard result == KERN_SUCCESS else { return nil }
        let ticks = info.cpu_ticks
        return CPUTicks(user: ticks.0, system: ticks.1, idle: ticks.2, nice: ticks.3)
    }

    /// Mesma conta do Monitor de Atividade: apps + fixada + comprimida.
    public static func memory() -> MemoryUsage? {
        var stats = vm_statistics64()
        var count = mach_msg_type_number_t(MemoryLayout<vm_statistics64>.size / MemoryLayout<integer_t>.size)
        let result = withUnsafeMutablePointer(to: &stats) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics64(host, HOST_VM_INFO64, $0, &count)
            }
        }
        guard result == KERN_SUCCESS else { return nil }
        let page = UInt64(getpagesize())
        let internalPages = UInt64(stats.internal_page_count)
        let purgeable = UInt64(stats.purgeable_count)
        let appPages = internalPages > purgeable ? internalPages - purgeable : 0
        let compressed = UInt64(stats.compressor_page_count) * page
        return MemoryUsage(
            used: (appPages + UInt64(stats.wire_count)) * page + compressed,
            total: ProcessInfo.processInfo.physicalMemory,
            compressed: compressed,
            swapUsed: swapUsed(),
            pressure: pressure()
        )
    }

    private static func swapUsed() -> UInt64 {
        var usage = xsw_usage()
        var size = MemoryLayout<xsw_usage>.size
        return sysctlbyname("vm.swapusage", &usage, &size, nil, 0) == 0 ? usage.xsu_used : 0
    }

    private static func pressure() -> MemoryPressure {
        var level: Int32 = 1
        var size = MemoryLayout<Int32>.size
        guard sysctlbyname("kern.memorystatus_vm_pressure_level", &level, &size, nil, 0) == 0 else { return .normal }
        return MemoryPressure(rawValue: level) ?? .normal
    }
}
