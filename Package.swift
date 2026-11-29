// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CFSkinKit",
    defaultLocalization: "en",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "CFSkinKit", targets: ["CFSkinKit"])
    ],
    targets: [
        .target(
            name: "CFSkinKit",
            swiftSettings: [.enableExperimentalFeature("StrictConcurrency")]
        ),
        .testTarget(
            name: "CFSkinKitTests",
            dependencies: ["CFSkinKit"],
            resources: [.process("Resources")],
            swiftSettings: [.enableExperimentalFeature("StrictConcurrency")]
        )
    ]
)
