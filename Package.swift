// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "slab",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Slab", targets: ["Slab"]),
        .library(name: "Slab Inline", targets: ["Slab Inline"]),
    ],
    traits: [
        .trait(name: "Finite", description: "Slab Inline, the slab whose slots are stored inline, indexed by finite's bounded index")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/index", branch: "main"),
        .package(url: "https://github.com/rule-codes/finite", branch: "main", traits: ["Tagged"]),
        .package(url: "https://github.com/rule-codes/bit", branch: "main"),
        .package(url: "https://github.com/rule-codes/sequence", branch: "main"),
        .package(url: "https://github.com/rule-codes/buffer", branch: "main", traits: ["Slab"]),
        .package(url: "https://github.com/rule-codes/storage", branch: "main", traits: ["Memory"]),
        .package(url: "https://github.com/rule-codes/memory", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
        .package(url: "https://github.com/rule-codes/store", branch: "main"),
    ],
    targets: [
        .target(
            name: "Slab",
            dependencies: [
                .product(name: "Bit", package: "bit"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Slab", package: "buffer"),
                .product(name: "Index", package: "index"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Storage", package: "storage"),
            ]
        ),
        .target(
            name: "Slab Inline",
            dependencies: [
                .target(name: "Slab"),
                .product(name: "Bit", package: "bit", condition: .when(traits: ["Finite"])),
                .product(name: "Buffer", package: "buffer", condition: .when(traits: ["Finite"])),
                .product(name: "Buffer Slab", package: "buffer", condition: .when(traits: ["Finite"])),
                .product(name: "Finite", package: "finite", condition: .when(traits: ["Finite"])),
                .product(name: "Index", package: "index", condition: .when(traits: ["Finite"])),
                .product(name: "Memory", package: "memory", condition: .when(traits: ["Finite"])),
                .product(name: "Storage", package: "storage", condition: .when(traits: ["Finite"])),
            ]
        ),
        .testTarget(
            name: "Slab Tests",
            dependencies: [
                .target(name: "Slab"),
                .target(name: "Slab Inline"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Finite", package: "finite"),
                .product(name: "Index", package: "index"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Store", package: "store"),
                .product(name: "Tagged", package: "tagged"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
