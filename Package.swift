// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MacAmp",
    platforms: [
        .macOS(.v15)
    ],
    targets: [
        .executableTarget(
            name: "MacAmp",
            path: "Sources/MacAmp",
            resources: [
                .process("Resources")
            ]
        )
    ]
)
