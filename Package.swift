// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Enrow",
    platforms: [.macOS(.v12), .iOS(.v15)],
    products: [
        .library(name: "Enrow", targets: ["Enrow"]),
    ],
    targets: [
        .target(name: "Enrow", path: "Sources/Enrow"),
        .testTarget(name: "EnrowTests", dependencies: ["Enrow"], path: "Tests/EnrowTests"),
    ]
)
