// swift-tools-version: 5.9
import PackageDescription

// Tests compile the exact core sources used by the app, without a simulator or dependencies.
let package = Package(
    name: "FitQuestSportsCore",
    platforms: [.macOS(.v14), .iOS(.v17)],
    products: [.library(name: "FitQuestSportsCore", targets: ["FitQuestSportsCore"])],
    targets: [
        .target(name: "FitQuestSportsCore", path: "MyApp/Core/Sports"),
        .testTarget(name: "FitQuestSportsCoreTests", dependencies: ["FitQuestSportsCore"], path: "Tests/FitQuestSportsCoreTests")
    ]
)
