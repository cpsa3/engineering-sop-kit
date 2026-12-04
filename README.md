<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./docs/assets/banner-dark.svg" />
  <source media="(prefers-color-scheme: light)" srcset="./docs/assets/banner-light.svg" />
  <img src="./docs/assets/banner-light.svg" alt="Engineering SOP Kit" width="100%" />
</picture>

<p><strong>给 AI 编程装上防返工、可评审、可测试的全生命周期工程护栏</strong></p>

<p><em>Turn ad-hoc AI coding into a reviewable, test-first, traceable engineering loop — built on <a href="https://agentskills.io">agentskills.io</a>.</em></p>

<p>
  <a href="./CHANGELOG.md"><img src="https://img.shields.io/badge/release-v1.2.0-blue.svg" alt="Release v1.2.0" /></a>
  <a href="https://github.com/cpsa3/engineering-sop-kit/actions/workflows/validate.yml"><img src="https://github.com/cpsa3/engineering-sop-kit/actions/workflows/validate.yml/badge.svg" alt="Validate Kit" /></a>
  <a href="./LICENSE"><img src="https://img.shields.io/badge/License-MIT-green.svg" alt="License: MIT" /></a>
  <a href="https://agentskills.io"><img src="https://img.shields.io/badge/standard-agentskills.io-purple.svg" alt="agentskills.io" /></a>
</p>

<p>
  <a href="#快速上手">快速上手</a> ·
  <a href="#实际效果预览">效果预览</a> ·
  <a href="#核心机制与工作流">核心工作流</a> ·
  <a href="#宿主兼容与项目结构">宿主兼容</a> ·
  <a href="./docs/user-guide.md">使用手册</a> ·
  <a href="./docs/team-rollout.md">团队推广</a>
</p>

</div>

---

## 为什么需要它？

| AI 研发失控点 | 自由 Vibe Coding 的隐患 | Engineering SOP Kit 的解法 |
|---|---|---|
| **自审回音室** *(Confirmation Bias)* | 同窗口自写自审，天然为刚写出的代码辩护，易漏越权（BOLA）、静默失败与并发竞态 | **零历史隔离审阅**：产品、架构、计划与 Diff 交由不继承编写历史的只读 Subagent 审查 |
| **长对话契约漂移** *(Context Drift)* | 多轮压缩或多人接力后凭记忆“脑补”字段名与状态码，联调时集中爆发 | **L3 契约与 Delta 引用**：上游契约用路径指针 ＋ Delta 差异表锁定，Test Vector 折叠防漂移 |
| **测试后置与假绿** *(Testing Theater)* | 先写业务再补 Happy Path 单测，或全 Mock 绿灯却在真实生产验签/文件边界报错 | **参数化测试矩阵 ＋ 双轨 E2E**：编码前冻结矩阵，隔离栈（Track A）与真实探针（Track B）双锁 |
| **流程轻重失衡** *(Ceremony vs Scope)* | 要么全无门禁反复返工，要么加一个小接口也被迫写上千行文档 | **三轨自适应 ＋ 零接入审计**：`Express`（`<= 200` 行单门禁）/ `Fast` / `Full` 分流，老仓零侵入审 MR |

- **适用场景**：中大型业务工程协同迭代、0→1 架构立项，以及上线前他人 MR / 发布分支的跨维度准入把关。
- **不适用边界**：`20` 行一次性脚本或轻量 Demo 无需启用；未配置 `.sop-profile.yaml` 的存量仓库默认静默，绝不强套重流程。

---

## 实际效果预览

<details open>
<summary>样例 1 · 日常需求单门禁（<code>Express-Track</code> 收到“四要素阶段收口卡”后才允许动手）</summary>

