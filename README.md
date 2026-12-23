# Beaver IM Mobile (Flutter)

[![License](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)
[![Version](https://img.shields.io/badge/version-3.0.5-blue.svg)](VERSION)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-blue.svg)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.x-blue.svg)](https://dart.dev/)
[![QQ群](https://img.shields.io/badge/QQ群-1013328597%2B-blue.svg)](https://qm.qq.com/q/82rbf7QBzO)

海狸即时通讯移动端，基于 Flutter + Dart 构建，支持 Android / iOS / Web。

核心闭环独立可用：`beaver-flutter` 与 [beaver-server](https://github.com/beaver-im/beaver-server) 自身即构成完整的即时通讯闭环；`beaver-server-package/` 与 `beaver-desktop-package/` 均为独立可选的增值服务/能力包，不部署也不影响核心 IM 正常使用。

**当前版本：[3.0.5](VERSION)**（以仓库根目录 [`VERSION`](VERSION) 文件为准，与 `pubspec.yaml` 同步）

[English](README_EN.md) | [中文](README.md)

---

## 核心功能

- **用户认证**：注册、登录、密码找回
- **即时通讯**：私聊、群聊、文本、图片、表情
- **社交功能**：好友管理、二维码添加、好友备注
- **多媒体支持**：图片发送、文件传输、屏幕截图
- **多端同步**：与桌面端数据实时同步
- **实时通信**：WebSocket 长连接

## 技术栈

- **Flutter** 3.x - 跨平台 UI 框架
- **Dart** 3.x - 类型安全的编程语言
- **flutter_bloc** - 状态管理
- **Drift** - SQLite ORM
- **WebSocket** - 实时通信
- **getIt** - 依赖注入
- **go_router** - 路由管理

---

## 功能展示

### 聊天功能
<div align="center">
  <img src="./static/flutter/消息.jpg" width="200" alt="消息列表"/>
  <img src="./static/flutter/聊天-markdown.jpg" width="200" alt="Markdown 消息"/>
  <img src="./static/flutter/聊天-图片预览.jpg" width="200" alt="图片预览"/>
  <img src="./static/flutter/私聊-设置.jpg" width="200" alt="私聊设置"/>
  <img src="./static/flutter/表情-商店.jpg" width="200" alt="表情商店"/>
</div>

### 社交功能
<div align="center">
  <img src="./static/flutter/朋友.jpg" width="200" alt="好友列表"/>
  <img src="./static/flutter/好友-详情.jpg" width="200" alt="好友详情"/>
  <img src="./static/flutter/好友-新的朋友.jpg" width="200" alt="新的朋友"/>
  <img src="./static/flutter/添加朋友.jpg" width="200" alt="添加朋友"/>
  <img src="./static/flutter/搜索好友.jpg" width="200" alt="搜索好友"/>
</div>

### 群聊功能
<div align="center">
  <img src="./static/flutter/群聊-发起群聊.jpg" width="200" alt="创建群聊"/>
  <img src="./static/flutter/群聊-列表.jpg" width="200" alt="群聊列表"/>
  <img src="./static/flutter/群聊-群聊设置.jpg" width="200" alt="群聊设置"/>
</div>

### 朋友圈
<div align="center">
  <img src="./static/flutter/朋友圈-详情.jpg" width="200" alt="朋友圈详情"/>
  <img src="./static/flutter/朋友圈-回复.jpg" width="200" alt="朋友圈回复"/>
</div>

### 系统功能
<div align="center">
  <img src="./static/flutter/我的.jpg" width="200" alt="个人中心"/>
  <img src="./static/flutter/我的-二维码.jpg" width="200" alt="我的二维码"/>
  <img src="./static/flutter/基础-通用设置.jpg" width="200" alt="通用设置"/>
  <img src="./static/flutter/升级.jpg" width="200" alt="检查更新"/>
  <img src="./static/flutter/扫码.jpg" width="200" alt="扫码"/>
  <img src="./static/flutter/账号-登录.jpg" width="200" alt="登录"/>
</div>

---

## 快速开始

### 环境要求

- Flutter >= 3.0.0
- Dart >= 3.0.0
- Android SDK
- Xcode
- FVM (推荐用于 Flutter 版本管理)

---

## 相关项目

以下仓库均位于 GitHub `beaver-im` 组织。核心客户端与核心后端自身即完整闭环；`beaver-server-package/` 与 `beaver-desktop-package/` 均为独立可选的增值服务/能力包。

| 类别 | 项目 | 仓库地址 | 说明 |
|------|------|----------|------|
| 核心端 | beaver-flutter | [GitHub](https://github.com/beaver-im/beaver-flutter) | 移动端（Flutter，推荐，本仓库） |
| | beaver-desktop | [GitHub](https://github.com/beaver-im/beaver-desktop) | 桌面端核心（Electron） |
| | beaver-server | [GitHub](https://github.com/beaver-im/beaver-server) | 后端微服务核心仓（自身即完整闭环） |
| 周边门户 / SDK / 文档 | beaver-web-manager | [GitHub](https://github.com/beaver-im/beaver-web-manager) | 后台管理系统 |
| | beaver-web-open | [GitHub](https://github.com/beaver-im/beaver-web-open) | 开放平台门户 |
| | beaver-web-oauth | [GitHub](https://github.com/beaver-im/beaver-web-oauth) | OAuth 授权登录 |
| | beaver-sdk | [GitHub](https://github.com/beaver-im/beaver-sdk) | JS SDK & OpenClaw 插件 |
| | beaver-docs | [GitHub](https://github.com/beaver-im/beaver-docs) | 官方文档站点 |
| 可选服务端增值包 | beaver-server-package | [beaver-server-ai](https://github.com/beaver-im/beaver-server-ai) · [backend](https://github.com/beaver-im/beaver-server-backend) · [call](https://github.com/beaver-im/beaver-server-call) · [observability](https://github.com/beaver-im/beaver-server-observability) · [online](https://github.com/beaver-im/beaver-server-online) · [open](https://github.com/beaver-im/beaver-server-open) · [social](https://github.com/beaver-im/beaver-server-social) | 独立可选增值服务（不部署不影响核心 IM） |
| 可选桌面增值包 | beaver-desktop-package | [beaver-desktop-ai](https://github.com/beaver-im/beaver-desktop-ai) · [online](https://github.com/beaver-im/beaver-desktop-online) | 桌面端独立可选能力包 |

## 文档与帮助

- **详细文档**：[Beaver IM 文档](https://beaver-im.github.io/beaver-docs/)
- **视频教程**：[B站教程](https://www.bilibili.com/video/BV1HrrKYeEB4/)
- **体验包下载**：[海狸IM Android体验包](https://github.com/beaver-im/beaver-docs/releases/download/lastest/latest.apk)
- **QQ群**：
  - [1013328597](https://qm.qq.com/q/82rbf7QBzO) - 群一
  - [1044762885](https://qm.qq.com/q/82rbf7QBzO) - 群二
  - [1003121259](https://qm.qq.com/q/82rbf7QBzO) - 群三

## 贡献指南

欢迎通过 Issue 或 Pull Request 参与贡献。

1. Fork 本仓库
2. 创建特性分支 (`git checkout -b feature/my-change`)
3. 提交更改 (`git commit -m 'Describe your change'`)
4. 推送到分支 (`git push origin feature/my-change`)
5. 开启 Pull Request

## 支持项目

如果这个项目对你有帮助，欢迎给我们点一个 Star。

## 赞助支持

如果这个项目对你有帮助，欢迎请作者喝杯咖啡：

<div align="center">
  <img src="./static/sponsor/wechat.jpg" width="200" alt="微信赞助码"/>
  <img src="./static/sponsor/zhifubao.jpg" width="200" alt="支付宝赞助码"/>
</div>

## 开源协议与免责声明

本项目基于 [Apache-2.0](LICENSE) 协议开源，详见 [LICENSE](LICENSE)。

使用要点（摘要）：

- 闭源自用商用、二次开源均可免费，但须保留根目录 `LICENSE`，上线前端须有「关于」署名（基于海狸 IM + 仓库地址）
- 闭源交付第三方、去掉署名、对外 SaaS 收费等，请采购商业授权（书面合同）
- 无论是否付费，不得删除或篡改 `LICENSE`

完整免责与署名要求：[LEGAL.md](LEGAL.md)<br>
商业授权产品线与报价：[版权与商业授权](https://beaver-im.github.io/beaver-docs/community/license.html)<br>
联系：[751135385@qq.com](mailto:751135385@qq.com)

## Star 历史

[![Star History Chart](https://api.star-history.com/svg?repos=beaver-im/beaver-flutter&type=Date)](https://star-history.com/#beaver-im/beaver-flutter&Date)
