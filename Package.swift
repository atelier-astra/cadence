// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Cadence",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(name: "CadenceCore", targets: ["CadenceCore"]),
        .executable(name: "Cadence", targets: ["Cadence"])
    ],
    targets: [
        .target(
            name: "CadenceCore",
            path: "Sources/CadenceCore",
            linkerSettings: [
                .linkedFramework("AVFoundation")
            ]
        ),
        .executableTarget(
            name: "Cadence",
            dependencies: ["CadenceCore"],
            path: "Sources/Cadence",
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("AVFoundation"),
                .linkedFramework("SwiftUI")
            ]
        ),
        .testTarget(
            name: "CadenceCoreTests",
            dependencies: ["CadenceCore"],
            path: "Tests/CadenceCoreTests"
        )
    ],
    swiftLanguageModes: [.v6]
)
