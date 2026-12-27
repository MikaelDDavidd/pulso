import AppKit
import BarraKit
import Observation
import PulsoCore

struct KillRequest {
    let title: String
    let targets: [ProcessIdentity]
}

@Observable
final class PanelModel {
    enum State {
        case loading
        case failed
        case ready(Snapshot)
    }

    private(set) var state: State = .loading
    var order: GroupOrder = .memory { didSet { restart() } }
    var pendingForce: KillRequest?
    var message: String?
    var opensAtLogin = LoginItem.isEnabled { didSet { LoginItem.set(opensAtLogin) } }
    private var task: Task<Void, Never>?
    private let sampler = Sampler()
    @ObservationIgnored private var icons: [String: NSImage] = [:]

    func start() {
        task = Task { [weak self, sampler] in
            try? await Task.sleep(for: .milliseconds(400))
            while !Task.isCancelled {
                guard let order = self?.order else { return }
                let snapshot = await sampler.next(order: order)
                guard !Task.isCancelled else { return }
                self?.state = snapshot.map(State.ready) ?? .failed
                try? await Task.sleep(for: .seconds(2))
            }
        }
    }

    func stop() {
        task?.cancel()
        task = nil
    }

    func restart() {
        stop()
        start()
    }

    func icon(for group: AppGroup) -> NSImage {
        if let cached = icons[group.id] { return cached }
        if let tool = group.tool, let symbol = NSImage(systemSymbolName: tool.symbol, accessibilityDescription: nil) {
            icons[group.id] = symbol
            return symbol
        }
        let image = NSWorkspace.shared.icon(forFile: group.bundlePath ?? group.id)
        icons[group.id] = image
        return image
    }

    /// Encerrar educado: app com janela recebe o pedido de sair e pode salvar antes.
    func quit(_ group: AppGroup) {
        let pids = Set(group.processes.map(\.id))
        let main = NSWorkspace.shared.runningApplications.first {
            pids.contains($0.processIdentifier) && $0.bundleURL?.path == group.bundlePath
        }
        if let main {
            report(main.terminate() ? nil : "\(group.name) não aceitou encerrar.")
        } else {
            signal(group.processes.map(\.identity), force: false)
        }
    }

    func askForce(title: String, targets: [ProcessIdentity]) {
        message = nil
        pendingForce = KillRequest(title: title, targets: targets)
    }

    func confirmForce() {
        guard let request = pendingForce else { return }
        pendingForce = nil
        signal(request.targets, force: true)
    }

    func signal(_ targets: [ProcessIdentity], force: Bool) {
        var refused: KillRefusal?
        for target in targets {
            do throws(KillRefusal) {
                try KillGuard.signal(target, force: force)
            } catch {
                refused = error
            }
        }
        report(refused.map(Self.describe))
        restart()
    }

    private func report(_ text: String?) {
        message = text
    }

    private static func describe(_ refusal: KillRefusal) -> String {
        switch refusal {
        case .system: "Processo do sistema não pode ser encerrado."
        case .ownProcess: "O Pulso não encerra a si mesmo por aqui."
        case .otherUser: "Processo de outro usuário."
        case .gone: "Algum processo já tinha saído."
        }
    }
}
