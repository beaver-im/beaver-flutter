# 11.2 日志 text 中文与结构化 data

[返回全书目录](../README.md) · [本章首页](README.md)

- 状态：已接受（既有约定，代码实现基本一致）
- 日期：2026-11-23（记录日；约定先于本记录存在）
- 相关：[8.1 日志规范](../08-logging/01-日志规范.md)、[3.2 设备信息与公参](../03-config/02-设备信息与公参.md)

## 背景

`lib/common/logger/index.dart` 对标 Desktop 端 Logger，云端上报字段与 PC 完全一致，便于同一后台聚合检索。调用方需要既能读文案，又能按结构化字段过滤。

## 决定

调用方传入的 `Map` 里：`text` 用**中文短语**描述事件，不允许纯英文；业务变量统一放 `data`。模块级 logger 在文件顶部定义 `final _logger = Logger('模块名')`。`Logger.formatLog()` 负责把 `user_id / device_id / platform / version / timestamp` 等公共字段补齐，调用方不手写。

## 理由

- 中文 `text` 便于人工排障时直接读日志；
- 结构化 `data` 便于后台按字段检索、聚合；
- 公共字段统一注入避免各文件重复拼、口径漂移。

## 代价

- 新增日志要遵守文案语言与字段分层，不能图省事把变量拼进 `text`；
- `Logger` 未初始化时取 `AppConfig` 字段会静默降级为空串，排障要注意时序。

## 复核

抽样核对 `main.dart`、`request.dart`、`websocket/index.dart`、`core/message/index.dart`、`router.dart`：日志 `text` 均为中文，`error/stack/url/code` 等进 `data`。本 ADR 记录的是既有约定，不是新规范；如需改变语言策略，应连带上报字段口径与 Desktop 端一起评估。
