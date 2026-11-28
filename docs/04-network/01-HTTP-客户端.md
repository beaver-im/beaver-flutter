# 4.1 HTTP 客户端

[返回全书目录](../README.md) · [本章首页](README.md)

事实源：`lib/common/request/request.dart`。

## 结构

- `HttpClient`：封装一个 Dio，`BaseOptions` 设 `baseUrl`（默认空串）、`connectTimeout/receiveTimeout = 50s`、`Content-Type: application/json;charset=UTF-8`。
- `httpClient`：全局唯一实例，业务一律复用，不要另建 Dio。
- `BaseResponse<T>`：`code / msg / result`，`BaseResponse.fromJson` 里 `code` 缺省为 `0`；`isSuccess => code == 0`。

## 请求方法

`post<T>(url, {data, fromJsonT, queryParameters, headers})` 与 `get<T>(url, {fromJsonT, queryParameters, headers})`：都返回 `Future<BaseResponse<T>>`；`catch` 到异常时返回 `code: 500, msg: '网络请求失败: $e'`，**不向调用方抛**。调用方用 `isSuccess` 判断，不要假设异常会被抛出。

## 三个拦截器回调

| 回调 | 行为 |
|---|---|
| `onRequest` | 注入 8 个公参头（见 [3.2](../03-config/02-设备信息与公参.md)） |
| `onResponse` | `code == 0` 记 info「接口成功」，否则记 warn「状态码异常」；FormData 请求体打 `[FormData]` 避免 jsonEncode 失败 |
| `onError` | 记 error「接口异常」，含 url/method/error/响应数据；不吞错误，交 `handler.next(error)` |

日志文案为中文 `text`、结构化字段进 `data`（见 [8.1](../08-logging/01-日志规范.md)）。

## 约束

- `updateToken(token)` 写 `Authorization: Bearer`，`setBaseUrl()` 改 base；二者与请求拦截器注入的 `token` 头并存。
- 日志上报刻意用**独立 Dio**（`lib/common/logger/index.dart`），不走本拦截器，避免日志请求再次触发 `Logger` 递归。
- `fromJsonT` 负责 `result` 的反序列化；DTO 在 `lib/types/api/`（见 [4.2](02-API-层与-DTO.md)）。
