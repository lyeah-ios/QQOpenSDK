// swift-tools-version:5.9
// QQOpenSDK 以预编译 XCFramework 形式分发，故使用 SwiftPM 的二进制 target（本地 path 形式）：
// 无需 zip / 远端 URL / checksum，仓库内的 Frameworks/TencentOpenAPI.xcframework 即制品本体。
// 注意：本地 binaryTarget 意味着本包不能发布到 Swift Package Registry（registry 要求远程二进制），
// 但基于 Git tag 的 SPM 集成完全正常，与本仓库以 Git tag 为源的 podspec 一致。
import PackageDescription

let package = Package(
    name: "QQOpenSDK",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        // 与 pod 同名，宿主只需选一个 product；wrapper 依赖二进制 target 并传递其系统依赖，
        // 确保静态库被链入宿主（SDK 无可导入的 Swift 模块，用法见 Sources/QQOpenSDK 注释）。
        .library(name: "QQOpenSDK", targets: ["QQOpenSDK"]),
        // 同时直接暴露二进制 framework，供仅需链接/头文件引用的宿主（含 ObjC/UTS 混编宿主）使用，零额外代码。
        .library(name: "TencentOpenAPI", targets: ["TencentOpenAPI"]),
    ],
    targets: [
        .binaryTarget(
            name: "TencentOpenAPI",
            path: "Frameworks/TencentOpenAPI.xcframework"
        ),
        .target(
            name: "QQOpenSDK",
            dependencies: ["TencentOpenAPI"],
            path: "Sources/QQOpenSDK",
            // 与 QQOpenSDK.podspec 的 s.frameworks / s.libraries / s.ios.frameworks 对齐的显式声明；
            // 静态 framework 的实际链接由 Xcode 依据 xcframework 完成，删掉也不影响可用性。
            linkerSettings: [
                .linkedFramework("UIKit"),
                .linkedFramework("Foundation"),
                .linkedFramework("WebKit"),
                .linkedFramework("Security"),
                .linkedFramework("SystemConfiguration"),
                .linkedFramework("CoreGraphics"),
                .linkedFramework("CoreTelephony"),
                .linkedLibrary("iconv"),
                .linkedLibrary("sqlite3"),
                .linkedLibrary("c++"),
                .linkedLibrary("z"),
            ]
        ),
    ]
)
