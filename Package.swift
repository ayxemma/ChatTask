// swift-tools-version:5.9
// Test-only package for ChatTask's platform-independent logic.
// The iOS app itself is built from ChatTask.xcodeproj; this package compiles
// a subset of the same source files (no UIKit / SwiftUI / SwiftData) so the
// parsing and scheduling logic can be tested with `swift test`.
import PackageDescription

let package = Package(
    name: "ChatTaskCore",
    platforms: [.macOS(.v13), .iOS(.v17)],
    products: [
        .library(name: "ChatTaskCore", targets: ["ChatTaskCore"]),
    ],
    targets: [
        .target(
            name: "ChatTaskCore",
            path: "ChatTask",
            exclude: [
                "Assets.xcassets",
                "ChatTask.entitlements",
                "ChatTask.storekit",
                "Info.plist",
                "Secrets.swift.example",
            ],
            sources: [
                "Models/ChatActiveTaskContext.swift",
                "Models/ParsedCommand.swift",
                "Models/ReminderAlertStyle.swift",
                "Services/IntentParserService.swift",
                "Services/LocalTranscriptEvaluator.swift",
                "Services/TaskParsing.swift",
                "Utilities/DateParser.swift",
                "Utilities/ShortInputLLMPresentation.swift",
                "Utilities/TaskScheduleHelpers.swift",
            ]
        ),
        .testTarget(
            name: "ChatTaskCoreTests",
            dependencies: ["ChatTaskCore"],
            path: "Tests/ChatTaskCoreTests"
        ),
    ],
    swiftLanguageVersions: [.v5]
)
