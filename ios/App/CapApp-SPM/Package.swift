// swift-tools-version: 5.9
import PackageDescription

// DO NOT MODIFY THIS FILE - managed by Capacitor CLI commands
let package = Package(
    name: "CapApp-SPM",
    platforms: [.iOS(.v16)],
    products: [
        .library(
            name: "CapApp-SPM",
            targets: ["CapApp-SPM"])
    ],
    dependencies: [
        .package(name: "capacitor-ios", path: "../../../node_modules/@capacitor/ios"),
        .package(name: "MeteorjsCapacitor", path: "../../../node_modules/@meteorjs/capacitor"),
        .package(name: "CordovaPluginInappbrowser", path: "../../capacitor-cordova-ios-plugins/sources/CordovaPluginInappbrowser")
    ],
    targets: [
        .target(
            name: "CapApp-SPM",
            dependencies: [
                .product(name: "Capacitor", package: "capacitor-ios"),
                .product(name: "CapacitorCordova", package: "capacitor-ios"),
                .product(name: "MeteorjsCapacitor", package: "MeteorjsCapacitor"),
                .product(name: "CordovaPluginInappbrowser", package: "CordovaPluginInappbrowser")
            ]
        )
    ]
)
