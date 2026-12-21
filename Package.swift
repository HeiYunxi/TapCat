// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TapCat",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "TapCat", targets: ["TapCat"])
    ],
    targets: [
        .executableTarget(
            name: "TapCat",
            path: "Sources/TapCat",
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("ApplicationServices"),
                .linkedFramework("SwiftUI")
            ]
        )
    ]
)
