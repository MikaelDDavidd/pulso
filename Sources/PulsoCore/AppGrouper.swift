import Foundation

public struct ProcessRow: Sendable, Identifiable {
    public let identity: ProcessIdentity
    public let name: String
    public let memory: UInt64
    /// Fração do processador inteiro: 1 = todos os núcleos, a mesma escala da barra de CPU.
    public let cpu: Double

    public var id: pid_t { identity.pid }
}

public struct AppGroup: Sendable, Identifiable {
    public let id: String
    public let name: String
    public let bundlePath: String?
    public let processes: [ProcessRow]

    /// O simulador são centenas de processos de um iOS inteiro: não se encerra em bloco.
    public var isSimulator: Bool { id == AppGrouper.simulatorID }

    public var memory: UInt64 { processes.reduce(0) { $0 + $1.memory } }
    public var cpu: Double { processes.reduce(0) { $0 + $1.cpu } }
}

public enum GroupOrder: Sendable {
    case memory
    case cpu
}

public enum AppGrouper {
    static let simulatorID = "simulador-ios"

    static func isSimulator(_ path: String) -> Bool {
        ["/CoreSimulator/", "/CoreSimulator.framework/", ".simruntime/"].contains { path.contains($0) }
    }

    /// O `.app` mais externo do caminho: os auxiliares entram no app que os contém.
    public static func bundlePath(of path: String) -> String? {
        guard let range = path.range(of: ".app/") else { return nil }
        return String(path[..<range.lowerBound]) + ".app"
    }

    /// O app dono de um processo. Ferramenta que um app instalado baixa para outra pasta
    /// (como o Claude Code) se declara dona de si mesma: aí vale o ancestral instalado.
    static func owner(of sample: ProcessSample, in byPID: [pid_t: ProcessSample]) -> ProcessSample {
        let responsible = byPID[sample.responsiblePID] ?? sample
        var current = responsible
        for _ in 0..<16 {
            if isInstalled(current) { return current }
            guard let parent = byPID[current.parentPID] else { break }
            current = parent
        }
        return responsible
    }

    private static func isInstalled(_ sample: ProcessSample) -> Bool {
        let path = sample.identity.path
        return path.hasPrefix("/Applications/") || path.hasPrefix("/System/Applications/")
    }

    /// Fração de um núcleo usada por cada PID entre duas amostras; quem chama divide pelos núcleos.
    public static func cpu(
        of samples: [ProcessSample], since previous: [ProcessIdentity: UInt64], elapsed: Double
    ) -> [pid_t: Double] {
        guard elapsed > 0 else { return [:] }
        var result: [pid_t: Double] = [:]
        for sample in samples {
            guard let before = previous[sample.identity], sample.cpuTime >= before else { continue }
            result[sample.identity.pid] = Double(sample.cpuTime - before) / (elapsed * 1_000_000_000)
        }
        return result
    }

    public static func group(_ samples: [ProcessSample], cpu: [pid_t: Double], by order: GroupOrder) -> [AppGroup] {
        let byPID = Dictionary(samples.map { ($0.identity.pid, $0) }) { first, _ in first }
        var members: [String: [ProcessRow]] = [:]
        for sample in samples {
            let owner = owner(of: sample, in: byPID)
            let path = owner.identity.path
            let simulated = isSimulator(path) || isSimulator(sample.identity.path)
            let key = simulated ? simulatorID : bundlePath(of: path) ?? (path.isEmpty ? owner.name : path)
            members[key, default: []].append(ProcessRow(
                identity: sample.identity, name: sample.name,
                memory: sample.memory, cpu: cpu[sample.identity.pid] ?? 0
            ))
        }
        let groups = members.map { key, rows in makeGroup(key: key, rows: rows) }
        return groups.sorted {
            switch order {
            case .memory: ($0.memory, $1.id) > ($1.memory, $0.id)
            case .cpu: ($0.cpu, $0.memory) > ($1.cpu, $1.memory)
            }
        }
    }

    private static func makeGroup(key: String, rows: [ProcessRow]) -> AppGroup {
        let isBundle = key.hasSuffix(".app")
        let file = (key as NSString).lastPathComponent
        return AppGroup(
            id: key,
            name: key == simulatorID ? "Simulador de iOS" : isBundle ? (file as NSString).deletingPathExtension : file,
            bundlePath: isBundle ? key : nil,
            processes: rows.sorted { $0.memory > $1.memory }
        )
    }
}
