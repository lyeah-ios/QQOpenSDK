# QQOpenSDK
iOS 腾讯开放平台 TencentOpenAPI.xcframework v3.6.22 Lite。

- 最低支持 iOS 15.0。
- 真机架构：arm64；模拟器架构：arm64、x86_64。
- 宿主应用需按[官方接入指南](https://wiki.connect.qq.com/ios_sdk环境搭建/)配置 Universal Links、URL Scheme 和隐私授权。
- 此版本不支持部署目标低于 iOS 15.0 的应用；升级前请确认宿主应用的最低版本。
- Pod 将 SDK 的隐私清单打包到 `QQOpenSDKPrivacy.bundle`；该清单直接引用官方 XCFramework 中的文件。

SDK 下载及版本信息参见[QQ 互联官方文档](https://wiki.connect.qq.com/sdk下载/)。

通过 Git 标签安装时，需先将对应版本标签发布到 podspec 指定的远端仓库。
