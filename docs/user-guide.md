# Engineering SOP Kit 实战使用手册

> 本手册面向使用 **Google Antigravity / T3 Code**、**Claude Code**、**OpenAI Codex CLI** 与 **Cursor** 的一线研发、架构与 QA 同学，说明如何安装自检、将存量老项目 60 秒接入 SOP、在不同研发场景下选用合适的工作流，以及如何与「门禁拍板机制」高效协作。  
> 若你负责在团队或组织内统筹推广，请继续阅读 [团队推广与工程治理指南](./team-rollout.md)。

---

## 一、安装模式选型、生效自检与升级卸载

### 1. 选 `--mode skills` 还是 `--mode both`？

[`scripts/install-links.sh`](../scripts/install-links.sh) 提供两种常用安装范围，建议按团队所处阶段选择：

| 安装命令 | 安装内容 | 适用人群与效果 |
|---|---|---|
| `./scripts/install-links.sh --tool all --mode skills` | 仅把 `skills/` 下的 **7 个按需触发 Skill** 软链到各端工具目录 | **零侵入试跑（最推荐团队新人起步）**：不修改全局常驻规则（不碰 `~/.claude/CLAUDE.md`），只在你显式呼出或命中场景时按需加载对应 Skill（例如随时用 `sop-mr-release-audit` 审核他人分支/MR） |
| `./scripts/install-links.sh --tool all --mode both` | `7` 个按需 Skill **＋** Antigravity 插件目录 / Claude Code 全局受控规则块（`<!-- BEGIN engineering-sop-kit -->`） | **完整全生命周期闭环（主力开发推荐）**：在拥有 `.sop-profile.yaml` 的项目、`0→1` 空仓库或显式按 SOP 执行时自动激活全局路由守卫与门禁纪律；未接入 `.sop-profile.yaml` 的老仓默认**静默不打扰** |

> 只需安装给单个工具时，将 `--tool all` 替换为 `antigravity`、`claude`、`codex` 或 `cursor` 即可。所有 `install-links.sh` 与 `--uninstall` 操作都支持先加 `--dry-run` 预演。

### 2. 四端宿主挂载路径与生效自检

执行安装后，脚本创建的目录映射如下：

| 宿主工具 | Skill 软链目标（`skills` / `both`） | 全局插件 / 规则挂载（仅 `both` / `plugin`） | 验证生效方式 |
|---|---|---|---|
| **Google Antigravity / T3 Code** | `~/.gemini/config/skills/sop-*` | `~/.gemini/config/plugins/engineering-sop-kit` | 新开会话询问：`请列出当前已加载的 sop-* Skills` |
| **Claude Code** | `${CLAUDE_CONFIG_DIR:-~/.claude}/skills/sop-*` | `~/.claude/CLAUDE.md` 受控注释块（若已有自定义规则会先自动生成 `.bak.*` 备份）；另可用 `claude --plugin-dir "<kit_root>"` 做单次免安装调试 | 运行 `/skills` 或在对话中问：`确认工程 SOP 规则块和 sop-* skills 是否已生效` |
| **OpenAI Codex CLI** | `${CODEX_HOME:-~/.codex}/skills/sop-*` | 套件根目录含 `.codex-plugin/plugin.json` | 启动 Codex 检查可用 Skills，或在对话中直接点名 `sop-navigator` / `sop-mr-release-audit` |
| **Cursor** | `~/.cursor/skills/sop-*` | 套件根目录含 `.cursor-plugin/plugin.json` | 在 Cursor Agent / Rules 设置页查看 Skills 列表是否出现 `sop-*` |

### 3. 日常升级与安全卸载

- **日常升级**（软链自动指向最新文件）：
  ```bash
  cd /path/to/engineering-sop-kit
  git pull
  ./scripts/validate-kit.sh
  # 若版本更新涉及新增 Skill 或全局路由规则，补跑一次：
  ./scripts/install-links.sh --tool all --mode both
  ```
- **安全卸载**（仅移除本套件创建的软链及 `~/.claude/CLAUDE.md` 中的受控注释块，保留个人自定义规则）：
  ```bash
  ./scripts/install-links.sh --tool all --mode both --uninstall --dry-run
  ./scripts/install-links.sh --tool all --mode both --uninstall
  ```

---

## 二、老项目 60 秒接入（Brownfield Onboarding）

把一个已有业务仓库接入全套工程闭环，**不需要复制任何模板目录**，只需在项目根目录准备 3 个极轻文件：
1. `.sop-profile.yaml`：告诉 AI 你的测试命令、E2E 隔离库、双视口检查和工程红线；
2. `AGENTS.md`（建议 `30～50` 行）：**只写**项目级命令和业务/安全不可妥协底线（严禁把通用 SOP 抄进项目文档）；
3. `CLAUDE.md`（仅 `1` 行正文 `@AGENTS.md`）：让 Claude Code 与其他工具共读同一真源。

