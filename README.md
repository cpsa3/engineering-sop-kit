<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./docs/assets/banner-dark.svg" />
  <source media="(prefers-color-scheme: light)" srcset="./docs/assets/banner-light.svg" />
  <img src="./docs/assets/banner-light.svg" alt="Engineering SOP Kit" width="100%" />
</picture>

<p><strong>给 AI 编程装上防返工、可评审、可测试的全生命周期工程护栏</strong></p>

<p><em>Turn ad-hoc AI coding into a reviewable, test-first, traceable engineering loop — built on <a href="https://agentskills.io">agentskills.io</a>.</em></p>

<p>
  <a href="./CHANGELOG.md"><img src="https://img.shields.io/badge/release-v1.2.1-blue.svg" alt="Release v1.2.1" /></a>
  <a href="https://github.com/cpsa3/engineering-sop-kit/actions/workflows/validate.yml"><img src="https://github.com/cpsa3/engineering-sop-kit/actions/workflows/validate.yml/badge.svg" alt="Validate Kit" /></a>
  <a href="./LICENSE"><img src="https://img.shields.io/badge/License-MIT-green.svg" alt="License: MIT" /></a>
  <a href="https://agentskills.io"><img src="https://img.shields.io/badge/standard-agentskills.io-purple.svg" alt="agentskills.io" /></a>
</p>

<p>
  <a href="#它是什么">它是什么</a> ·
  <a href="#快速上手">快速上手</a> ·
  <a href="#实际效果预览">效果预览</a> ·
  <a href="#设计哲学与核心工作流">设计哲学</a> ·
  <a href="#宿主兼容与项目结构">宿主兼容</a> ·
  <a href="./docs/user-guide.md">使用手册</a> ·
  <a href="./docs/team-rollout.md">团队推广</a>
</p>

</div>

---

## 它是什么？

**Engineering SOP Kit** 是一套面向 AI 编程的**全生命周期工程护栏**——将“靠提示词和运气写代码”，升级为**团队可复制、可审计、生产级可靠**的标准化交付流水线。

> [!IMPORTANT]
> **第一性原理**：AI 研发的瓶颈从来不是**代码生成速度**，而是**缺陷排查与返工成本**。靠更长的 Prompt 约束 AI，本质仍是用“概率”对抗“确定性”；唯有将约束外化为**契约、隔离评审与自动化门禁**，才能稳定交付。

| 阶段 | 核心机制 | 解决什么问题 |
|---|---|---|
| **事前 · 锁边界** | 按需求体量自动分流，编码前冻结方案与测试矩阵 | 杜绝需求模糊与长对话契约漂移 |
| **事中 · 破盲区** | 关键节点拉起零历史只读 Reviewer 独立审查 | 打破 AI 同窗自审的确认偏误 |
| **事后 · 留证据** | TDD ＋ 隔离 E2E / 截屏目检 ＋ 真实协议探针 | 消灭假绿单测，凭 SHA 证据交付 |

### 自由 Vibe Coding 的 4 大失控点与解法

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

https://github.com/user-attachments/assets/26f9aa8a-d455-48f6-a488-493868eca2ee

<details>
<summary>展开查看：样例 1 · 日常需求单门禁（<code>Express-Track</code> 收到“四要素阶段收口卡”后才允许动手）</summary>

```text
👤 开发者：基于现有用户网关新增「按时间导出审计日志 CSV」接口与按钮，走 Express-Track 评估。

🤖 AI（完成 <= 200 行三合一方案并派发隔离双审后，自动停在门禁）：
1. 交付物清单：docs/phases/phase-1/2026-12-03-Phase1-轻量方案与实现计划.md（164 行 · 涉及 4 文件 · 待拍板）
2. 审阅与门禁结论：senior-dev PASS（补齐租户 ID 服务端校验）；qa-sdet PASS（参数化覆盖 403/空态边界）
3. 待拍板取舍：同步流式导出上限 10,000 行（推荐） vs 异步任务导出（需建表，升档 Lite）
4. 下一阶段入口：请明确回复「确认按推荐方案继续」后，切分支进入 Red->Green->Refactor 编码
```

</details>

<details>
<summary>展开查看：样例 2 · 零接入上线前 MR 审计（<code>Gatekeeper</code> 在无配置老仓一键输出四维准入裁决）</summary>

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

## 设计哲学与核心工作流

