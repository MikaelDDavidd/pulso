import Foundation
import IOKit

public struct DiskSpace: Sendable, Equatable {
    public let free, total: Int64

    public var usedFraction: Double { total == 0 ? 0 : 1 - Double(free) / Double(total) }
}

/// Bytes lidos e gravados desde o boot.
public struct DiskTraffic: Sendable, Equatable {
    public var read: UInt64
    public var written: UInt64
}

public enum HardwareProbe {
    /// Uso da GPU de 0 a 1, ou `nil` se o driver não informar.
    public static func gpuUsage() -> Double? {
        var usage: Double?
        forEachService("IOAccelerator") { service in
            let stats = property("PerformanceStatistics", of: service)
            if let percent = stats?["Device Utilization %"] as? Int { usage = max(usage ?? 0, Double(percent) / 100) }
        }
        return usage
    }

    public static func diskTraffic() -> DiskTraffic {
        var traffic = DiskTraffic(read: 0, written: 0)
        forEachService("IOBlockStorageDriver") { service in
            guard let stats = property("Statistics", of: service) else { return }
            traffic.read += (stats["Bytes (Read)"] as? NSNumber)?.uint64Value ?? 0
            traffic.written += (stats["Bytes (Write)"] as? NSNumber)?.uint64Value ?? 0
        }
        return traffic
    }

    public static func diskSpace() -> DiskSpace? {
        let keys: Set<URLResourceKey> = [.volumeTotalCapacityKey, .volumeAvailableCapacityForImportantUsageKey]
        guard let values = try? URL(fileURLWithPath: "/").resourceValues(forKeys: keys),
              let total = values.volumeTotalCapacity,
              let free = values.volumeAvailableCapacityForImportantUsage
        else { return nil }
        return DiskSpace(free: free, total: Int64(total))
    }

    private static func forEachService(_ name: String, _ body: (io_service_t) -> Void) {
        var iterator: io_iterator_t = 0
        guard IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching(name), &iterator) == KERN_SUCCESS
        else { return }
        defer { IOObjectRelease(iterator) }
        var service = IOIteratorNext(iterator)
        while service != 0 {
            body(service)
            IOObjectRelease(service)
            service = IOIteratorNext(iterator)
        }
    }

    private static func property(_ key: String, of service: io_service_t) -> [String: Any]? {
        IORegistryEntryCreateCFProperty(service, key as CFString, kCFAllocatorDefault, 0)?
            .takeRetainedValue() as? [String: Any]
    }
}
