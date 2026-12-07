// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "FadeOutCore",
    platforms: [.macOS("14.2")],
    products: [
        .library(name: "FadeOutAudio", targets: ["FadeOutAudio"]),
        .executable(name: "FadeOutHarness", targets: ["FadeOutHarness"])
    ],
    targets: [
        .target(name: "FadeOutDSP", exclude: ["FadeOutDSP 2.c", "include/FadeOutDSP 2.h"],
                publicHeadersPath: "include"),
        .target(name: "FadeOutAudio", dependencies: ["FadeOutDSP"],
                exclude: ["AppListState 2.swift", "AppMonitor 2.swift", "AppSortPriority 2.swift",
                          "AppVisibilityPolicy 2.swift", "AudioEngine 2.swift", "SettingsStore 2.swift"]),
        .executableTarget(name: "FadeOutHarness", dependencies: ["FadeOutAudio", "FadeOutDSP"],
                          exclude: ["main 2.swift"]),
        .testTarget(name: "FadeOutAudioTests", dependencies: ["FadeOutAudio", "FadeOutDSP"],
                    exclude: ["FadeOutAudioTests 2.swift"])
    ]
)
