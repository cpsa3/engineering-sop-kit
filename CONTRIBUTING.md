# Contributing to Engineering SOP Kit

感谢你关注并参与 `engineering-sop-kit` 的共建！本套件面向多款 AI 编程宿主（Google Antigravity、Claude Code、OpenAI Codex CLI、Cursor），强调**零业务词污染、低上下文占用、高信噪比门禁**。

## 贡献方向

- **新增或改进宿主适配壳**：如新增 AI IDE / CLI 的插件清单或 `scripts/install-links.sh` 挂载支持。
- **强化隔离审阅清单（`reviewers/`）**：补充高价值缺陷检查项（如并发竞态、越权 BOLA、静默失败、无障碍边界）。
- **打磨去业务化模板（`templates/`）与示例（`examples/`）**：提升人机读写分离体验，严禁引入特定公司或私域业务术语。

## 设计红线

1. **一核多壳与渐进披露**：常驻路由 `rules/AGENTS.md` 保持精炼，仅在目标项目存在 `.sop-profile.yaml` 时激活；单个 `SKILL.md` 正文尽量控制在 `60` 行内。
2. **版本与演进留痕**：历史版本说明仅维护在 `CHANGELOG.md` 与 `README.md`，严禁写入 `AGENTS.md`、`rules/AGENTS.md` 或 `SKILL.md`。
3. **Markdown 卫生**：正文数值区间统一使用全角 `～`（禁止同一非代码行出现两个半角波浪号导致 GFM 误触发删除线）。
4. **L3 / L4 边界洁癖**：L3 技术方案（`spec-lite.md` / `spec-full.md`）仅冻结契约、DDL 与业务规则；物理文件路径与框架防雷编码细节归 L4 实现计划（`plan-ledger.md`）或 `spec-express.md`。

## 提交前必跑校验

```bash
bash -n scripts/install-links.sh scripts/validate-kit.sh
./scripts/validate-kit.sh
./scripts/install-links.sh --tool all --mode both --dry-run
./scripts/install-links.sh --tool all --mode both --uninstall --dry-run
```

如果改动涉及版本号升级，请确保 `.claude-plugin/plugin.json`、`.codex-plugin/plugin.json`、`.cursor-plugin/plugin.json` 中的 `"version"` 完全一致，并在 `CHANGELOG.md` 顶部补充对应的 `## [<version>] - YYYY-MM-DD` 章节。
