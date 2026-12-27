// swift-tools-version: 6.2
import PackageDescription

let core: [SwiftSetting] = [.treatAllWarnings(as: .error)]
let app: [SwiftSetting] = [.treatAllWarnings(as: .error), .defaultIsolation(MainActor.self)]

let package = Package(
    name: "Pulso",
    platforms: [.macOS(.v26)],
    targets: [
        .target(name: "PulsoCore", swiftSettings: core),
        .executableTarget(name: "Pulso", dependencies: ["PulsoCore"], swiftSettings: app),
        .testTarget(name: "PulsoCoreTests", dependencies: ["PulsoCore"], swiftSettings: core),
    ]
)
