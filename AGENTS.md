# Beaver Flutter：给协作者的入口

这不是全仓摘要。先读 [工程手册目录](docs/README.md)，按任务进入对应章，再核实局部源码。
源码、`pubspec.yaml`、`VERSION`、`scripts/` 与 [RUNBOOK.md](RUNBOOK.md) 是事实源；手册是全仓统一规范，不表示存量已全部达标。
工具是否自动加载本文件取决于编辑器；没有自动加载时请主动打开，不依赖永久记忆。

## 变更策略（只在这里写一次）

- 开源且不运营：目录、接口、模型可破坏性重构；改齐全部调用方，删除废弃路径，不双轨并行。
- **不可绕过**：版权头、日志中文 `text`、按 `userId` 分库与迁移版本、环境地址单一来源、他人改动与环境的授权边界。
- **产品需求、功能规格、路线图、任务流水账不写进本仓 `docs/`**；`docs/` 只放工程规范、架构与 ADR。
- **文档结构**：一章一目录；`README.md` 只做章首；正文在 `01-…md`（对应 `1.1`）。见 [docs/README.md](docs/README.md)。

## 不可漏掉的要求

1. 本项目是 **Flutter 客户端**，用 **FVM** 锁定 SDK（`.fvmrc`）；命令一律 `fvm flutter …`。版本以本机 `fvm` 安装为准，RUNBOOK 里的版本号只针对原开发机。
2. 环境由 `--dart-define=ENV=<dev|test|prod>` 注入（默认 `prod`）；地址只在 `lib/common/config/env.dart` 的 `_configs` 改，禁止在业务调用处硬编码域名或 WS 路径。
3. HTTP 只走 `lib/common/request/request.dart` 的全局 `httpClient`；`BaseResponse.isSuccess` 以 `code == 0` 为准；`source/version/timestamp/env/deviceId/platform/token/uuid` 由拦截器统一注入，调用方不要重复拼。
4. 本地库是 Drift，按 `userId` 分库（`DatabaseManager.init(userId)`）；`schemaVersion` 当前为 `3`，改表必须同步升版本与 `MigrationStrategy`，并让 `build.yaml` 重新生成 `db.g.dart`。禁止跨用户读写库文件。
5. 日志用 `Logger('module')` 在文件顶部定义实例：`text` 必须是中文短语、结构化变量进 `data`；禁止纯英文 `text`，禁止裸 `print`。见 [8 日志与诊断](docs/08-logging/)。
6. 所有 `lib/**/*.dart` 保留完整双语版权头（`SPDX-License-Identifier: Apache-2.0`）；新增文件用 `node scripts/add-copyright-header.mjs` 补齐，不要手改已有头。
7. 状态用 `flutter_bloc`、路由用 `go_router`、依赖注入用 `get_it`；加页面/状态/服务要挂到对应入口（`lib/router/modules/`、`lib/store/`、`lib/di/`），不要另起平行体系。
8. WS 连接与业务分发分层：`WsClient` 只管连接与心跳，`MessageManager` 负责“先同步后分发”；新增 `command` 在 `MessageManager._processMessage` 登记路由，不要在连接层处理业务。
9. 不擅自构建、运行、装依赖、改库、改版本或打包发布；这些操作有写入/环境成本，按任务授权执行。不读取/输出密钥、证书或真实凭据。不暂存、提交、推送、还原他人修改，除非明确授权。
10. 修改前看暂存、未暂存和未跟踪状态；发现并发修改先对照，不能覆盖。保留完整版权头。
11. 文档按需维护；未经请求不制造任务报告 md。新知识放对应章；进度在对话里交代；不写产品需求，不复制多套规则。

## 任务入口

| 任务 | 先读 |
|---|---|
| 不知道文件/目录在哪、这文件能不能改 | [工程目录](docs/directory.md) |
| 改启动顺序、环境变量、设备信息 | [3 配置与环境](docs/03-config/) |
| 加/改 HTTP 接口、DTO、请求头 | [4 网络与契约](docs/04-network/) |
| 加页面、改状态、改路由、注册服务 | [5 状态与路由](docs/05-state/) |
| 改表、数据库迁移、数据同步、缓存 | [6 数据与同步](docs/06-data/) |
| 改 WS、心跳、消息分发、通话 | [7 消息与实时](docs/07-realtime/) |
| 改日志格式、异常兜底 | [8 日志与诊断](docs/08-logging/) |
| 启动/打包脚本、签名、版本号 | [9 构建与发布](docs/09-build/) |
| 验证、评审、文档维护 | [10 实施与验证](docs/10-workflow/) |

普通任务先搜符号/路径 → 目标模块 → 必要调用方；不要默认扫完全仓。
跨域改造、端间联调可以扩大范围，但交代原因。检索避开 `.git`、构建产物、依赖缓存，不屏蔽自有源码。
