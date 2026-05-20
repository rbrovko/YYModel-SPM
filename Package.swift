// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "YYModel",
    platforms: [
        .iOS(.v12),
        .macOS(.v10_13),
        .watchOS(.v4),
        .tvOS(.v12)
    ],
    products: [
        .library(
            name: "YYModel",
            targets: ["YYModel"]
        )
    ],
    targets: [
        .target(
            name: "YYModel",
            path: "Sources/YYModel",
            publicHeadersPath: ".",
            cSettings: [
                .headerSearchPath("."),
            ],
            linkerSettings: [
                .linkedFramework("Foundation"),
                .linkedFramework("CoreFoundation")
            ]
        )
    ]
)
