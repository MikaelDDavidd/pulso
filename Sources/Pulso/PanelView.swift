import PulsoCore
import SwiftUI

struct PanelView: View {
    static let size = NSSize(width: 340, height: 580)

    @Bindable var model: PanelModel

    var body: some View {
        VStack(spacing: 0) {
            switch model.state {
            case .loading:
                ProgressView("Lendo o sistema").frame(maxHeight: .infinity)
            case .failed:
                ContentUnavailableView {
                    Label("Sem leitura do sistema", systemImage: "exclamationmark.triangle")
                } actions: {
                    Button("Tentar de novo") { model.restart() }
                }
            case .ready(let snapshot):
                MetricsView(snapshot: snapshot).padding(14)
                Divider()
                AppListView(model: model, apps: snapshot.apps, totalCPU: snapshot.cpu, system: snapshot.system)
            }
            Divider()
            FooterView(model: model).padding(10)
        }
        .frame(width: Self.size.width, height: Self.size.height)
    }
}

struct FooterView: View {
    @Bindable var model: PanelModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let request = model.pendingForce {
                Text("Forçar encerrar \(request.title) (\(request.targets.count) processos)? O que não foi salvo se perde.")
                    .font(.callout)
                HStack {
                    Spacer()
                    Button("Cancelar") { model.pendingForce = nil }.buttonStyle(.glass)
                    Button("Forçar encerrar", role: .destructive) { model.confirmForce() }.buttonStyle(.glassProminent)
                }
            } else {
                if let message = model.message {
                    Text(message).font(.callout).foregroundStyle(.secondary)
                }
                HStack {
                    Toggle("Abrir no login", isOn: $model.opensAtLogin).toggleStyle(.checkbox)
                    Spacer()
                    Button("Sair") { NSApplication.shared.terminate(nil) }.buttonStyle(.glass)
                }
            }
        }
    }
}
