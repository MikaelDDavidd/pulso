import AppKit

/// Item novo nasce à esquerda de todos, que no notch significa fora de vista.
/// Na primeira vez, pede um lugar perto do relógio; depois vale onde a pessoa arrastar.
public enum BarPlacement {
    public static func statusItem(length: CGFloat, name: String, fromRight: Double) -> NSStatusItem {
        let key = "NSStatusItem Preferred Position \(name)"
        if UserDefaults.standard.object(forKey: key) == nil {
            UserDefaults.standard.set(fromRight, forKey: key)
        }
        let item = NSStatusBar.system.statusItem(withLength: length)
        item.autosaveName = name
        return item
    }
}
