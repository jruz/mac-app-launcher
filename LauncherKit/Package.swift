// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "LauncherKit",
    platforms: [.macOS(.v26)],
    products: [.library(name: "LauncherKit", targets: ["LauncherKit", "LauncherUI"])],
    targets: [
        .target(name: "LauncherKit"),
        .target(name: "LauncherUI", dependencies: ["LauncherKit"]),
        .testTarget(name: "LauncherKitTests", dependencies: ["LauncherKit"]),
        .testTarget(name: "PanelTests", dependencies: ["LauncherKit", "LauncherUI"])
    ]
)
