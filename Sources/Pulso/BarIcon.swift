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

    /// Nomes por fora, barras juntas no meio: `CPU ▮▮ RAM`.
    func image() -> NSImage {
        let levels = [cpu, memory]
        let left = Self.label("CPU")
        let right = Self.label("RAM")
        let barsStart = left.size().width.rounded(.up) + 3
        let rightStart = barsStart + 14 + 3
        let size = NSSize(width: rightStart + right.size().width.rounded(.up), height: CGFloat(Self.height))
        // Sem modelo monocromático, para a cor aparecer. Texto e trilho acompanham a barra clara ou escura.
        let image = NSImage(size: size, flipped: false) { _ in
            left.draw(at: NSPoint(x: 0, y: (size.height - left.size().height) / 2))
            right.draw(at: NSPoint(x: rightStart, y: (size.height - right.size().height) / 2))
            for (index, level) in levels.enumerated() {
                Self.draw(level, at: barsStart + CGFloat(index * 8))
            }
            return true
        }
        image.isTemplate = false
        return image
    }

    private static func label(_ text: String) -> NSAttributedString {
        NSAttributedString(string: text, attributes: [
            .font: NSFont.systemFont(ofSize: 9, weight: .semibold),
            .foregroundColor: NSColor.labelColor
        ])
    }

    private static func draw(_ level: Level, at offset: CGFloat) {
        let track = NSRect(x: offset, y: 0, width: 6, height: CGFloat(height))
        NSColor.labelColor.withAlphaComponent(0.3).setFill()
        NSBezierPath(roundedRect: track, xRadius: 2, yRadius: 2).fill()
        level.load.barColor.setFill()
        let filled = NSRect(x: offset, y: 0, width: 6, height: CGFloat(max(level.steps, 1)))
        NSBezierPath(roundedRect: filled, xRadius: 2, yRadius: 2).fill()
    }
}
