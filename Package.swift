// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "IPhotoAdmin",
    platforms: [.macOS(.v12)],
    targets: [
        .executableTarget(name: "IPhotoAdmin"),
        .testTarget(name: "IPhotoAdminTests", dependencies: ["IPhotoAdmin"])
    ],
    swiftLanguageModes: [.v5]
)
