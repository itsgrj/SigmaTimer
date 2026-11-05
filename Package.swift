// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "SigmaTimer",
    platforms: [.macOS(.v26)],
    targets: [
        .executableTarget(
            name: "SigmaTimer",
            path: "Sources/SigmaTimer",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
