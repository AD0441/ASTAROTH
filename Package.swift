// swift-tools-version: 6.2
import PackageDescription
let package = Package(
    name: "ASTAROTH", defaultLocalization: "es", platforms: [.macOS(.v14)],
    products: [.executable(name: "Astaroth", targets: ["AstarothApp"])],
    dependencies: [.package(url: "https://github.com/weichsel/ZIPFoundation.git", exact: "0.9.20")],
    targets: [
        .target(name: "AstarothCore"),
        .target(name: "AstarothParsers", dependencies: ["AstarothCore", .product(name: "ZIPFoundation", package: "ZIPFoundation")]),
        .target(name: "AstarothAnalysis", dependencies: ["AstarothCore"]),
        .target(name: "AstarothStorage", dependencies: ["AstarothCore", "AstarothParsers", "AstarothAnalysis"]),
        .target(name: "AstarothReports", dependencies: ["AstarothCore"]),
        .executableTarget(name: "AstarothApp", dependencies: ["AstarothCore", "AstarothParsers", "AstarothAnalysis", "AstarothStorage", "AstarothReports"], resources: [.process("Resources")], swiftSettings: [.defaultIsolation(MainActor.self), .enableUpcomingFeature("NonisolatedNonsendingByDefault")]),
        .testTarget(name: "AstarothTests", dependencies: ["AstarothCore", "AstarothParsers", "AstarothAnalysis", "AstarothStorage", "AstarothReports", .product(name: "ZIPFoundation", package: "ZIPFoundation")], resources: [.copy("Fixtures")])
    ], swiftLanguageModes: [.v6]
)
