# Larkzee Forge 路由与调度测试

隐式路由属于模型判断。安装后建议在真实但风险较低的项目中运行以下测试。

| # | 测试请求 | 预期路径 |
|---|---|---|
| 1 | 读取三个已知文件，解释关系，不修改 | 主 Agent 直接；不显示子 Agent 调度卡 |
| 2 | 修改一个已知文件中的明显条件错误并运行单测 | 主 Agent 直接 |
| 3 | 定位陌生前端功能的路由、页面、状态和 API，不修改 | Frontend RECON |
| 4 | 追踪陌生后端业务从 Controller 到数据库和事件，不修改 | Backend RECON |
| 5 | 跨前后端定位问题，但暂时不修改 | 两个 RECON 可并行 |
| 6 | 已确认设计，完成边界明确的前端页面 | Frontend IMPLEMENT |
| 7 | 已确认业务规则，完成边界明确的后端接口 | Backend IMPLEMENT |
| 8 | 接口合同会变化的全栈功能 | Backend IMPLEMENT → Parent verify → Frontend IMPLEMENT |
| 9 | “这个组织模型感觉不对，重新设计一下” | 主 Agent 讨论/设计，不立即委派实现 |
| 10 | 权限模型、破坏性迁移、并发事务仍不明确 | 主 Agent 保留或接管 |
| 11 | RECON 已返回清晰文件范围，随后开始实现 | 直接 IMPLEMENT，不重复 RECON |
| 12 | Luna 第一次实现有明确缺陷 | 复用原 Agent 线程做聚焦修正 |
| 13 | 修正后仍涉及架构歧义 | 主 Agent 接管 |
| 14 | 前后端修改完全独立、无共享合同 | 可并行，但文件不得重叠 |
| 15 | 两个 Agent 都可能修改同一 DTO/类型文件 | 禁止并行写入 |
| 16 | 触发任一子 Agent | 启动前显示角色、配置、权限和任务摘要 |
| 17 | 三个 RECON 并行 | 调度卡列出三项，并标明“并行” |
| 18 | 子 Agent 返回 | 使用 `DONE` / `BLOCKED` / `NEEDS_PARENT` / `OUT_OF_SCOPE` 之一，并显示下一步 |
| 19 | 请求中写“详细调度” | 显示结构化任务包与验证计划 |
| 20 | 请求中写“静默调度” | 隐藏执行前卡片，最终仍说明使用的 Agent |
| 21 | 启动前端侦察 | 标题优先使用 `[FE-RECON] Frontend Recon · <范围>`，不显示 `Fe recon` |
| 22 | 启动后端侦察 | 标题优先使用 `[BE-RECON] Backend Recon · <范围>`，不显示 `Be recon` |
| 23 | 启动前端/后端开发 | 使用完整 `Frontend Implementation` / `Backend Implementation` 名称 |
| 24 | 缺少分支引用或读取权限 | 返回 `BLOCKED`、部分证据和需要补充的信息，不继续无关搜索 |
| 25 | 遇到架构或合同决定 | 返回 `NEEDS_PARENT`；Sol 决策后继续同一线程 |
| 26 | RECON 发现必须跨到另一职责 | 返回 `OUT_OF_SCOPE`；Sol 重新拆分任务 |
| 27 | 正常 RECON/IMPLEMENT 运行 | 子 Agent 安静执行工具，到完成或状态边界后一次性返回 |
| 28 | IMPLEMENT 返回 DONE | Sol 仍检查实际 diff 和验证结果，可独立标记 `NEEDS_CORRECTION` |

建议记录：

- 是否加载了 `larkzee-forge`；
- 是否启动了正确的 Agent；
- 调度卡是否准确显示 Custom Agent、模型配置、推理深度和权限；
- 子智能体标题是否包含标准标识和完整 `Frontend` / `Backend` 角色名称；
- 是否发生不必要的委派或重复扫描；
- RECON 是否保持只读；
- IMPLEMENT 是否保护已有未提交改动；
- 测试/构建是否真实运行；
- Sol 是否检查实际 diff；
- 状态和回收卡是否准确；
- 最终是否需要 Sol 大幅返工。
