## 改动摘要

<!-- 请简要说明本 PR 解决的问题、改动动机与影响范围（推荐使用中文描述） -->

- 改动类型（保留适用项）：`新功能` / `审阅清单增强` / `模板优化` / `脚本与CI` / `文档与样例`
- 核心变更说明：

## 提交前自检清单

- [ ] 已运行 `bash -n scripts/install-links.sh scripts/validate-kit.sh scripts/mr-audit-preflight.sh` 且无语法报错
- [ ] 已运行 `./scripts/validate-kit.sh` 并全部通过
- [ ] 已确认不包含任何私域项目名、真实账号/域名或特定业务硬编码
- [ ] Markdown 数值区间已使用全角 `～`（无同行双半角 `~` 误触发删除线风险），`~/` 路径均已包裹在反引号中
- [ ] 若涉及跨端挂载脚本或规则修改，已运行 `./scripts/install-links.sh --tool all --mode both --dry-run` 核对挂载结果
- [ ] 若涉及版本升级，已同步更新 3 份宿主插件清单 `"version"` 与 `CHANGELOG.md`
