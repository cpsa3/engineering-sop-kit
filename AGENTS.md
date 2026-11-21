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
8. 单元测试 + 双轨隔离 E2E 回归 (Track A 确定性隔离栈 + 必要时 Track B 真实协议探针)
   └─▶ 9. 对照前置矩阵逐条核销并输出绑定 Commit SHA 的验证报告
10. PR 合入 main + 5 段式错题沉淀 + README 索引更新
```

## 2. 六条不可妥协的工程红线

1. **隔离反回音室（Fresh-Context Maker-Checker）**：产品、架构、计划、测试矩阵与代码 Diff 审查必须由**不继承编写过程对话历史**的只读隔离 Subagent 执行；每轮审阅与修补严格 **1 轮封顶**。
2. **先测试基准，后写业务代码（ATDD + TDD）**：编码前先与用户确认实现计划与《测试用例矩阵》；编码中先看红测失败，再写最小绿码实现。
3. **只读诊断先于动手（Read-Only Diagnosis First）**：收到线上/用户缺陷反馈或排查请求时，先只读定位根因并出方案（必要时跑最小真实请求探针），确认后再改代码。
4. **双轨隔离与真实协议校验**：自动化测试严禁污染开发/生产库（必须独立库/独立端口）；凡修改外部模型或 HTTP multipart/请求体协议，即使 Track A Mock 全绿也必须跑 1 次 Track B / 真实协议 Canary 验证。
5. **文档质量自我稽核**：产出或修改 Markdown 文档后，扫描同段落多个英文半角 `~`（统一改中文全角 `～` 防 GFM 误触发删除线），确保 Mermaid 含括号/斜杠节点用双引号包裹，清零 `{...}` 占位符。
6. **配置与分支安全**：任何设计/规划类请求必须先获用户明确拍板才可改代码；启动带凭证本地服务须通过脚本（`set -a` 加载 `.env`），禁私改 `.env`/密钥，禁本地直接合并入 `main`。
7. **L3 方案 vs L4 计划抽象边界**：`L3 阶段技术方案` 只写范围、逻辑拓扑、表模型/DDL、业务规则、API 契约与 Test Vector（严禁堆砌物理文件列表或框架编码防雷细节）；`L4 实现计划` 独占维护 `Files:` 物理路径与框架级落地避坑约束，严禁反向回灌污染方案。

## 3. 项目栈参数解耦

新项目接入时，在仓库根目录放置 `.sop-profile.yaml`（参考模板 `templates/project-sop.template.yaml`）或项目 `AGENTS.md` / `CLAUDE.md` 中声明单测命令、双轨 E2E 命令、隔离库与 `ui_guardrails`；其余方法论直接复用 `sop-*` Skills。
