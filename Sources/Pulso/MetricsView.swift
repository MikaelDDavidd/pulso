import PulsoCore
import SwiftUI

struct MetricsView: View {
    let snapshot: Snapshot

    var body: some View {
        VStack(spacing: 10) {
            MetricRow(name: "CPU", value: percent(snapshot.cpu), fraction: snapshot.cpu)
            MetricRow(name: "Memória", value: memoryText, fraction: snapshot.memory.fraction, tint: pressureColor)
            if let gpu = snapshot.gpu {
                MetricRow(name: "GPU", value: percent(gpu), fraction: gpu)
            }
            if let disk = snapshot.disk {
                MetricRow(name: "Disco", value: "\(bytes(disk.free)) livres", fraction: disk.usedFraction)
            }
            HStack {
                Text("Lendo \(bytes(Int64(snapshot.readPerSecond)))/s")
                Text("Gravando \(bytes(Int64(snapshot.writtenPerSecond)))/s")
                Spacer()
                Text("Swap \(bytes(Int64(snapshot.memory.swapUsed)))")
            }
            .font(.caption.monospacedDigit())
            .foregroundStyle(.secondary)
        }
    }

    private var memoryText: String {
        "\(bytes(Int64(snapshot.memory.used))) de \(bytes(Int64(snapshot.memory.total)))"
    }

    private var pressureColor: Color? {
        switch snapshot.memory.pressure {
        case .normal: nil
        case .warning: .yellow
        case .critical: .red
        }
    }

    private func percent(_ value: Double) -> String {
        value.formatted(.percent.precision(.fractionLength(0)))
    }

    private func bytes(_ value: Int64) -> String {
        value.formatted(.byteCount(style: .memory))
    }
}

struct MetricRow: View {
    let name: String
    let value: String
    let fraction: Double
    var tint: Color?

    var body: some View {
        VStack(spacing: 3) {
            HStack {
                Text(name).fontWeight(.medium)
                Spacer()
                Text(value).monospacedDigit().foregroundStyle(.secondary)
            }
            ProgressView(value: min(max(fraction, 0), 1)).tint(tint)
        }
        .accessibilityElement(children: .combine)
    }
}
