// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Orbita",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "Orbita", targets: ["Orbita"]),
        .library(name: "OrbitaCore", targets: ["OrbitaCore"]),
        .library(name: "OrbitaUI", targets: ["OrbitaUI"]),
    ],
    targets: [
        // Domain + data access. No UI imports, fully unit-testable.
        .target(name: "OrbitaCore"),

        // State, design system and SwiftUI views.
        .target(name: "OrbitaUI", dependencies: ["OrbitaCore"]),

        // The menu bar app: only the composition root lives here.
        .executableTarget(name: "Orbita", dependencies: ["OrbitaCore", "OrbitaUI"]),

        // Developer tool: renders the icon and UI snapshots, runs a live fetch.
        .executableTarget(
            name: "orbita-dev",
            dependencies: ["OrbitaCore", "OrbitaUI"],
            path: "Sources/OrbitaDev"
        ),

        .testTarget(name: "OrbitaCoreTests", dependencies: ["OrbitaCore"]),
    ]
)
