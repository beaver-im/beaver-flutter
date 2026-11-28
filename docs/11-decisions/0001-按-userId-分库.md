# 11.1 按 userId 分库

[返回全书目录](../README.md) · [本章首页](README.md)

- 状态：已接受（既有实现）
- 日期：2026-11-23（记录日；代码先于本记录存在）
- 相关：[6.1 Drift 数据库](../06-data/01-Drift-数据库.md)、[1.2 启动链路](../01-architecture/02-启动链路.md)

## 背景

移动端支持多账号切换；`lib/main.dart` 启动时会从 `StorageUtil` 读 `userId` 决定是否初始化本地库。

## 决定

`DatabaseManager.init(userId)` 按 `userId` 在 `CachePathConfig.userDbRoot(userId)` 下各建一个 `database.db`（`lib/core/database/db.dart`）；切用户先 `close()` 旧实例，再打开目标用户的库。

## 理由

- 数据与账号物理隔离，切换/登出不串数据；
- 与 Desktop 端 DBManager 的按用户分库设计一致（`db.dart` 注释标注"与 PC db.ts 一致"）。

## 代价

- 任何库访问前必须先 `init(userId)`，否则 `instance` 抛 `StateError`；
- 升级迁移要对每个用户的库分别生效（`schemaVersion` + `MigrationStrategy`）。

## 复核

代码现状：`init` 有 `_initFuture` 去抖、`close()` 清实例、媒体缓存随 `init(userId)` 一起初始化。若改为共享库，需要同步改启动顺序、迁移策略与清数据逻辑——属于破坏性改动，不在本 ADR 授权范围。