```text
👤 开发者：基于现有用户网关新增「按时间导出审计日志 CSV」接口与按钮，走 Express-Track 评估。

🤖 AI（完成 <= 200 行三合一方案并派发隔离双审后，自动停在门禁）：
1. 交付物清单：docs/phases/phase-1/2026-12-03-Phase1-轻量方案与实现计划.md（164 行 · 涉及 4 文件 · 待拍板）
2. 审阅与门禁结论：senior-dev PASS（补齐租户 ID 服务端校验）；qa-sdet PASS（参数化覆盖 403/空态边界）
3. 待拍板取舍：同步流式导出上限 10,000 行（推荐） vs 异步任务导出（需建表，升档 Lite）
4. 下一阶段入口：请明确回复「确认按推荐方案继续」后，切分支进入 Red->Green->Refactor 编码
```

</details>

<details open>
<summary>样例 2 · 零接入上线前 MR 审计（<code>Gatekeeper</code> 在无配置老仓一键输出四维准入裁决）</summary>

```text
👤 评审者：用 sop-mr-release-audit 深审 feature/billing-sync 对比 main，并核验这份 PR 改动说明。

🤖 AI（已生成 docs/reviews/2026-12-03-feature-billing-sync-review.md）：
- 准入裁决：⛔ CONDITIONAL NO-GO（P0 阻断 2 项 · P1 高危 2 项）
- P0-1 基线漂移：分支落后 main 热修 a91f0c2，直接上线将回滚存量空值容忍逻辑
- P0-2 性能与测试假绿：BillingDao#queryPending:84 无索引全表扫；单测被默认 Profile 跳过实际运行 0 条
- 下一步：先合并 main 并补齐索引 EXPLAIN 与真实单测回归后再放行
```

</details>

---

## 快速上手

> **前置依赖**：仅需 `git` ＋ `bash` ＋ `python3`（macOS / Linux，**零 Node/npm、零 Docker、零额外 API Key**）。

### 路径 A · 30 秒零改造尝鲜（推荐先试，不改业务仓任何文件）

适合先体验 `7` 个按需 Skill（尤其是零接入上线前 MR 审计），完全不写入全局常驻规则：

```bash
git clone https://github.com/cpsa3/engineering-sop-kit.git
cd engineering-sop-kit
./scripts/validate-kit.sh
./scripts/install-links.sh --tool all --mode skills
```

安装完成后，在任意存量 Git 仓库打开 AI 工具直接试跑：

```text
用 sop-mr-release-audit 审核 <你的分支名> 对比 master 的上线准入风险
```

### 路径 B · 60 秒接入完整研发闭环（推荐新项目 / 重点业务仓）

开启全套路由守卫（仅在包含 `.sop-profile.yaml`、`0→1` 新仓或显式要求按 SOP 时激活，不打扰普通老仓）：

```bash
./scripts/install-links.sh --tool all --mode both
```

切换到你的业务仓库根目录，对 AI 发送下面这句话即可自动完成初始化（或手工参考 [`examples/minimal-project/`](./examples/minimal-project/)）：

```text
触发 sop-navigator 扫描当前仓库构建与测试脚本，生成 .sop-profile.yaml、30～50 行 AGENTS.md 与 @AGENTS.md 的 CLAUDE.md 草案供我确认
```

> 业务仓无需整包拷贝母版，只需按需在 `docs/templates/` 放入同名文件即可实现**单文件本地优先覆盖**。

<details>
<summary>展开查看：单工具挂载、Claude 临时调试、路径自检与安全卸载</summary>

```bash
# 仅预演（不改磁盘），确认软链与 Claude 受控规则块
./scripts/install-links.sh --dry-run

# 仅针对单个宿主挂载（antigravity | claude | codex | cursor）
./scripts/install-links.sh --tool claude --mode both

# Claude Code 临时目录调试（不写入全局配置）
claude --plugin-dir "$(pwd)"

# 安全卸载（精准移除套件软链与 ~/.claude/CLAUDE.md 受控块，保留个人自定义规则）
./scripts/install-links.sh --tool all --mode both --uninstall --dry-run
./scripts/install-links.sh --tool all --mode both --uninstall
```

- 常用升级：在套件目录运行 `git pull && ./scripts/validate-kit.sh`；因采用软链接机制，模板与现有 Skill 即刻同步生效。

