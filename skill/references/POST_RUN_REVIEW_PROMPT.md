# Larkzee Forge 开发后复盘提示词

## 简单触发

在完成开发的同一个 Codex 对话中，可以直接说：

```text
总结本次 Forge 使用情况。
```

或者：

```text
总结本次开发过程中的错误，评估 Luna、Terra 和 Sol 的分工，并给出可转发的 Forge 复盘。
```

父 Agent 应基于当前对话和可见证据完成只读总结，默认不修改代码、不重新启动实现 Agent。

## 完整复制粘贴提示词

```text
请进入 Larkzee Forge Post-run Assessment 模式，对本次开发做一份可转发的工程复盘。

只使用可观察证据：当前对话、Dispatch/Return 卡、子 Agent 最终返回、实际 git diff、编译/构建/测试/目标平台输出、修正记录和最终结果。不要披露隐藏思维链，不要把推测写成事实。除非我明确要求，不要修改代码，也不要重新启动实现 Agent。

请输出：

1. 任务与最终结果
- 目标、实际完成范围、最终状态、尚未完成或未验证事项。

2. 调度记录
- 每个 Agent/阶段的配置、任务、状态、返工和是否存在重复扫描或不必要调度。

3. 开发反馈信号
- 编译器/目标平台阻塞性 error 原始条数；
- 去重后的独立根因；
- 非阻塞 warning；
- validator、lint、build 或 test failure；
- 父 Agent Review 新确认缺陷；
- 最终未解决问题。
不要把不同类别全部称为“语法错误”。

4. 根因与责任链
- 错误类型、原始信号、独立根因、引入阶段/Agent、发现方式、修复者、最终状态和证据位置。
- 区分模型错误、外部合同/环境未知、项目原有问题和工具限制。

5. 验证链
- 列出实际执行的 lint/validator、编译/build、单测/集成测试、目标运行时/平台检查、activation/readback/E2E 等。
- 标明通过、失败、未执行或无证据。
- 说明哪些属于权威目标验证，哪些只是辅助验证。
- 若实现和 validator 共享同一个未经验证的合同假设，明确指出它不是独立验证。

6. Agent 评价
- Terra：侦察是否找到真正需要的事实，是否有无效扫描；
- Luna：实现正确性、返工量、适合和不适合的任务；
- 父 Agent：需求、架构、Review、纠错和最终验收是否有效。

7. 路由与效率评价
- 哪些任务应由父 Agent 直接完成；哪些需要 Terra Recon；哪些适合 Luna；哪些高风险部分应由父 Agent保留；是否存在并发冲突、重复 Recon 或协调浪费。

8. 改进建议
- 每条建议包含：证据、建议规则、适用范围、预期收益、额外成本和置信度。
- 单次样本不足时标记为“暂定观察”，不要直接建议全局升级模型或新增领域 Agent。

9. 可转发摘要
- Forge version:
- Project/task:
- Parent configured profile:
- Agents used:
- Raw errors / unique root causes / warnings / validator-test failures / new review defects:
- Authoritative validation state:
- Main strengths:
- Main weaknesses:
- Routing changes recommended:
- Evidence gaps:
- Suggested next experiment:
```

## 口径要求

- 复盘可观察的工作过程，不输出私有思维链。
- 如果 UI 不能验证实际运行时模型，写 `configured/requested profile`。
- 原始错误信号与去重根因要分开统计。
- 目标编译器、目标运行时和真实集成测试通常高于本地近似 validator。
- 一次成功或失败不应自动转化为全局路由规则。
