// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "TezgahScriptToolkit",
    products: [.executable(name: "tezgah-script", targets: ["TezgahScript"])],
    targets: [
        .executableTarget(name: "TezgahScript"),
        .testTarget(name: "TezgahScriptTests", dependencies: ["TezgahScript"])
    ]
)
