import Darwin
import Foundation

/// Identidade de um processo: o PID sozinho é reaproveitado pelo sistema.
public struct ProcessIdentity: Sendable, Hashable {
    public let pid: pid_t
    public let startTime: UInt64
    public let path: String
    public let uid: uid_t

    public init(pid: pid_t, startTime: UInt64, path: String, uid: uid_t) {
        (self.pid, self.startTime, self.path, self.uid) = (pid, startTime, path, uid)
    }
}

public struct ProcessSample: Sendable {
    public let identity: ProcessIdentity
    public let name: String
    public let parentPID: pid_t
    public let responsiblePID: pid_t
    /// RAM física que o processo ocupa agora, sem o que foi comprimido ou mandado para o swap.
    public let memory: UInt64
    /// Tempo de CPU acumulado, em nanossegundos.
    public let cpuTime: UInt64
    /// Tempo de CPU dos filhos que já saíram e foram recolhidos por este processo, em nanossegundos.
    public let childTime: UInt64

    public init(
        identity: ProcessIdentity, name: String,
        lineage: (parent: pid_t, responsible: pid_t), usage: (memory: UInt64, cpuTime: UInt64), childTime: UInt64 = 0
    ) {
        (self.identity, self.name) = (identity, name)
        (parentPID, responsiblePID) = (lineage.parent, lineage.responsible)
        (memory, cpuTime, self.childTime) = (usage.memory, usage.cpuTime, childTime)
    }
}

public enum ProcessProbe {
    private typealias ResponsibleFunction = @convention(c) @Sendable (pid_t) -> pid_t

    /// Função sem cabeçalho público: diz qual app é dono de um processo auxiliar.
    private static let responsibleFunction: ResponsibleFunction? = dlsym(
        UnsafeMutableRawPointer(bitPattern: -2), "responsibility_get_pid_responsible_for_pid"
    ).map { unsafeBitCast($0, to: ResponsibleFunction.self) }

    private static let timebase: mach_timebase_info_data_t = {
        var info = mach_timebase_info_data_t()
        mach_timebase_info(&info)
        return info
    }()

    /// Processos do usuário atual. Os de outros usuários não liberam a leitura e vêm de `OtherProcesses`.
    public static func sample() -> [ProcessSample] {
        let capacity = Int(proc_listallpids(nil, 0)) + 64
        var pids = [pid_t](repeating: 0, count: capacity)
        let count = Int(proc_listallpids(&pids, Int32(capacity * MemoryLayout<pid_t>.size)))
        return pids.prefix(max(0, count)).compactMap(sample(pid:))
    }

    public static func sample(pid: pid_t) -> ProcessSample? {
        var usage = rusage_info_v4()
        let result = withUnsafeMutablePointer(to: &usage) { pointer in
            pointer.withMemoryRebound(to: rusage_info_t?.self, capacity: 1) {
                proc_pid_rusage(pid, RUSAGE_INFO_V4, $0)
            }
        }
        guard result == 0, let (identity, parent) = identity(pid: pid, startTime: usage.ri_proc_start_abstime) else { return nil }
        let responsible = responsibleFunction?(pid) ?? pid
        let ticks = usage.ri_user_time + usage.ri_system_time
        let childTicks = usage.ri_child_user_time + usage.ri_child_system_time
        return ProcessSample(
            identity: identity,
            name: name(of: pid) ?? (identity.path as NSString).lastPathComponent,
            lineage: (parent, responsible > 0 ? responsible : pid),
            usage: (realMemory(usage), nanoseconds(ticks)),
            childTime: nanoseconds(childTicks)
        )
    }

    private static func nanoseconds(_ ticks: UInt64) -> UInt64 {
        ticks * UInt64(timebase.numer) / UInt64(timebase.denom)
    }

    /// O residente inclui páginas divididas com outros processos, e o total do processo inclui o que
    /// saiu da RAM. O menor dos dois não passa de nenhum.
    private static func realMemory(_ usage: rusage_info_v4) -> UInt64 {
        min(usage.ri_resident_size, usage.ri_phys_footprint)
    }

    private static func identity(pid: pid_t, startTime: UInt64) -> (ProcessIdentity, parent: pid_t)? {
        var info = proc_bsdinfo()
        let size = Int32(MemoryLayout<proc_bsdinfo>.size)
        guard proc_pidinfo(pid, PROC_PIDTBSDINFO, 0, &info, size) == size else { return nil }
        var buffer = [UInt8](repeating: 0, count: 4096)
        let length = Int(proc_pidpath(pid, &buffer, UInt32(buffer.count)))
        let path = String(bytes: buffer.prefix(max(0, length)), encoding: .utf8) ?? ""
        let identity = ProcessIdentity(pid: pid, startTime: startTime, path: path, uid: info.pbi_uid)
        return (identity, pid_t(info.pbi_ppid))
    }

    private static func name(of pid: pid_t) -> String? {
        var buffer = [UInt8](repeating: 0, count: 256)
        let length = Int(proc_name(pid, &buffer, UInt32(buffer.count)))
        return length > 0 ? String(bytes: buffer.prefix(length), encoding: .utf8) : nil
    }
}
