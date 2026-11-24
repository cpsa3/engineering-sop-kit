# Engineering Closed-Loop SOP (跨工具 AI 研发闭环规约)

> 本规则适用于所有接入 `engineering-sop-kit` 的工程项目，保持极简红线；全生命周期（L1 PRD → L2 系统架构与原型 → L3 阶段 Spec → L4 计划与左移测试 → TDD 编码 → E2E 验收与沉淀）均已内聚于本套件的 6 个渐进加载 `sop-*` Skill 中，无需分散切换其他规范套件。

## 1. 上下游全周期定位（自适应 Full-Track / Fast-Track）

```text
[Full-Track（0→1 新项目 / 大架构调整时启用，已有基线常规迭代自动跳过）]
0A. L1 产品方案 (PRD，全屏线框无略写) ─▶ prd-challenger 只读隔离审阅 ─▶ 用户拍板
0B. L2 系统架构 (ADR/SSOT/ACL) + 全流程故事板 HTML 原型 ─▶ architect(Mode A) 审阅 ─▶ 用户拍板
   │
   ▼ [Fast-Track（常规 Phase 迭代起点）]
1. L3 阶段技术方案 (Spec-Lite / Spec-Full) ─▶ 2. architect(Mode B) 隔离审阅 ─▶ 用户拍板
3. L4 功能实现计划 (Plan+台账) + 测试用例矩阵 (ATDD+金字塔分层)
   └─▶ 4a. 资深研发隔离审阅 || 4b. 测试专家(QA/SDET)隔离审阅 ─▶ 用户确认基准
5. 特性分支 ATDD/TDD 编码 (Red -> Green -> Refactor，对照矩阵逐条落实)
   └─▶ 6. 自适应脉冲 / Pre-PR 隔离 Diff 审查 (含矩阵 P0/P1 双向核查) ─▶ 7. 缺陷清零
8. 单元测试 + 双轨隔离 E2E 回归 (Track A 确定性隔离栈 + 必要时 Track B 真实协议探针；有 UI 改动时基于本地忽略目录截图目检关键画面)
   └─▶ 9. PR 前封版文档汇总 (绑定最终 Code SHA 的矩阵销账报告 + 审视 git log 宁缺毋滥沉淀真坑 + README 同步)
10. 洁净门禁复核 (确认代码零漂移与工作区干净) 后推送分支并发起 PR 合入 main
```

## 2. 六条不可妥协的工程红线

1. **隔离反回音室（Fresh-Context Maker-Checker）**：产品、架构、计划、测试矩阵与代码 Diff 审查必须由**不继承编写过程对话历史**的只读隔离 Subagent 执行；每轮审阅与修补严格 **1 轮封顶**。
2. **先测试基准，后写业务代码（ATDD + TDD，防伪测与膨胀）**：编码前先与用户确认实现计划与《测试用例矩阵》；编码中先看红测失败（确认因功能缺失失败），再写最小绿码实现；一个测试只验证一个行为，优先使用真实对象、仅在必要时 Mock；禁止先写实现再补测试、用“我手动测过了”替代自动化测试或保留未测试的兜底代码；共性缺陷能写进自动化测试的优先用测试代码锁死。
3. **只读诊断先于动手 ＋ 用户视角沟通**：收到线上/用户缺陷反馈或排查请求时，先只读定位根因（扫读 `<pitfalls_file>`）并出方案确认后再改代码，且站在用户界面业务概念沟通，避免抛出底层库中间坐标或无关调试噪音。
4. **双轨隔离与真实协议校验**：自动化测试严禁污染开发/生产库（必须独立库/独立端口）；凡修改外部模型或 HTTP multipart/请求体协议，即使 Track A Mock 全绿也必须跑 1 次 Track B / 真实协议 Canary 验证。
5. **文档质量与 Mermaid 语法防踩坑**：产出或修改 Markdown 文档后，扫描同段落多个英文半角 `~`（统一改中文全角 `～` 防 GFM 误触发删除线），确保 Mermaid 含括号/斜杠/空格节点用双引号 `""` 包裹，**ER 图关系线左侧禁止出现 `}` 且属性严格遵循 `<type> <name> [<key>]` 顺序**，清零 `{...}` 占位符。
6. **配置、文件安全与中文 PR**：设计/规划先描述界面布局、交互逻辑、数据模型与技术路径并获明确拍板（`嗯/好/你看着办` 不算授权）；覆盖/删除文件前先用绝对路径检查并留备份，改 `.env`/密钥/数据库/外部参数前先备份（`cp .env .env.bak.$(date +%Y%m%d-%H%M%S)`）、说明影响范围并获同意，跨目录一律使用绝对路径；本地带凭证服务统一脚本 `set -a` 启动，改 `.env` 后重启生效；**GitHub PR 标题与正文统一使用中文**，禁本地直接合并入 `main`。
7. **L3 方案 vs L4 计划抽象边界**：`L3 阶段技术方案` 只写范围、逻辑拓扑、表模型/DDL、业务规则、API 契约与 Test Vector（严禁堆砌物理文件列表或框架编码防雷细节）；`L4 实现计划` 独占维护 `Files:` 物理路径与框架级落地避坑约束，严禁反向回灌污染方案。

## 3. 文档命名与分层存放规范

项目内业务与设计 Markdown 文档统一使用 `YYYY-MM-DD-中文名.md` 格式命名，按职能分层存放（模板优先读项目 `docs/templates/` 定制版，缺省回退 `engineering-sop-kit/templates/`）：

| 目录 | 用途 |
|---|---|
| `docs/design/` | 跨阶段设计决策：`product/`（PRD）、`architecture/`（架构与 ADR）、`ai/`（模型/ASR/RAG/导入方案）、`integration/`（对接与 Open API 规范） |
| `docs/phases/` | 各阶段实现计划与技术方案（如 `phase1-mvp-core/YYYY-MM-DD-Phase1-功能实现计划.md`） |
| `docs/testing/` | 测试方案、评测集、测试用例矩阵、自动化验证报告 |
| `docs/guides/` | 部署指南、对接指南、操作手册、开发踩坑教训与经验进化手册 |
| `docs/reports/` | 代码审核、兼容性核查、现状盘点 |
| `docs/assets/` | 统一资源（`prototypes/` 可点击 HTML 原型、`screenshots/` 真机或 E2E DOM 截图） |
| `docs/data/` | 预置规范库、热词表、CSV/JSON/SQL 数据文件 |
| `docs/templates/` | 项目级重用模板文件（统一使用 `中文名模板.md` 或对应文件名命名，无需日期前缀） |

## 4. 项目栈参数解耦

新项目接入时，在仓库根目录放置 `.sop-profile.yaml`（参考模板 `templates/project-sop.template.yaml`）与薄版根目录 `AGENTS.md`（仅放命令与业务/UI 红线 ＋ 1 行 `@AGENTS.md` 的 `CLAUDE.md`），声明单测命令、双轨 E2E 命令、隔离库与 `ui_guardrails`；其余方法论直接复用 `sop-*` Skills。
