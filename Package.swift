// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "DuckPomodoro",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "DuckPomodoro", targets: ["DuckPomodoro"])
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "DuckPomodoro",
            dependencies: [],
            path: "Sources",
            resources: [
                .process("Resources")
            ]
        )
    ]
)
