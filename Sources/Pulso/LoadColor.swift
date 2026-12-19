import AppKit
import PulsoCore
import SwiftUI

extension LoadLevel {
    var barColor: NSColor {
        switch self {
        case .normal: .systemGreen
        case .high: .systemYellow
        case .critical: .systemRed
        }
    }

    var color: Color { Color(nsColor: barColor) }
}
