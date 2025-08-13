// swift-tools-version: 6.1
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription
import CompilerPluginSupport

let package = Package(
    name: "PopulateMacros",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6), .macCatalyst(.v13)],
    products: [
        .library(
            name: "PopulateMacros",
            targets: ["PopulateMacros"]
        ),
        .executable(
            name: "PopulateMacrosClient",
            targets: ["PopulateMacrosClient"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-syntax.git", from: "600.0.0-latest"),
    ],
    targets: [
        .macro(
            name: "PopulateMacrosMacros",
            dependencies: [
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax")
            ]
        ),
        .target(name: "PopulateMacros", dependencies: ["PopulateMacrosMacros"]),
        .executableTarget(name: "PopulateMacrosClient", dependencies: ["PopulateMacros"]),
        .testTarget(
            name: "PopulateMacrosTests",
            dependencies: [
                "PopulateMacrosMacros",
                .product(name: "SwiftSyntaxMacrosTestSupport", package: "swift-syntax"),
            ]
        ),
    ]
)
