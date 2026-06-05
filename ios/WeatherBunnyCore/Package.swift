// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "WeatherBunnyCore",
    platforms: [.iOS(.v16), .watchOS(.v9), .macOS(.v13)],
    products: [
        .library(name: "WeatherBunnyCore", targets: ["WeatherBunnyCore"])
    ],
    targets: [
        .target(name: "WeatherBunnyCore"),
        .testTarget(name: "WeatherBunnyCoreTests", dependencies: ["WeatherBunnyCore"])
    ]
)
