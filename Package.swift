// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Toast",
    platforms: [.iOS(.v14)],
    products: [.library(name: "Toast", targets: ["Toast"])],
    dependencies: [
        .package(url: "https://github.com/efremidze/VisualEffectView", from: "6.0.0")
    ],
    targets: [
        .target(name: "Toast", dependencies: ["VisualEffectView"], path: "Toast"),
        .testTarget(name: "ToastTests", dependencies: ["Toast", "VisualEffectView"])
    ],
    swiftLanguageVersions: [.v5]
)
