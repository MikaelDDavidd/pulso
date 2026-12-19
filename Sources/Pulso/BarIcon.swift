import AppKit

/// Duas barras: CPU à esquerda, memória à direita.
struct BarIcon: Equatable {
    static let height = 14
    let cpu, memory: Int

    init(cpu: Double, memory: Double) {
        self.cpu = Self.steps(cpu)
        self.memory = Self.steps(memory)
    }

    private static func steps(_ fraction: Double) -> Int {
        Int((min(max(fraction, 0), 1) * Double(height)).rounded())
    }

    func image() -> NSImage {
        let filled = [cpu, memory]
        let image = NSImage(size: NSSize(width: 14, height: Self.height), flipped: false) { _ in
            for (index, value) in filled.enumerated() {
                let track = NSRect(x: index * 8, y: 0, width: 6, height: Self.height)
                NSColor.black.withAlphaComponent(0.3).setFill()
                NSBezierPath(roundedRect: track, xRadius: 2, yRadius: 2).fill()
                NSColor.black.setFill()
                let level = NSRect(x: index * 8, y: 0, width: 6, height: max(value, 1))
                NSBezierPath(roundedRect: level, xRadius: 2, yRadius: 2).fill()
            }
            return true
        }
        image.isTemplate = true
        return image
    }
}
