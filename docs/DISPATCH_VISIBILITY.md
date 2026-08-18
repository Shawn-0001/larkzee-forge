# 调度可视化

Larkzee Forge 会在主线程显示子 Agent 的调度计划和返回状态，让使用者知道“谁在做、使用什么配置、是否能写文件、当前负责什么”。

## 默认调度卡

```text
Larkzee Forge · 调度
- [FE-RECON] V3 frontend — gpt-5.6-terra / high / read-only — 定位页面、状态、API 和共享依赖
- [BE-RECON] DB Info LAP — gpt-5.6-terra / high / read-only — 追踪接口到数据库的完整调用链
执行：并行
```

四种标准角色：

| 前缀 | Custom Agent | 配置 | 权限 |
|---|---|---|---|
| `[FE-RECON]` | `larkzee_forge_frontend_recon` | `gpt-5.6-terra / high` | `read-only` |
| `[BE-RECON]` | `larkzee_forge_backend_recon` | `gpt-5.6-terra / high` | `read-only` |
| `[FE-IMPL]` | `larkzee_forge_frontend_impl` | `gpt-5.6-luna / max` | `workspace-write` |
| `[BE-IMPL]` | `larkzee_forge_backend_impl` | `gpt-5.6-luna / max` | `workspace-write` |

调度卡中的模型、推理深度和权限来自 Custom Agent 配置。它用于说明请求的执行配置；当 Codex UI 不提供独立运行时遥测时，不代表额外完成了底层运行时验证。

## 返回卡

```text
Larkzee Forge · 回收
- [FE-RECON] V3 frontend — 完成 — 已定位页面、状态、API 和共享组件
- [BE-RECON] DB Info LAP — 阻塞 — 缺少目标分支引用
下一步：Sol 汇总已完成结果并处理缺失引用。
```

实施任务还应显示测试、构建或类型检查结果。

## 可选控制

在自然语言任务中加入以下词语即可：

- `详细调度`：除基本配置外，显示目标、验收条件、允许范围、限制和验证计划。
- `显示任务包`：显示发送给子 Agent 的结构化工作任务包。
- `静默调度`：不显示执行前卡片，但最终结果仍说明实际使用了哪些 Agent。

## 不显示的内容

Larkzee Forge 不会在调度卡中展示：

- 私有思维链；
- 隐藏的系统或开发者指令；
- 密钥、Token、密码等敏感信息；
- 大段原始源码或完整子 Agent 日志。

“显示任务包”展示的是可执行的工作说明，不是隐藏提示词或私有推理。

## 子智能体面板名称

Forge 会尽量使用 `[FE-RECON]`、`[BE-RECON]`、`[FE-IMPL]`、`[BE-IMPL]` 前缀作为任务标题。Codex 不同版本可能根据任务内容自动生成侧栏名称，因此最终显示文字可能略有变化；主线程调度卡仍是配置和任务分工的主要可视记录。
