// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "NullMode",
    platforms: [
        .macOS(.v13)
    ],
    targets: [
        .target(
            name: "NullModeCore",
            path: "Sources/BlockSitesCore"
        ),
        .executableTarget(
            name: "NullMode",
            dependencies: [
                "NullModeCore"
            ],
            path: "Sources/BlockSitesApp"
        ),
        .executableTarget(
            name: "NullModeEnforcer",
            dependencies: [
                "NullModeCore"
            ],
            path: "Sources/BlockSitesEnforcer"
        ),
        .testTarget(
            name: "NullModeCoreTests",
            dependencies: ["NullModeCore"],
            path: "Tests/BlockSitesCoreTests"
        ),
        .testTarget(
            name: "NullModeE2ETests",
            dependencies: ["NullModeCore"],
            path: "Tests/BlockSitesE2ETests"
        )
    ]
)
