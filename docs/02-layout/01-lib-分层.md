# 2.1 lib 分层

[返回全书目录](../README.md) · [本章首页](README.md)

`lib/` 一级目录（事实源：仓库实际结构，17 个 features、16 个 store、15 个 router/modules）：

| 层 | 职责 | 允许做什么 |
|---|---|---|
| `api/` | 出站 HTTP 声明：URL 字符串 + 请求方法 | 只声明调用；公参由 `common/request` 注入 |
| `app/` | 应用壳（`BeaverApp` + `MultiBlocProvider`） | 装配全局 Store |
| `common/` | 无业务公共能力：`config/`、`request/`、`websocket/`、`logger/`、`ua/` | 可被任意层依赖；不含业务逻辑 |
| `core/` | 业务无关基础设施：`business/`、`database/`、`datasync/`、`message/`、`cache/` | 消息/同步/存储的统一入口 |
| `di/` | get_it 注册：`injection.dart`、`modules.dart` 及三个子目录 | 注册与装配，不写业务流程 |
| `features/` | 页面与交互，17 个一级模块 | 页面、页面局部 Bloc、组件 |
| `router/` | 路由表、路径常量、守卫、15 个模块路由文件 | 路由声明与跳转控制 |
| `shared/` | UI 复用：`ui/`、`utils/`、`widgets/` | 通用组件与工具 |
| `store/` | 全局 Bloc，16 个模块 | 跨页面共享状态 |
| `theme/` | `colors.dart` | 颜色常量 |
| `types/` | 手写 DTO：`api/`、`business/`、`cache.dart`、`call.dart` | 数据结构与 JSON 转换 |

## 依赖方向的隐含约束

- `common/` 与 `core/` 不依赖 `features/`（从源码 import 看：它们是底层能力）。
- 页面通过 `getIt<T>()` 拿服务、通过 Bloc 拿状态，不直接 new 跨模块对象（见 [5.3](../05-state/03-依赖注入.md)）。
- 数据库外部访问只走 `core/database/services/`，`core/database/database.dart` 文件注释明确要求（见 [6.2](../06-data/02-数据与缓存落点.md)）。

## 注意

- `lib/features/home/main/main.dart`、`discover/main/main.dart`、`guide/main/main.dart`、`setting/main/main.dart` 是功能页入口，**不是应用入口**；真正入口是 `lib/main.dart`。
- 生成代码只有 `lib/core/database/db.g.dart`，不要手改。
