// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "arena",
    platforms: [.macOS(.v15)],
    dependencies: [
        .package(url: "https://github.com/apple/swift-collections", from: "1.3.0"),
        .package(url: "https://github.com/apple/swift-crypto", from: "5.0.0"),
        .package(url: "https://github.com/attaswift/BigInt", from: "6.0.0"),
        .package(url: "https://github.com/nicklockwood/LRUCache", from: "1.2.0"),
        .package(url: "https://github.com/swiftcsv/SwiftCSV", from: "0.10.0"),
    ],
    targets: [
        .executableTarget(
            name: "arena",
            dependencies: [
                "BigInt", "LRUCache", "SwiftCSV",
                .product(name: "Crypto", package: "swift-crypto"),
                .product(name: "HeapModule", package: "swift-collections"),
            ],
            path: "Sources"
        ),
        .testTarget(name: "arenaTests", dependencies: ["arena"], path: "tests"),
    ]
)
