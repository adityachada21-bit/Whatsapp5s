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
            dependencies: [],
            path: "WhatsApp5s",
            sources: [
                "App/AppDelegate.swift",
                "Models/Chat.swift",
                "Models/APIResponse.swift",
                "Services/KeychainService.swift",
                "Services/WhatsAppService.swift",
                "Services/AuthenticationService.swift",
                "ViewControllers/ChatListViewController.swift",
                "Views/ChatTableViewCell.swift"
            ],
            resources: [
                .process("Resources/Info.plist"),
                .process("Resources/LaunchScreen.storyboard")
            ],
            publicHeadersPath: nil,
            cSettings: [],
            cxxSettings: [],
            swiftSettings: [
                .define("DEBUG", .when(configuration: .debug)),
                .define("RELEASE", .when(configuration: .release)),
            ],
            linkerSettings: []
        )
    ]
)