### 方式 A：一句话让 AI 自动扫描并初始化（推荐）

在你的业务仓库根目录下打开任意已挂载套件的 AI 工具，直接发送：

> 「请触发 `sop-navigator` 为当前仓库接入 `engineering-sop-kit`：先只读扫描本仓库目录结构、构建/测试脚本（`package.json` / `pom.xml` / `pyproject.toml` / `Makefile` / `scripts/`）及现有文档约定，然后按套件模板生成 `.sop-profile.yaml`、极薄根目录 `AGENTS.md`（`30～50` 行）以及仅含 `@AGENTS.md` 的 `CLAUDE.md`。请先输出配置草案与说明让我确认，不要直接修改业务代码。」

### 方式 B：手工复制最小样例修改

直接参考 [`examples/minimal-project/`](../examples/minimal-project/)（内置真实可读的完整最小样例），或复制 [`templates/project-sop.template.yaml`](../templates/project-sop.template.yaml) 到业务仓根目录并按需调整以下 5 个配置区：

- `project`：项目名、`main_branch`（如 `main` 或 `master`）、特性分支命名规范；
- `docs`：设计、阶段方案、测试、验收报告、MR 审核报告（`reports_dir`）及错题本路径；
- `commands`：`dev_start`、`backend_unit_test`、`frontend_unit_test`、`e2e_track_a`（隔离库）、`e2e_track_b`（真实外部协议 Canary，无则填 `"N/A"`）；
- `isolation`：E2E 专用库、隔离端口与受保护文件（`.env*`、`secrets/`）；
- `ui_viewports` & `ui_guardrails`：移动端（`390x844`）与桌面端（`1280x800`）必检项、项目高频防雷红线，以及触发脉冲 Diff 审阅的高危域（如鉴权、多租户隔离 BOLA、支付、异步锁）。

---

## 三、五大实战场景全流程剧本（Prompt Cookbook）

整套套件共包含 **7 个正交 Skill**，按「立项规划 → 分档设计 → 计划矩阵 → TDD 编码与脉冲审 → 验收沉淀」或「上线前只读把关」两条主线运转。你不需要记忆内部文件名，直接按下面 5 类场景开口即可。

### 场景 1：`0→1` 新项目立项与大重构（`Full-Track` · Step 0A–0B）

- **触发时机**：新建独立服务/应用，或缺少 L1 产品方案、L2 系统架构与全流程原型时。
- **自动流转**：`sop-prd-and-arch` 依次引导 `0A`（L1 PRD + `prd-challenger` 零历史审阅）→ `0B`（L2 技术架构 + 全流程平铺故事板 HTML 原型 + `architect Mode A` 零历史审阅）。
- **可以直接这样说**：
  > 「这是一个 `0→1` 新项目，请按 `engineering-sop-kit` 的 **L1 PRD（Step 0A）** 先行规划：我要做一个『支持多租户配额管理的文档审校平台』，先跟我澄清目标用户、核心闭环指标与非目标边界，再起草 PRD 并派发 `prd-challenger` 独立审阅后给我拍板。」
- **你会在关口收到什么**：一份 `YYYY-MM-DD-<project>-产品方案设计.md`（所有页面与异常态全屏线框、H1～H3 验证假设）和一张紧凑的 **四要素阶段收口汇报卡**；拍板后才进入 `0B` L2 架构与原型。

### 场景 2：日常小增量开发（`Express-Track` · Step 1E 单门禁直通）

- **自动命中条件**：`0` DDL 变更 ＋ 复用现有鉴权/网关/签名基础设施 ＋ 预计核心实现文件 `<= 8` 个（净增改业务代码 `< 600` 行）。
- **安全防偷懒守卫**：即使文件数 `<= 8`，只要涉及**破坏性公开 API 变更、核心计费/状态机重构、或新的无幂等外部写操作**，系统会强制升档为 `Spec-Lite`/`Spec-Full`。
- **自动流转**：`sop-spec-and-review` 产出一份 `<= 200` 行的三合一轻量方案与实现计划（含 `30 秒人类拍板摘要卡` + Delta 契约 + 内嵌核心测试简表）→ 并行派发 `senior-dev` 与 `qa-sdet` 零历史双审 → **单次拍板直通 TDD 编码**，跳过独立 L4 Plan 与独立 Testing Matrix，大幅降低轻量改动仪式感。
- **可以直接这样说**：
  > 「基于现有用户网关和 RBAC 体系，新增一个『按时间范围导出操作审计日志 CSV』接口与前端导出按钮。请按 **Express-Track** 先做评估：如果符合条件，直接出一页三合一轻量方案并完成 `senior-dev` + `qa-sdet` 并行审阅后让我拍板。」

