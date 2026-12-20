import SwiftUI

/// O que a barra de CPU mostra e a lista não alcança: processos do sistema e de outros usuários.
struct SystemRow: View {
    let share: Double

    var body: some View {
        HStack(spacing: 8) {
            Color.clear.frame(width: 10, height: 1)
            Image(systemName: "gearshape").frame(width: 20, height: 20)
            Text("Sistema (sem detalhe)")
            Spacer(minLength: 4)
            Text(CPUShare.text(share)).monospacedDigit()
        }
        .foregroundStyle(.secondary)
        .padding(.vertical, 4)
        .padding(.leading, 6)
        .padding(.trailing, 30)
        .accessibilityElement(children: .combine)
    }
}
