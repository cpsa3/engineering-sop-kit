---
trigger: always_on
description: Global routing and closed-loop SOP guardrails for engineering-sop-kit across projects.
---

# Engineering SOP Kit Active Rules

当项目启用 `engineering-sop-kit`（工作区含 `.sop-profile.yaml`）或用户发起 **0→1 新建项目、新特性/Phase 开发、架构重构** 时，即使项目本地 `AGENTS.md` / `CLAUDE.md` 未写任何研发流程，也必须先激活 `sop-navigator` 按当前阶段按需读取对应 `sop-*` Skill 执行（避免一次性加载冗余上下文）：

1. **统一阶段路由与极简项目接入**：激活 `sop-navigator`。`0→1` 立项或重大重构走 `sop-prd-and-arch`（L1 PRD ＋ L2 架构与故事板原型）；已有架构基线的常规迭代自动快进跳过 L1/L2，直入 `sop-spec-and-review`。接入新项目仅需 `.sop-profile.yaml` ＋ 薄版根目录 `AGENTS.md`（仅放命令与业务/UI 底线 ＋ `1` 行 `@AGENTS.md` 的 `CLAUDE.md` 兼容多端），**严禁把通用 SOP 抄进项目文档**。
2. **模板按单文件本地优先覆盖**：所有文档生成时优先查找本地 `docs/templates/`（`<templates_dir>`）下是否存在对应定制模板；**仅当本地无该模板时自动回退消费 `engineering-sop-kit/templates/` 母版**，兼顾项目级扩展与零预拷负担。
3. **先拍板后动代码 ＋ 隔离反回音室**：所有设计、规划与架构变更必须经**零草拟历史上下文的只读隔离 Subagent**（对照 `reviewers/*.md`）审阅并获用户明确拍板后，才可进入编码；审阅修补严格 `1` 轮封顶。
4. **排障先诊断 ＆ L3/L4 契约边界**：故障排查先只读定位根因并扫读 `<pitfalls_file>` 历史错题后再动手；L3《技术方案》只冻契约/表结构/业务规则/API（严禁混入 `.java`/`.vue` 物理文件列表或框架编码细节，统一归 L4《实现计划》独占）；生成 Markdown 前自查全角 `～`、Mermaid 双引号及清零占位符。
5. **测试安全 ＆ PR 前封版收口**：严格 `Red -> Green -> Refactor`；E2E 跑在隔离库/隔离端口；外部协议变更必跑真实 Canary 探针；有 UI 改动须抽检本地报告截图无残影；提 PR 合入 `main` 前先完成「`Code SHA` 验证报告 ＋ `git log` 宁缺毋滥真坑沉淀 ＋ `README` 同步」单次 `docs(...)` 提交；禁私改 `.env`/密钥，禁本地直接合并入 `main`。
