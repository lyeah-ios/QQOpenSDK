# 编码代理指南

## 项目定位

- 本仓库通过 CocoaPods 分发腾讯 iOS SDK 的预编译 XCFramework，不包含 SDK 实现源码。
- `QQOpenSDK.podspec` 是包定义；`Frameworks/TencentOpenAPI.xcframework` 是交付制品。
- 仓库没有 Xcode 工程、示例应用、测试 target、CI 配置或独立的构建脚本。
- 不要声称可以在此仓库重新编译 SDK，或把头文件视为可单独修改的 SDK 实现。

## 目录与文件

- `README.md`：项目及当前 SDK 版本的简要说明。
- `QQOpenSDK.podspec`：CocoaPods 元数据、Git tag、系统依赖和二进制路径。
- `Frameworks/TencentOpenAPI.xcframework/Info.plist`：XCFramework 切片和架构声明。
- `Frameworks/TencentOpenAPI.xcframework/ios-arm64/`：iOS 真机切片。
- `Frameworks/TencentOpenAPI.xcframework/ios-arm64_x86_64-simulator/`：iOS 模拟器切片。
- 各切片的 `TencentOpenAPI.framework/Headers/`：SDK 的 Objective-C 公开头文件和模块映射。
- 各切片的 `TencentOpenAPI.framework/PrivacyInfo.xcprivacy`：SDK 隐私清单。
- XCFramework 内还有二进制及签名文件；没有独立的应用资源目录。
- `LICENSE`：仓库许可证；`.gitignore`：Xcode 和依赖管理工具的常见产物。
- 当前没有源码目录或测试文件目录；新增宿主工程或测试时应明确说明其位置和用途。

## 构建、检查与测试

在仓库根目录执行；CocoaPods 验证需要 macOS、Xcode 和 CocoaPods。

```sh
# 检查 podspec 的 Ruby 语法
ruby -c QQOpenSDK.podspec

# 快速校验 podspec，跳过需要下载和构建的检查
pod spec lint QQOpenSDK.podspec --quick

# 本地制品验证；会构建临时宿主
pod lib lint QQOpenSDK.podspec --allow-warnings

# 完整远端 CocoaPods 验证；需要发布对应 Git tag
pod spec lint QQOpenSDK.podspec

# 检查 XCFramework 元数据和两个切片的隐私清单
plutil -lint Frameworks/TencentOpenAPI.xcframework/Info.plist
plutil -lint Frameworks/TencentOpenAPI.xcframework/ios-arm64/TencentOpenAPI.framework/PrivacyInfo.xcprivacy
plutil -lint Frameworks/TencentOpenAPI.xcframework/ios-arm64_x86_64-simulator/TencentOpenAPI.framework/PrivacyInfo.xcprivacy
```

- 没有配置独立代码格式化工具或其他 lint 命令；快速校验不能代替完整 lint 或宿主工程构建。
- 本地 `pod lib lint` 不验证远端 Git tag；发布后还需验证对应 tag 的完整 lint 和安装。
- 没有仓库内的全量测试或单个测试命令。需要使用外部 iOS 宿主工程验证集成行为。
- 外部工程有 XCTest 时，可按其实际 workspace、scheme、destination 和测试标识运行单测，例如：

```sh
xcodebuild test -workspace <宿主工程.xcworkspace> -scheme <scheme> -destination '<destination>' -only-testing:<测试target>/<测试类>/<测试方法>
```

- 以上占位符必须替换为外部工程的实际值；本仓库不提供这些配置。
- 报告实际执行的检查及结果，明确区分语法检查、快速 lint、完整 lint、构建和测试。

## 维护约定

- 优先做范围最小的改动，保留既有未提交改动；不要随意格式化或改写第三方制品。
- SDK 升级应以可信来源提供的完整 XCFramework 为单位更新，核对真机和模拟器切片、公开头文件、模块映射、隐私清单及签名；不要只修改一个切片的头文件来模拟升级。
- 检查 `Info.plist` 中的平台和架构与实际制品一致；不要假定所有架构在当前 Xcode 或目标设备上均可用。
- 版本变更时核对 `QQOpenSDK.podspec` 的版本、摘要、Git tag 与 `README.md` 和实际制品；不要擅自创建或推送 tag。
- 保持 podspec 的 vendored framework 路径、系统 framework、库依赖及 ARC 设置与 SDK 的实际要求一致。
- podspec 的最低 iOS 部署版本为 15.0；变更时应与 SDK 制品和实际集成验证保持一致。
- 变更隐私清单、许可证或 SDK 签名时，以上游制品和适用要求为准，不要猜测或自行生成声明。
- 资源 bundle 固定引用真机切片的隐私清单；SDK 升级时比较两个切片的清单，并检查最终宿主 App 中 `QQOpenSDKPrivacy.bundle` 包含正确清单。

## 代码风格与接口

- podspec 使用 Ruby 的 `Pod::Spec.new do |s|` 和两空格缩进；局部修改沿用周围写法，避免无关格式化。
- 公开头文件是第三方接口，格式并不完全统一；没有仓库自有的 Objective-C 或 Swift 实现风格可推断。
- 查看或编写使用示例时，系统头文件使用 `#import <...>`，SDK 内部头文件使用 `#import "..."`；遵循实际公开接口和宿主工程约定。
- 保留已有类型、方法名和大小写，包括历史不一致的拼写；不要为统一命名而修改二进制 SDK 的公开 API。
- 按公开声明使用 `BOOL`、`NSInteger`、枚举、代理和 block 等类型；不要在缺少契约时假设参数可空或线程行为。
- 检查 SDK 返回码以及代理或 block 的异步结果；网络请求成功不等于业务操作成功，必要时检查 `APIResponse` 的错误字段。
- 接入授权和日志回调前阅读对应头文件的隐私同意、弃用和引用生命周期说明；不要在日志中泄露凭证或用户数据。

## 规则来源

检查时未发现仓库内的 `CLAUDE.md`、`.cursorrules`、`.cursor/rules/` 或 `.github/copilot-instructions.md`。如之后新增适用规则，应一并遵守并保持本文件同步。
