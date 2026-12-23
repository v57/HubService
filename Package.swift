// swift-tools-version: 6.3
import PackageDescription

// V57_ANDROID: cross-compiling for Android from a Mac, where the manifest itself runs.
#if canImport(CryptoKit) && !V57_ANDROID
let package = Package(
  name: "HubService",
  platforms: [.macOS(.v14), .iOS(.v17), .visionOS(.v1), .tvOS(.v17), .watchOS(.v10), .macCatalyst(.v17)],
  products: [
    .library(name: "HubService", targets: ["HubService"]),
    .library(name: "HubUI", targets: ["HubUI"])
  ],
  dependencies: [.package(url: "https://github.com/v57/ChannelSwift.git", branch: "main")],
  targets: [
    .target(name: "HubService", dependencies: [.product(name: "Channel", package: "ChannelSwift")]),
    .target(name: "HubUI", dependencies: ["HubService", .product(name: "Channel", package: "ChannelSwift")]),
    .testTarget(
      name: "HubServiceTests",
      dependencies: ["HubService"],
      exclude: ["HubNetworkWireCompatibility.md"],
      resources: [.copy("Fixtures")]
    ),
  ]
)
#else // Linux/Windows/Android
let package = Package(
  name: "HubService",
  platforms: [.macOS(.v14), .iOS(.v17), .visionOS(.v1), .tvOS(.v17), .watchOS(.v10), .macCatalyst(.v17)],
  products: [
    .library(name: "HubService", targets: ["HubService"]),
    .library(name: "HubUI", targets: ["HubUI"])
  ],
  dependencies: [
    .package(url: "https://github.com/v57/ChannelSwift.git", branch: "main"),
    .package(url: "https://github.com/apple/swift-crypto.git", "1.0.0" ..< "5.0.0"),
  ],
  targets: [
    .target(name: "HubService", dependencies: [
      .product(name: "Channel", package: "ChannelSwift"),
      .product(name: "Crypto", package: "swift-crypto", condition: .when(platforms: [.linux, .windows, .android])),
    ]),
    .target(name: "HubUI", dependencies: [
      "HubService", .product(name: "Channel", package: "ChannelSwift"), .product(name: "SwiftUI", package: "SwiftUI"),
      .product(name: "Charts", package: "SwiftUI"),
    ]),
    .testTarget(
      name: "HubServiceTests",
      dependencies: [
        "HubService",
        .product(name: "Crypto", package: "swift-crypto", condition: .when(platforms: [.linux, .windows, .android])),
      ],
      exclude: ["HubNetworkWireCompatibility.md"],
      resources: [.copy("Fixtures")]
    ),
  ]
)

#if os(Linux) || V57_ANDROID
// The Keychain off Apple platforms: v57/SwiftUI's SecretService (the freedesktop Secret Service through libsecret, the
// Android Keystore)
for target in package.targets where target.name == "HubService" {
  target.dependencies.append(.product(name: "SecretService", package: "SwiftUI"))
}
#endif

// Off Apple platforms SwiftUI is v57/SwiftUI, as for ComponentKit: GitHub's main branch, or the checkout at
// ~/Developer/v57/SwiftUI with `V57_LOCAL=1`.
package.dependencies.append(Context.environment["V57_LOCAL"] == nil
  ? .package(url: "https://github.com/v57/SwiftUI.git", branch: "main") : .package(path: "../../../v57/SwiftUI"))
#endif
