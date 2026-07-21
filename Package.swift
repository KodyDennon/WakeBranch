// swift-tools-version: 6.0

import PackageDescription

let package = Package(
  name: "WakeBranch",
  platforms: [
    .macOS(.v13)
  ],
  products: [
    .executable(name: "WakeBranch", targets: ["WakeBranch"])
  ],
  targets: [
    .target(
      name: "WakeBranchCore",
      linkerSettings: [
        .linkedFramework("IOKit")
      ]
    ),
    .executableTarget(
      name: "WakeBranch",
      dependencies: ["WakeBranchCore"],
      linkerSettings: [
        .linkedFramework("AppKit"),
        .linkedFramework("ServiceManagement"),
      ]
    ),
    .testTarget(
      name: "WakeBranchCoreTests",
      dependencies: ["WakeBranchCore"]
    ),
  ]
)
