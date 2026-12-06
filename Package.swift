// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "itu-r-bt-709",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "ITU-R BT 709", targets: ["ITU-R BT 709"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/itu-r-bt", branch: "main")
    ],
    targets: [
        .target(
            name: "ITU-R BT 709",
            dependencies: [.product(name: "ITU-R BT", package: "itu-r-bt")]
        ),
        .testTarget(
            name: "ITU-R BT 709 Tests",
            dependencies: [
                .target(name: "ITU-R BT 709")
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
