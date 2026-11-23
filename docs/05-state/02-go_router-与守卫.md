# 5.2 go_router 与守卫

[返回全书目录](../README.md) · [本章首页](README.md)

## 路由表（事实源：`lib/router/router.dart`）

- `appRouter = GoRouter(...)`：`navigatorKey = rootNavigatorKey`、`initialLocation = AppRoutes.login`、`observers = [routeLogger]`。
- `redirect` 统一委托 `AuthGuard.redirect(context, state)`。
- `routes` 由基础路由 `/`、`lib/router/modules/` 的 15 个模块路由函数（`authRoutes()`、`chatRoutes()` … `oauthRoutes()`）展开，另有深链 `/share/:type/:id`（按 `type` 转发到圈子/群组加入页）。
- 路径常量集中在 `lib/router/routes.dart` 的 `AppRoutes`。

## 登录守卫（`lib/router/guards/auth_guard.dart`）

- 登录条件：`StorageUtil` 的 `token` 与 `userId` **都非空**；缺一按未登录处理。
- 已登录访问登录/注册页 → 跳首页 `AppRoutes.root`。
- 未登录访问需认证页（排除 login/register/forgotPassword）→ 跳登录页；期间暂存 `sceneId`（OAuth 确认页）或 `circleId`（圈子分享深链），登录后继续。
- 未命中任何分支返回 `null`（放行）。

## 导航追踪

`RouteLogger extends NavigatorObserver` 记录 `didPush/didPop/didReplace`，写入 `Logger('router')` 的中文 `text`「页面入栈/出栈/替换」与 `route/path/from/to` 结构化字段（见 [8.2](../08-logging/02-异常兜底与路由追踪.md)）。

## 约束

- 新页面路由要在 `routes.dart` 加常量 + 对应 `router/modules/<模块>.dart` 加 `GoRoute`，不要直接在 `router.dart` 堆路由。
- 登录态判断以 `StorageUtil` 为准，不要用 Bloc 内存状态替代（见 [5.1](01-Bloc-与-Store.md)）。
- 改守卫后验证深链与未登录跳转两条路径（见 [10.2](../10-workflow/02-验证矩阵.md)）。
