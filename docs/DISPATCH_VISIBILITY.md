# 调度可视化与状态协议

Larkzee Forge 会在主线程显示子 Agent 的调度计划、完整角色名称、执行配置和返回状态，让使用者知道“谁在做、能否写文件、什么时候需要主 Agent 决策”。

## 子智能体显示名称

```text
[FE-RECON] Frontend Recon · <范围>
[BE-RECON] Backend Recon · <范围>
[FE-IMPL] Frontend Implementation · <范围>
[BE-IMPL] Backend Implementation · <范围>
```

范围名称应尽量简短。Codex 客户端仍可能截断或改写侧栏标题；主线程调度卡会保留完整标题。

## 默认调度卡

```text
Larkzee Forge · 调度
- [FE-RECON] Frontend Recon · DB Info V3 — gpt-5.6-terra / high / read-only — 定位页面、状态、API 和共享依赖
- [BE-RECON] Backend Recon · DB Info LAP — gpt-5.6-terra / high / read-only — 追踪接口到数据库的完整调用链
执行：并行
```

| 标识 | 角色全称 | Custom Agent | 配置 | 权限 |
|---|---|---|---|---|
| `[FE-RECON]` | `Frontend Recon` | `larkzee_forge_frontend_recon` | `gpt-5.6-terra / high` | `read-only` |
| `[BE-RECON]` | `Backend Recon` | `larkzee_forge_backend_recon` | `gpt-5.6-terra / high` | `read-only` |
| `[FE-IMPL]` | `Frontend Implementation` | `larkzee_forge_frontend_impl` | `gpt-5.6-luna / max` | `workspace-write` |
| `[BE-IMPL]` | `Backend Implementation` | `larkzee_forge_backend_impl` | `gpt-5.6-luna / max` | `workspace-write` |

调度卡展示的是请求的 Custom Agent 配置；当 Codex UI 不提供独立遥测时，不代表额外验证了实际运行时配置。

## 风险信息

普通任务不增加风险说明。只有较大实现出现未知合同、版本差异、动态运行时、并发/事务、安全、迁移/不可逆操作或高影响计算时，调度卡才增加一行：

```text
风险：较高 — 陌生平台合同；权威验证：目标编译器 + 集成测试
```

Forge 不使用复杂风险分数，也不会为了分类风险单独启动 Agent。编程语言名称本身不触发升级。

## 子 Agent 的正常运行方式

子 Agent 会在独立线程中自行推理、执行命令、读取结果并继续下一步。它不需要持续和 Sol 对话；只有任务完成或出现边界条件时，才一次性返回结构化结果。

## 四种返回状态

| 状态 | 含义 | 主 Agent 处理方式 |
|---|---|---|
| `DONE` | 当前任务范围和该阶段必要验证已完成 | Review 后继续 |
| `BLOCKED` | 缺少分支、文件、权限、服务、工具或环境条件 | 能补齐则继续原线程，否则询问用户 |
| `NEEDS_PARENT` | 需要业务、架构、合同、安全、风险或优先级判断 | 主 Agent 决策后继续原线程 |
| `OUT_OF_SCOPE` | 完成任务需要扩大范围、切换角色或处理重叠写入 | 重新拆分或切换 Agent |

标准返回头：

```text
Status: NEEDS_PARENT
Task: [BE-RECON] Backend Recon · DB Info LAP
Configured profile: larkzee_forge_backend_recon | model=gpt-5.6-terra | reasoning=high | access=read-only
```

非 `DONE` 状态还必须包含：

```text
Reason:
Work completed:
Need from parent:
Repository state:
```

IMPLEMENT 返回 `DONE` 只代表其有边界的实施阶段完成。Sol Review 后仍可标记：

- `NEEDS_CORRECTION`
- `NOT_FULLY_VERIFIED`

例如目标编译器、目标运行时或 E2E 尚未执行时，不应把整体任务描述成已经完全验证。

## 返回卡

```text
Larkzee Forge · 回收
- [FE-RECON] Frontend Recon · DB Info V3 — DONE — 已定位页面、状态、API 和共享组件
- [BE-RECON] Backend Recon · DB Info LAP — NEEDS_PARENT — 需要确认 Git 比较基线
下一步：Sol 确认基线后继续原 Backend Recon 线程。
```

实施 Agent 返回后，Sol 仍需检查真实 diff 和验证证据：

```text
[BE-IMPL] Backend Implementation · Employee Exit Sync — DONE — 定向测试通过
Sol Review：NOT_FULLY_VERIFIED — 目标环境迁移检查尚未执行
```

## 中途转向

遇到 `NEEDS_PARENT` 或可解决的 `BLOCKED` 时，Sol 优先补充信息并继续同一个子线程，不创建重复 Agent。只有角色、权限或任务边界发生实质变化时，才重新显示完整调度卡。

## 可选控制

- `详细调度`：显示目标、验收条件、允许范围、限制、风险原因和验证计划。
- `显示任务包`：显示发送给子 Agent 的结构化工作任务包。
- `静默调度`：不显示执行前卡片，但最终仍说明使用了哪些 Agent。

## 不显示的内容

Larkzee Forge 不会展示私有思维链、隐藏系统/开发者指令、密钥、Token、密码、大段原始源码或完整子 Agent 日志。“显示任务包”展示的是可执行工作说明，不是隐藏提示词或私有推理。
