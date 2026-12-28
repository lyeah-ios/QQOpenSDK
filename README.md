# QQOpenSDK
iOS 腾讯开放平台 TencentOpenAPI.xcframework v3.6.23 Lite。

- 最低支持 iOS 15.0。
- 真机架构：arm64；模拟器架构：arm64、x86_64。
- 宿主应用需按[官方接入指南](https://wiki.connect.qq.com/ios_sdk环境搭建/)配置 Universal Links、URL Scheme 和隐私授权。
- 此版本不支持部署目标低于 iOS 15.0 的应用；升级前请确认宿主应用的最低版本。
- Pod 将 SDK 的隐私清单打包到 `QQOpenSDKPrivacy.bundle`；该清单直接引用官方 XCFramework 中的文件。

## 安装

本库同时支持 CocoaPods 和 Swift Package Manager，两条链路共用仓库内同一份 `Frameworks/TencentOpenAPI.xcframework`。

### CocoaPods

```ruby
pod 'QQOpenSDK', '3.6.23'
```

### Swift Package Manager

仓库根提供 `Package.swift`，以 SwiftPM 的二进制 target（本地 `binaryTarget(path:)`）直接引用仓库内的 xcframework，无需 zip、远端 URL 或 checksum。

- Xcode：File → Add Package Dependencies… → 输入 `https://github.com/lyeah-ios/QQOpenSDK.git`，依赖规则选 Branch `main` 或对应 Version tag。
- `Package.swift`：

```swift
.package(url: "https://github.com/lyeah-ios/QQOpenSDK.git", from: "3.6.23")
```

然后依赖 `QQOpenSDK` product（或直接用二进制 framework product `TencentOpenAPI`）。

> 按 Version tag 添加 SPM 依赖前，需确保该 tag 指向包含 `Package.swift` 的提交；本次升级对应的 `3.6.23` tag（由维护者发布）将同时包含 `Package.swift` 与新制品，届时按 Version 添加即可用。

## 使用

该 SDK 未提供可被 Swift `import` 的 Clang 模块（其 `module.modulemap` 位于非标准的 `TencentOpenAPI.framework/Headers/Modules/`，且 umbrella 头名与 framework 名不一致），CocoaPods 与 SPM 集成的用法一致：

- Objective-C：文本式引用 framework 头文件，例如 `#import <TencentOpenAPI/TencentOAuth.h>`。
- Swift：通过宿主桥接头 `#import <TencentOpenAPI/...>` 引用后使用；不要写 `import TencentOpenAPI`。

## 使用示例

以下均按当前 3.6.23 公开头文件（`TencentOAuth.h`、`QQApiInterface.h`）声明书写。具体 AppID、Universal Link 域名与权限列表以你在 QQ 互联平台申请到的配置为准。

### Objective-C

```objectivec
#import <TencentOpenAPI/TencentOAuth.h>
#import <TencentOpenAPI/QQApiInterface.h>

// 1) 隐私授权：自 3.5.7 起，必须先获得用户同意，否则 SDK（含初始化）不可用
[TencentOAuth setIsUserAgreedAuthorization:YES];

// 2) 初始化并发起授权登录（setupAppId:... 为当前推荐接口，旧的 initWithAppId:... 已标记即将下线）
TencentOAuth *oauth = [TencentOAuth sharedInstance];
[oauth setupAppId:@"<你的AppID>"
enableUniveralLink:YES
     universalLink:@"https://<你的域名>/qq/"
          delegate:self];
[oauth authorize:@[@"get_user_info"]];

// 3) 回调转发（AppDelegate）
- (BOOL)application:(UIApplication *)app openURL:(NSURL *)url options:(NSDictionary *)opts {
    return [TencentOAuth HandleOpenURL:url];
}
- (BOOL)application:(UIApplication *)app continueUserActivity:(NSUserActivity *)activity restorationHandler:(void (^)(NSArray *))handler {
    return [TencentOAuth HandleUniversalLink:activity.webpageURL];
}

// 4) 实现 <TencentSessionDelegate>
- (void)tencentDidLogin {
    NSLog(@"登录成功 accessToken=%@ openId=%@", self.oauth.accessToken, self.oauth.openId);
}
- (void)tencentDidNotLogin:(BOOL)cancelled { /* 授权失败或取消 */ }
- (void)tencentDidNotNetWork { /* 无网络 */ }

// 5) 分享前先判断，并检查返回码（业务成功与否需另行校验 resp/error）
if ([QQApiInterface isQQInstalled] && [QQApiInterface isSupportShareToQQ]) {
    QQApiSendResultCode code = [QQApiInterface sendReq:req]; // req 为 QQBaseReq 子类
    (void)code;
}
```

### Swift（经桥接头）

```swift
// 在宿主 Bridging Header(.h) 中：
//   #import <TencentOpenAPI/TencentOAuth.h>
//   #import <TencentOpenAPI/QQApiInterface.h>

final class LoginViewController: UIViewController, TencentSessionDelegate {
    private let oauth = TencentOAuth.sharedInstance()

    func startLogin() {
        TencentOAuth.setIsUserAgreedAuthorization(true)
        oauth?.setupAppId("<你的AppID>",
                          enableUniveralLink: true,
                          universalLink: "https://<你的域名>/qq/",
                          delegate: self)
        _ = oauth?.authorize(["get_user_info"])
    }

    func tencentDidLogin() {
        print("accessToken=\(oauth?.accessToken ?? "")")
    }
    func tencentDidNotLogin(_ cancelled: Bool) { /* 失败/取消 */ }
    func tencentDidNotNetWork() { /* 无网络 */ }
}
```

### 宿主 Info.plist 配置

- URL Scheme：添加 `tencent<AppID>`（用于拉起手Q 并接收回调）。
- `LSApplicationQueriesSchemes`：加入 SDK 需要探测的手Q 相关 scheme（如 `mqq`、`mqqapi`、`mqqwpa`、`mqqconnect` 等，以官方接入指南列出的为准）。
- Universal Links：在 Apple Developer 配置 `applinks:<你的域名>` 的 associated domains，并在 QQ 互联平台登记同一 Universal Link。

## 两条链路的差异

- 隐私清单：CocoaPods 会把清单打包为 `QQOpenSDKPrivacy.bundle`；SPM 直接引用 xcframework，不产生该 bundle。静态库场景下请核对最终宿主 App 的隐私报告是否包含 SDK 的 `PrivacyInfo.xcprivacy`，若未自动纳入，需由宿主自行把清单并入 App target。
- 系统依赖：CocoaPods 由 podspec 声明；SPM 由 `Package.swift` 的 `linkerSettings` 声明（framework 本体链接由 Xcode 处理）。
- Universal Links、URL Scheme 与隐私授权配置在两种方式下要求一致，仍由宿主按[官方接入指南](https://wiki.connect.qq.com/ios_sdk环境搭建/)完成。

SDK 下载及版本信息参见[QQ 互联官方文档](https://wiki.connect.qq.com/sdk下载/)。

通过 Git 标签安装时（CocoaPods 与 SPM 均按 tag 取版本），需先将对应版本标签发布到 podspec 指定的远端仓库。
