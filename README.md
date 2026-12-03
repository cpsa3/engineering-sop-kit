# Engineering SOP Kit

[![Release](https://img.shields.io/badge/release-v1.2.0-blue.svg)](./CHANGELOG.md)
[![Validate Kit](https://github.com/cpsa3/engineering-sop-kit/actions/workflows/validate.yml/badge.svg)](https://github.com/cpsa3/engineering-sop-kit/actions/workflows/validate.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](./LICENSE)
[![Standard: agentskills.io](https://img.shields.io/badge/standard-agentskills.io-purple.svg)](https://agentskills.io)

> **一核多壳 · 全生命周期 AI 研发闭环套件** — 融合标准化工程模板与多项目实战沉淀，为 **Google Antigravity**、**Claude Code**、**OpenAI Codex CLI** 与 **Cursor** 提供统一的渐进加载工程闭环：**L1 产品 PRD → L2 系统架构与原型 → 三档自适应阶段方案 (`Express` / `Lite` / `Full`) → L4 实现计划与参数化测试矩阵 → ATDD/TDD → 零历史脉冲 Diff 审查 → 双轨 E2E 门禁 → 矩阵销账报告 → PR 与错题飞轮进化**（另内置零接入、跨仓即用的 **Gatekeeper 上线前 MR/分支四维准入审计**）。
>
> *A stack-agnostic, cross-tool AI software engineering closed-loop SOP kit built on the open [`agentskills.io`](https://agentskills.io) standard — featuring 7 progressive-disclosure skills, 6 fresh-context isolated reviewer checklists, and 11 domain-clean engineering templates.*

**文档导航**：[📖 完整实战使用手册](./docs/user-guide.md) ｜ [🚀 团队推广与落地指南](./docs/team-rollout.md) ｜ [📦 最小接入样例](./examples/minimal-project/) ｜ [📝 版本演进 CHANGELOG](./CHANGELOG.md) ｜ [🤝 贡献指南](./CONTRIBUTING.md)

---

## 快速上手（Quick Start · 30 秒接入）

### 1. 克隆并校验套件

```bash
git clone https://github.com/cpsa3/engineering-sop-kit.git
cd engineering-sop-kit
./scripts/validate-kit.sh
```

### 2. 一键挂载到本机 AI 编程工具

先按需选择**零侵入按需体验**（`--mode skills`）或**完整工程闭环**（`--mode both`，仅在存在 `.sop-profile.yaml`、`0→1` 新仓或显式要求按 SOP 时激活，不打扰普通老仓）：

```bash
# 先预演（不改磁盘），确认将创建的软链与 Claude 受控规则块
./scripts/install-links.sh --dry-run

# 选项 A：仅挂载 7 个按需触发 Skill（零侵入起步，适合先试用上线前 MR 审计）
./scripts/install-links.sh --tool all --mode skills

# 选项 B（推荐）：完整跨端挂载（Antigravity + Claude Code + Codex CLI + Cursor）
./scripts/install-links.sh --tool all --mode both
```

<details>
<summary>单工具挂载、四端生效验证、Claude 临时调试与安全卸载</summary>

```bash
# 仅针对单个宿主挂载（antigravity | claude | codex | cursor）
./scripts/install-links.sh --tool claude --mode both

# Claude Code 临时目录调试（不写入全局配置）
claude --plugin-dir "$(pwd)"

# 安全卸载（精准移除套件软链与 ~/.claude/CLAUDE.md 中的受控注释块，保留个人自定义规则）
./scripts/install-links.sh --tool all --mode both --uninstall --dry-run
./scripts/install-links.sh --tool all --mode both --uninstall
```

- **挂载路径与生效自检**：Antigravity / T3 Code 查看 `~/.gemini/config/skills/`；Claude Code 查看 `~/.claude/skills/` 与 `~/.claude/CLAUDE.md` 受控块（或执行 `/skills`）；Codex CLI 查看 `~/.codex/skills/`；Cursor 查看 `~/.cursor/skills/`。详见 [完整实战使用手册](./docs/user-guide.md#一安装模式选型生效自检与升级卸载)。

</details>

### 3. 业务项目 60 秒接入（零模板拷贝）

参考完整最小样例 [`examples/minimal-project/`](./examples/minimal-project/)，两种方式二选一：

- **一句话让 AI 自动生成（推荐）**：在目标仓库根目录打开 AI 工具，发送「`触发 sop-navigator 为当前仓库接入 engineering-sop-kit：只读扫描构建测试脚本与文档约定，生成 .sop-profile.yaml、30～50 行 AGENTS.md 与 @AGENTS.md 的 CLAUDE.md 草案供我确认`」。
- **手工复制最小样例**：复制 [project-sop.template.yaml](./templates/project-sop.template.yaml) 为 `.sop-profile.yaml`（填入单测、双轨 E2E、`reports_dir` 与 `ui_guardrails`），建极薄 `AGENTS.md`（`30～50` 行）＋ 1 行 `@AGENTS.md` 的 `CLAUDE.md`。仅当需要定制某份模板时，才在业务仓 `docs/templates/` 放入同名文件实现**单文件本地优先覆盖**。

### 4. 高频场景速查表（直接对 AI 这么说）

| 你要做什么 | 适用模式 / Skill | 直接复制这句话对 AI 说 |
|---|---|---|
| **存量老项目接入 SOP** | `sop-navigator` | `触发 sop-navigator 扫描当前仓库脚本与栈信息，帮我初始化 .sop-profile.yaml、薄版 AGENTS.md 和 CLAUDE.md` |
| **0→1 新立项 / 大重构** | `Full-Track` (`sop-prd-and-arch`) | `这是一个 0→1 新项目，请按 L1 PRD（Step 0A）先与我澄清指标边界并起草方案` |
| **日常小增量功能/接口** | `Express-Track` (`sop-spec-and-review`) | `基于现有鉴权与网关新增 XXX 功能，请按 Express-Track 出三合一轻量方案并双审后给我拍板` |
| **建表/复杂协议/全流程迭代** | `Fast-Track` (`L3`→`L4`→`TDD`→`E2E`) | `启动 Phase X『XXX』，按 Fast-Track 从 L3 技术方案开始规划并过架构师隔离审阅` |
| **零接入上线前 MR 审计** | `Gatekeeper` (`sop-mr-release-audit`) | `用 sop-mr-release-audit 审核 <分支名> 对比 master 的上线准入风险`（大变更可加 `深审`） |

> 💡 更多完整对话剧本、四要素汇报卡解读与 FAQ 见 [📖 完整实战使用手册](./docs/user-guide.md)；如何在团队渐进落地（`--mode skills` 破冰 → 试点仓 → 错题飞轮 ＋ 研发群启动公告模板）见 [🚀 团队推广与工程治理指南](./docs/team-rollout.md)。

---

## 一、为什么需要 Engineering SOP Kit？（解决 AI 研发的 4 大失控点）

传统自由对话写代码（Vibe Coding）或堆砌静态巨型 Prompt 往往会在真实中大型工程里遇到 4 类顽疾：

1. **自审回音室（Confirmation Bias）**：同一个对话窗口自己写方案、自己审代码、自己补测试，模型天然倾向为刚才写出的代码辩护，极易放过越权（BOLA）、静默失败与并发竞态。
2. **长对话契约漂移（Context Drift）**：一旦经历长上下文压缩或多人/多模型协作，AI 很容易把上游字段名、错误码映射或状态边界凭记忆“脑补”改写，直到联调才炸。
3. **测试后置与 Mock 盲区（Testing Theater）**：先写完业务再补几条 Happy Path 单测，或所有接口全部 Mock 绿灯却在真实生产验签/Multipart 边界当场报错。
4. **流程轻重失衡（Ceremony vs Scope Mismatch）**：要么全无门禁直接改代码导致反复返工，要么接入一个小接口也被迫产出上千行八股文，导致人类评审者看不下去。

---

## 二、五大核心设计理念（Design Philosophy）

| 设计理念 | 核心解决的问题 | 本套件中的工程实现 |
|---|---|---|
| **1. 一核多壳与渐进式披露**<br>*Progressive Disclosure* | 常驻规则过长会挤占上下文预算、稀释注意力 | 常驻路由 `rules/AGENTS.md` 严控在 `20` 行内且仅在存在 `.sop-profile.yaml` 时激活（`sop-mr-release-audit` 支持零接入按需独立触发）；`7` 个正交 `SKILL.md` 与 `11` 套模板仅在抵达对应阶段时懒加载，单 Skill 正文 `< 60` 行；多工具共享同一实体目录软链。 |
| **2. 零历史对抗制衡**<br>*Fresh-Context Maker-Checker* | 消灭同一推理上下文里的确认偏误 | 产品、架构、计划、测试矩阵与增量 Diff 全部由**不继承起草/调试历史的隔离 Subagent** 对照 `reviewers/*.md` 审核；严格限制每关 **1 轮自动修补封顶**，避免无限内耗；受工作区沙箱限制时由主 Agent 预读清单内联 Prompt。 |
| **3. 人机读写分离与 Delta 引用**<br>*Human Cockpit vs AI Anchor* | 既要给 AI 精确契约防漂移，又不能淹没人类决策视线 | 首屏强制置顶 **30 秒人类拍板摘要卡**（体量温度计 ＋ 3 句话方案 ＋ 排雷 ＋ 前置取舍）；黄金 JSON 与 Test Vector 折叠入 `<details>`；已有定稿上游接口说明书时采用**路径指针 ＋ Delta 差异表**，严禁整篇重抄。 |
| **4. 三轨自适应风险分级**<br>*Express / Fast / Full Routing* | 让流程仪式感严格匹配改动爆炸半径 | 依变更风险自动分流至 `Full-Track`（0→1 立项）、`Fast-Track`（标准 `Lite` / 高合规 `Full`）与 `Express-Track`（0 DDL ＋ 复用基建 ＋ `<= 8` 文件，三合一短文档 **1 次拍板直通 TDD**，并配高危负向一票升档守卫）。 |
| **5. 参数化左移与错题飞轮**<br>*Dual-Track Gate & Flywheel* | 防止“写完补假测”与重复掉进同一个框架暗坑 | 测试先于编码冻结，同构枚举/错误码推行 **参数化折叠**（`@ParameterizedTest` / `it.each`）聚焦高信噪比行为；Track A 隔离栈 ＋ Track B 真实协议 Canary 双重锁死；每次退出强制汇报**四要素交付物清单卡**，并在提 PR 前扫描 `git log` 宁缺毋滥沉淀进错题本。 |

---

## 三、系统四层解耦架构（System Architecture）

套件与任意具体业务代码仓库保持 **零业务词污染、零源码入侵** 的正交解耦关系：

```mermaid
flowchart TB
    subgraph L1["1. 多宿主适配壳层 (Multi-Host Shells)"]
        AGY["Antigravity / T3 Code\n(skills + rules/AGENTS.md)"]
        CLD["Claude Code\n(.claude-plugin + CLAUDE.md 内联块)"]
        CDX["Codex CLI & Cursor\n(openai.yaml + plugin.json)"]
    end

    subgraph L2["2. 渐进编排内核层 (7 个正交 agentskills.io Skill)"]
        NAV["sop-navigator\n阶段识别与三轨路由"] --> PRD["sop-prd-and-arch\nL1 PRD + L2 架构/原型"]
        NAV --> SPEC["sop-spec-and-review\nExpress 三合一 / Lite / Full"]
        SPEC --> PLAN["sop-plan-and-qa-matrix\nL4 计划台账 + 参数化矩阵"]
        SPEC -->|"Express 单门禁直通"| TDD["sop-tdd-and-pulse-review\n分支 TDD + 脉冲 Diff 审"]
        PLAN --> TDD
        TDD --> E2E["sop-e2e-report-and-learn\n双轨 E2E + 报告 + 真坑沉淀"]
        MRA["sop-mr-release-audit\n零接入上线前 MR 准入审计"]
    end

    subgraph L3["3. 对抗检查与文档资产层 (6 Reviewers · 11 Templates · Scripts)"]
        REV["零历史隔离审阅清单\nprd-challenger / architect / senior-dev / qa-sdet / diff / gatekeeper"]
        TPL["11 套去业务化标准模板\n(本地 docs/templates/ 单文件优先覆盖)"]
        CHK["validate-kit.sh / install-links.sh / mr-audit-preflight.sh\n版本+校验门禁 · 跨端挂载 · 零信任预检"]
    end

    subgraph L4["4. 目标业务仓库解耦层 (Target Repo Boundary)"]
        PROF[".sop-profile.yaml\n命令 / 隔离库 / 双视口 / UI 守卫"]
        THIN["薄版 AGENTS.md + CLAUDE.md(@AGENTS.md)\n仅放构建命令与领域底线"]
    end

    L1 -->|"按需激活"| L2
    L2 -->|"加载与隔离派发"| L3
    L2 -.->|"读取栈参数与本地覆写"| L4
```

---

## 四、全生命周期三轨路由与阶段交付物全景图

### 1. 三轨自适应执行闭环

```mermaid
flowchart LR
    U0["0A. L1 产品 PRD\n(0→1新项目启用)"] --> G0A{"prd-challenger\n隔离审阅"}
    G0A -->|"阶段收口汇报 + 拍板"| U1["0B. L2 系统架构\n＋ 故事板原型"]
    U1 --> G0B{"architect Mode A\n隔离审阅"}
    G0B -->|"小增量 Express 通道\n(0 DDL / <=8 核心文件)"| EX["1E. 三合一轻量方案与计划\n(spec-express <=200行)"]
    EX --> G2A
    EX --> G2B
    G0B -->|"标准 / 高合规 Fast 通道"| S1["1. L3 阶段 Spec\n(Lite / Full 选档)"]
    S1 --> G1{"2. architect Mode B\n隔离审阅"}
    G1 -->|"清零 P0/P1 + 收口拍板"| S2["3. 实现计划(台账)\n＋ 参数化测试矩阵"]
    S2 --> G2A{"4a. 资深研发\n隔离审阅"}
    S2 --> G2B{"4b. 测试专家\n隔离审阅"}
    G2A -->|"并行汇合 + 收口确认"| S3["5. 分支 ATDD/TDD\n红绿重构编码"]
    G2B -->|"并行汇合 + 收口确认"| S3
    S3 -->|"边界 / 高危 / 30文件 / Pre-PR"| G3{"6. 隔离 Diff 审查\n＋ 矩阵覆盖核对"}
    G3 -->|"7. 缺陷清零"| S4["8. 全量单测 + 双轨 E2E\n(UI 改动看本地截图)"]
    S4 --> S5["9. 报告(Code SHA) + README\n＋ git log 宁缺毋滥复盘"]
    S5 --> S6["10. 洁净门禁复核\n＋ 发起中文 PR + 收口汇报"]
```

### 2. 各阶段标准交付物与退出汇报清单（Stage Deliverables Panorama）

每完成以下任一阶段，Agent 均须输出紧凑的 **四要素阶段收口汇报卡**（`交付物清单表` ＋ `隔离审阅与门禁结论` ＋ `待拍板取舍` ＋ `下一阶段坐标`）：

| 阶段 | 激活条件 / 适用轨迹 | 激活 Skill | 隔离审阅人 | 标准交付物清单（存放在业务仓 `docs/`） | 退出门禁 |
|---|---|---|---|---|---|
| **Step 0A · L1 产品** | `Full-Track`：0→1 新项目或大重构 | `sop-prd-and-arch` | `prd-challenger` | `docs/design/product/*-产品方案设计.md` | P0 归零 ＋ 用户拍板 |
| **Step 0B · L2 架构** | `Full-Track`：全局基线缺失/大改 | `sop-prd-and-arch` | `architect` (`Mode A`) | `docs/design/architecture/*-系统技术架构与选型方案.md` ＋ 全流程故事板 HTML 原型（若有 UI） | P0/P1 归零 ＋ 用户拍板 |
| **Step 1E · Express** | `Express-Track`：0 DDL ＋ 复用基建 ＋ `<= 8` 文件（非高危负向条款） | `sop-spec-and-review` | `senior-dev` `||` `qa-sdet` | `docs/phases/*/YYYY-MM-DD-PhaseX-轻量方案与实现计划.md`（`<= 200` 行，三合一含 30 秒摘要卡与内嵌测试简表）＋ 更新 `docs/README.md` | 并行双审清零 ＋ **单次拍板直通 TDD** |
| **Step 1～2 · L3 方案** | `Fast-Track`：标准增量(`Lite`) / 新签名或重 DDL(`Full`) | `sop-spec-and-review` | `architect` (`Mode B`) | `docs/phases/*/YYYY-MM-DD-PhaseX-*技术方案.md`（仅冻契约/DDL/规则）＋ 更新 `docs/README.md` | P0/P1 归零 ＋ 用户拍板 |
| **Step 3～4 · 计划与矩阵** | `Fast-Track`：`Lite`/`Full` 方案拍板后 | `sop-plan-and-qa-matrix` | `senior-dev` `||` `qa-sdet` | `docs/phases/*/YYYY-MM-DD-PhaseX-功能实现计划.md`（含台账）＋ `docs/testing/*-测试用例矩阵.md`（参数化折叠）＋ `docs/README.md` | 双路审阅清零 ＋ 用户冻结 |
| **Step 5～7 · 编码与脉冲审** | 特性分支 `feature/*` | `sop-tdd-and-pulse-review` | `fresh-context-diff` | 原子 Red→Green→Refactor 提交 ＋ 实时更新计划台账/矩阵状态 | 边界/高危/Pre-PR `PASS` |
| **Step 8～10 · 验收与 PR** | 代码收口准备交付 | `sop-e2e-report-and-learn` | — | 绑定最终 `Code SHA` 的 `E2E 自动化验证报告` ＋ `pitfalls-handbook.md` 真坑 ＋ `README.md` 同步 ＋ 中文 PR | 全量单测＋双轨 E2E 全绿 |
| **Gatekeeper · 上线前 MR 审计** | 他人分支/MR/PR 准入把关（支持无 `.sop-profile.yaml` 老仓） | `sop-mr-release-audit` | `mr-release-gatekeeper` | `docs/{reviews,reports}/YYYY-MM-DD-<slug>-review.md`（金字塔 + 第一性原理 + 奥卡姆精炼报告） | 双口径预检 + 坑点照射 + 四维 P0/P1 核验 |

---

## 五、目录结构与维护规范

### 1. 目录树（`7 Skills · 6 Reviewers · 11 Templates`）

```text
engineering-sop-kit/
├── plugin.json                     # Antigravity 原生插件清单
├── .claude-plugin/plugin.json      # Claude Code 插件清单 (version: 1.2.0)
├── .codex-plugin/plugin.json       # OpenAI Codex CLI 插件清单 (version: 1.2.0)
├── .cursor-plugin/plugin.json      # Cursor 插件清单 (version: 1.2.0)
├── .github/workflows/validate.yml  # GitHub Actions 自动化结构与脚本校验 CI
├── CHANGELOG.md                    # 演进 Release Note（与清单 version 强绑定）
├── CONTRIBUTING.md                 # 贡献与设计红线指南
├── LICENSE                         # MIT 开源协议
├── AGENTS.md                       # 跨工具通用七条工程红线（含只读先诊、真实探针、文档与收口契约）
├── rules/AGENTS.md                 # Antigravity 插件与 Claude Code 全局受控规则块
├── docs/                           # 面向人类团队与开源用户的实战文档（不注入 AI 全局规则）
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

### 2. 套件自身迭代发版规范（Maintainer Checklist）

每次升级 `engineering-sop-kit` 时，必须按以下 4 步收口：
1. 同步递增 `.claude-plugin/plugin.json`、`.codex-plugin/plugin.json` 与 `.cursor-plugin/plugin.json` 中的 `"version"`；
2. 在 [CHANGELOG.md](./CHANGELOG.md) 顶部追加对应 `## [<version>] - YYYY-MM-DD` Release Note（写清 `Why / Added / Changed / Sync & Compatibility`）；
3. 运行 `./scripts/validate-kit.sh` 验证清单版本、CHANGELOG 章节与全部规则/路径无误；
4. 运行 `./scripts/install-links.sh --tool all --mode both --force` 同步各端挂载与 `~/.claude/CLAUDE.md` 内联受控块。

---

## 参与贡献与开源协议

- 欢迎提交 Issue 与 Pull Request，贡献规范详见 [CONTRIBUTING.md](./CONTRIBUTING.md)。
- 本项目基于 [MIT License](./LICENSE) 开源。
