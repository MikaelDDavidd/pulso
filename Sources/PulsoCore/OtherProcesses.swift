import Foundation

public struct SystemProcess: Sendable, Identifiable {
    public let id: pid_t
    public let name: String
    public let path: String
    /// Fração do processador inteiro, a mesma escala da barra de CPU.
    public let cpu: Double

    public init(id: pid_t, path: String, cpu: Double) {
        (self.id, self.path, self.cpu) = (id, path, cpu)
        name = (path as NSString).lastPathComponent
    }
}

public struct OtherReading: Sendable, Equatable {
    public let pid: pid_t
    /// Tempo de CPU acumulado, em segundos.
    public let seconds: Double
    public let path: String
}

/// Processos do sistema e de outros usuários. A leitura direta é negada para eles; o `ps` é do root
/// e enxerga todos, então só roda com o painel aberto e a lista em ordem de CPU.
public enum OtherProcesses {
    public static func read() -> [OtherReading] {
        let process = Process()
        let output = Pipe()
        process.executableURL = URL(fileURLWithPath: "/bin/ps")
        process.arguments = ["-axo", "pid=,time=,comm="]
        process.environment = ["LC_ALL": "C"]
        process.standardOutput = output
        do {
            try process.run()
        } catch {
            return []
        }
        let data = output.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return parse(String(bytes: data, encoding: .utf8) ?? "").filter { $0.pid != process.processIdentifier }
    }

    /// Linhas "pid minutos:segundos.centésimos caminho"; o caminho pode ter espaço.
    static func parse(_ text: String) -> [OtherReading] {
        text.split(separator: "\n").compactMap { line in
            let fields = line.split(separator: " ", maxSplits: 2, omittingEmptySubsequences: true)
            guard fields.count == 3, let pid = pid_t(fields[0]) else { return nil }
            let parts = fields[1].split(separator: ":").map { Double($0) }
            guard !parts.contains(nil) else { return nil }
            let seconds = parts.compactMap { $0 }.reduce(0) { $0 * 60 + $1 }
            return OtherReading(pid: pid, seconds: seconds, path: fields[2].trimmingCharacters(in: .whitespaces))
        }
    }

    /// Uso de um núcleo por quem não está em `skipping`, do maior para o menor, dividido por `scale`.
    static func usage(
        of readings: [OtherReading], since before: [pid_t: Double], scale: (skipping: Set<pid_t>, seconds: Double)
    ) -> [SystemProcess] {
        guard scale.seconds > 0 else { return [] }
        return readings.compactMap { reading in
            guard !scale.skipping.contains(reading.pid) else { return nil }
            let spent = reading.seconds - (before[reading.pid] ?? 0)
            return spent > 0 ? SystemProcess(id: reading.pid, path: reading.path, cpu: spent / scale.seconds) : nil
        }
        .sorted { ($0.cpu, $1.id) > ($1.cpu, $0.id) }
    }
}
