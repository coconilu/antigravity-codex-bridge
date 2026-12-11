# antigravity-codex-bridge

简体中文 | [English](./README.en.md)

在 **Google Antigravity** 中直接调用本机 **OpenAI Codex CLI (`codex`)** 的原生插件，零常驻 MCP Token 开销，支持在 Antigravity 面板中独立启停，用于将常规代码编写、多文件重构与独立交叉 Code Review 委派给本地 Codex，并附带经实战验证的 **Windows 沙箱避坑指南**。

仓库同时在 `examples/smart-model-router/` 中附带一份可选的复杂度分层路由规则示例（极小任务走 `flash` / 常规编码走 `codex` / 复杂攻坚主动借调 `pro`）。

---

## 为什么选择纯 CLI 原生插件，而不是重型 MCP Bridge？

1. **零常驻 MCP Schema 开销**：相比常驻 MCP Server 每轮向系统提示词注入工具定义，本插件采用 Antigravity 原生 `rules/AGENTS.md` + 按需加载的 `skills/codex-delegate/SKILL.md`，平时不调用时仅占极少上下文。
2. **输出隔离与会话洁净**：统一通过 `codex exec -o <temp_file> --ephemeral` 只回读最终精简总结，不把中间调试日志灌回 Antigravity 上下文，也不污染交互式 Codex 历史会话。
3. **独立可视化开关**：安装后在 Antigravity 左侧 **Skills & Customizations** 面板中拥有独立开关，随时可一键开启或停用。
4. **Windows 沙箱实战规范**：内置针对 Windows 11 + PowerShell 7 环境下 Codex 沙箱的避坑指引（如规避内置 `chrome-headless-shell` 触发 `dbghelp.dll` 弹窗、内外层验收分工）。

> **实战背景说明**：在单用户两周真实开发记录中（Windows 11 + PowerShell 7 + `codex-cli 0.174.0`），本插件累计触发了 **143 次**本地 Codex 委派调用。实际额度节省幅度与 macOS/Linux 兼容性取决于各自的任务结构与运行环境。

---

## 目录结构

```text
antigravity-codex-bridge/
├── README.md
├── LICENSE
├── install.ps1                    # Windows 一键安装脚本
├── install.sh                     # macOS / Linux 一键安装脚本
├── plugins/
│   └── codex-bridge/              # 核心插件：Antigravity -> 本地 Codex CLI 协同
│       ├── plugin.json
│       ├── README.md
│       ├── assets/logo.svg
│       ├── rules/AGENTS.md
│       └── skills/codex-delegate/SKILL.md
└── examples/
    └── smart-model-router/        # 可选规则示例：L0-L3 复杂度分层路由（含 Neon High -> Pro 借调）
        ├── plugin.json
        ├── README.md
        ├── assets/logo.svg
        └── rules/AGENTS.md
```

---

## 前置条件

1. 已安装 **Google Antigravity**（桌面端或 CLI）。
2. 已安装并登录 **OpenAI Codex CLI**（已验证版本：`codex-cli 0.174.0`）：

```bash
codex --version
codex login status
```

确保 `codex` 位于系统 `PATH` 中，且登录状态正常（如 `Logged in using ChatGPT`）。

---

## 快速安装

先克隆仓库到本地：

```bash
git clone https://github.com/coconilu/antigravity-codex-bridge.git
cd antigravity-codex-bridge
```

### Windows (PowerShell 7)

```powershell
# 仅安装核心插件 codex-bridge
.\install.ps1

# 同时安装可选的 smart-model-router 示例插件
.\install.ps1 -IncludeRouter
```

### macOS / Linux (Bash)

```bash
# 仅安装核心插件 codex-bridge
bash ./install.sh

# 同时安装可选的 smart-model-router 示例插件
bash ./install.sh --with-router
```

安装脚本会将插件复制到 `~/.gemini/config/plugins/` 下。安装后打开 Antigravity 的 **Skills & Customizations** 即可看到独立插件卡片与启停开关。

---

## 典型用法示例

* **委派多文件实现 / 重构**：
  > “按刚才确认的方案，让 codex 帮我完成这几个文件的重构并跑通单元测试。”
* **标准未提交改动交叉审查**：
  > “用 codex 对当前未提交的 Git 改动做一次 Code Review。”
* **对抗式 P0/P1 漏洞审查**：
  > “让 codex 用只读模式审查当前 diff，只关注生产级边界条件、并发竞态和安全隐患。”
* **可选三层分工（同时启用 `examples/smart-model-router` 时）**：
  * L0（1～2 步极简操作）→ 主模型直出
  * L1（零碎检索/格式化/网页检查）→ `flash` / `flash_lite` 子代理
  * L2（常规开发/多文件修改/Code Review）→ 本地 `codex`
  * L3（跨系统架构/高审美 UI/尝试 1 次未解的疑难 Bug）→ 主动借调 `pro` 旗舰子代理诊断，再交回 L2 落地

---

## 已知边界与注意事项

* **`codex review --uncommitted` 参数限制**：在 `codex-cli 0.174.0` 中，`--uncommitted` 不能同时附带 `[PROMPT]` 位置参数（否则直接退出码 2 报错）。需要自定义审查重点时，插件会自动走 `codex exec -s read-only -o <tmp>` 模式。
* **防超时重复写入**：若长时间编码任务触发超时提醒，插件规则要求先检查后台任务状态、退出码与 `git diff`，禁止盲目二次发起写入。
* **Windows 沙箱边界**：不要让 Codex 在 Windows 沙箱内启动自带的 `chrome-headless-shell.exe`（可能触发 `dbghelp.dll` 弹窗）或宿主 `%TEMP%` 嵌入式数据库服务；UI 视觉验收留在 Antigravity 的 `browser` 子代理，容器化集成测试留在外层 Shell 执行。

## License

MIT — see [LICENSE](./LICENSE).
