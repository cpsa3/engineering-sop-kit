# Engineering SOP Kit (`一核多壳 · L1～L4 全生命周期 AI 研发闭环套件`)

> 融合 `authoring-technical-specs` 的全套规范模板精华与多项目工程实战沉淀，打造从 **L1 产品 PRD → L2 系统架构与故事板原型 → L3 阶段 Spec(Lite/Full) → L4 计划台账与左移测试矩阵 → ATDD/TDD → 脉冲 Diff 审查 → 双轨 E2E 门禁 → 矩阵销账报告 → PR 与错题复盘** 的唯一统一闭环入口。
> * **一套通用内核**：遵循 [`agentskills.io`](https://agentskills.io) 开放标准的 6 个按需渐进加载 Skill ＋ 5 份零历史隔离审阅清单 ＋ 9 套去业务化工程模板；
> * **多套轻薄外壳**：原生兼容 **Google Antigravity**、**Claude Code**、**OpenAI Codex CLI** 与 **Cursor**，无需再分开记忆并手动串联多套文档/评审 Skill。

---

## 一、全生命周期闭环视图（自适应 Full-Track / Fast-Track）

```mermaid
flowchart LR
    U0["0A. L1 产品 PRD\n(0→1新项目启用)"] --> G0A{"prd-challenger\n隔离审阅"}
    G0A -->|"拍板"| U1["0B. L2 系统架构\n＋ 故事板原型"]
    U1 --> G0B{"architect Mode A\n隔离审阅"}
    G0B -->|"拍板"| S1["1. L3 阶段 Spec\n(Lite / Full 选档)"]
    S1 --> G1{"2. architect Mode B\n隔离审阅"}
    G1 -->|"清零 P0/P1 + 用户拍板"| S2["3. 实现计划(台账)\n＋ 测试用例矩阵"]
    S2 --> G2A{"4a. 资深研发\n隔离审阅"}
    S2 --> G2B{"4b. 测试专家\n隔离审阅"}
    G2A -->|"并行汇合 + 用户确认"| S3["5. 分支 ATDD/TDD\n红绿重构编码"]
    G2B -->|"并行汇合 + 用户确认"| S3
    S3 -->|"边界 / 高危 / 30文件 / Pre-PR"| G3{"6. 隔离 Diff 审查\n＋ 矩阵覆盖核对"}
    G3 -->|"7. 缺陷清零"| S4["8. 全量单测 + 双轨 E2E\n(UI 改动看本地截图)"]
    S4 --> S5["9. 报告(Code SHA) + README\n＋ git log 宁缺毋滥复盘"]
    S5 --> S6["10. 洁净门禁复核\n＋ 发起 PR 合入 main"]
```

---

## 二、目录结构（6 Skills · 5 Reviewers · 9 Templates）

```text
engineering-sop-kit/
├── plugin.json                     # Antigravity 原生插件清单
├── .claude-plugin/plugin.json      # Claude Code 插件清单
├── .codex-plugin/plugin.json       # OpenAI Codex CLI 插件清单
├── .cursor-plugin/plugin.json      # Cursor 插件清单
├── AGENTS.md                       # 跨工具通用工程铁律（含只读先诊、真实探针与文档自检）
├── rules/AGENTS.md                 # Antigravity 插件随包激活规则
├── skills/                         # 6 个开放标准模块化 Skill（按阶段渐进加载）
│   ├── sop-navigator/              # 阶段路由、Fast/Full Track 自适应判定与新项目接入
│   ├── sop-prd-and-arch/           # Step 0A～0B：L1 PRD ＋ L2 系统架构 ＋ 故事板 HTML 原型
│   ├── sop-spec-and-review/        # Step 1～2：L3 阶段 Spec (Lite/Full 双档) 与架构隔离审阅
│   ├── sop-plan-and-qa-matrix/     # Step 3～4：计划台账合一＋左移测试矩阵＋研发/QA 双路并发审阅
│   ├── sop-tdd-and-pulse-review/   # Step 5～7：ATDD/TDD 编码与脉冲/Pre-PR Diff 审查
│   └── sop-e2e-report-and-learn/   # Step 8～10：双轨 E2E/看图、PR 前报告/README/错题收口与 PR
├── reviewers/                      # 5 位零历史隔离审阅专家检查清单
│   ├── prd-challenger.md           # L1 产品不脑补、全屏无漏、隐含假设、奥卡姆防伪需求
│   ├── architect.md                # 双模式：Mode A (L2 全局架构) / Mode B (L3 阶段施工)
│   ├── senior-dev.md               # 代码拆解精确度、框架陷阱、TDD 可测性
│   ├── qa-sdet.md                  # 静默失败盲区、测试金字塔分层、真实协议探针核查
│   └── fresh-context-diff.md       # 读取 .sop-profile.yaml ui_guardrails，无业务硬编码
├── templates/                      # 9 套技术栈无关模板
│   ├── project-sop.template.yaml   # 项目栈画像（单测/E2E/隔离库/视口/ui_guardrails）
│   ├── prd-mvp.md                  # L1 产品方案设计模板（含全屏线框与 H1～H3 假设）
│   ├── arch-design.md              # L2 系统架构模板（含 ADR 矩阵、6层拓扑与 Day-1 租户）
│   ├── spec-full.md                # L3 阶段技术方案完整版（14 章高合规/跨系统/Test Vector）
│   ├── spec-lite.md                # L3 阶段技术方案精简版（常规敏捷阶段）
│   ├── plan-ledger.md              # L4 计划与台账合一模板（含 Goal/验证节点/Exit Checklist）
│   ├── testing-matrix.md           # ATDD 分层测试用例矩阵与双向核销记录模板
│   ├── e2e-report.md               # 含 390×844 零溢出 & 1280×800/<880px 折叠硬门槛
│   └── pitfalls-handbook.md        # 5 段式双层进化错题本模板
└── scripts/
    ├── install-links.sh            # 跨工具挂载脚本（默认安全 --mode skills）
    └── validate-kit.sh             # 全量校验清单、Skill、模板必填章、去业务化与 ~ 防线
```

---

## 三、跨工具挂载使用指南

### 1. 自检与预演（不修改本机磁盘）
```bash
./scripts/validate-kit.sh
./scripts/install-links.sh --dry-run
```

### 2. 推荐挂载方式
```bash
# 默认方式（推荐）：同时挂载 6 个 Skill + Antigravity 常驻路由插件 + Claude Code 全局 @AGENTS.md 引用
./scripts/install-links.sh --tool all --mode both

# 若只需挂载被动按需触发的 6 个 Skill（不激活全局常驻路由）
./scripts/install-links.sh --tool all --mode skills
```

* **关于原有独立技能 `authoring-technical-specs` / `prd-review`**：仓库中原文件夹继续保留不影响既有记录；启用本套件后，全生命周期研发可直接统一通过 `sop-*` 推进，如希望避免全局 Skill 列表重复触发，可按需移除旧技能软链。
* **Claude Code 额外按目录调试插件**：
  ```bash
  claude --plugin-dir "/Users/jiechuan/Documents/AI思考/agent-skills/engineering-sop-kit"
  ```

---

## 四、新项目 30 秒接入流程（免拷贝全套 SOP 与模板）

1. **栈画像（必需）**：复制 `templates/project-sop.template.yaml` 为新项目根目录 `.sop-profile.yaml`，填入启停/测试命令、隔离 E2E 库与 `ui_guardrails`。
2. **极薄项目规约（推荐 30～50 行，兼容双端 Agent）**：在项目根目录创建 `AGENTS.md`（**只写**构建测试命令与业务/UI 红线，不抄通用 SOP），并配一个仅有 1 行 `@AGENTS.md` 的 `CLAUDE.md`，使 Antigravity、Claude Code、Codex 与 Cursor 读取同一真相源。
3. **模板扩展（默认零拷贝，本地优先）**：新项目无需预先复制 `docs/templates/`；若日后某项目需要个性化模板，只需把该模板文件放进项目 `docs/templates/` 即可单文件覆盖，其余模板仍自动消费 `sop-kit/templates/` 母版。
4. 直接向任意 AI 工具发起任务：
   * 0→1 新项目：“从 L1 PRD 开始规划新项目”（由全局常驻路由自动激活 `sop-navigator`）
   * 已有基线的常规迭代：“进入 Phase X 技术方案设计”
