# 术语

[返回全书目录](README.md)

本表只收**跨章高频且易混淆**的名词，同一术语只在这里定义一次；各章用链接指回。事实源仍是源码与 `pubspec.yaml`，表格与源码冲突时以源码为准并同任务修正（2026-11-23 核对）。

## 小节

- 工具链
- 网络与同步
- 状态与消息
- 数据与构建

## 工具链

| 术语 | 定义 | 易混淆点 |
|---|---|---|
| FVM | Flutter 版本管理工具；`.fvmrc` 写 `stable`，命令前缀一律 `fvm flutter …` | `stable` 是通道不是固定版本；RUNBOOK 里"3.47.7 / Dart 3.13.5"是原开发机实际值，换机器以本机为准 |
| `ENV` | `String.fromEnvironment('ENV', defaultValue: 'prod')`，由 `--dart-define=ENV=<dev|test|prod>` 注入 | 不写 `--dart-define` 就是 prod，不是 dev |
| `AppConfig` / `currentEnvConfig` | `AppConfig.init()` 把 `ENV` 字符串映射到 `Env` 枚举；环境地址由 `lib/common/config/env.dart` 的 `_configs` 提供 | `AppConfig.env` 是字符串，`currentEnv` 是枚举，别混用 |
| `source` | 请求头与日志里的客户端标识，`AppConfig.source = 'beaver-flutter'` | 与 `project_name`（日志上报固定值）、`platform`（ios/android）是三个不同字段 |

## 网络与同步

| 术语 | 定义 | 易混淆点 |
|---|---|---|
| `httpClient` / `HttpClient` | `lib/common/request/request.dart` 的全局 Dio 封装实例与类；`post`/`get` 统一返回 `BaseResponse<T>` | 不要另建 Dio 实例；日志上报刻意用独立 Dio，避免递归 |
| `BaseResponse` / `code == 0` | 响应包 `code/msg/result`；`isSuccess` 仅当 `code == 0` | 网络异常在 `catch` 里被包成 `code: 500`，不是抛异常给调用方 |
| 请求公参 | 拦截器注入 `source/version/timestamp/env/deviceId/platform/token/uuid`，`token` 仅登录态存在时加 | `uuid` 每请求新生成；`updateToken()` 另写 `Authorization: Bearer`，与 `token` 头并存，不是替代 |
| `WsClient` / `WsConnectionManager` | 前者只管连接、心跳、控制帧；后者协调生命周期并接 `MessageManager` | 业务 command 不在 `WsClient` 处理；`connectWithToken` 会先断开旧连接 |
| 心跳三件套 | `WsClient` 心跳 30s、PONG 超时 15s、断线 5s 后重连；服务端 401 触发自动登出并停止重连 | `PING` 按 `WsMessage` 结构带 `content`，`PONG` 是扁平 `WsControlFrame`，两种结构不同 |
| `datasync` / `DataSyncManager` | 全仓 `syncManager` 单例，`autoSync()` 按用户→聊天→好友→群→圈子→表情→通知顺序同步 | 后台同步 60s 内去重且不发 UI 状态；它不是业务层，是拉取落库协调层 |

## 状态与消息

| 术语 | 定义 | 易混淆点 |
|---|---|---|
| Bloc / Store | `lib/store/` 放全局 Bloc（16 个模块），`lib/features/*/bloc/` 放页面局部 Bloc；`MultiBlocProvider` 在 `app.dart` 装配 | "全局 Store"不是新的状态框架，就是 Bloc 的集中注册 |
| `go_router` / `AuthGuard` | `appRouter` 在 `router.dart` 统一定义，`redirect` 交给 `AuthGuard`；模块路由在 `router/modules/` 拼装 | 登录判断看 `StorageUtil` 的 `token` + `userId` 两个键，缺一即未登录 |
| `getIt` / `configureDependencies()` | `main.dart` 启动时调用，注册 `di/modules.dart` 的各模块与 `DataSyncManager` | `getIt` 是全局单例容器；注册顺序在初始化前完成 |
| `MessageManager` | `core/message/index.dart` 的消息总线：先等全量同步完成，再按队列顺序派发 | "同步优先"是它的核心约束：同步期间消息入队不处理 |
| `command` | WS 消息顶层键，如 `CHAT_MESSAGE`、`FRIEND_OPERATION`、`CALL`；控制帧另有 `PING/PONG/ACK` | 控制帧在 `WsClient` 内消费，业务 `command` 才交给 `MessageManager` |
| receiver / router | `core/message/receivers/<域>/` 下的具体处理器，由 `MessageManager` 按 `command` 路由 | `PING`/`HEARTBEAT` 等空分支不是"待实现"，是明确忽略 |

## 数据与构建

| 术语 | 定义 | 易混淆点 |
|---|---|---|
| `DatabaseManager` / `AppDatabase` | 前者按 `userId` 打开/切换库文件，后者是 Drift 库定义（23 张声明表 + 1 张自定义表） | 库按用户隔离，`init(userId)` 必须先于任何读写；`instance` 未初始化会抛 `StateError` |
| `schemaVersion` / `MigrationStrategy` | `db.dart` 当前版本 `3`；`onCreate` 建全部表 + `chat_message_medias`，`onUpgrade` 按 `from` 分流 | 改表不改版本不会触发迁移；`chat_message_medias` 是 `customStatement` 建的，不在 `@DriftDatabase(tables:)` 里 |
| `tables/` / `services/` | `core/database/tables/` 定义表结构，`services/` 封装读写；`database.dart` 要求外部只用 services 层 | 不要在页面直接写 Drift 查询 |
| 版权头 | `lib/**/*.dart` 顶部中英双语 Apache-2.0 声明；由 `add-copyright-header.mjs` 注入 | 生成文件（`*.g.dart` 等）跳过；`SPDX-License-Identifier: Apache-2.0` 用于脚本识别，不要手删 |
| `VERSION` / `pubspec version` | 前者 `2.1.0` 打包进 assets 供运行时显示，后者 `2.1.0+1` 含构建号 | 两处都要维护；`AppConfig` 优先读打包的 `VERSION`，失败才回退 `PackageInfo` |
| `updateAppId` | `AppConfig` 里的升级服务应用 ID，与后台种子及 Desktop 端一致 | 是升级服务的标识，不是客户端版本或 `source` |

新术语先在对应主章节写清语义，再回填本表；不要在这里复制整段规则。
