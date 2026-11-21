# Engineering SOP Kit Active Rules

当项目启用 `engineering-sop-kit` 研发闭环流程时，必须严格遵守以下跨阶段铁律（详细步骤按当前阶段按需读取对应 `sop-*` Skill，避免一次性加载冗余上下文）：

1. **统一阶段路由**：启动新项目或任何 Phase 时激活 `sop-navigator`。0→1 立项或重大重构走 `sop-prd-and-arch`（L1 PRD ＋ L2 架构与故事板原型）；已有架构基线的常规 Phase 自动快进跳过 L1/L2，直入 `sop-spec-and-review`（支持 `Spec-Lite` / `Spec-Full` 选档）。
2. **先拍板后动代码**：所有设计、规划与架构变更必须经对应隔离审阅后获用户明确拍板，方可进入下一环节或拉分支写代码。
3. **隔离审阅原则**：产品、架构（L2/L3 双模式）、研发、QA/SDET 与 Diff 审阅均须派发**零草拟历史上下文的只读隔离 Subagent**（对照 `reviewers/*.md`），审阅修补严格 1 轮封顶。
4. **排障先诊断 & 文档边界清晰**：故障排查先只读诊断根因后动手；L3《技术方案》只冻契约/表结构/业务规则/API，严禁混入 `.java/.vue` 物理文件列表或框架编码防雷细节（统一归 L4《实现计划》独占）；生成 Markdown 前自查全角 `～`、Mermaid 双引号及清零占位符。
5. **测试与环境安全**：严格 Red -> Green -> Refactor；E2E 必须跑在隔离库/隔离端口；外部协议变更必跑真实 Canary 探针；禁私改 `.env`/密钥，禁直接本地合入 `main`。
