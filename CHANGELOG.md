# Changelog (`engineering-sop-kit`)

> 本文件记录 `engineering-sop-kit` 的版本演进历史（遵循 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/) 与语义化版本规范）。  
> **设计纪律**：历史版本记录仅保存在本文件与 [README.md](./README.md)，严禁写入 `AGENTS.md`、`rules/AGENTS.md` 或 `SKILL.md`（避免污染运行时上下文或诱发旧指令幻觉）。

---

## [1.2.1] - 2026-12-05

### Why

完善开源仓库首页视觉呈现、社区协作模板与 CI 自动预检闭环，使 `main` 分支与最新发布标签保持一致。

### Added

- `docs/assets/workflow-{light,dark}.svg` 与 `docs/assets/architecture-{light,dark}.svg`：Excalidraw 风格手绘深浅双模流程图与孤立审校架构图。
- `docs/assets/demo-highlight.gif`：15 秒核心闭环动图并嵌入 [README.md](./README.md) 首屏展示。
- `.github/ISSUE_TEMPLATE/{bug_report,feature_request,config}.yml` 与 `.github/PULL_REQUEST_TEMPLATE.md`：标准化 GitHub Issue 表单与中文 PR 自检模板。

### Changed

- `.github/workflows/validate.yml`：启用 `fetch-depth: 2` 并新增 `mr-audit-preflight.sh` 冒烟校验步骤。
- [README.md](./README.md)：收拢示例报告折叠展示、更新版本徽章与目录树说明至 `1.2.1`。

### Sync & Compatibility

- 同步升级 `.claude-plugin/plugin.json`、`.codex-plugin/plugin.json` 与 `.cursor-plugin/plugin.json` 清单版本至 `1.2.1`；向下兼容，运行 `./scripts/install-links.sh --tool all --mode both --force` 即可刷新本地挂载。

## [1.2.0] - 2026-12-03

### Why（演进背景与解决痛点）
1. **补齐 Gatekeeper（发布守门人）闭环**：既有 6 个 Skill 完整覆盖了 Maker（自研分支从 0 到 1 建设）内循环，但面对**零接入 `.sop-profile.yaml` 的存量老仓**或**他人分支/MR 上线前多维准入审查**时，仍需人工反复口述审查角度、第一性原理/奥卡姆剃刀要求及报告产出结构。
2. **消除“轻信变更清单”与“测试假绿”盲区**：仅看分支三点 Diff 或作者自述清单，容易遗漏主干已上线热修被回滚（两点基线漂移）、无索引大表全表扫雪崩、Mock 默认值掩盖的不变量破坏等高危隐患。

### Added
- **新增第 7 个正交独立 Skill `sop-mr-release-audit`**：[skills/sop-mr-release-audit/SKILL.md](./skills/sop-mr-release-audit/SKILL.md)（+ `agents/openai.yaml`），支持在任意 Git 仓库（含无 `.sop-profile.yaml` 老仓）**Zero-Bootstrap 独立触发**，自适应分流 `Standard`（单核把关）与 `Deep`（`Dev+Arch || QA+SRE` 双轨并行深审；Deep 档由主控预采并内联 CLI 事实与外部清单，避免子代理沙箱超时）。
- **新增第 6 份零信任审阅清单**：[reviewers/mr-release-gatekeeper.md](./reviewers/mr-release-gatekeeper.md)，固化双口径 Git 事实核验、历史坑点交叉照射（Pitfall Cross-Check）、研发/架构/质量/运维四维审阅、假绿识别与 P0/P1/P2 准入红线。
- **新增第 11 套协作友好型精炼报告母版**：[templates/mr-release-audit-report.md](./templates/mr-release-audit-report.md)，隐性遵循金字塔结论前置、第一性原理根因收敛（`<= 3` 条）与奥卡姆剃刀减法，去除主观百分制打分与术语化标题，采用 `ClassName#method:line` 锚点、`<details>` 可复制 SQL 块及按研发/运维/观测角色分组的上线前核对清单。
- **新增确定性只读预检脚本**：[scripts/mr-audit-preflight.sh](./scripts/mr-audit-preflight.sh)，一键采集精确 SHA、两点基线回归漂移、三点净改动规模、高危信号雷达（SQL/DDL、Query/Mapper、Auth/Controller、Deps/Config、Tests）及仓库既有事故库/目录探测。
- **新增面向全套件与团队落地的实战文档体系**：新增 [docs/user-guide.md](./docs/user-guide.md)（全套 7 Skill 实战使用手册，含四端安装自检、老项目 60 秒接入、五大场景对话剧本与交互契约 FAQ）与 [docs/team-rollout.md](./docs/team-rollout.md)（四周渐进式团队推广路线图、内网托管建议、三层治理边界与研发群启动公告模板），升级 [README.md](./README.md) 补充 5 大高频场景速查表，并同步补全 [examples/minimal-project/](./examples/minimal-project/) 配置与演示口令。

### Changed
- **触发语义与全局路由互斥消歧**：收紧 [sop-tdd-and-pulse-review](./skills/sop-tdd-and-pulse-review/SKILL.md) `description` 锚定自研分支 TDD 内循环；在 [sop-navigator](./skills/sop-navigator/SKILL.md)、[AGENTS.md](./AGENTS.md) 与 [rules/AGENTS.md](./rules/AGENTS.md) 显式增加 `sop-mr-release-audit` 路由与零接入豁免（不破坏存量仓防打扰红线）。
- **目录与配置模板自适应兼容**：[templates/project-sop.template.yaml](./templates/project-sop.template.yaml) 新增可选 `docs.reports_dir`，并在老仓已有 `docs/reviews/` 时自适应沿用。
- **校验门禁与 CI 同步升级**：[scripts/validate-kit.sh](./scripts/validate-kit.sh) 与 [.github/workflows/validate.yml](./.github/workflows/validate.yml) 升级为校验 `7 skills / 6 reviewers / 11 templates` 及 `mr-audit-preflight.sh` 语法/可执行权限。

### Sync & Compatibility（兼容与升级动作）
- **完全向后兼容**：既有 6 个 Skill、`.sop-profile.yaml` 与 `v1.1.0` 模板/脚本无需改造。
- **跨端同步命令**：拉取升级后执行 `./scripts/validate-kit.sh && ./scripts/install-links.sh --tool all --mode both` 即可完成四端挂载与 Claude 受控规则块同步。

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
