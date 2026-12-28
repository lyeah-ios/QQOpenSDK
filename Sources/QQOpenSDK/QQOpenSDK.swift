// QQOpenSDK 的 SwiftPM product 入口。
//
// 本 target 不实现任何逻辑，仅作为与 pod 同名的 `QQOpenSDK` product 锚点：
// 依赖并把静态 XCFramework TencentOpenAPI 及其系统依赖传递给宿主，确保其被链接进宿主。
//
// 注意：该 SDK 未提供可被 Swift `import` 的 Clang 模块（其 modulemap 位于非标准的
// `TencentOpenAPI.framework/Headers/Modules/`，且 umbrella 头名与 framework 名不一致），
// 因此这里不做 `@_exported import`。宿主按官方方式接入：
//   - Objective-C：`#import <TencentOpenAPI/TencentOAuth.h>` 等文本式引用。
//   - Swift：通过桥接头引用上述头文件（与 CocoaPods 集成时的用法一致）。
