import AppKit
import PulsoCore

/// Duas barras coloridas pela faixa de uso: CPU à esquerda, memória à direita.
struct BarIcon: Equatable {
    static let height = 14

    private struct Level: Equatable {
        let steps: Int
        let load: LoadLevel

        init(_ fraction: Double, of resource: LoadLevel.Resource) {
            steps = Int((min(max(fraction, 0), 1) * Double(BarIcon.height)).rounded())
            load = LoadLevel(fraction, of: resource)
        }
    }

    private let cpu, memory: Level

    init(cpu: Double, memory: Double) {
        self.cpu = Level(cpu, of: .cpu)
        self.memory = Level(memory, of: .memory)
    }

    func image() -> NSImage {
        let levels = [cpu, memory]
        // Sem modelo monocromático, para a cor aparecer. O trilho acompanha a barra clara ou escura.
        let image = NSImage(size: NSSize(width: 14, height: Self.height), flipped: false) { _ in
            for (index, level) in levels.enumerated() {
                let track = NSRect(x: index * 8, y: 0, width: 6, height: Self.height)
                NSColor.labelColor.withAlphaComponent(0.3).setFill()
                NSBezierPath(roundedRect: track, xRadius: 2, yRadius: 2).fill()
                level.load.barColor.setFill()
                let filled = NSRect(x: index * 8, y: 0, width: 6, height: max(level.steps, 1))
                NSBezierPath(roundedRect: filled, xRadius: 2, yRadius: 2).fill()
            }
            return true
        }
        image.isTemplate = false
        return image
    }
}
