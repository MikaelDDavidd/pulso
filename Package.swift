// swift-tools-version: 6.2
import PackageDescription

let core: [SwiftSetting] = [.treatAllWarnings(as: .error)]
let app: [SwiftSetting] = [.treatAllWarnings(as: .error), .defaultIsolation(MainActor.self)]

let package = Package(
    name: "BarraMac",
    platforms: [.macOS(.v26)],
    targets: [
        .target(name: "BarraKit", swiftSettings: app),
        .target(name: "PulsoCore", swiftSettings: core),
        .executableTarget(name: "Pulso", dependencies: ["PulsoCore", "BarraKit"], swiftSettings: app),
        .target(name: "MenuBarBridge"),
        .target(name: "GavetaCore", swiftSettings: core),
        .executableTarget(name: "Gaveta", dependencies: ["GavetaCore", "MenuBarBridge", "BarraKit"], swiftSettings: app),
        .target(name: "BauCore", swiftSettings: core),
        .executableTarget(name: "Bau", dependencies: ["BauCore", "BarraKit"], swiftSettings: app),
        .testTarget(name: "PulsoCoreTests", dependencies: ["PulsoCore"], swiftSettings: core),
        .testTarget(name: "GavetaCoreTests", dependencies: ["GavetaCore"], swiftSettings: core),
        .testTarget(name: "BauCoreTests", dependencies: ["BauCore"], swiftSettings: core),
    ]
)
