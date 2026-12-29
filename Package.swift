// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "amazon-login",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Amazon Login", targets: ["Amazon Login"]),
        .library(name: "Amazon Login HTTP Client", targets: ["Amazon Login HTTP Client"]),
        .library(name: "Amazon Login Test Support", targets: ["Amazon Login Test Support"]),
    ],
    traits: [
        .trait(name: "HTTPClient", description: "Amazon Login HTTP Client: the calls of the Selling Partner API signed in with Login with Amazon, over http-client")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/amazon-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/amazon-signature", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/clock", branch: "main"),
        .package(url: "https://github.com/rule-codes/http", branch: "main"),
        .package(url: "https://github.com/rule-codes/http-client", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-6749", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-6750", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9110", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9207", branch: "main"),
        .package(url: "https://github.com/rule-codes/oauth", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
        .package(url: "https://github.com/rule-codes/time", branch: "main"),
    ],
    targets: [
        .target(
            name: "Amazon Login",
            dependencies: [
                .product(name: "Amazon", package: "amazon-publications"),
                .product(name: "Clock Concurrency", package: "clock"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Client", package: "http-client"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 6749", package: "ietf-rfc-6749"),
                .product(name: "IETF RFC 6750", package: "ietf-rfc-6750"),
                .product(name: "IETF RFC 9207", package: "ietf-rfc-9207"),
                .product(name: "OAuth", package: "oauth"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .target(
            name: "Amazon Login HTTP Client",
            dependencies: [
                .target(name: "Amazon Login"),
                .product(name: "Amazon Signature", package: "amazon-signature", condition: .when(traits: ["HTTPClient"])),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["HTTPClient"])),
                .product(name: "Clock Concurrency", package: "clock", condition: .when(traits: ["HTTPClient"])),
                .product(name: "HTTP", package: "http", condition: .when(traits: ["HTTPClient"])),
                .product(name: "HTTP Client", package: "http-client", condition: .when(traits: ["HTTPClient"])),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986", condition: .when(traits: ["HTTPClient"])),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110", condition: .when(traits: ["HTTPClient"])),
                .product(name: "OAuth", package: "oauth", condition: .when(traits: ["HTTPClient"])),
                .product(name: "Time", package: "time", condition: .when(traits: ["HTTPClient"])),
            ]
        ),
        .target(
            name: "Amazon Login Test Support",
            dependencies: [
                .target(name: "Amazon Login"),
                .product(name: "Byte Test Support", package: "byte"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
            ]
        ),
        .testTarget(
            name: "Amazon Login Tests",
            dependencies: [
                .target(name: "Amazon Login"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Clock Concurrency", package: "clock"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Client", package: "http-client"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 6749", package: "ietf-rfc-6749"),
                .product(name: "IETF RFC 6750", package: "ietf-rfc-6750"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "OAuth", package: "oauth"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .testTarget(
            name: "Amazon Login HTTP Client Tests",
            dependencies: [
                .target(name: "Amazon Login"),
                .target(name: "Amazon Login HTTP Client"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Clock Concurrency", package: "clock"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Client", package: "http-client"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 6749", package: "ietf-rfc-6749"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "OAuth", package: "oauth"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .testTarget(
            name: "Amazon Login Test Support Tests",
            dependencies: [
                .target(name: "Amazon Login"),
                .target(name: "Amazon Login Test Support"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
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
