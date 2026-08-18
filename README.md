# Larkzee Forge

> A Sol-led multi-agent development workflow for Codex.
>
> 让 **GPT-5.6 Sol** 负责理解需求、技术判断和最终验收；让 **Terra** 承担大范围只读侦察，让两个 **Luna Max** 分别完成前端和后端开发。

## 它解决什么问题

在大型项目中，主模型经常把大量时间花在扫描目录、追调用链和机械改代码上。Larkzee Forge 为 Codex 增加一套自动分工规则：

- 少量明确文件或小改动：Sol 直接处理；
- 范围不清、跨模块找代码：Terra 只读侦察；
- 需求明确、工作量较大的前端开发：Luna Max 前端；
- 需求明确、工作量较大的后端开发：Luna Max 后端；
- 所有委派结果：回到 Sol 检查真实 diff、测试结果和最终质量。

```text
用户
  ↓
GPT-5.6 Sol（技术负责人）
  ├─ 小任务 → Sol 直接完成
  ├─ 大范围找代码 → Terra RECON
  ├─ 前端实现 → Luna Max Frontend
  └─ 后端实现 → Luna Max Backend
                         ↓
                   Sol Review
```

Larkzee Forge 不会为了使用 Agent 而使用 Agent。是否委派由 Sol 根据任务范围、明确程度和协调成本自行判断。

## 调度可视化

启动子 Agent 前，主线程会显示一张简洁调度卡，标明：

```text
[FE-RECON] V3 frontend
配置：gpt-5.6-terra / high / read-only
任务：定位页面、数据流和依赖
```

子 Agent 返回后还会显示完成、阻塞或需要修正的状态。默认只展示任务摘要，不展示隐藏推理或内部系统指令。

需要更多信息时可在任务中写：

- `详细调度`：显示目标、验收条件、范围、约束和验证计划；
- `显示任务包`：显示发送给子 Agent 的工作任务包；
- `静默调度`：隐藏执行前调度卡。

详细说明见 [`docs/DISPATCH_VISIBILITY.md`](docs/DISPATCH_VISIBILITY.md)。

## 下载

在 GitHub 仓库中任选一种方式：

- 打开 **Releases**，下载最新版本压缩包；
- 点击 **Code → Download ZIP**；
- 点击 **Code → HTTPS** 复制仓库地址后，使用 `git clone` 克隆。

## 安装

### Windows

在项目目录打开 PowerShell：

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

主对话建议选择 **GPT-5.6 Sol**；一般开发使用 High，复杂架构或疑难 Debug 使用 Max。之后按平时方式描述任务，不需要手工指定 Agent。

例如：

```text
先定位员工离职后组织、薪酬和权限没有同步的完整调用链，不要改代码。
```

```text
方案和接口已经确认。现在完成前后端开发，运行相关测试，并检查现有未提交改动。
```

需要测试路由与调度显示时，可参考 [`docs/ROUTING_TESTS.md`](docs/ROUTING_TESTS.md)。

## 更新

通过 Git 安装：

```bash
git pull
```

然后重新运行 `install.ps1` 或 `install.sh`。安装脚本会备份现有同名配置后再更新。

通过 ZIP 安装：下载最新版本、解压并重新运行安装脚本即可。

## 卸载

Windows：

```powershell
.\uninstall.ps1
```

macOS / Linux：

```bash
./uninstall.sh
```

卸载不会自动删除历史备份。

## 注意

- 调度卡显示的是 Custom Agent 的配置值；Codex UI 未提供独立运行时遥测时，不应把它理解为额外验证结果。
- 子 Agent 会独立消耗模型使用量；本项目的目标是提高复杂开发任务的分工和上下文质量，并不保证每次都更省额度。
- 隐式调用属于模型判断，不是固定程序分支；建议先在风险较低的项目中测试。
- 写代码的 Agent 默认保护已有未提交改动，不自动 commit、push 或执行破坏性 Git 操作。

## License

MIT License
