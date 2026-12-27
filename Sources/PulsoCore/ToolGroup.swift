/// Ferramentas que viram linha própria, mesmo quando outro app as abriu (um teste rodado pelo Claude
/// aparece como Flutter, não como Claude).
public enum ToolGroup: String, CaseIterable, Sendable {
    case simulator = "simulador-ios"
    case docker
    case flutter
    case android

    public var name: String {
        switch self {
        case .simulator: "Simulador de iOS"
        case .docker: "Docker (OrbStack)"
        case .flutter: "Flutter e Dart"
        case .android: "Android (emulador e Gradle)"
        }
    }

    /// Ícone do sistema da linha.
    public var symbol: String {
        switch self {
        case .simulator: "iphone"
        case .docker: "shippingbox"
        case .flutter: "hammer"
        case .android: "candybarphone"
        }
    }

    private var fragments: [String] {
        switch self {
        case .simulator: ["/CoreSimulator/", "/CoreSimulator.framework/", ".simruntime/"]
        case .docker: ["/OrbStack.app/", "/.orbstack/", "/Docker.app/"]
        case .flutter: ["/fvm/versions/", "/flutter/bin/cache/"]
        case .android: ["/Android/sdk/emulator/", "/Android/sdk/platform-tools/", "/.gradle/"]
        }
    }

    /// Olha o caminho do processo e o do app dono; a ordem dos casos decide (o simulador vem primeiro).
    static func matching(_ paths: [String]) -> ToolGroup? {
        allCases.first { tool in paths.contains { path in tool.fragments.contains { path.contains($0) } } }
    }
}
