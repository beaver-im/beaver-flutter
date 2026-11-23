# 5.1 Bloc 与 Store

[返回全书目录](../README.md) · [本章首页](README.md)

## 两级 Bloc

- **全局 Store**：`lib/store/` 下 16 个模块目录（`ai`、`app`、`call`、`chat`、`circle`、`contact`、`emoji`、`friend`、`group`、`message`、`message_media`、`notification`、`update`、`user`、`voice`、`ws`）。每个模块通常是 `bloc / event / state` 三文件结构。
- **页面局部 Bloc**：`lib/features/<模块>/<页面>/bloc/`，如 `auth/login/bloc/`、`discover/main/bloc/`。页面级状态放这里，不上提到全局。

## 装配（事实源：`lib/app/app.dart`）

`BeaverApp` 用 `MultiBlocProvider` 注册全局 Store。新增全局状态时，除了建 `lib/store/<模块>/`，还要在 `app.dart` 的 provider 列表里加入，否则页面 `context.read/watch` 取不到。

## 与启动的关系

- `main.dart` 里 `getIt<AppStore>().initApp()` 负责初始化全局 Store 的内存数据（见 [1.2](../01-architecture/02-启动链路.md)）。
- `WsStore` 由 `MessageManager` 在连接各阶段更新状态（`setConnecting/Connected/Disconnected/Syncing`，见 [7.2](../07-realtime/02-消息分发.md)）。
- `AuthGuard` 的登录判断读 `StorageUtil` 而非 Store（见 [5.2](02-go_router-与守卫.md)）；不要把登录态只放内存。

## 约束

- 跨页面共享状态才进 `lib/store/`；只在本页面用的状态留在 `features/*/bloc/`。
- 依赖业务服务用 `getIt<T>()`（见 [5.3](03-依赖注入.md)），不要 new 重复实例。
- 状态变更要落到 UI 的常规 Bloc 流程，不要在 Bloc 外直接改 state 字段。
