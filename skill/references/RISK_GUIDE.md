# Larkzee Forge 轻量风险指南

仅当任务可能具有较高风险、外部合同不明确，或父 Agent 需要示例时读取本文件。不要让它成为每个任务的固定检查表。

## 核心原则

风险由**任务特征**决定，不由编程语言名称决定。

- 普通、静态、合同明确、影响有限的实现：可继续使用 Luna Max + 常规测试 + 父 Agent Review。
- 事实或边界未知：按需要使用现有 Terra RECON，先把未知事实变成有证据的合同。
- 架构、安全、迁移、不可逆操作或高影响决策：由父 Agent 保留决策权。
- 有目标编译器、运行时、平台或集成环境时，以其结果作为权威验证。

## 常见风险特征

1. **外部合同不确定**：陌生 SDK/API、数据库 schema、平台对象、第三方服务、生成客户端、版本差异。
2. **动态运行时**：反射、代理、运行时代码生成、动态类型、泛型表、AST/字节码转换、monkey patch。
3. **并发与一致性**：锁、事务、重试、幂等、消息顺序、分布式状态、异步竞态。
4. **安全与权限**：登录、授权、Token、密钥、加密、租户隔离、审计。
5. **高破坏性**：数据迁移、批量更新/删除、不可逆 schema 变化、生产配置、回滚。
6. **高影响逻辑**：财务、合规、安全、关键业务计算或生产控制。

## 技术栈示例（不是语言专用路由）

| 技术栈 | 通常可按普通流程 | 可能触发风险升级的示例 |
|---|---|---|
| Java | Spring CRUD、DTO、常规 Service | Spring Security、复杂 Migration、Reflection、ClassLoader、分布式事务 |
| .NET / C# | ASP.NET API、EF 查询、普通业务逻辑 | Identity/Auth、EF 破坏性 Migration、Reflection、Expression Tree、P/Invoke |
| Python | FastAPI、脚本、数据清洗 | asyncio 竞态、multiprocessing、monkey patch、C 扩展、生产迁移 |
| JavaScript / TypeScript | React/Vue、普通 Node API | SSR hydration、AST transform、复杂 WebSocket、认证、安全边界 |
| SAP / ABAP | 固定类型、已确认签名的小型修改 | 陌生 DDIC/Class/FM、Release 差异、RTTI/RTTS、TYPE any、ANY TABLE、大型 collector |
| SQL / 数据库 | 明确查询、只读报表 | schema migration、批量更新、锁/隔离级别、不可逆数据修复 |

## 权威验证示例

- Java：Maven/Gradle 编译、单元/集成测试、目标 JDK/容器运行。
- .NET：`dotnet build`、`dotnet test`、Analyzer、目标运行环境。
- Python：实际运行、单元/集成测试、类型检查、目标依赖版本。
- JS/TS：`tsc`、build、单测、浏览器或 E2E。
- SAP/ABAP：目标 SAP strict syntax、activation、active readback、ATC/ABAP Unit/E2E（可用时）。
- 数据库：目标数据库 migration dry-run、schema check、事务测试、回滚验证。

本地 lint、stub 或 validator 可以很有价值，但若它和实现共享同一个未经验证的外部合同假设，就不构成独立验证。

## 避免过早领域化

不要因为一次失败就新增语言专用 Agent 或全局升级模型。先通过 Post-run Assessment 收集多个真实任务的证据。只有当某类错误跨多次代表性任务重复出现，并且额外 Recon/Review 能稳定减少返工时，才考虑领域 Profile。实践上可先观察约 8–12 次具有代表性的运行，但这不是硬性阈值。