</details>

### 高频场景速查表

| 你要做什么 | 适用模式 / Skill | 直接复制这句话对 AI 说 |
|---|---|---|
| **存量老项目接入 SOP** | `sop-navigator` | `触发 sop-navigator 扫描当前仓库脚本与栈信息，帮我初始化 .sop-profile.yaml、薄版 AGENTS.md 和 CLAUDE.md` |
| **0→1 新立项 / 大重构** | `Full-Track` (`sop-prd-and-arch`) | `这是一个 0→1 新项目，请按 L1 PRD（Step 0A）先与我澄清指标边界并起草方案` |
| **日常小增量功能/接口** | `Express-Track` (`sop-spec-and-review`) | `基于现有鉴权与网关新增 XXX 功能，请按 Express-Track 出三合一轻量方案并双审后给我拍板` |
| **建表/复杂协议/全流程迭代** | `Fast-Track` (`L3`→`L4`→`TDD`→`E2E`) | `启动 Phase X『XXX』，按 Fast-Track 从 L3 技术方案开始规划并过架构师隔离审阅` |
| **零接入上线前 MR 审计** | `Gatekeeper` (`sop-mr-release-audit`) | `用 sop-mr-release-audit 审核 <分支名> 对比 master 的上线准入风险`（大变更可加 `深审`） |

> [!TIP]
> 更多实战对话剧本、四要素汇报卡解读与 FAQ 见 [完整实战使用手册](./docs/user-guide.md)；如何在团队四周渐进落地与群启动公告模板见 [团队推广与工程治理指南](./docs/team-rollout.md)。

---

## 核心机制与工作流

- **渐进式披露**：常驻路由 `rules/AGENTS.md` 严格控制在 `20` 行内；`7` 个 `SKILL.md`（单文件 `< 60` 行）与 `11` 套模板按阶段懒加载，零冗余上下文开销。
- **零历史对抗制衡**：方案、测试矩阵与关键 Diff 均交由不继承起草历史的隔离 Subagent 对照 `reviewers/*.md` 审阅，严格 `1` 轮自动修补封顶。
- **人机读写分离与 Delta 引用**：首屏置顶 **30 秒人类拍板摘要卡**，重报文折叠入 `<details>`；上游已有定稿契约时只引路径与 Delta 差异表。
- **三轨自适应分级**：依改动爆炸半径自动分流至 `Full-Track`、`Express-Track`（`0 DDL ＋ 复用基建 ＋ <= 8 文件`，配高危负向升档守卫）或 `Fast-Track`。
- **参数化左移与错题飞轮**：同构枚举/错误码推行参数化折叠（`@ParameterizedTest` / `it.each`）；每次提 PR 前扫描 `git log` 宁缺毋滥沉淀真坑至 `pitfalls-handbook.md`。

### 闭环工作流总览（含独立上线审计支线）

左侧覆盖从立项到发版的三轨自研闭环，右侧独立承接零接入 MR 上线准入审计：

```mermaid
flowchart TB
    subgraph MAKER["Maker 自研闭环（Full / Express / Fast 三轨汇合）"]
        direction TB
        F0["0A L1 PRD → prd-challenger<br/>0B L2 架构 + 原型 → architect(Mode A)"]
        EX["Express-Track（0 DDL / <=8 文件）<br/>1E 三合一短方案 <=200行 → Dev/QA 并行双审"]
        FT["Fast-Track（标准 / 高合规）<br/>1～2 L3 Spec(Lite/Full) → 3～4 Plan + 参数化矩阵"]
        TDD["5～7 ATDD/TDD (Red→Green→Refactor)<br/>+ 边界/高危/Pre-PR 隔离脉冲 Diff 审"]
        E2E["8～10 全量单测 + 双轨 E2E (UI 截图目检)<br/>+ Code SHA 报告 + 真坑沉淀 + 中文 PR"]

        F0 -->|"小增量单门禁"| EX
        F0 -->|"常规/建表迭代"| FT
        EX -->|"单次拍板直通"| TDD
        FT -->|"冻结计划与矩阵"| TDD
        TDD --> E2E
    end

    subgraph GATE["Gatekeeper 独立审计（零接入老仓即用）"]
        direction TB
        G1["双口径只读预检<br/>mr-audit-preflight.sh<br/>(两点漂移 + 三点规模 + 风险雷达)"]
        G2["历史坑点交叉照射<br/>+ 四维盲审 (Standard / Deep 双轨)<br/>Dev × Arch × QA × SRE-Ops"]
        G3["产出精炼准入报告<br/>docs/reviews/ 或 docs/reports/<br/>Go / Conditional No-Go 裁决"]

        G1 --> G2 --> G3
    end
```

