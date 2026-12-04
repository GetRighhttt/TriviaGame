// swift-tools-version: 5.7
import PackageDescription

/// Builds the quiz models and services separately so their tests can run without the SwiftUI app.
///
/// - Author: Stefan Bayne
/// - Since: 2026-10-29
let package = Package(
    name: "TriviaCore",
    platforms: [.iOS(.v16), .macOS(.v12)],
    products: [.library(name: "TriviaCore", targets: ["TriviaCore"])],
    targets: [
        .target(
            name: "TriviaCore",
            path: "Trivia",
            exclude: ["Assets.xcassets", "Preview Content", "Components", "Views", "TriviaApp.swift", "Text+TriviaStyle.swift"],
            sources: ["Models", "Services", "TriviaManager.swift", "CategoryStore.swift"]
        ),
        .testTarget(name: "TriviaCoreTests", dependencies: ["TriviaCore"], path: "Tests/TriviaCoreTests")
    ]
)
