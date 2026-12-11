# Codex Bridge (Codex 双剑合璧)

在 Google Antigravity 中直接调用本机 **OpenAI Codex CLI (`codex`)** 的零常驻 MCP 开销原生插件，用于将常规代码实现、多文件重构与独立交叉 Code Review 委派给本地 Codex，同时附带经实战验证的 Windows 沙箱避坑规范。

> **单用户实战记录**：在两周真实开发工作流中（Windows 11 + PowerShell 7 + `codex-cli 0.174.0`），本插件驱动了 **143 次**本地 Codex 委派调用；具体额度节省幅度与跨平台兼容性取决于你的任务结构与环境配置。

## 前置条件

在终端运行以下两条命令确认环境就绪：

```bash
codex --version
codex login status
```

需确保 `codex` 在系统 `PATH` 中，且已登录可用的 OpenAI / ChatGPT 账号（已验证版本：`codex-cli 0.174.0`）。

## 工作模式与独立开关

本插件可与可选的 `Smart Model Router` 插件配合或独立使用，在 Antigravity 左侧 **Skills & Customizations** 面板中可随时启停（停用后规则与技能不再注入新回合）：

| `Smart Model Router` | `Codex Bridge` | 实际分工模式 |
| :---: | :---: | :--- |
| 开启 | **开启** | **三层协同**：极小/机械排查走 `flash`；常规编程与交叉审查走本地 `codex`；复杂架构与卡点主动借调 `pro`（Carbon 级） |
| 关闭 | **开启** | **纯 Gemini + Codex 协同**：日常问答与规划留给主模型，重度编程与 Code Review 委派给本地 Codex |
| 开启 | **关闭** | **纯 Gemini 内部分流**：不调用外部 Codex，全部由 Gemini 内部高低档子代理完成 |
