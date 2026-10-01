// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "WristKit",
    platforms: [
        .watchOS(.v11),
        .iOS(.v18),
        .macOS(.v15),
    ],
    products: [
        .library(name: "WristKit", targets: ["WristKit"]),
    ],
    targets: [
        .target(name: "WristKit"),
        .testTarget(name: "WristKitTests", dependencies: ["WristKit"]),
    ]
)
