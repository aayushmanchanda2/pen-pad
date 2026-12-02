// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "PenKit",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [.library(name: "PenKit", targets: ["PenKit"])],
    targets: [
        .target(name: "PenKit", resources: [.copy("Resources/hand.pen")]),
        .testTarget(name: "PenKitTests", dependencies: ["PenKit"], resources: [.copy("Fixtures")]),
    ]
)
