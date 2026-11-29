# 工程目录

[返回全书目录](README.md)

本页只回答"文件在哪、能不能改"。事实源是仓库真实目录与 `pubspec.yaml`；目录会随代码变化，新增/移动文件后同步改本页（2026-11-23 核对）。

## 小节

- 顶层
- lib 分层
- 平台与资源
- 脚本与文档
- 改动落点速查

## 顶层

| 路径 | 职责 | 改动注意 |
|---|---|---|
| `lib/` | Dart 源码主目录 | 见下节；所有 `.dart` 带完整版权头 |
| `android/` / `ios/` / `web/` | 三个平台工程（无 macos/windows/linux 目录） | 签名、版本号、权限在此；见 [9.2](09-build/02-打包与签名.md) |
| `assets/` | `images/`（14 子目录）、`icons/`（6 子目录）应用资源 | 新增资源必须在 `pubspec.yaml` 声明；`images/chat/` 存在重复声明，属存量 |
| `static/` | 仓库文档用静态图（`flutter/` 截图、`sponsor/` 赞助码） | 非应用资源，不进 `pubspec` |
| `scripts/` | 5 个脚本：3 个 run、1 个 build、1 个版权头 | 见[脚本与文档](#脚本与文档) |
| `pubspec.yaml` / `pubspec.lock` | 依赖与版本（`name: beaver`、`version: 2.1.0+1`、`sdk: ^3.11.1`） | 改依赖锁文件随之更新 |
| `build.yaml` | `drift_dev` 生成目标，仅指向 `lib/core/database/db.dart` 与 `tables/**` | 改表后重新生成 |
| `.fvmrc` / `.metadata` | FVM 锁定 `stable`；平台迁移元数据 | 见 [1.1](01-architecture/01-项目与工具链.md) |
| `VERSION` | `2.1.0`，打包进 assets，运行时由 `AppConfig` 读取 | 与 `pubspec version` 同步维护 |
| `README.md` / `README_EN.md` / `RUNBOOK.md` / `CONTRIBUTING.md` / `SECURITY.md` / `LEGAL.md` / `LICENSE` | 对外文档 | 启动/打包即时步骤以 `RUNBOOK.md` 为准 |

## lib 分层

| 路径 | 职责 | 典型内容 |
|---|---|---|
| `lib/main.dart` | 应用入口 | `runZonedGuarded` 内初始化 → `runApp` |
| `lib/app/` | 应用壳 | `app.dart`：`MultiBlocProvider` 装配全局 Store |
| `lib/api/` | 出站 HTTP 声明层（17 文件，含 `index.dart` 聚合） | `auth.dart`、`chat.dart`、`datasync.dart`…；路径字符串在此 |
| `lib/common/` | 无业务的公共能力 | `config/`（env、config）、`request/`（Dio）、`websocket/`、`logger/`、`ua/` |
| `lib/core/` | 业务无关的基础设施 | `business/`、`database/`、`datasync/`、`message/`、`cache/` |
| `lib/di/` | get_it 注册 | `injection.dart`、`modules.dart`、`business/`、`core/`、`features/` |
| `lib/features/` | 页面与交互（17 个一级模块） | `ai`、`auth`、`calls`、`chat`、`circle`、`common`、`contact`、`discover`、`emoji`、`group`、`guide`、`home`、`moment`、`oauth`、`setting`、`user`、`workbench` |
| `lib/router/` | 路由 | `router.dart`、`routes.dart`、`guards/`、`modules/`（15 个模块文件） |
| `lib/shared/` | UI 复用 | `ui/`、`utils/`、`widgets/` |
| `lib/store/` | 全局 Bloc（16 个模块） | `app`、`chat`、`message`、`ws`、`user`… |
| `lib/theme/` | 主题 | `colors.dart` |
| `lib/types/` | 手写 DTO | `api/`（请求响应类）、`business/`、`cache.dart`、`call.dart` |

> 名为 `main.dart` 的文件不止一个：`lib/features/home/main/main.dart`、`discover/main/main.dart`、`guide/main/main.dart`、`setting/main/main.dart` 是功能页入口，不是应用入口。

## 平台与资源

- `android/`：Gradle KTS 工程（`build.gradle.kts`、`settings.gradle.kts`、`gradle.properties`）。
- `ios/`：`Runner.xcodeproj` / `Runner.xcworkspace`、Flutter 插件注册、`RunnerTests/`（模板测试）。
- `web/`：`index.html`、`manifest.json`、`favicon.png`、`icons/`（存在但不作为主要发布目标）。
- 生成代码全仓仅 `lib/core/database/db.g.dart` 一个 `*.g.dart`；无 freezed、无 mock 生成。要改生成逻辑先看 [6.1](06-data/01-Drift-数据库.md)。

## 脚本与文档

| 脚本 | 作用 | 危险度 |
|---|---|---|
| `scripts/run-dev.bat` | `fvm flutter run`，指定小米设备 `454pukytzlrkp7bm`，`ENV=dev` | 低（换设备需改 `DEVICE_ID`） |
| `scripts/run-dev-pad.bat` | `fvm flutter run`，指定雷电模拟器 `emulator-5572`，`ENV=dev` | 低（端口随实例变化需改 `DEVICE_ID`） |
| `scripts/run-test.bat` | 自动选设备，`ENV=test` | 低 |
| `scripts/run-prod.bat` | 自动选设备，`ENV=prod` | 低（连生产服） |
| `scripts/build-apk-prod.bat` | `fvm flutter build apk --release --dart-define=ENV=prod` | 中（产出 release 包） |
| `scripts/add-copyright-header.mjs` | 给 `lib/**/*.dart` 批量加/更新双语版权头 | 中（批量写源码，见 [9.3](09-build/03-版权头脚本.md)） |
| `scripts/check-knowledge.mjs` | 文档只读校验 | 无（不写盘） |

`docs/` 结构：本页 + [glossary.md](glossary.md) 为参考页；`01-`～`11-` 为编号章，每章 `README.md` 章首 + `01-….md` 小节。现有根目录 Markdown 不迁进 `docs/`：`RUNBOOK.md` 是即时操作手册，`CONTRIBUTING.md` 面向外部贡献者。

## 改动落点速查

| 要改什么 | 去哪 |
|---|---|
| 服务器地址 / WS 路径 | `lib/common/config/env.dart` 的 `_configs` |
| HTTP 接口路径 / 请求 DTO | `lib/api/` + `lib/types/api/` |
| 请求公参 / token 注入 | `lib/common/request/request.dart` 拦截器 |
| 新页面 / 路由 | `lib/features/` + `lib/router/modules/` + `lib/router/routes.dart` |
| 全局状态 | `lib/store/` + `lib/app/app.dart` |
| 注册可注入服务 | `lib/di/` |
| 数据库表 / 迁移 | `lib/core/database/tables/` + `db.dart`（升 `schemaVersion`） |
| 同步模块 | `lib/core/datasync/` + `lib/api/datasync.dart` |
| WS 心跳 / 重连 | `lib/common/websocket/index.dart` |
| 消息 command 分发 | `lib/core/message/index.dart` |
| 日志格式 / 上报 | `lib/common/logger/index.dart` |
| 版本号 | `VERSION` + `pubspec.yaml` 的 `version` |
