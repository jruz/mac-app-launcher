// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "StarterKit",
    platforms: [.macOS(.v26)],
    products: [.library(name: "StarterKit", targets: ["StarterKit"])],
    targets: [
        .target(name: "StarterKit"),
        .testTarget(name: "StarterKitTests", dependencies: ["StarterKit"])
    ]
)
