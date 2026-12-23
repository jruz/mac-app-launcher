// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "AppLauncherKit",
    platforms: [.macOS(.v26)],
    products: [.library(name: "AppLauncherKit", targets: ["AppLauncherKit", "AppLauncherUI"])],
    targets: [
        .target(name: "AppLauncherKit"),
        .target(name: "AppLauncherUI", dependencies: ["AppLauncherKit"]),
        .testTarget(name: "AppLauncherKitTests", dependencies: ["AppLauncherKit"]),
        .testTarget(name: "PanelTests", dependencies: ["AppLauncherKit", "AppLauncherUI"])
    ]
)
