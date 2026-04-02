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
            targets: ["ClipBoredApp"]
        )
    ],
    targets: [
        .executableTarget(
            name: "ClipBoredApp"
        ),
        .testTarget(
            name: "ClipBoredAppTests",
            dependencies: ["ClipBoredApp"]
        )
    ]
)
