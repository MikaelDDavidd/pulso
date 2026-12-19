import PulsoCore
import SwiftUI

struct MetricsView: View {
    let snapshot: Snapshot

    var body: some View {
        VStack(spacing: 10) {
            MetricRow(name: "CPU", value: percent(snapshot.cpu), fraction: snapshot.cpu, resource: .cpu)
            MetricRow(name: "Memória", value: memoryText, fraction: snapshot.memory.fraction, resource: .memory)
            if let gpu = snapshot.gpu {
                MetricRow(name: "GPU", value: percent(gpu), fraction: gpu, resource: .gpu)
            }
            if let disk = snapshot.disk {
                MetricRow(name: "Disco", value: "\(bytes(disk.free)) livres", fraction: disk.usedFraction, resource: .disk)
            }
            Grid(alignment: .leading, verticalSpacing: 3) {
                detail("Memória comprimida", bytes(Int64(snapshot.memory.compressed)))
                detail("Swap", bytes(Int64(snapshot.memory.swapUsed)))
                detail("Disco lendo", "\(bytes(Int64(snapshot.readPerSecond)))/s")
                detail("Disco gravando", "\(bytes(Int64(snapshot.writtenPerSecond)))/s")
            }
            .font(.callout)
        }
    }

    private func detail(_ name: String, _ value: String) -> some View {
        GridRow {
            Text(name).foregroundStyle(.secondary)
            Text(value).monospacedDigit().frame(maxWidth: .infinity, alignment: .trailing)
        }
        .accessibilityElement(children: .combine)
    }

    private var memoryText: String {
        "\(bytes(Int64(snapshot.memory.used))) de \(bytes(Int64(snapshot.memory.total)))"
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
    let resource: LoadLevel.Resource

    var body: some View {
        VStack(spacing: 3) {
            HStack {
                Text(name).fontWeight(.medium)
                Spacer()
                Text(value).monospacedDigit().foregroundStyle(.secondary)
            }
            ProgressView(value: min(max(fraction, 0), 1)).tint(LoadLevel(fraction, of: resource).color)
        }
        .accessibilityElement(children: .combine)
    }
}
