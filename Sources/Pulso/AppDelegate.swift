import AppKit
import BarraKit
import PulsoCore
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate, NSPopoverDelegate {
    private var statusItem: NSStatusItem?
    private var timer: Timer?
    private var ticks = SystemProbe.cpuTicks()
    private var icon: BarIcon?
    private let popover = NSPopover()
    private var model: PanelModel?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let item = BarPlacement.statusItem(length: NSStatusItem.variableLength, name: "Pulso", fromRight: 260)
        item.button?.target = self
        item.button?.action = #selector(togglePanel)
        statusItem = item
        popover.behavior = .transient
        popover.delegate = self
        refreshIcon()
        let timer = Timer(timeInterval: 2, target: self, selector: #selector(refreshIcon), userInfo: nil, repeats: true)
        timer.tolerance = 1
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
        // `open -a Pulso --args --abrir` mostra o painel sem clicar (usado para conferir a tela).
        if CommandLine.arguments.contains("--abrir") {
            perform(#selector(togglePanel), with: nil, afterDelay: 1)
        }
    }

    /// Só duas chamadas ao kernel: a lista de processos fica para o painel aberto.
    @objc private func refreshIcon() {
        guard let now = SystemProbe.cpuTicks(), let memory = SystemProbe.memory() else { return }
        let cpu = ticks.map { now.usage(since: $0) } ?? 0
        ticks = now
        let next = BarIcon(cpu: cpu, memory: memory.fraction)
        guard next != icon, let button = statusItem?.button else { return }
        icon = next
        button.image = next.image()
        let text = "CPU \(cpu.formatted(.percent.precision(.fractionLength(0)))), "
            + "memória \(memory.fraction.formatted(.percent.precision(.fractionLength(0))))"
        button.toolTip = text
        button.setAccessibilityLabel(text)
    }

    @objc private func togglePanel() {
        guard let button = statusItem?.button else { return }
        if popover.isShown {
            popover.performClose(nil)
            return
        }
        let model = PanelModel()
        self.model = model
        // Tamanho fixado antes de abrir: se o SwiftUI informa depois, o popover cresce para cima e sai da tela.
        let content = NSHostingController(rootView: PanelView(model: model))
        content.sizingOptions = []
        content.view.setFrameSize(PanelView.size)
        popover.contentViewController = content
        popover.contentSize = PanelView.size
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        popover.contentViewController?.view.window?.makeKey()
        model.start()
    }

    func popoverDidClose(_ notification: Notification) {
        model?.stop()
        model = nil
        popover.contentViewController = nil
    }
}
