# Minimal Project Onboarding Example

本目录展示一个真实业务仓库接入 `engineering-sop-kit` 所需的**最小文件集**（零模板预拷贝、零通用 SOP 重复粘贴）。

## 目录结构

```text
minimal-project/
├── .sop-profile.yaml                                         # 项目技术栈、测试命令、隔离库与 UI 守卫声明
├── AGENTS.md                                                 # 极薄项目规约（只写本项目命令与领域底线）
├── CLAUDE.md                                                 # 仅 1 行 @AGENTS.md，供 Claude Code 共读唯一真源
└── docs/
    └── phases/
        └── phase-1/
            └── 2026-11-26-Phase1-导出账单轻量方案与实现计划.md  # Express-Track 三合一短文档范例
```

## 如何在你自己的项目中使用

1. 将 `.sop-profile.yaml`、`AGENTS.md`、`CLAUDE.md` 复制到你的业务仓库根目录。
2. 按实际技术栈修改 `.sop-profile.yaml` 中的测试命令、E2E 隔离库和 `ui_guardrails`。
3. 无需复制本套件的 `templates/` —— 仅当你需要定制某一具体模板时，在业务仓库的 `docs/templates/` 下放入同名文件即可按单文件本地优先覆盖。
4. 在已安装 `engineering-sop-kit` 的 AI 宿主中，直接按场景下达需求（完整剧本见 [`docs/user-guide.md`](../../docs/user-guide.md)）：
   - **老仓自动接入**：`触发 sop-navigator 扫描当前仓库脚本与结构，为我生成 .sop-profile.yaml、30～50 行 AGENTS.md 与 CLAUDE.md 草案`
   - **0→1 新立项（Full-Track）**：`按 SOP 从 L1 PRD 开始规划这个项目`
   - **日常小增量（Express-Track）**：`基于现有鉴权与网关，按 Express-Track 评估“导出月度账单 CSV”并出轻量方案后等我拍板`
   - **中大型建表迭代（Fast-Track）**：`启动 Phase 2『多级审批流』，按 Fast-Track 从 L3 技术方案开始规划并过架构师隔离审阅`
   - **零接入上线前 MR 审计（Gatekeeper）**：`用 sop-mr-release-audit 审核 <分支名> 对比 main 的上线准入风险`（大变更可加 `深审`）
