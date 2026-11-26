# Phase X · {阶段/特性名称} 实现计划与执行台账

> **关联方案**：[`YYYY-MM-DD-PhaseX-技术方案.md`](./YYYY-MM-DD-PhaseX-技术方案.md)  
> **关联测试矩阵**：[`YYYY-MM-DD-PhaseX-测试用例矩阵.md`](../testing/YYYY-MM-DD-PhaseX-测试用例矩阵.md)  
> **分支约定**：`feature/phaseX-{slug}`（严禁直接在本地合入主分支）  
> **审阅状态**：🟡 待「研发 + 测试」双路并行隔离审阅 / 🟢 已冻结（准许开发）  

---

## 零、30秒人类拍板摘要卡 (Executive TL;DR)

| 评估维度 | 本期施工预估 | 关键说明 |
|---|---|---|
| **体量与文件数** | 新增 `X` / 修改 `Y` 业务文件（约 `Z` 净行），测试文件 `W` 个 | `DB 迁移：N 项` · `Task 数：M 个` |
| **老代码排雷 Top 3** | {1. 框架拦截/注入坑；2. 存量判空/类型坑；3. 路由匹配/超时预算坑} | 已锁死在对应 Task 护栏中 |

---

## 一、阶段目标与价值背景（Goal & Context）

* **本阶段核心目标**：{2～3 条精准说明本阶段可验收的功能行为与工程边界，包含成功路径与降级路径}。
* **关联业务价值**：

| 子目标 | 对应角色/场景 | 优先级 | 关联 Task |
|---|---|:---:|---|
| {能力 1} | {使用方} | `P0` | `Task X.1～X.2` |
| {能力 2} | {使用方} | `P1` | `Task X.3～X.4` |

---

## 二、任务总览与实时执行台账（Plan & Ledger 合一）

| Task 编号 | 模块与任务名 | 对应矩阵 TC-ID | 前置依赖 | 预期产出/验证命令 | 状态 | Commit SHA |
|---|---|---|---|---|---|---|
| **Task X.1** | {数据库迁移与领域模型} | `TC-PX-01` | 无 | 迁移通过 + 领域单测全绿 | `⬜ 待办` | `-` |
| **Task X.2** | {核心业务 Service 与异常降级} | `TC-PX-02`, `TC-PX-03` | `Task X.1` | 后端单测全绿 | `⬜ 待办` | `-` |
| **Task X.3** | {API 控制器与鉴权/BOLA 校验} | `TC-PX-02` | `Task X.2` | 脉冲审查基准 1 + 单测全绿 | `⬜ 待办` | `-` |
| **Task X.4** | {前端页面 / 客户端与交互接入} | `TC-PX-01`, `TC-PX-03` | `Task X.3` | 前端单测与生产构建通过 | `⬜ 待办` | `-` |
| **Task X.5** | {Mock 桩 + 夹具 + E2E 自动化脚本} | `TC-PX-01`～`TC-PX-04` | `Task X.4` | Track A 全量 E2E 通过 | `⬜ 待办` | `-` |

> 状态字典：`⬜ 待办` / `🔄 进行中` / `✅ 已完成`（仅在 Red→Green→Refactor 验证通过并 Commit 后改为 `✅ 已完成`）

---

## 三、逐 Task TDD 施工拆解

### Task X.1：{任务名称}
* **涉及文件（Files）**：
  * Create / Modify: `{exact_file_path}`
  * Test: `{exact_test_path}`
* **框架与实现避坑约束（Implementation Guardrails）**：
  * {记录事务隔离、框架生命周期（如 Servlet Filter vs MVC 异常拦截、Spring Bean 注入排序）、序列化/TypeHandler、前端路由时序与防 N+1 等代码级落地约束}
* **TDD 施工步骤（Step）**：
  1. **Red**：先编写失败断言，运行单测确认因功能缺失失败（而非编译/语法错误）。
  2. **Green**：编写满足契约的最小实现使测试通过。
  3. **Refactor**：消除重复逻辑并保持测试全绿。
* **核心测试断言（Test Cases）**：
  * `{TestClassOrSpec}`：
    * `[正常路径]` {预期输出与落盘状态}
    * `[边界/权限异常]` {空输入、403 越权、超时降级断言}
* **建议提交（Commit）**：
  ```bash
  git commit -m "feat(phaseX): {任务简述}"
  ```

---

## 四、脉冲代码审查检查点规划（Adaptive Pulse Checkpoints）

| 触发点 | 触发条件 | 审查范围 | 状态 |
|---|---|---|---|
| **脉冲 1** | 后端契约收口 → 前端开工前（跨端边界） | `base..backend_head` | `⬜ 待触发` |
| **脉冲 2** | 命中高危域（鉴权/BOLA/并发锁/外部协议/批量导入）或累计超 30 文件 | `prev_reviewed..HEAD` | `⬜ 待触发` |
| **Pre-PR 终审** | 全部 Task 收口进入 E2E 门禁前（必选关门项） | `last_reviewed..HEAD` + 矩阵 P0/P1 核对 | `⬜ 待触发` |

---

## 五、编译与分阶段验证节点

| 验证节点 | 触发时机 | 精确验证命令（对齐 `.sop-profile.yaml`） |
|---|---|---|
| 节点 1 | 后端 Task 收口后 | `{backend_unit_test}` |
| 节点 2 | 前端 Task 收口后 | `{frontend_unit_test}` |
| 全量门禁 | 全部 Task 完成进入 Step 4 | `{backend_unit_test}` && `{frontend_unit_test}` && `{e2e_track_a}` |

---

## 六、阶段完成标准（Exit Checklist）

- [ ] 后端/前端所有新增与修改模块的 TDD 红绿测试 100% 通过
- [ ] 权限与多租户隔离（BOLA / 401 / 403）单测断言 100% 覆盖
- [ ] 经 QA/SDET 隔离审阅冻结的《测试用例矩阵》全部 `P0/P1` 自动化用例 100% 落地且未削弱断言
- [ ] 若涉外部模型或 HTTP multipart 协议变更，已通过 1 次 Live Canary / 真实协议探针验证
- [ ] 验证报告已绑定最终 Commit SHA 并完成矩阵逐条核销，文档与 README 索引同步更新
