// swift-tools-version:5.5
import PackageDescription

let package = Package(
    name: "WhatsApp5s",
    platforms: [
        .iOS(.v12)
    ],
    products: [
        .library(
            name: "WhatsApp5s",
            targets: ["WhatsApp5s"]
        )
    ],
    targets: [
        .target(
            name: "WhatsApp5s",
            dependencies: []
        )
    ]
)