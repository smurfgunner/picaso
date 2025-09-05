// swift-tools-version: 6.1
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Picaso",
    platforms: [
        .iOS(.v17),
        .macOS(.v15)
    ],
    products: [
      .library(
        name: "Picaso",
        targets: ["Picaso"]),
    ],
    targets: [
        .target(
            name: "Picaso"),
        .testTarget(
            name: "PicasoTests",
            dependencies: ["Picaso"]
        ),
    ]
)
