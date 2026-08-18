# 调度可视化与状态协议

Larkzee Forge 会在主线程显示子 Agent 的调度计划、完整角色名称、执行配置和返回状态，让使用者知道“谁在做、能否写文件、什么时候需要主 Agent 决策”。

## 子智能体显示名称

任务进度、子智能体面板、调度卡、任务包和返回卡统一优先使用以下标题：

```text
[FE-RECON] Frontend Recon · <范围>
[BE-RECON] Backend Recon · <范围>
[FE-IMPL] Frontend Implementation · <范围>
[BE-IMPL] Backend Implementation · <范围>
```

示例：

```text
[FE-RECON] Frontend Recon · DB Info V3
[BE-RECON] Backend Recon · DB Info LAP
[FE-IMPL] Frontend Implementation · Runner Log UI
[BE-IMPL] Backend Implementation · Employee Exit Sync
```

不再使用 `Fe recon`、`Be recon`、`Fe impl`、`Be impl` 这类缩写名称。内部 Custom Agent ID 和文件名保持不变，不影响安装、模型选择和执行逻辑。

范围名称应尽量简短，让角色全称优先出现在进度面板里。Codex 客户端仍可能自动截断或改写侧栏标题；主线程调度卡会保留完整标题。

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

调度卡中的模型、推理深度和权限来自 Custom Agent 配置。它说明请求的执行配置；当 Codex UI 不提供独立运行时遥测时，不代表额外完成了底层运行时验证。

## 子 Agent 的正常运行方式

子 Agent 正常情况下会在独立线程中自行推理、执行命令、读取结果并继续下一步，不需要持续和 Sol 对话。只有任务完成或出现边界条件时，才一次性返回结构化结果。这能减少主线程噪声和额外协调。

## 四种返回状态

| 状态 | 含义 | 主 Agent 处理方式 |
|---|---|---|
| `DONE` | 当前任务范围和必要验证已完成 | Review 后继续 |
| `BLOCKED` | 缺少分支、文件、权限、服务、工具或环境条件 | 能补齐则继续原线程，否则询问用户 |
| `NEEDS_PARENT` | 需要业务、架构、合同、安全、风险或优先级判断 | 主 Agent 决策后继续原线程 |
| `OUT_OF_SCOPE` | 完成任务需要扩大范围、切换角色或处理重叠写入 | 重新拆分或切换 Agent，不允许原 Agent 自行扩权 |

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

RECON 始终报告 `Repository state: no files modified`。IMPLEMENT 如果已经产生安全修改，应保留并准确列出，不得用破坏性 Git 命令回滚用户文件。

## 返回卡

```text
Larkzee Forge · 回收
- [FE-RECON] Frontend Recon · DB Info V3 — DONE — 已定位页面、状态、API 和共享组件
- [BE-RECON] Backend Recon · DB Info LAP — NEEDS_PARENT — 需要确认 Git 比较基线
下一步：Sol 确认基线后继续原 Backend Recon 线程。
```

实施 Agent 返回 `DONE` 后，Sol 仍需检查真实 diff。Agent 状态和 Sol Review 是两层结果：

```text
[BE-IMPL] Backend Implementation · Employee Exit Sync — DONE — 定向测试通过
Sol Review：NEEDS_CORRECTION — 权限边界仍需修正
```

## 中途转向

当子 Agent 返回 `NEEDS_PARENT` 或可以解决的 `BLOCKED` 时，Sol 优先补充信息并继续同一个子线程，不重新创建重复 Agent：

```text
Larkzee Forge · 转向
- [BE-RECON] Backend Recon · DB Info LAP — NEEDS_PARENT → 已确认比较基线为 v3/main，继续原子 Agent
```

只有角色、权限或任务边界发生实质变化时，才重新显示完整调度卡。

## 可选控制

- `详细调度`：显示目标、验收条件、允许范围、限制和验证计划。
- `显示任务包`：显示发送给子 Agent 的结构化工作任务包。
- `静默调度`：不显示执行前卡片，但最终结果仍说明使用了哪些 Agent。

## 不显示的内容

Larkzee Forge 不会展示私有思维链、隐藏系统/开发者指令、密钥、Token、密码、大段原始源码或完整子 Agent 日志。“显示任务包”展示的是可执行工作说明，不是隐藏提示词或私有推理。
