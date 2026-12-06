// swift-tools-version:5.10
import PackageDescription

let package = Package(
    name: "Checkpoint",
    platforms: [.macOS(.v14)],
    targets: [
        // Pure logic: model, storage, panel geometry. No AppKit, fully unit-tested.
        .target(name: "CheckpointCore"),
        // The app: NSPanel + SwiftUI + menu bar item.
        .executableTarget(name: "Checkpoint", dependencies: ["CheckpointCore"]),
        .testTarget(name: "CheckpointCoreTests", dependencies: ["CheckpointCore"]),
    ]
)
