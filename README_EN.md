# 🦫 Beaver IM - Mobile Instant Messaging Client

[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Version](https://img.shields.io/badge/version-3.0.4-blue.svg)](VERSION)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-blue.svg)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.x-blue.svg)](https://dart.dev/)
[![QQ Groups](https://img.shields.io/badge/QQ_Groups-1013328597%2B-blue.svg)](https://qm.qq.com/q/82rbf7QBzO)

> 🚀 **Modern Mobile Instant Messaging Application** - Built with Flutter + Dart, providing a complete, self-contained core IM mobile experience for Android/iOS/Web.
>
> **Core Closed Loop**: `beaver-flutter` paired with [beaver-server](https://github.com/beaver-im/beaver-server) forms a complete IM closed loop. `beaver-server-package/` and `beaver-desktop-package/` are **independent, optional value-added services / capability packs**—core IM works normally without them.

**Current Version: [3.0.4](VERSION)** (see [`VERSION`](VERSION) at repository root, synced with `pubspec.yaml`)

[English](README_EN.md) | [中文](README.md)

---

## ✨ Core Features

- 🔐 User authentication (registration, login, password recovery)
- 💬 Instant messaging (private chat, group chat, text, images, emojis)
- 👥 Social features (friend management, QR code adding, friend notes)
- 🖼️ Multimedia support (image sending, file transfer, screenshot sharing)
- 📱 Multi-platform sync (real-time data sync between mobile and desktop)
- 🔄 Real-time communication (WebSocket long connection)

## 🛠️ Technology Stack

- **Flutter** 3.x - Cross-platform UI framework
- **Dart** 3.x - Type-safe programming language
- **flutter_bloc** - State management
- **Drift** - SQLite ORM
- **WebSocket** - Real-time communication
- **getIt** - Dependency injection
- **go_router** - Route management

---

## 📱 Screenshots

### 💬 Chat Features
<div align="center">
  <img src="./static/flutter/消息.jpg" width="200" alt="Message List"/>
  <img src="./static/flutter/聊天-markdown.jpg" width="200" alt="Markdown Message"/>
  <img src="./static/flutter/聊天-图片预览.jpg" width="200" alt="Image Preview"/>
  <img src="./static/flutter/私聊-设置.jpg" width="200" alt="Private Chat Settings"/>
  <img src="./static/flutter/表情-商店.jpg" width="200" alt="Emoji Store"/>
</div>

### 👥 Social Features
<div align="center">
  <img src="./static/flutter/朋友.jpg" width="200" alt="Friend List"/>
  <img src="./static/flutter/好友-详情.jpg" width="200" alt="Friend Profile"/>
  <img src="./static/flutter/好友-新的朋友.jpg" width="200" alt="New Friends"/>
  <img src="./static/flutter/添加朋友.jpg" width="200" alt="Add Friend"/>
  <img src="./static/flutter/搜索好友.jpg" width="200" alt="Search Friend"/>
</div>

### 👥 Group Features
<div align="center">
  <img src="./static/flutter/群聊-发起群聊.jpg" width="200" alt="Create Group"/>
  <img src="./static/flutter/群聊-列表.jpg" width="200" alt="Group List"/>
  <img src="./static/flutter/群聊-群聊设置.jpg" width="200" alt="Group Settings"/>
</div>

### 🌐 Moments
<div align="center">
  <img src="./static/flutter/朋友圈-详情.jpg" width="200" alt="Moment Detail"/>
  <img src="./static/flutter/朋友圈-回复.jpg" width="200" alt="Moment Reply"/>
</div>

### ⚙️ System Features
<div align="center">
  <img src="./static/flutter/我的.jpg" width="200" alt="Profile Page"/>
  <img src="./static/flutter/我的-二维码.jpg" width="200" alt="My QR Code"/>
  <img src="./static/flutter/基础-通用设置.jpg" width="200" alt="General Settings"/>
  <img src="./static/flutter/升级.jpg" width="200" alt="Check Update"/>
  <img src="./static/flutter/扫码.jpg" width="200" alt="Scan"/>
  <img src="./static/flutter/账号-登录.jpg" width="200" alt="Login"/>
</div>

---

---

## 🚀 Quick Start

### System Requirements

- Flutter >= 3.0.0
- Dart >= 3.0.0
- Android SDK (for Android development)
- Xcode (for iOS development, macOS only)
- FVM (recommended for Flutter version management)

---

## 🔗 Related Projects

All repositories live under the GitHub `beaver-im` organization. **Core clients and `beaver-server` form a complete IM closed loop**; `beaver-server-package/` and `beaver-desktop-package/` are **independent, optional value-added services / capability packs**.

| Group | Project | Repository | Description |
|-------|---------|------------|-------------|
| **Core** | beaver-flutter | [GitHub](https://github.com/beaver-im/beaver-flutter) | Mobile (Flutter, recommended, this repo) |
| | beaver-desktop | [GitHub](https://github.com/beaver-im/beaver-desktop) | Desktop core (Electron) |
| | beaver-server | [GitHub](https://github.com/beaver-im/beaver-server) | Core backend microservices (self-contained closed loop) |
| **Portals / SDK / Docs** | beaver-manager | [GitHub](https://github.com/beaver-im/beaver-manager) | Admin management system |
| | beaver-open | [GitHub](https://github.com/beaver-im/beaver-open) | Open platform web portal |
| | beaver-oauth | [GitHub](https://github.com/beaver-im/beaver-oauth) | OAuth authorization portal |
| | beaver-sdk | [GitHub](https://github.com/beaver-im/beaver-sdk) | JS SDK & OpenClaw adapter |
| | beaver-docs | [GitHub](https://github.com/beaver-im/beaver-docs) | Official documentation site |
| **Optional Server Add-ons** | beaver-server-package | [beaver-server-ai](https://github.com/beaver-im/beaver-server-ai) · [backend](https://github.com/beaver-im/beaver-server-backend) · [call](https://github.com/beaver-im/beaver-server-call) · [observability](https://github.com/beaver-im/beaver-server-observability) · [online](https://github.com/beaver-im/beaver-server-online) · [open](https://github.com/beaver-im/beaver-server-open) · [social](https://github.com/beaver-im/beaver-server-social) | Optional standalone services (core IM works without them) |
| **Optional Desktop Packs** | beaver-desktop-package | [beaver-desktop-ai](https://github.com/beaver-im/beaver-desktop-ai) · [online](https://github.com/beaver-im/beaver-desktop-online) | Optional desktop capability packs |

## 📚 Documentation & Help

- 📖 **Detailed Documentation**: [Beaver IM Docs](https://wsrh8888.github.io/beaver-docs/)
- 🎥 **Video Tutorial**: [Bilibili Tutorial](https://www.bilibili.com/video/BV1HrrKYeEB4/)
- 📱 **Experience Package Download**: [Beaver IM Android Experience Package](https://github.com/wsrh8888/beaver-docs/releases/download/lastest/latest.apk)
- 💬 **QQ Groups**:
  - [1013328597](https://qm.qq.com/q/82rbf7QBzO) - Group 1
  - [1044762885](https://qm.qq.com/q/82rbf7QBzO) - Group 2
  - [1003121259](https://qm.qq.com/q/82rbf7QBzO) - Group 3

## 🤝 Contributing

We welcome all forms of contributions!

1. Fork this repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## ⭐ Support Project

If this project helps you, please give us a ⭐ Star!

## ☕ Buy Me a Coffee

If this project helps you, welcome to buy me a coffee ☕

<div align="center">
  <img src="./static/sponsor/wechat.jpg" width="200" alt="WeChat Sponsor Code"/>
  <img src="./static/sponsor/zhifubao.jpg" width="200" alt="Alipay Sponsor Code"/>
</div>

## 📄 License & Legal Disclaimer

This project is licensed under the [MIT License](LICENSE) — see [LICENSE](LICENSE).

**Summary:**

- Closed-source self-use and re-open-sourcing derivatives are free if you keep the root `LICENSE` and show About attribution when deployed (Based on Beaver IM + repo link)
- Closed-source delivery to third parties, removing About, or running a paid IM SaaS requires a commercial license (written contract)
- **Do not delete or alter `LICENSE`**, whether paid or free

Full disclaimer & attribution: [LEGAL.md](LEGAL.md)  
Commercial product lines & pricing: [Copyright & Commercial Licensing](https://wsrh8888.github.io/beaver-docs/community/license.html)  
Contact: [751135385@qq.com](mailto:751135385@qq.com)

## ⭐ Star History

[![Star History Chart](https://api.star-history.com/svg?repos=beaver-im/beaver-flutter&type=Date)](https://star-history.com/#beaver-im/beaver-flutter&Date)

---

<div align="center">
  <strong>Made with ❤️ by Beaver IM Team</strong><br>
  <em>Enterprise Instant Messaging Platform</em>
</div>
