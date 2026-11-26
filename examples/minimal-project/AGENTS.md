# acme-billing-portal · 项目工程规约

> **跨工具唯一真源**：通用研发闭环 SOP、设计评审与 TDD 铁律已由全局 `engineering-sop-kit` 驱动，项目栈与守卫参数见 [`.sop-profile.yaml`](./.sop-profile.yaml)；[`CLAUDE.md`](./CLAUDE.md) 通过 `@AGENTS.md` 同步继承。本文件仅保留本项目专属命令与领域红线。

## 1. 常用开发与验证命令

- 本地启动：`./scripts/start-dev.sh`（自动 `set -a` 加载 `.env`，修改 `.env` 后须重启）
- 后端单测：`./mvnw test`
- 前端单测与构建：`npm --prefix web test && npm --prefix web run build`
- 隔离栈 E2E：`./scripts/run-e2e.sh`（独立 `acme_billing_e2e` 库与 `18080 / 15173` 端口）

## 2. 本项目专属领域红线

1. **多租户隔离（BOLA 防线）**：所有查询与导出接口必须从已验签 JWT 提取 `tenantId`，严禁信任前端入参中的 `tenantId`。
2. **金额精度铁律**：数据库与 DTO 统一以 `amountCents`（`BIGINT` / `long`）存储与传输，禁止使用 `double` / `float` 参与金额计算。
3. **CSV 导出安全**：所有导出单元格必须转义以 `=`、`+`、`-`、`@` 开头的公式注入前缀，且单次导出上限 `10,000` 行。
4. **文档归档目录**：阶段方案、测试矩阵、E2E 报告与错题本按 `YYYY-MM-DD-中文名.md` 归档于 `docs/{phases,testing,reports,guides}`。