### 五条设计哲学

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./docs/assets/philosophy-dark.svg" />
  <source media="(prefers-color-scheme: light)" srcset="./docs/assets/philosophy-light.svg" />
  <img src="./docs/assets/philosophy-light.svg" alt="Engineering SOP Kit 五条设计哲学" width="100%" />
</picture>

<details>
<summary>展开查看：五条设计哲学的底层思考与落地机制（可检索 / 复制）</summary>

| 设计原则 | 底层思考 | 在套件中的落地机制 |
|---|---|---|
| **1. 契约优先于提示词**<br>*Constraints over Prompts* | 模型推理天然具有概率性，靠“求 AI 小心点”无法保证生产可靠性；必须把要求外化为硬边界 | 编码前冻结 L3 契约与测试矩阵；上游契约用路径指针 ＋ Delta 差异表锁定防漂移 |
| **2. 零历史对抗制衡**<br>*Zero-History Adversarial Review* | 写代码的窗口自带确认偏误，同窗自查天然会为刚写出的逻辑辩护 | 方案、矩阵与关键 Diff 交由不继承编写历史的只读 Subagent 独立审阅，严控 1 轮修补封顶 |
| **3. 实证交付，绝不隐瞒**<br>*Evidence-Driven, Zero-Hiding* | Mock 全绿不等于线上可用；隐瞒未测项比发现 Bug 更危险 | ATDD 参数化左移 ＋ 双轨验收（隔离 E2E / 实机截屏目检 ＋ 真实探针），凭 Commit SHA 逐条销账 |
| **4. 流程与爆炸半径成正比**<br>*Proportional Ceremony* | 为小改动套重流程会被团队抛弃；常驻塞满规则会挤占模型推理注意力 | 三轨自适应分流（`Express` / `Fast` / `Full` ＋ 零接入老仓审计）；常驻规则 `< 20` 行，模板与 Skill 按需懒加载 |
| **5. 人类拍板，错题复利**<br>*Human-on-the-Loop & Flywheel* | 人应把精力花在关键架构取舍上，把重复核对交给机器，让每次踩坑不再重演 | 首屏 **30 秒人类拍板摘要卡**（重报文折叠）；提 PR 前扫描 `git log` 沉淀真坑，优先锁进单测再入错题本 |

</details>

### 闭环工作流总览（含独立上线审计支线）

左侧覆盖从立项到发版的三轨自研闭环，右侧独立承接零接入 MR 上线准入审计：

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./docs/assets/workflow-dark.svg" />
  <source media="(prefers-color-scheme: light)" srcset="./docs/assets/workflow-light.svg" />
  <img src="./docs/assets/workflow-light.svg" alt="Engineering SOP Kit 闭环工作流总览（含独立上线审计支线）" width="100%" />
</picture>

<details>
<summary>展开查看：系统四层正交解耦架构图</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./docs/assets/architecture-dark.svg" />
  <source media="(prefers-color-scheme: light)" srcset="./docs/assets/architecture-light.svg" />
  <img src="./docs/assets/architecture-light.svg" alt="Engineering SOP Kit 系统四层正交解耦架构图" width="100%" />
</picture>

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
├── .claude-plugin/plugin.json      # Claude Code 插件清单 (version: 1.2.1)
├── .codex-plugin/plugin.json       # OpenAI Codex CLI 插件清单 (version: 1.2.1)
├── .cursor-plugin/plugin.json      # Cursor 插件清单 (version: 1.2.1)
├── .github/
│   ├── ISSUE_TEMPLATE/             # GitHub Bug 与提案表单模板
│   ├── PULL_REQUEST_TEMPLATE.md    # 中文 PR 提交与自检清单模板
│   └── workflows/validate.yml      # GitHub Actions 自动化结构与脚本校验 CI
├── CHANGELOG.md                    # 演进 Release Note（与清单 version 强绑定）
├── CONTRIBUTING.md                 # 贡献指南、提交校验与发版维护清单
├── LICENSE                         # MIT 开源协议
├── AGENTS.md                       # 跨工具通用七条工程红线（含只读先诊、真实探针、文档与收口契约）
├── rules/AGENTS.md                 # Antigravity 插件与 Claude Code 全局受控规则块
├── docs/                           # 面向人类团队与开源用户的实战文档（不注入 AI 全局规则）
│   ├── assets/                     # 明暗自适应矢量视觉资产
│   │   ├── banner-{light,dark}.svg
│   │   ├── philosophy-{light,dark}.svg
│   │   ├── workflow-{light,dark}.svg
│   │   └── architecture-{light,dark}.svg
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
