# Larkzee Forge

> 面向 Codex 的 Sol 主导式多 Agent 开发工作流。

让 **GPT-5.6 Sol** 负责理解需求、技术判断和最终验收；让 **Terra** 承担大范围只读侦察，让两个 **Luna Max** 分别完成前端和后端开发。

## 工作方式

- 少量明确文件、小改动：Sol 直接处理；
- 范围不清、跨模块找代码：Terra 只读侦察；
- 需求明确、工作量较大的前端开发：Luna Max Frontend；
- 需求明确、工作量较大的后端开发：Luna Max Backend；
- 所有委派结果：回到 Sol 检查真实 diff、测试结果和整体质量。

```text
用户
  ↓
GPT-5.6 Sol（技术负责人）
  ├─ 小任务 → Sol 直接完成
  ├─ 大范围找代码 → Terra Recon
  ├─ 前端实现 → Luna Max Frontend
  └─ 后端实现 → Luna Max Backend
                         ↓
                   Sol Review
```

Larkzee Forge 不会为了使用 Agent 而使用 Agent。是否委派由 Sol 根据任务范围、明确程度和协调成本自行判断。

## 调度可视化

启动子 Agent 前，主线程和任务进度区会尽量使用完整角色名称：

```text
[FE-RECON] Frontend Recon · V3 UI
配置：gpt-5.6-terra / high / read-only
任务：定位页面、数据流和依赖
```

其他角色分别显示 `[BE-RECON] Backend Recon`、`[FE-IMPL] Frontend Implementation` 和 `[BE-IMPL] Backend Implementation`，不再只显示 `Fe recon` / `Be recon`。Codex 客户端仍可能截断或改写侧栏标题，主线程调度卡会保留完整名称。

子 Agent 通常会安静地执行命令，完成后一次性返回；这是正常工作方式。返回状态统一为 `DONE`、`BLOCKED`、`NEEDS_PARENT` 或 `OUT_OF_SCOPE`。需要 Sol 判断时会继续原子线程，不让子 Agent 自行扩大范围。

需要更多信息时可在任务中写：

- `详细调度`：显示目标、验收条件、范围、约束和验证计划；
- `显示任务包`：显示发送给子 Agent 的工作任务包；
- `静默调度`：隐藏执行前调度卡。

详细说明见 [`docs/DISPATCH_VISIBILITY.md`](docs/DISPATCH_VISIBILITY.md)。

## 下载

在 GitHub 仓库中：

- 打开 **Releases** 下载最新压缩包；
- 点击 **Code → Download ZIP**；
- 或复制 HTTPS 地址后执行 `git clone`。

## 安装

### Windows

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\install.ps1
```

### macOS / Linux

```bash
chmod +x install.sh
./install.sh
```

安装后完全退出并重新打开 Codex，运行：

```text
/skills
```

确认列表中出现 `larkzee-forge`。

## 使用

主对话建议选择 **GPT-5.6 Sol**。之后按平时方式描述任务，不需要手工指定 Agent。

```text
先定位员工离职后组织、薪酬和权限没有同步的完整调用链，不要改代码。
```

```text
方案和接口已经确认。现在完成前后端开发，运行相关测试，并检查现有未提交改动。
```

需要验证自动路由时，参考 [`docs/ROUTING_TESTS.md`](docs/ROUTING_TESTS.md)。

## 更新

Git 安装：

```bash
git pull
```

然后重新运行 `install.ps1` 或 `install.sh`。通过 ZIP 安装时，下载新版本并重新运行安装脚本即可。安装脚本会先备份现有同名配置。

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

- 调度卡显示的是 Custom Agent 配置值；Codex UI 未提供独立运行时遥测时，不代表额外完成了底层验证。
- 子 Agent 会独立消耗模型使用量，本项目不保证每次都更省额度。
- Codex 客户端可能截断或改写较长侧栏标题；主线程调度卡和返回卡会保留完整名称。
- 写代码的 Agent 默认保护已有未提交改动，不自动 commit、push 或执行破坏性 Git 操作。

## License

MIT License
