// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "LittleArtist",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "LittleArtist",
            targets: ["LittleArtist"]
        ),
    ],
    targets: [
        .target(
            name: "LittleArtist",
            path: "LittleArtist",
            exclude: ["Resources/Assets.xcassets", "Info.plist"]
        ),
    ]
)
