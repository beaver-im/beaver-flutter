# 4.2 API 层与 DTO

[返回全书目录](../README.md) · [本章首页](README.md)

## API 层（`lib/api/`）

17 个文件：`agent`、`auth`、`call`、`chat`、`circle`、`datasync`、`emoji`、`file`、`friend`、`group`、`index`、`moment`、`notification`、`oauth`、`update`、`user`、`workbench`。`index.dart` 聚合导出其中 15 个（`agent`、`oauth`、`update` 未在其 export 列表）。

- 职责：声明服务端路径字符串与 `httpClient.post/get` 调用；公参由拦截器注入，API 方法不重复拼。
- 路径示例：`lib/api/auth.dart` 的 `/beaver/api/account/auth_public/v1/phone_login`、`/beaver/api/account/auth/v1/logout`；`lib/api/datasync.dart` 的 `/beaver/api/datasync/sync/v1/get_sync_chat_messages` 等（见 [4.3](03-路由约定.md)）。
- 新增域才在 `lib/api/index.dart` 加 export；现有域加方法即可。

## DTO（`lib/types/api/`）

- 手写请求/响应类，不是生成物：如 `IChatSyncReq.toJson()`、`IMessageSender.fromJson()`。
- 与 `lib/api/` 的方法成对维护：改请求字段改 Req 类，改响应字段改 Res 类与 `fromJsonT`。
- 另有 `lib/types/business/` 与 `lib/types/cache.dart`、`call.dart`，承载非 HTTP 的结构。

## 约束

- 本项目**没有** protobuf / pb.dart / grpc 生成代码；全仓 `*.g.dart` 仅数据库一个。不要在本仓找或生成服务端契约（见 [1.3](../01-architecture/03-端边界.md)）。
- 服务端契约变更不会自动反映，字段对齐必须人工核对真实响应（见 [10.2](../10-workflow/02-验证矩阵.md) 的验证边界）。
- 不要绕过 `lib/api/` 在页面里直接调 `httpClient`：路径集中在此便于端间联调核对。
