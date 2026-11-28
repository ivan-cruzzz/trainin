// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "AtletCore",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "AtletCore", targets: ["AtletCore"]),
    ],
    targets: [
        .target(name: "AtletCore"),
        .testTarget(name: "AtletCoreTests", dependencies: ["AtletCore"]),
    ]
)
