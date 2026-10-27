// swift-tools-version:5.10
import PackageDescription

let package = Package(
    name: "SideQuest95",
    platforms: [.macOS(.v14)],
    targets: [
        // Pure logic: model, storage, panel geometry. No AppKit, fully unit-tested.
        .target(name: "SideQuestCore"),
        // The app: NSPanel + SwiftUI + menu bar item.
        .executableTarget(name: "SideQuest95", dependencies: ["SideQuestCore"]),
        .testTarget(name: "SideQuestCoreTests", dependencies: ["SideQuestCore"]),
    ]
)
