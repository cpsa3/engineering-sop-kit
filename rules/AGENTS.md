---
trigger: always_on
description: Global routing and closed-loop SOP guardrails for engineering-sop-kit across enabled projects.
---

# Engineering SOP Kit Active Rules

仅当工作区存在 `.sop-profile.yaml`（已接入 `engineering-sop-kit`），或在空仓库发起 **0→1 新建工程**、或用户明确要求按 SOP 执行时，激活 `sop-navigator` 并按阶段渐进读取对应 `sop-*` Skill（**严禁在未接入 `.sop-profile.yaml` 的存量项目或轻量 Demo 中强行套用重流程**；例外：`sop-mr-release-audit` 为零接入只读审阅 Skill，可在任意存量 Git 仓库按需独立触发上线前 MR/分支准入审计）：

1. **统一三档路由、文档分层与模板本地优先覆盖**：激活 `sop-navigator`。`0→1` 立项/重大重构走 `sop-prd-and-arch`（L1/L2）；已有基线的小增量改动（`0 DDL ＋ 复用既有鉴权/网关/签名基建 ＋ <= 8 核心文件 / < 600 行`，且非破坏性公开 API / 核心计费或状态机重构 / 无幂等外部写操作）直接走 `Express-Track`（`spec-express.md` 三合一短文档 `<= 200` 行，经研发+QA 并行审阅后**单次拍板直通分支 TDD**）；其余标准/高合规迭代走 `sop-spec-and-review`（`Lite`/`Full`）→ `sop-plan-and-qa-matrix`。方案/计划首屏置顶 `30秒人类拍板摘要卡`，已有上游说明书时仅引路径 ＋ 写 Delta 差异表（大段报文收 `<details>` 折叠），测试矩阵对同构枚举/错误码推行**参数化折叠**。接入新项目仅需 `.sop-profile.yaml` ＋ 薄版根目录 `AGENTS.md` ＋ `1` 行 `@AGENTS.md` 的 `CLAUDE.md`，**严禁把通用 SOP 抄进项目文档**；业务与设计 Markdown 统一 `YYYY-MM-DD-中文名.md` 归档于 `docs/{design,phases,testing,guides,reports,assets,data}`，`docs/templates/` 按**单文件本地优先**覆盖。
2. **设计先出方案、阶段交付物清单汇报 ＆ 防模糊确认**：收到「设计 / 方案 / 规划 / 怎么做 / 给思路」等请求时，必须先描述界面布局、交互逻辑、数据模型与技术路径，并经**零草拟历史上下文的只读隔离 Subagent**（对照 `reviewers/*.md`；若 Subagent 受工作区沙箱限制，须由主 Agent 预读清单与外部契约片段并内联进 Prompt，只传工作区内路径）审阅（严格 `1` 轮封顶）。每个阶段完成或停在人工拍板门禁时，必须固定输出紧凑「四要素阶段收口汇报卡」（**交付物清单表**含链接/角色/摘要/状态 ＋ **审阅与门禁结论** ＋ **待拍板取舍** ＋ **下一阶段入口**，不复述正文），获用户**明确拍板**（如「确认」「按这个做」）后方可改代码或提交 Commit；**「嗯 / 好 / 了解 / 你看着办」等模糊确认绝不视为动手授权**。
3. **TDD 开发铁律（防伪测、滥用 Mock 与死代码）**：没有先失败的测试就不写生产代码（`Red -> Green -> Refactor`：先写最小失败测试并确认因功能缺失失败，再写最小实现并重构）。**一个测试只验证一个行为，优先使用真实对象、仅在必要时 Mock**，覆盖正常路径、边界条件与异常路径；**禁止先写实现再补测试，禁止用“我手动测过了”替代自动化测试，禁止保留未测试的兜底代码**。
4. **文件与凭证安全操作规范**：覆盖或删除任何文件前，必须先用绝对路径查看目标文件是否存在及其内容，并先留备份；修改 `.env`、证书、密钥、数据库或外部对接参数前，必须先备份（如 `cp .env .env.bak.$(date +%Y%m%d-%H%M%S)`）、说明影响范围并获明确同意；**跨目录操作一律使用绝对路径，不假设 shell `cwd` 仍停留在原目录**；本地开发统一通过启动脚本（`set -a` 加载 `.env`）拉起，修改 `.env` 后必须重启生效。
5. **排障先诊、双轨 E2E ＆ Git/文档/沟通底线**：L3《技术方案》只冻契约/DDL/规则/API（禁混 `.java`/`.vue` 物理路径或框架编码防雷细节，统一归 L4《实现计划》独占）。缺陷排查先只读定位根因并扫读 `<pitfalls_file>` 历史错题后再动手，且**站在用户界面业务概念（如“第 4 列：条文内容”）沟通，避免抛出底层库中间坐标或无关调试噪音**；E2E 跑在隔离库/隔离端口，外部协议变更必跑真实 Canary 探针，有 UI 改动须抽检本地报告截图无残影；所有新功能与修复在 `feature/*` / `fix/*` 完成后，提 PR 前先完成「`Code SHA` 报告 ＋ `git log` 宁缺毋滥真坑 5 段式沉淀 ＋ `README.md` 同步（架构图、ER 图、API 清单、环境变量说明与版本记录）」单次 `docs(...)` 提交；**PR 标题与正文统一用中文撰写，严禁本地直接 `git merge` 入 `main`**；Markdown 区间统一全角 `～`（禁半角 `~` 触发删除线），Mermaid 含括号/斜杠/空格节点用双引号包裹，**ER 图关系线左侧禁止出现 `}` 且属性按 `<type> <name> [<key>]` 顺序书写**。
