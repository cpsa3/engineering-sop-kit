# {PROJECT_NAME} · 系统技术架构设计规格书 (L2 Arch Spec)

> **文档层级**：L2 全局系统架构（上承《L1 产品方案 PRD》，下启《L3 阶段技术方案》与《HTML 故事板原型》）  
> **所属项目**：`{PROJECT_NAME_LOWER}`  
> **关联文档**：[L1 产品方案](./PRD.md) · [项目工程画像](../../.sop-profile.yaml)  
> **产出日期**：YYYY-MM-DD  
> **审阅状态**：`🟡 待架构师(L2视角)隔离审阅` / `🟢 已拍板（准许进入 L3 施工）`  

---

## 一、架构设计目标与奥卡姆原则

* **快 (Speed)**：{核心链路非阻塞、异步编排与流式反馈设计}
* **稳 (Safety & Resilience)**：{核心业务状态守恒、降级兜底、必要时人在环终态生效}
* **省 (Occam's Razor)**：{优先复用成熟栈与轻量存储，无必要不引入独立重型中间件}
* **活 (Extensibility)**：{外部模型/支付/三方接口通过防腐隔离层（ACL）抽象，支持可插拔替换}

---

## 二、技术栈选型与架构决策记录 (ADR)

### 2.1 技术栈清单

| 层级 | 技术选型 | 版本/规格 | 选型依据 |
|---|---|---|---|
| **后端语言与框架** | `{如 Java 17 + Spring Boot 3 / Python + FastAPI / Go + Gin}` | `{版本号}` | {团队熟练度、生态契合度} |
| **持久化与迁移** | `{如 MySQL 8 + Flyway / PostgreSQL + Alembic}` | `{版本号}` | {强一致主存 + 版本化迁移} |
| **鉴权与安全** | `{如 JWT / Session / Sa-Token + RBAC}` | `{规格}` | {无状态与租户隔离} |
| **前端工程** | `{如 Vue 3 + Vite / React + Next.js / 无前端}` | `{版本号}` | {跨端效率与构建速度} |
| **外部/AI 网关** | `{如 OpenAI-Compatible Client / 策略装饰器}` | `{规格}` | {可替换性与多模型适配} |

### 2.2 关键架构选型决策矩阵（必须附对比与取舍）

| 决策议题 | 备选方案 A（重型/传统） | 备选方案 B（选用方案） | 推荐与舍弃依据 (Trade-off) |
|---|---|---|---|
| **如：检索/存储方案** | 独立向量数据库集群 | 结构化关系库 + 关键词/层级过滤 | **选用 B**：当前规模数百至数千条，零额外运维依赖，预留 `Retriever` 接口未来可换 |
| **如：前端形态** | 原生多端 App | 响应式 Web / H5 | **选用 B**：零审核快速验证，通过独立视口适配覆盖移动与桌面 |

---

## 三、全局逻辑架构、模块划分与核心时序

### 3.1 六层逻辑架构（含无状态能力层 vs 有状态业务层分层）

```mermaid
flowchart TB
    subgraph Client["1. 客户端展示层"]
        UI["移动端 / 桌面端视图 / 外部调用方"]
    end
    subgraph Gateway["2. 接入与安全隔离层"]
        AUTH["认证鉴权 Filter (401) + 角色拦截 (403) + 限流审计"]
    end
    subgraph Biz["3. 有状态业务平面"]
        SVC["业务编排 + 终态台账 + 反馈闭环 + SSOT 配置管理"]
    end
    subgraph ACL["4. 防腐层与外部能力平面 (无状态可复用)"]
        EXT["外部模型 / 三方网关 Client + 策略降级装饰器 + 媒体预处理"]
    end
    subgraph Storage["5. 持久化与存储层"]
        DB[("关系主库 (含 tenant_id + 迁移脚本)")]
        OSS["对象存储 / 本地日期分区目录"]
    end
    UI --> AUTH --> SVC
    SVC --> ACL
    SVC --> DB
    ACL --> OSS
```

### 3.2 核心业务端到端时序流

```mermaid
sequenceDiagram
    autonumber
    participant U as 用户/终端
    participant FE as 前端/调用方
    participant BE as 业务网关与服务
    participant EXT as 外部/AI 防腐层
    participant DB as 主数据库
    U->>FE: 发起输入与提交
    FE->>BE: 请求创建任务/操作
    BE->>EXT: 预处理与能力调用（带超时隔离）
    alt 上游异常/超时/空载荷
        EXT-->>BE: 返回降级状态
        BE-->>FE: 显式返回降级结果与重试引导
    else 正常
        EXT-->>BE: 返回结构化结果
        BE->>DB: 写入核心实体与唯一统计底表
        BE-->>FE: 返回成功响应
    end
```

### 3.3 物理工程模块划分
```text
{PROJECT_NAME}/
├── backend/       # 分层：入口路由/鉴权、领域业务与防腐 Client、契约 DTO/SSOT、公共工具
├── frontend/      # 前端视图、状态 Store、API 客户端、端到端自动化测试
└── scripts/       # 一键启停（加载 .env）与双轨隔离 E2E 脚本
```

---

## 四、全局数据基线与唯一真相源 (ER Baseline & SSOT)

### 4.1 实体关系图（从 Day 1 预留多租户与反馈闭环底表）

```mermaid
erDiagram
    TENANT ||--o{ SYS_USER : "隔离归属"
    SYS_USER ||--o{ BIZ_TASK : "发起"
    BIZ_TASK ||--o{ BIZ_RECORD : "生成"
    BIZ_RECORD ||--o{ FEEDBACK_RECORD : "终态反馈采样"

    TENANT {
        string tenant_id PK
        string name
    }
    SYS_USER {
        bigint id PK
        string tenant_id
        string external_user_id
        string role
    }
    BIZ_TASK {
        bigint id PK
        string tenant_id
        bigint user_id FK
        string status
        text raw_result_json
    }
    BIZ_RECORD {
        bigint id PK
        string tenant_id
        bigint task_id FK
        string category_code
    }
    FEEDBACK_RECORD {
        bigint id PK
        string tenant_id
        bigint record_id FK
        string action_type
        text before_json
        text after_json
    }
```

### 4.2 数据与架构铁律
1. **原生多租户隔离（BOLA 防线）**：核心业务表带 `tenant_id`，禁止使用全局跨租户唯一的外部用户 ID 唯一索引（应改为 `(tenant_id, external_user_id)` 联合唯一）。
2. **全栈唯一真相源（SSOT）**：核心业态/分类/风险枚举由后端配置或版本化字典统一下发，禁止前后端各自手写 `switch-case`。
3. **测试库与生产库 DDL 同源兼容**：迁移脚本须保证在测试隔离库顺畅执行。

---

## 五、鉴权、接口总览与防腐隔离边界

### 5.1 双层 RBAC 与 BOLA 防护流

```mermaid
flowchart LR
    Req["请求携带凭证"] --> AuthN{"凭证解析 Filter"}
    AuthN -->|"无效/缺失"| R401["返回 401"]
    AuthN -->|"有效(注入 UserContext)"| AuthZ{"角色 & 租户归属拦截"}
    AuthZ -->|"越权或跨租户"| R403["返回 403"]
    AuthZ -->|"通过"| Handler["执行核心业务"]
```

### 5.2 核心接口总览与外部防腐边界
* **接口前缀约定**：`/api/v1/{resource}`，管理员接口统一归口受保护前缀并加双层拦截；
* **外部接口防腐（ACL）**：外部供应商字段变化只准在 `Client/Mapper` 层消化，严禁反向污染内部领域模型与前端 ViewModel。

---

## 六、非功能设计（安全 / 并发幂等 / 降级 / 存储）
* **凭证与配置安全**：密钥一律由 `.env` 或环境变量注入，禁止源码硬编码；
* **并发与幂等**：关键提交/批导/回调设计幂等键或分布式锁；
* **文件存储分区**：`{tenant_id}/{domain}/{yyyy/MM/dd}/{uuid}.{ext}` 按日期和租户隔离存储。

---

## 七、分阶段演进路线图与风险矩阵

| 阶段 | 核心交付范围 | 出口门槛 |
|---|---|---|
| **Phase 1 (MVP)** | 核心闭环 + SSOT + 隔离 E2E 门禁 | 端到端闭环可运行、单测与 E2E 全绿 |
| **Phase 2 (增强)** | 规则治理 / 开放对接 / 质量看板 | 测试矩阵 P0/P1 全核销 |

| 架构风险 | 等级 | 应对与降级方案 |
|---|---|---|
| 外部依赖延迟或协议不兼容 | 高 | 能力矩阵 profile ＋ 超时降级 ＋ Track B 真实协议冒烟 |
| UI 原型与真实实现割裂 | 中 | 先确立视觉 Token 母版＋全流程故事板 HTML 原型，再进前端编码 |

---

## 八、与下游阶段交接契约 & 文档自稽核
* [ ] 本架构中的所有 ADR 选型、ER 表和防腐边界将作为下游《L3 阶段技术方案》强制约束基准。
* [ ] 全文数值区间均采用中文全角 `～`，所有 Mermaid 节点文本含括号/斜杠已用双引号包裹，所有 `{...}` 占位符已清零。
