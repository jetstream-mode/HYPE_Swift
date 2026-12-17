// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "HYPE_Swift",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "HYPE_Swift", targets: ["HYPE_Swift"])
    ],
    targets: [
        .target(name: "HYPE_Swift"),
        .testTarget(name: "HYPE_SwiftTests", dependencies: ["HYPE_Swift"])
    ]
)