### 场景 3：中大型 / 高合规迭代（`Fast-Track` · Step 1–10 完整闭环）

- **适用时机**：需要新增数据库表（`1～2` 张以上）、改写关键协议/状态机、或重型多端联调（`Spec-Lite` 适用标准迭代；`Spec-Full` 严格用于 `0→1` 新建加密签名体系、复杂/破坏性 DDL 或影子双跑）。
- **四步标准接力与开口方式**：
  1. **冻结契约与规则（`sop-spec-and-review`）**  
     > 「我们要启动 Phase 2『多级审批流与定时催办』，涉及新增 2 张审批单表与回调验签。请走 `sop-spec-and-review`（自判 `Spec-Lite` 或 `Spec-Full`），先产出 L3 技术方案（首屏放 30 秒拍板摘要卡，已有上游契约仅写路径与 Delta 表）并过 `architect Mode B` 隔离审阅。」
  2. **冻结计划台账与左移测试矩阵（`sop-plan-and-qa-matrix`）**  
     > 「L3 技术方案确认冻结。请进入 `sop-plan-and-qa-matrix`，读取历史错题本并产出 L4 功能实现计划与参数化折叠测试矩阵（同构枚举/错误码折叠为参数化用例），经 `senior-dev` 与 `qa-sdet` 并行审阅后等我确认。」
  3. **分支 TDD 编码与脉冲 Diff 审查（`sop-tdd-and-pulse-review`）**  
     > 「计划与测试矩阵确认冻结。请基于主干切 `feature/phase2-approval` 分支，严格按 Red→Green→Refactor 推进：遇到跨前后端边界、高危安全域或达到阈值时自动触发零历史 `fresh-context-diff` 脉冲审查，并实时回写台账与矩阵核销状态。」
  4. **双轨 E2E 验收、错题沉淀与提 PR（`sop-e2e-report-and-learn`）**  
     > 「所有任务和单测已绿，请执行 `sop-e2e-report-and-learn`：跑全量单测 ＋ 隔离栈 Track A E2E（含 UI 截图目检）＋ 真实外部网关 Canary 探针，随后生成绑定最终 `Code SHA` 的验收报告、扫描 `git log` 沉淀高信号真坑、同步 `README.md`，收口文档后推分支发起中文 PR。」

### 场景 4：零接入上线前 MR / 分支准入审计（`Gatekeeper` · `sop-mr-release-audit`）

- **最大特点**：**无需 `.sop-profile.yaml`**，可以在任意老仓库对同事或自己即将合入生产/主干的分支做只读上线准入审计，不会修改业务代码。
- **两种深度自适应**：
  - `Standard`（`<= 20` 业务文件、`<= 1000` 行净变更、无 SQL/DDL/依赖改动）：单核通读变更与调用链上下游并四维把关；
  - `Deep`（超过规模阈值、触及 SQL/DDL/核心依赖/鉴权，或你在口令中写了「`深审`」）：主控先采集全部 CLI 事实与附件清单，**并发派发双轨零历史子代理（`Dev+Arch || QA+SRE`）盲审**，再去重汇总。
- **三条开箱即用的触发口令**：
  - **日常审他人分支**：`用 sop-mr-release-audit 审核 feat/order-export 对比 master 的上线准入风险`
  - **大版本强制深审**：`用 sop-mr-release-audit 深审 release/v2.4 对比 main`
  - **带上线自述清单零信任核验**：`用 sop-mr-release-audit 深审 feature/billing 对比 main，并核验这份改动说明与真实 Git/测试事实是否一致：<粘贴 PR 描述或附文件>`
- **也可独立执行预检脚本**（快速看 SHA、两点回归漂移、三点净变更与高危雷达）：
  ```bash
  /path/to/engineering-sop-kit/scripts/mr-audit-preflight.sh --repo /path/to/your-repo --base origin/main --head feature/xxx
  ```

### 场景 5：生产 / 测试缺陷排障（只读先诊 ＋ 错题飞轮）

- **规则保障**：遵循套件 [`AGENTS.md`](../AGENTS.md) 红线第 3 条与 `sop-tdd-and-pulse-review` 纪律——先只读定位根因并查阅 `<pitfalls_file>`，站在用户界面业务概念沟通，确认方案后再补 Red 回归测试，修完将可复用真坑写进自动测试与五段式错题本。
- **可以直接这样说**：
  > 「测试环境在导入第 4 列包含空值时界面一直转圈无提示（附上截图/日志）。请先按 SOP 做只读排查并核对 `docs/guides/pitfalls-handbook.md`，告诉我用户视角的问题原因与修复方案，确认后再按 TDD 补回归测试修复。」

