# Larkzee Forge

> 面向 Codex 的 Sol 主导式多 Agent 开发工作流。

Larkzee Forge 让主 Agent 负责需求理解、技术判断和最终验收，把大范围只读侦察交给 Terra，把边界明确的前后端实现交给两个 Luna Max。它不会为了使用 Agent 而使用 Agent，也不会按编程语言机械升级模型。

## 工作方式

```text
用户
  ↓
GPT-5.6 Sol（技术负责人）
  ├─ 少量明确文件 / 小改动 → Sol 直接处理
  ├─ 大范围前端侦察 → Terra High（只读）
  ├─ 大范围后端侦察 → Terra High（只读）
  ├─ 明确前端实现 → Luna Max（可写）
  └─ 明确后端实现 → Luna Max（可写）
                              ↓
                    Sol Review + 验证
```

四个 Agent 保持简单固定：

| 显示名称 | 用途 | 配置 |
|---|---|---|
| `[FE-RECON] Frontend Recon` | 前端大范围只读侦察 | Terra / High / read-only |
| `[BE-RECON] Backend Recon` | 后端、API、数据只读侦察 | Terra / High / read-only |
| `[FE-IMPL] Frontend Implementation` | 前端实现 | Luna / Max / workspace-write |
| `[BE-IMPL] Backend Implementation` | 后端实现 | Luna / Max / workspace-write |

## 轻量风险闸门

在较大实现开始前，Sol 会简要判断任务是否包含：未知外部合同、版本差异、动态运行时、并发/事务、安全权限、数据迁移/不可逆操作或高影响计算。

这不会额外创建“风险判断 Agent”，也不会因为 Java、C#、Python、JavaScript、ABAP 等语言名称本身就升级流程。

风险较高时：

- 只有事实或边界不清时才使用现有 Terra Recon；
- 架构、安全、迁移和高影响决策由 Sol 保留；
- 清晰可控的实现仍可交给 Luna Max；
- 最后由 Sol 重点检查，并使用目标编译器、运行时、测试环境或平台验证。

本地 lint/validator 与实现若共享同一个未经确认的外部合同假设，不算独立验证。目标环境结果与本地近似检查冲突时，以目标环境为准。

## 调度可视化

启动子 Agent 前会显示角色、配置、权限和任务；结束后统一返回：

- `DONE`
- `BLOCKED`
- `NEEDS_PARENT`
- `OUT_OF_SCOPE`

高风险任务会额外显示简短原因和权威验证目标，但不使用复杂评分。子 Agent 通常安静执行命令，完成或遇到边界后一次性返回，这是正常行为。

详细说明见 [`docs/DISPATCH_VISIBILITY.md`](docs/DISPATCH_VISIBILITY.md)。

## 下载与安装

在 GitHub Releases 下载最新版，或执行：

```bash
git clone <你的 GitHub 仓库地址>
cd larkzee-forge
```

Windows：

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\install.ps1
```

macOS / Linux：

```bash
chmod +x install.sh
./install.sh
```

安装后完全退出并重新打开 Codex，运行 `/skills`，确认出现 `larkzee-forge`。

## 使用

主对话建议选择 GPT-5.6 Sol。之后照常描述任务，不需要手工指定 Agent。

```text
先定位员工离职后组织、薪酬和权限没有同步的完整调用链，不要改代码。
```

```text
方案和接口已经确认。现在完成前后端开发，运行相关测试，并保护现有未提交改动。
```

需要强制使用时，可通过 `/skills` 选择 Larkzee Forge，或显式提及 `$larkzee-forge`。

## 开发完成后复盘

在同一个 Codex 对话中直接说：

```text
总结本次 Forge 使用情况。
```

或：

```text
总结本次开发过程中的错误，评估 Luna、Terra 和 Sol 的分工。
```

Sol 会基于本次真实 Dispatch、Agent 返回、diff、编译/测试和目标平台结果生成只读复盘，区分原始错误、独立根因、warning、validator/test failure、Review 新缺陷和未验证事项。完整提示词见 [`skill/references/POST_RUN_REVIEW_PROMPT.md`](skill/references/POST_RUN_REVIEW_PROMPT.md)。

## 更新

Git 安装：

```bash
git pull
```

然后重新运行 `install.ps1` 或 `install.sh`。ZIP 安装时下载新版本并重新运行安装脚本。现有同名配置会先备份。

## 卸载

Windows：

```powershell
.\uninstall.ps1
```

macOS / Linux：

```bash
./uninstall.sh
```

历史备份不会自动删除。

## 注意

- 调度卡展示的是 Custom Agent 的 configured/requested profile；Codex UI 不提供底层遥测时，不代表额外验证了实际运行时配置。
- 子 Agent 会独立消耗模型使用量，Forge 不保证每次都更省额度。
- 写代码的 Agent 默认保护未提交改动，不自动 commit、push、安装依赖或执行破坏性 Git 操作。
- 风险与路由示例见 [`skill/references/RISK_GUIDE.md`](skill/references/RISK_GUIDE.md)。
- 路由测试见 [`docs/ROUTING_TESTS.md`](docs/ROUTING_TESTS.md)。

## License

MIT License
