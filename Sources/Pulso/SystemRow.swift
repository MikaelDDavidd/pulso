import PulsoCore
import SwiftUI

/// O que a barra de CPU mostra e os apps não explicam: processos do sistema, de outros usuários e o kernel.
struct SystemRow: View {
    static let visible = 8

    let share: Double
    let processes: [SystemProcess]
    let isExpanded: Bool
    let toggle: () -> Void

    var body: some View {
        Button(action: toggle) {
            HStack(spacing: 8) {
                Image(systemName: isExpanded ? "chevron.down" : "chevron.right").font(.caption2).frame(width: 10)
                Image(systemName: "gearshape").frame(width: 20, height: 20)
                Text("Sistema")
                Spacer(minLength: 4)
                Text(CPUShare.text(share)).monospacedDigit()
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .foregroundStyle(.secondary)
        .padding(.vertical, 4)
        .padding(.leading, 6)
        .padding(.trailing, 30)
        if isExpanded {
            ForEach(processes.prefix(Self.visible)) { process in
                SystemLine(name: process.name, share: process.cpu).help("\(process.path) (\(process.id))")
            }
            if processes.count > Self.visible {
                SystemLine(name: "Outros processos do sistema", share: total(processes.dropFirst(Self.visible)))
            }
            SystemLine(name: "Kernel e o que não dá para medir", share: max(0, share - total(processes[...])))
        }
    }

    private func total(_ slice: ArraySlice<SystemProcess>) -> Double {
        slice.reduce(0) { $0 + $1.cpu }
    }
}

struct SystemLine: View {
    let name: String
    let share: Double

    var body: some View {
        HStack {
            Text(name).lineLimit(1).truncationMode(.middle)
            Spacer(minLength: 4)
            Text(CPUShare.text(share))
        }
        .font(.caption.monospacedDigit())
        .foregroundStyle(.secondary)
        .padding(.leading, 44)
        .padding(.trailing, 30)
        .padding(.vertical, 2)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}