<details>
<summary>展开查看：系统四层正交解耦架构图</summary>

```mermaid
flowchart TB
    subgraph L1["1. 多宿主适配壳层 (Multi-Host Shells)"]
        AGY["Antigravity / T3 Code<br/>(skills + rules/AGENTS.md)"]
        CLD["Claude Code<br/>(.claude-plugin + CLAUDE.md 内联块)"]
        CDX["Codex CLI & Cursor<br/>(openai.yaml + plugin.json)"]
    end

    subgraph L2["2. 渐进编排内核层 (7 个正交 agentskills.io Skill)"]
        NAV["sop-navigator<br/>阶段识别与三轨路由"] --> PRD["sop-prd-and-arch<br/>L1 PRD + L2 架构/原型"]
        NAV --> SPEC["sop-spec-and-review<br/>Express 三合一 / Lite / Full"]
        SPEC --> PLAN["sop-plan-and-qa-matrix<br/>L4 计划台账 + 参数化矩阵"]
        SPEC -->|"Express 单门禁直通"| TDD["sop-tdd-and-pulse-review<br/>分支 TDD + 脉冲 Diff 审"]
        PLAN --> TDD
        TDD --> E2E["sop-e2e-report-and-learn<br/>双轨 E2E + 报告 + 真坑沉淀"]
        MRA["sop-mr-release-audit<br/>零接入上线前 MR 准入审计"]
    end

    subgraph L3["3. 对抗检查与文档资产层 (6 Reviewers · 11 Templates · 3 Scripts)"]
        REV["零历史隔离审阅清单<br/>prd-challenger / architect / senior-dev / qa-sdet / diff / gatekeeper"]
        TPL["11 套去业务化标准模板<br/>(支持业务仓 docs/templates/ 单文件优先覆盖)"]
        CHK["validate-kit.sh / install-links.sh / mr-audit-preflight.sh<br/>版本+校验门禁 · 跨端挂载 · 零信任预检"]
    end

    subgraph L4["4. 目标业务仓库解耦层 (Target Repo Boundary)"]
        PROF[".sop-profile.yaml<br/>命令 / 隔离库 / 双视口 / UI 守卫"]
        THIN["薄版 AGENTS.md + CLAUDE.md(@AGENTS.md)<br/>仅放构建命令与领域底线"]
    end

    L1 -->|"按需激活"| L2
    L2 -->|"加载与隔离派发"| L3
    L2 -.->|"读取栈参数与本地覆写"| L4
```

</details>

<details>
<summary>展开查看：8 阶段标准交付物、隔离审阅人与退出门禁全景表</summary>

每完成以下任一阶段，Agent 均须输出紧凑的 **四要素阶段收口汇报卡**（`交付物清单表` ＋ `隔离审阅与门禁结论` ＋ `待拍板取舍` ＋ `下一阶段入口`）：

