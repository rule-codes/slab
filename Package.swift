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

        .library(name: "Slab Primitive", targets: ["Slab Primitive"]),
        .library(name: "Slab", targets: ["Slab"]),

        .library(name: "Slab Inline Primitive", targets: ["Slab Inline Primitive"]),

        .library(name: "Slab Test Support", targets: ["Slab Test Support"]),
    ],
    traits: [
        .trait(name: "SlabInlinePrimitive", description: "Slab Inline Primitive and the dependencies only it needs")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ratio", branch: "main", traits: ["Bit", "Ordinal", "Difference"]),
        .package(
            url: "https://github.com/rule-codes/index",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/finite",
            branch: "main",
            traits: ["Tagged"]
        ),
        .package(
            url: "https://github.com/rule-codes/bit",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/collection",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/sequence",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/buffer",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/buffer-slab",
            branch: "main"
        ),

        .package(
            url: "https://github.com/rule-codes/storage",
            branch: "main",
            traits: ["Memory"]
        ),
        .package(
            url: "https://github.com/rule-codes/memory",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/memory-allocation",
            branch: "main"
        ),

        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
        .package(url: "https://github.com/rule-codes/store", branch: "main"),
    ],
    targets: [

        .target(
            name: "Slab Primitive",
            dependencies: [

                .product(name: "Buffer", package: "buffer"),

                .product(name: "Bit", package: "bit"),
                .product(name: "Buffer Slab", package: "buffer-slab"),
                .product(name: "Index", package: "index"),
                .product(
                    name: "Storage",
                    package: "storage"
                ),
                .product(name: "Memory", package: "memory"),
                .product(
                    name: "Memory Allocator",
                    package: "memory-allocation"
                ),
                .product(name: "Memory Allocator Protocol", package: "memory-allocation"),
            ]
        ),

        .target(
            name: "Slab Inline Primitive",
            dependencies: [
                .target(name: "Slab Primitive"),
                .product(name: "Buffer", package: "buffer"),
                .product(
                    name: "Buffer Slab Inline",
                    package: "buffer-slab"
                ),
                .product(name: "Bit", package: "bit"),
                .product(name: "Finite", package: "finite", condition: .when(traits: ["SlabInlinePrimitive"])),
                .product(name: "Index", package: "index"),
                .product(
                    name: "Storage",
                    package: "storage"
                ),
                .product(name: "Memory", package: "memory"),
                .product(
                    name: "Memory Allocator",
                    package: "memory-allocation"
                ),
            ]
        ),

        .target(
            name: "Slab",
            dependencies: [
                .target(name: "Slab Primitive"),
                .product(name: "Bit", package: "bit"),
                .product(name: "Buffer Slab", package: "buffer-slab"),
                .product(name: "Index", package: "index"),
                .product(name: "Sequence", package: "sequence"),
                .product(
                    name: "Storage",
                    package: "storage"
                ),
                .product(name: "Memory", package: "memory"),
                .product(
                    name: "Memory Allocator",
                    package: "memory-allocation"
                ),
            ]
        ),

        .testTarget(
            name: "Slab Tests",
            dependencies: [
                .target(name: "Slab"),
                .target(name: "Slab Inline Primitive"),
                .product(
                    name: "Buffer Test Support",
                    package: "buffer"
                ),
                .product(name: "Index Test Support", package: "index"),
            ]
        ),

        .target(
            name: "Slab Test Support",
            dependencies: [
                .target(name: "Slab"),
                .product(name: "Index Test Support", package: "index"),
                .product(
                    name: "Finite Test Support",
                    package: "finite",
                    condition: .when(traits: ["SlabInlinePrimitive"])
                ),
                .product(name: "Bit Test Support", package: "bit"),
                .product(
                    name: "Buffer Test Support",
                    package: "buffer"
                ),
                .product(
                    name: "Collection Test Support",
                    package: "collection"
                ),
                .product(
                    name: "Sequence Test Support",
                    package: "sequence"
                ),
            ],
            path: "Tests/Support"
        ),

        .testTarget(
            name: "Decision Slab Integration Tests",
            dependencies: [
                .target(name: "Slab"), .product(name: "Cardinal", package: "cardinal"), .product(name: "Ordinal", package: "ordinal"), .product(name: "Tagged", package: "tagged"),
                .product(name: "Index", package: "index"), .product(name: "Storage", package: "storage"), .product(name: "Store", package: "store"),
                .product(name: "Buffer", package: "buffer"), .target(name: "Slab Inline Primitive"), .product(name: "Finite", package: "finite"),
            ],
            path: "Tests/Decision Slab Integration Tests"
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