---

## 四、理解人机协作契约：为什么 AI 会停下来等你？

初次使用本套件时，最常见的一个体感差异是：**AI 在出完方案或审查报告后，会主动停下来等待，而不是直接替你改业务代码。**

这是为了彻底消除「AI 误解需求直接写错 30 个文件」而设计的结构化门禁。每次抵达阶段出口时，AI 都会收口成一张紧凑的 **「四要素阶段收口汇报卡」**（不在聊天窗复述数百行文档）：

> **阶段收口示例（仅供理解交互格式）**
> 1. **交付物清单**：`spec-express.md`（[`docs/phases/phase-1/2026-12-03-Phase1-轻量方案与实现计划.md`](#)｜168 行，影响 4 个文件｜状态：`🟡 待拍板`）
> 2. **审阅与门禁结论**：`senior-dev` `PASS`（已修补租户 ID 越权校验缺口）；`qa-sdet` `PASS`（补齐 403 与空列表边界参数化用例）
> 3. **待拍板取舍**：同步导出限制 `10,000` 行内直下（推荐） vs 异步任务导出（多 1 张任务表，需升档 `Lite`）
> 4. **下一阶段入口**：`Step 1E (Express 三合一) ──▶ 明确拍板后直接切分支进入 Step 5 TDD 编码`

- **什么是有效拍板**：明确的指令词，如「`确认，按推荐方案继续`」「`选方案 A，开始实施`」「`冻结矩阵，切分支开写`」。
- **什么是无效/模糊确认（AI 会拒绝猜着动手）**：`「嗯」`、`「好的」`、`「知道了」`、`「你看着办」`。当你还在思考或只是礼貌回应时，这层保护可以防止 AI 擅自写代码。
- **每关 `1` 轮自动修补封顶**：隔离审阅 Subagent 发现客观漏洞时，主 AI 最多自动修补 `1` 轮；如果涉及业务或架构取舍，会直接交回给你拍板，避免死循环内耗。

---

## 五、进阶定制与高频 FAQ

### Q1：某个模板（例如 MR 审计报告或测试矩阵）我想加公司特定字段，必须改整个套件吗？
不用。采用 **「单文件本地优先覆盖」**：只需把套件 [`templates/`](../templates/) 中你想定制的那 1 个文件复制到你业务仓的 `docs/templates/`（保持同名，如 `docs/templates/mr-release-audit-report.md`）并按需修改即可。其余未拷贝的模板依然自动继承全局套件母版，享受集中升级。

### Q2：装了 `--mode both` 后，如果我只是开一个没接入 SOP 的老项目改两行配置，AI 会不会突然逼我写 PRD？
不会。[`rules/AGENTS.md`](../rules/AGENTS.md) 明确约束常驻路由**仅**在以下三种情况激活：① 工作区根目录存在 `.sop-profile.yaml`；② 空仓库明确发起 `0→1` 新建工程；③ 你显式要求「按 SOP 执行」（另 `sop-mr-release-audit` 可在任意仓库按需单独触发 MR 审计）。存量普通小改不会触发重流程。

### Q3：如果在一个已接入 `.sop-profile.yaml` 的项目里，我就想快速改一个按钮文案或修复一句拼写错误，也要走方案评审吗？
日常微调文案、日志级别、纯样式 1～2 行修正等无需新契约的杂项任务，直接在 Prompt 里说清楚「仅作微调、免出方案、跑相关单测验证即可」，不需要走完整阶段文档流程；只要改动触及接口、状态逻辑或跨文件协作，建议走 `Express-Track`（1 页短文档一次拍板即可）。

### Q4：为什么有时候隔离审阅 Subagent 需要主 AI 帮它内联资料？
部分运行环境的只读 Subagent 存在**工作区沙箱隔离**，无法直接读取项目外部的 `~/.gemini/`、`~/.claude/` 套件清单或临时附件路径。本套件已在各 `SKILL.md` 内置沙箱兼容纪律：主 AI 会自动先读取 `reviewers/*.md` 与外部清单/Git 事实并内联进 Subagent Prompt，确保审阅流程稳定不超时。

### Q5：多人协作时，怎么让团队成员始终用上同一套最新版模板与审阅清单？
团队成员统一通过 git 软链安装本套件。平时升级只需在套件目录执行 `git pull && ./scripts/validate-kit.sh`（若团队锁版本管理，可统一 `git checkout v1.2.0`）。详细推广与治理建议见 [团队推广与工程治理指南](./team-rollout.md)。