| 阶段 | 激活条件 / 适用轨迹 | 激活 Skill | 隔离审阅人 | 标准交付物清单（存放在业务仓 `docs/`） | 退出门禁 |
|---|---|---|---|---|---|
| **Step 0A · L1 产品** | `Full-Track`：0→1 新项目或大重构 | `sop-prd-and-arch` | `prd-challenger` | `docs/design/product/*-产品方案设计.md` | P0 归零 ＋ 用户拍板 |
| **Step 0B · L2 架构** | `Full-Track`：全局基线缺失/大改 | `sop-prd-and-arch` | `architect` (`Mode A`) | `docs/design/architecture/*-系统技术架构与选型方案.md` ＋ 全流程故事板 HTML 原型（若有 UI） | P0/P1 归零 ＋ 用户拍板 |
| **Step 1E · Express** | `Express-Track`：0 DDL ＋ 复用基建 ＋ `<= 8` 文件（非高危负向条款） | `sop-spec-and-review` | `senior-dev` `||` `qa-sdet` | `docs/phases/*/YYYY-MM-DD-PhaseX-轻量方案与实现计划.md`（`<= 200` 行，三合一含 30 秒摘要卡与内嵌测试简表）＋ 更新 `docs/README.md` | 并行双审清零 ＋ **单次拍板直通 TDD** |
| **Step 1～2 · L3 方案** | `Fast-Track`：标准增量(`Lite`) / 新签名或重 DDL(`Full`) | `sop-spec-and-review` | `architect` (`Mode B`) | `docs/phases/*/YYYY-MM-DD-PhaseX-*技术方案.md`（仅冻契约/DDL/规则）＋ 更新 `docs/README.md` | P0/P1 归零 ＋ 用户拍板 |
| **Step 3～4 · 计划与矩阵** | `Fast-Track`：`Lite`/`Full` 方案拍板后 | `sop-plan-and-qa-matrix` | `senior-dev` `||` `qa-sdet` | `docs/phases/*/YYYY-MM-DD-PhaseX-功能实现计划.md`（含台账）＋ `docs/testing/*-测试用例矩阵.md`（参数化折叠）＋ `docs/README.md` | 双路审阅清零 ＋ 用户冻结 |
| **Step 5～7 · 编码与脉冲审** | 特性分支 `feature/*` | `sop-tdd-and-pulse-review` | `fresh-context-diff` | 原子 Red→Green→Refactor 提交 ＋ 实时更新计划台账/矩阵状态 | 边界/高危/Pre-PR `PASS` |
| **Step 8～10 · 验收与 PR** | 代码收口准备交付 | `sop-e2e-report-and-learn` | — | 绑定最终 `Code SHA` 的 `E2E 自动化验证报告` ＋ `pitfalls-handbook.md` 真坑 ＋ `README.md` 同步 ＋ 中文 PR | 全量单测＋双轨 E2E 全绿 |
| **Gatekeeper · 上线前 MR 审计** | 他人分支/MR/PR 准入把关（支持无 `.sop-profile.yaml` 老仓） | `sop-mr-release-audit` | `mr-release-gatekeeper` | `docs/{reviews,reports}/YYYY-MM-DD-<slug>-review.md` | 双口径预检 + 坑点照射 + 四维 P0/P1 核验 |

</details>

---

## 宿主兼容与项目结构

| 宿主工具 | `7` 个按需 Skill | 全局路由 / 插件支持 | 业务仓唯一真源 | 推荐挂载命令 |
|---|---|---|---|---|
| **Antigravity / T3 Code** | `~/.gemini/config/skills/` | `~/.gemini/config/plugins/` 软链 | `AGENTS.md` | `--tool antigravity --mode both` |
| **Claude Code** | `~/.claude/skills/` | `~/.claude/CLAUDE.md` 受控块 ＋ `--plugin-dir` | `CLAUDE.md` (`@AGENTS.md`) | `--tool claude --mode both` |
| **OpenAI Codex CLI** | `~/.codex/skills/` | `.codex-plugin/plugin.json` 清单 | `AGENTS.md` | `--tool codex --mode both` |
| **Cursor** | `~/.cursor/skills/` | `.cursor-plugin/plugin.json` 清单 | `AGENTS.md` | `--tool cursor --mode both` |

<details>
<summary>展开查看：完整仓库目录树（7 Skills · 6 Reviewers · 11 Templates · 3 Scripts）</summary>

