---
trigger: always_on
description: Global routing and closed-loop SOP guardrails for engineering-sop-kit across enabled projects.
---

# Engineering SOP Kit Active Rules

仅当工作区存在 `.sop-profile.yaml`（已接入 `engineering-sop-kit`），或在空仓库发起 **0→1 新建工程**、或用户明确要求按 SOP 执行时，激活 `sop-navigator` 并按阶段渐进读取对应 `sop-*` Skill（**严禁在未接入 `.sop-profile.yaml` 的存量项目或轻量 Demo 中强行套用重流程**）：

1. **统一阶段路由与极简接入**：激活 `sop-navigator`。`0→1` 立项或重大重构走 `sop-prd-and-arch`（L1 PRD ＋ L2 架构与故事板原型）；已有架构基线的常规迭代快进跳过 L1/L2，直入 `sop-spec-and-review`。接入新项目仅需 `.sop-profile.yaml` ＋ 薄版根目录 `AGENTS.md`（仅放命令与业务/UI 底线 ＋ `1` 行 `@AGENTS.md` 的 `CLAUDE.md` 兼容多端），**严禁把通用 SOP 抄进项目文档**。
2. **模板按单文件本地优先覆盖**：所有文档生成时优先查找本地 `docs/templates/`（`<templates_dir>`）是否存在对应定制模板；**仅当本地无该模板时自动回退消费 `engineering-sop-kit/templates/` 母版**，兼顾项目级扩展与零预拷负担。
3. **先明确拍板后动代码 ＋ 隔离反回音室**：所有设计、规划与架构变更必须经**零草拟历史上下文的只读隔离 Subagent**（对照 `reviewers/*.md`）审阅（严格 `1` 轮封顶），列明方案优缺点与推荐结论并获用户**明确拍板**后方可改代码；**「嗯 / 好 / 了解 / 你看着办」等模糊确认绝不视为动手授权**。
4. **排障先诊断 ＆ L3/L4 契约边界**：故障排查先只读定位根因并扫读 `<pitfalls_file>` 历史错题后再动手；L3《技术方案》只冻契约/表结构/业务规则/API（严禁混入 `.java`/`.vue` 物理文件列表或框架编码细节，统一归 L4《实现计划》独占）；生成 Markdown 前自查全角 `～`、Mermaid 双引号及清零占位符。
5. **测试安全 ＆ PR 前封版收口**：严格 `Red -> Green -> Refactor`；E2E 跑在隔离库/隔离端口；外部协议变更必跑真实 Canary 探针；有 UI 改动须抽检本地报告截图无残影；提 PR 合入 `main` 前先完成「`Code SHA` 验证报告 ＋ `git log` 宁缺毋滥真坑沉淀 ＋ `README` 同步」单次 `docs(...)` 提交；禁私改 `.env`/密钥，禁本地直接合并入 `main`。
