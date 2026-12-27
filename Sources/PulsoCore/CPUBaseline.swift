import Darwin

/// O que cada processo já tinha gasto numa leitura, para medir só o que veio depois.
/// O processo que nasce e morre entre duas leituras nunca é visto: o tempo dele aparece no pai,
/// quando o pai o recolhe, e é contado na linha do pai.
public struct CPUBaseline: Sendable {
    private struct Entry: Sendable {
        let startTime, cpuTime, childTime: UInt64
        let parent: pid_t
    }

    private let entries: [pid_t: Entry]

    public init(_ samples: [ProcessSample]) {
        entries = Dictionary(samples.map {
            ($0.identity.pid, Entry(startTime: $0.identity.startTime, cpuTime: $0.cpuTime, childTime: $0.childTime, parent: $0.parentPID))
        }) { first, _ in first }
    }

    /// Fração de um núcleo usada por cada PID desde esta leitura; quem chama divide pelos núcleos.
    public func cpu(of samples: [ProcessSample], elapsed: Double) -> [pid_t: Double] {
        guard elapsed > 0 else { return [:] }
        let counted = alreadyCounted(alive: Dictionary(samples.map { ($0.identity.pid, $0) }) { first, _ in first })
        var result: [pid_t: Double] = [:]
        for sample in samples {
            let before = entries[sample.identity.pid].flatMap { $0.startTime == sample.identity.startTime ? $0 : nil }
            let own = rest(sample.cpuTime, minus: before?.cpuTime ?? 0)
            let children = rest(sample.childTime, minus: (before?.childTime ?? 0) + (counted[sample.identity.pid] ?? 0))
            result[sample.identity.pid] = Double(own + children) / (elapsed * 1_000_000_000)
        }
        return result
    }

    /// Quem já tinha sido visto e saiu: o pai recolhe o tempo inteiro, mas parte já foi mostrada.
    private func alreadyCounted(alive: [pid_t: ProcessSample]) -> [pid_t: UInt64] {
        var counted: [pid_t: UInt64] = [:]
        for (pid, entry) in entries where alive[pid]?.identity.startTime != entry.startTime {
            var heir = entry.parent
            for _ in 0..<16 where alive[heir] == nil {
                guard let gone = entries[heir] else { break }
                heir = gone.parent
            }
            counted[heir, default: 0] += entry.cpuTime + entry.childTime
        }
        return counted
    }

    private func rest(_ value: UInt64, minus other: UInt64) -> UInt64 {
        value > other ? value - other : 0
    }
}
