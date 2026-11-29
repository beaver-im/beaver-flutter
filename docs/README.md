# Beaver Flutter 工程手册

给人顺着读、给 AI 按任务查；不是每次全部读入的提示词。

**定位**：Flutter / Dart 移动端客户端；源码、`pubspec.yaml`、`VERSION` 与实际脚本是事实源，手册只写工程规范与架构。

## 文档结构标准（固定）

1. **一个目录 = 一章**，目录名带序号：`01-architecture/`、`02-layout/` …
2. **章入口固定为 `README.md`（章首）**：只写编号、一句话说明、小节目录；不要把小节正文堆进 README。
3. **小节 = 章目录下的正文文件**：`01-主题.md` 对应 `1.1`，文件内标题写 `# 1.1 主题`。
4. **再往下拆 = 再开子目录**：对应 `1.1.1`；子目录同样有入口 `README.md`。
5. **编号规则**：章 `1` → 小节 `1.1` → 子节 `1.1.1`。标题与目录名序号一致，便于查找。
6. **不要提前拆**：只有写长了或确有独立主题，才把小节升级成子目录。
7. **全书目录**：本页「目录」必须列出全部章与小节链接；增删小节时同步改本页与章首。

参考页（不算章）：[directory.md](directory.md) 工程目录、[glossary.md](glossary.md) 术语。

变更策略见 [AGENTS.md](../AGENTS.md)。启动/打包的即时操作见根目录 [RUNBOOK.md](../RUNBOOK.md)；产品需求 / 流水账不进 `docs/`。

## 怎么读

- 找文件 → [工程目录](directory.md)
- 第一次 → [术语](glossary.md) → `1`–`4`、`8` → 负责模块
- 加接口 / 改网络 → `4`；加页面 / 改状态 → `5`；改库 / 同步 → `6`；改 WS → `7`

## 目录

### 参考
- [工程目录](directory.md)
- [术语](glossary.md)

### 章与小节

1. [架构与工具链](01-architecture/)
   - [1.1 项目与工具链](01-architecture/01-项目与工具链.md)
   - [1.2 启动链路](01-architecture/02-启动链路.md)
   - [1.3 端边界](01-architecture/03-端边界.md)

2. [目录与命名](02-layout/)
   - [2.1 lib 分层](02-layout/01-lib-分层.md)
   - [2.2 改动落点](02-layout/02-改动落点.md)
   - [2.3 命名与版权](02-layout/03-命名与版权.md)

3. [配置与环境](03-config/)
   - [3.1 环境与地址](03-config/01-环境与地址.md)
   - [3.2 设备信息与公参](03-config/02-设备信息与公参.md)

4. [网络与契约](04-network/)
   - [4.1 HTTP 客户端](04-network/01-HTTP-客户端.md)
   - [4.2 API 层与 DTO](04-network/02-API-层与-DTO.md)
   - [4.3 路由约定](04-network/03-路由约定.md)

5. [状态与路由](05-state/)
   - [5.1 Bloc 与 Store](05-state/01-Bloc-与-Store.md)
   - [5.2 go_router 与守卫](05-state/02-go_router-与守卫.md)
   - [5.3 依赖注入](05-state/03-依赖注入.md)

6. [数据与同步](06-data/)
   - [6.1 Drift 数据库](06-data/01-Drift-数据库.md)
   - [6.2 数据与缓存落点](06-data/02-数据与缓存落点.md)
   - [6.3 数据同步](06-data/03-数据同步.md)

7. [消息与实时](07-realtime/)
   - [7.1 WS 连接](07-realtime/01-WS-连接.md)
   - [7.2 消息分发](07-realtime/02-消息分发.md)
   - [7.3 通话](07-realtime/03-通话.md)

8. [日志与诊断](08-logging/)
   - [8.1 日志规范](08-logging/01-日志规范.md)
   - [8.2 异常兜底与路由追踪](08-logging/02-异常兜底与路由追踪.md)

9. [构建与发布](09-build/)
   - [9.1 启动脚本](09-build/01-启动脚本.md)
   - [9.2 打包与签名](09-build/02-打包与签名.md)
   - [9.3 版权头脚本](09-build/03-版权头脚本.md)

10. [实施与验证](10-workflow/)
    - [10.1 任务顺序](10-workflow/01-任务顺序.md)
    - [10.2 验证矩阵](10-workflow/02-验证矩阵.md)
    - [10.3 文档维护](10-workflow/03-文档维护.md)

11. [决策记录](11-decisions/)
    - [0001　按 userId 分库](11-decisions/0001-按-userId-分库.md)
    - [0002　日志 text 中文与结构化 data](11-decisions/0002-日志-text-中文与结构化-data.md)

12. [多端适配](12-多端适配/)
    - [12.1 窗口形态与断点](12-多端适配/01-窗口形态与断点.md)
    - [12.2 工作区导航与状态](12-多端适配/02-工作区导航与状态.md)
    - [12.3 页面复用与验证](12-多端适配/03-页面复用与验证.md)

## 仓库布局

```text
docs/
  README.md                 全书入口：结构标准 + 完整目录（章与小节）
  directory.md / glossary.md  参考（无序号）
  01-architecture/
    README.md               章首
    01-….md                 小节正文（1.1）
  …
  knowledge-checks.json
```

校验：`node scripts/check-knowledge.mjs`（纯只读：只校验链接、路径与章节顺序，不编译、不测试、不联网）。
