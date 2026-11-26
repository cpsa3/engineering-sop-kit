# Changelog (`engineering-sop-kit`)

> 本文件记录 `engineering-sop-kit` 的版本演进历史（遵循 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/) 与语义化版本规范）。  
> **设计纪律**：历史版本记录仅保存在本文件与 [README.md](./README.md)，严禁写入 `AGENTS.md`、`rules/AGENTS.md` 或 `SKILL.md`（避免污染运行时上下文或诱发旧指令幻觉）。

---

## [1.1.0] - 2026-11-26

### Why（演进背景与解决痛点）
1. **消除小增量需求的流程过重（仪式感 > 代码量）**：解决「复用既有鉴权/网关/签名基建新增 `1～2` 个无建表接口」却被迫触发 14 章 `Spec-Full` ＋ `L4 Plan` ＋ 独立 `Testing Matrix` 三份重文档的痛点。
2. **解决人机阅读阻抗失配与二次抄书**：人类决策者首屏只需 3 分钟看清改动体量、核心路径、排雷点与拍板项，而 AI 与隔离审阅 Subagent 才需要字典、Test Vector 与参数化断言矩阵。
3. **统一跨阶段交付物收口与跨宿主工作区沙箱安全**：固化阶段退出时向用户汇报「四要素交付物清单卡」，并修复工作区受限沙箱下隔离 Subagent 跨仓读取超时的隐患。

### Added
- **新增 `Express-Track` 一页纸三合一模板**：[templates/spec-express.md](./templates/spec-express.md)（上限 `200` 行，覆盖 `0 DDL ＋ 复用基建 ＋ <= 8 核心文件 / < 600 行`，经研发+QA 并行审阅后**单次拍板直通 TDD**）。
- **新增「30 秒人类拍板摘要卡」首屏结构**：覆盖 [templates/spec-express.md](./templates/spec-express.md)、[templates/spec-lite.md](./templates/spec-lite.md)、[templates/spec-full.md](./templates/spec-full.md) 与 [templates/plan-ledger.md](./templates/plan-ledger.md)。
- **新增标准化「四要素阶段交付物汇报卡」**：嵌入 `sop-prd-and-arch`、`sop-spec-and-review`、`sop-plan-and-qa-matrix`、`sop-e2e-report-and-learn` 阶段出口及全局规则，每次收口必列出可点击交付物清单、门禁结论、待拍板取舍与下一阶段入口。
- **新增发布演进记录与架构白皮书**：新增本 `CHANGELOG.md` 并在 [README.md](./README.md) 补充四大顽疾剖析、五大核心设计理念、四层解耦架构图、全阶段标准交付物全景表与升级发版规范。

### Changed
- **三档自适应路由与负向门禁**：[sop-navigator](./skills/sop-navigator/SKILL.md) 与 [sop-spec-and-review](./skills/sop-spec-and-review/SKILL.md) 拆分为 `Express` / `Lite` / `Full`；收窄 `Spec-Full` 仅用于 `0→1` 首次构建加密签名协议、重型 DDL 或影子双跑，并为 `Express-Track` 增加破坏性 API/状态机/无幂等写操作一票升档防偷懒守卫。
- **外部契约引用优先（Delta-Only）＋ `<details>` 折叠**：存在定稿上游接口说明书时仅写精确引用路径 ＋ 本地防腐差异表（Delta），黄金 JSON 报文与 Test Vector 折叠入 `<details>`。
- **测试矩阵参数化折叠（8～15 行高信噪比）**：[templates/testing-matrix.md](./templates/testing-matrix.md) 与 [qa-sdet.md](./reviewers/qa-sdet.md) 强制用 `@ParameterizedTest` / `it.each` 折叠同构枚举与错误码，下游 [fresh-context-diff.md](./reviewers/fresh-context-diff.md) 与 [templates/e2e-report.md](./templates/e2e-report.md) 同步兼容 `Express` 内嵌测试简表。
- **跨工具触发语义与工作区沙箱安全**：同步更新 YAML `description`、`skills/*/agents/openai.yaml` 与 4 个 `SKILL.md` 的 Subagent 内联 Prompt 规则，解决只读沙箱跨目录拒访问题。
- **校验门禁加固**：[scripts/validate-kit.sh](./scripts/validate-kit.sh) 新增清单版本一致性校验、`CHANGELOG.md` 对应版本段落非空检查、`spec-express.md` 与 `fresh-context-diff.md` 关键字检查。

### Sync & Compatibility（兼容与升级动作）
- **完全向后兼容**：既有已部署的 `.sop-profile.yaml` 与存量 `Spec-Lite` / `Spec-Full` 阶段无需改动，继续正常路由。
- **跨端同步命令**：拉取升级后请执行 `./scripts/validate-kit.sh && ./scripts/install-links.sh --tool all --mode both`（将同步更新 `~/.claude/CLAUDE.md` 内联受控规则块并自动备份旧文件）。

---

## [1.0.0] - 2026-11-24

### Added
- 初始发布跨工具 AI 研发闭环套件：6 个渐进加载 `sop-*` Skill（覆盖 `L1 PRD -> L2 架构与故事板原型 -> L3 阶段 Spec -> L4 计划与左移测试 -> ATDD/TDD + 脉冲 Diff -> 双轨 E2E + 绑定 SHA 报告 + 五段式错题本 + PR`）。
- 提供 5 位零历史隔离审阅专家清单（`prd-challenger`、`architect`、`senior-dev`、`qa-sdet`、`fresh-context-diff`）与 9 套去业务化基础模板。
- 建立 `.sop-profile.yaml` 项目栈参数解耦、`docs/templates/` 单文件本地优先覆盖、`AGENTS.md` + `CLAUDE.md`（`@AGENTS.md`）单真相源机制，以及 `install-links.sh` / `validate-kit.sh` 自动化跨工具分发与校验工具。
