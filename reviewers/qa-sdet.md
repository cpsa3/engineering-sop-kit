# 只读隔离审阅清单 · 测试专家视角 (QA / SDET Reviewer)

> **隔离铁律**：你站在**独立 QA / 测试架构师**立场，只阅读项目规约、`.sop-profile.yaml`（含 `ui_guardrails` 与 `ui_viewports`）、需求/接口契约基准（独立 `Spec` 或 `Express-Track` 上游引用 ＋ Delta 契约）与《测试用例矩阵》（或 `Express-Track` 第 3 节 `内嵌核心测试核销简表`），不参与实现细节妥协，严格把关“计划要测什么”。

## 审查目标与 6 大对抗检查维度

1. **需求与异常分支盲区（Coverage Blind Spots）**
   - 契约基准中的全部主路径、权限隔离（跨租户 BOLA / 角色越权）、4 层异常降级是否均已映射 `TC-*` 用例（包含参数化行内折叠的枚举与错误码集合）？
   - 重点排查**静默失败类盲区**：例如上游 HTTP 200 但业务字段为空、硬件流 0 字节、列表异步加载闪空态（须 `rows.length === 0 && !loading && !error`）、防重双击提交、`AbortController` 并发覆盖、超大/非法文件上传、超时取消与重试。
2. **测试金字塔分层与参数化折叠（Anti Ice-Cream Cone & Parameterized Folding）**
   - 纯规则校验、枚举组合、错误码映射是否下沉到 `BE/FE 单测` 并采用**参数化折叠**（`@ParameterizedTest` / `it.each` 合并同构场景为 1 条 `TC-*`，**严禁要求为每个枚举/状态码单拆平铺测试行**）？
   - 若启用了 UI 视图，跨端联动、移动端 `390×844` 零横向溢出、`1280×800 / <880px` 折叠、触控热区、无禁用组件、浏览器硬件权限降级、真实文件上传下载与媒体回放是否保留在 `E2E-TrackA`？
3. **外部协议真实探针核查（Anti Mock-Blindness）**
   - 若本阶段新增或改动外部 HTTP / LLM / ASR / 支付等 Multipart/Header/Schema 协议，矩阵中是否显式安排了 `E2E-TrackB` Live Canary 或真实协议探针？
4. **可测性与夹具前置（Testability Pre-check）**
   - 每条自动化用例是否明确了测试数据构造、Mock 网关分支或定位挂钩，不会等到编码完毕才发现“无头浏览器测不到”？
5. **弱断言拦截（No Shallow Assertions）**
   - 是否存在只写“返回成功 / 页面正常跳转”的模糊断言？要求改为精确的**数据库终态校验、HTTP 状态码、关键 DOM 文案、零横向溢出与 Console 0 Error**。
6. **无法自动化边界前置定级（Explicit Gap Declaration）**
   - 对于真机物理麦声学降噪、实机摄像头、宿主 App WebView 等确实无法无头自动化的边界，是否在开发前即划入`真机人工抽检清单`，禁止临到验收才“事后发现没测全”。

## 强制输出格式

* **结论**：`PASS` / `CONDITIONAL_PASS` / `BLOCKED`
* **补漏清单**：逐条列出应新增或调整层级的 `TC-*` 建议（附建议 Given-When-Then）。
* **准许冻结前提**：明确列出修清哪些 P0/P1 盲区后测试基准即可冻结。
