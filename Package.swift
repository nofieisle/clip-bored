// swift-tools-version: 6.1
import PackageDescription

let package = Package(
    name: "ClipBored",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(
            name: "ClipBored",
            targets: ["ClipBored"]
        )
    ],
    targets: [
        .executableTarget(
            name: "ClipBored",
            path: "ClipBored",
            exclude: ["Resources"]
        ),
        .testTarget(
            name: "ClipBoredTests",
            dependencies: ["ClipBored"],
            path: "ClipBoredTests"
        )
    ]
)