```text
engineering-sop-kit/
├── plugin.json                     # Antigravity 原生插件清单
├── .claude-plugin/plugin.json      # Claude Code 插件清单 (version: 1.2.0)
├── .codex-plugin/plugin.json       # OpenAI Codex CLI 插件清单 (version: 1.2.0)
├── .cursor-plugin/plugin.json      # Cursor 插件清单 (version: 1.2.0)
├── .github/workflows/validate.yml  # GitHub Actions 自动化结构与脚本校验 CI
├── CHANGELOG.md                    # 演进 Release Note（与清单 version 强绑定）
├── CONTRIBUTING.md                 # 贡献指南、提交校验与发版维护清单
├── LICENSE                         # MIT 开源协议
├── AGENTS.md                       # 跨工具通用七条工程红线（含只读先诊、真实探针、文档与收口契约）
├── rules/AGENTS.md                 # Antigravity 插件与 Claude Code 全局受控规则块
├── docs/                           # 面向人类团队与开源用户的实战文档（不注入 AI 全局规则）
│   ├── assets/banner-light.svg     # 浅色主题矢量 Banner
│   ├── assets/banner-dark.svg      # 深色主题矢量 Banner
│   ├── user-guide.md               # 完整实战使用手册（安装自检 / 老仓接入 / 五大场景剧本 / FAQ）
│   └── team-rollout.md             # 团队推广与工程治理指南（四周渐进路线图 / 内网托管 / 启动公告模板）
├── skills/                         # 7 个开放标准模块化 Skill（含 agents/openai.yaml）
├── reviewers/                      # 6 位零历史隔离审阅专家检查清单
├── templates/                      # 11 套技术栈无关模板
│   ├── project-sop.template.yaml   # 项目栈画像（单测/E2E/隔离库/视口/ui_guardrails）
│   ├── prd-mvp.md                  # L1 产品方案设计模板（全屏线框 + H1～H3 假设）
│   ├── arch-design.md              # L2 系统架构模板（ADR 矩阵 + 6层拓扑 + Day-1 租户）
│   ├── spec-express.md             # Express-Track 三合一模板（0 DDL / 复用基建 <=8 文件单门禁）
│   ├── spec-full.md                # L3 阶段技术方案完整版（0→1 新协议/重迁移/影子模式）
│   ├── spec-lite.md                # L3 阶段技术方案精简版（常规敏捷阶段 ＋ Delta 引用）
│   ├── plan-ledger.md              # L4 计划与台账合一模板（含 TL;DR 温度计/验证节点/Exit）
│   ├── testing-matrix.md           # ATDD 参数化折叠测试用例矩阵与双向核销记录模板
│   ├── e2e-report.md               # 双轨 E2E 验收与矩阵双向核销报告模板
│   ├── pitfalls-handbook.md        # 五段式双层进化错题本模板
│   └── mr-release-audit-report.md  # 上线前 MR/分支四维准入审核报告模板（无主观打分·按角色分组清单）
├── examples/
│   └── minimal-project/            # 最小接入样例（.sop-profile.yaml + 薄版 AGENTS.md + Express 范例）
└── scripts/
    ├── install-links.sh            # 跨工具挂载与卸载脚本（skills 软链 + Claude 内联受控块同步）
    ├── mr-audit-preflight.sh       # 上线前 MR 审计只读预检脚本（双口径 Diff + 高危雷达 + 坑点探测）
    └── validate-kit.sh             # 全量校验（清单版本、CHANGELOG、模板章、相对路径、~ 防线）
```

</details>

---

## 文档与社区

- 完整使用手册与团队推广路径见 [user-guide.md](./docs/user-guide.md) 与 [team-rollout.md](./docs/team-rollout.md)，版本演进详见 [CHANGELOG.md](./CHANGELOG.md)。
- 贡献规范、设计红线与发版维护清单详见 [CONTRIBUTING.md](./CONTRIBUTING.md)；本项目基于 [MIT License](./LICENSE) 开源。
