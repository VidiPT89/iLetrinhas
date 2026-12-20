// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "iLetrinhasCore",
    defaultLocalization: "en",
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [
        .library(name: "LearningCore", targets: ["LearningCore"]),
        .library(name: "ContentKit", targets: ["ContentKit"])
    ],
    targets: [
        .target(name: "LearningCore", path: "Sources/LearningCore"),
        .target(name: "ContentKit", dependencies: ["LearningCore"], path: "Sources/Content"),
        .testTarget(name: "LearningCoreTests", dependencies: ["LearningCore", "ContentKit"], path: "Tests/LearningCoreTests"),
        .testTarget(name: "ContentTests", dependencies: ["LearningCore", "ContentKit"], path: "Tests/ContentTests")
    ],
    swiftLanguageModes: [.v6]
)
