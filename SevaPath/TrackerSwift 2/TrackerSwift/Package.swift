// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SevaPath",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .executable(
            name: "SevaPath",
            targets: ["SevaPath"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/weichsel/ZIPFoundation.git", .upToNextMajor(from: "0.9.0"))
    ],
    targets: [
        .executableTarget(
            name: "SevaPath",
            dependencies: [
                "ZIPFoundation"
            ],
            path: "SevaPath",
            resources: [
                .copy("../env")
            ]
        )
    ]
)
