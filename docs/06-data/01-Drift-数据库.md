# 6.1 Drift 数据库

[返回全书目录](../README.md) · [本章首页](README.md)

事实源：`lib/core/database/db.dart`、`lib/core/database/database.dart`、`build.yaml`。

## 库定义

- `AppDatabase extends _$AppDatabase`，`@DriftDatabase(tables: [...])`：23 张声明表（Users、Chats、ChatConversations、Friends、Groups、Circles、Emojis、Notification* 等）。
- 另有 `chat_message_medias` **不在** `tables` 列表里：由 `onCreate` / `onUpgrade` 的 `customStatement` 建，列含 `user_id / message_id / version / created_at` 与唯一约束。
- `part 'db.g.dart'`：唯一生成文件，由 `build.yaml` 的 `drift_dev` 目标生成（只覆盖 `db.dart` 与 `tables/**`）。禁止手改 `db.g.dart`。

## 版本与迁移（`schemaVersion => 3`）

- `onCreate`：`m.createAll()` + `_createChatMessageMediasTable()`。
- `onUpgrade`：`from < 2` 建 `chat_message_medias`；`from < 3` 建 `circles`。
- 改表必须同步：在 `tables/<域>/` 加表类 → 加入 `@DriftDatabase(tables:)` → 升 `schemaVersion` → 补 `onUpgrade` 分支 → 重新生成 `db.g.dart`。漏任一步会导致老用户升级丢表。
- `clearAllData()` 在事务里清空 `allTables` 并删 `chat_message_medias`（设置-清理数据用）。

## 按 userId 分库（`DatabaseManager`）

- `init(userId)`：先 `close()` 旧连接，再在 `getApplicationDocumentsDirectory()` 下按 `CachePathConfig.userDbRoot(userId)` 建目录（`lib/core/cache/config.dart`），打开 `database.db`，最后 `mediaManager.init(userId)`。
- `instance` 未初始化时抛 `StateError('Database not initialized. Call init(userId) first.')`；`currentUserId` 可读。
- `_initFuture` 去抖：并发 `init` 同一用户只执行一次；`close()` 清空实例与 userId。
- 连接：`LazyDatabase` + `NativeDatabase.createInBackground(file)`，`sqlite3.tempDirectory` 指向临时目录。

## 约束

- **禁止跨用户读写库文件**：不同 `userId` 物理分目录，`init` 必须在任何库访问之前（见 [1.2](../01-architecture/02-启动链路.md)）。
- 外部读写走 `core/database/services/`，不在页面写 Drift 查询（见 [6.2](02-数据与缓存落点.md)）。
- 切用户/登出要 `close()`，避免旧实例残留。
