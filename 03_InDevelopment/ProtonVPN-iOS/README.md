# Proton VPN iOS 客户端源码

本目录收录 [ProtonVPN/ios-mac-app 的 d851e0f 版本](https://github.com/ProtonVPN/ios-mac-app/tree/d851e0fd1bad01a103d65bf816f2acc99115ff35)。[版本文件](apps/ios/Version.xcconfig) 标记的 iOS 版本为 8.0.0。本目录与上一级的 [VPN 模拟应用](../VPN/) 各自独立，两者没有建立构建依赖。

## 阅读入口

| 要查看的部分 | 路径 |
| --- | --- |
| Xcode 工作区与 iOS 工程 | [ProtonVPN.xcworkspace](ProtonVPN.xcworkspace/) · [iOS.xcodeproj](apps/ios/iOS.xcodeproj/) |
| 应用入口与功能组合 | [ProtonVPN](apps/ios/ProtonVPN/) · [ios_app](libraries/Features/ios_app/) |
| 首页、国家列表和设置 | [Home](libraries/Features/Home/) · [Countries](libraries/Features/Countries/) · [Settings](libraries/Features/Settings/) |
| 连接逻辑与隧道扩展 | [Connection](libraries/Shared/Connection/) · [NEProviders](libraries/Core/NEProviders/) · [ProTUN-Extension-Mobile](apps/ios/ProTUN-Extension-Mobile/) |
| 桌面小组件 | [ConnectWidget](apps/ios/ConnectWidget/) |
| 单元测试与 UI 测试 | [ProtonVPNTests](apps/ios/ProtonVPNTests/) · [ProtonVPNUITests](apps/ios/ProtonVPNUITests/) |

## 构建前须知

本次收录供源码阅读和对照。单独克隆本仓库不足以构建或运行 Proton VPN。

- 上游将三个外部依赖存为 Git 子模块。本目录记录了[原始提交和公开来源](external/README.md)，未内嵌子模块内容。SwiftPM 的第三方版本见 [Package.resolved](ProtonVPN.xcworkspace/xcshareddata/swiftpm/Package.resolved)。
- 上游的 [WidgetIntents 清单](libraries/Shared/WidgetIntents/Package.swift) 引用 `../Strings`，该版本的实际包位于 [libraries/Foundations/Strings](libraries/Foundations/Strings/)。如需尝试构建，请先核对该路径。
- 上游另行管理构建常量和签名。这里只含[常量示例](apps/ios/ProtonVPN/ObfuscatedConstants.example.swift)。请勿提交真实凭据、签名文件或私有配置。完整工程要求见[上游说明](https://github.com/ProtonVPN/ios-mac-app/blob/d851e0fd1bad01a103d65bf816f2acc99115ff35/README.md)。

## 许可及改动

Copyright (c) 2025 Proton Technologies AG

本目录中的 Proton VPN 源码及随附改动按 [GNU GPL 第 3 版](LICENSE) 提供，不提供任何担保。保留各文件的原始版权与许可声明。

2027-01-01 从上游 Apple 工程选取 iOS 应用、扩展、测试、示例和共享包。保留共享包内的跨平台代码与资源，排除 macOS 和 tvOS 独立应用、专属包及发布工具。调整工作区引用和忽略规则，新增本说明及外部依赖说明。Swift 文件和 iOS 工程文件保持上游原文。
