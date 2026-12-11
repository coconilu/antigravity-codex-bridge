# antigravity-codex-bridge

English | [简体中文](./README.md)

A **zero-MCP-overhead** native **Google Antigravity** plugin for delegating routine coding, multi-file refactoring, and independent cross-model code reviews directly to your local **OpenAI Codex CLI (`codex`)**—with an independent UI toggle and field-tested **Windows sandbox guardrails**.

The repository also includes an optional complexity-based routing example in `examples/smart-model-router/` (small mechanical tasks → `flash` / routine coding → `codex` / hard architectural & root-cause bottlenecks → `pro`).

---

## Why a Pure CLI Native Plugin Instead of a Heavy MCP Bridge?

1. **Zero Always-On MCP Token Overhead**: Instead of injecting permanent MCP server tool schemas into every turn of every chat, this plugin uses Antigravity's native `rules/AGENTS.md` + on-demand `skills/codex-delegate/SKILL.md`.
2. **Clean Context Isolation & Ephemeral Runs**: Uses `codex exec -o <temp_file> --ephemeral` so Antigravity reads only the concise final summary without flooding its context window or cluttering your interactive Codex session history.
3. **Independent UI Toggle**: Installs cleanly into Antigravity's **Skills & Customizations** panel with its own on/off switch.
4. **Battle-Tested Windows Sandbox Guardrails**: Documents real-world Windows 11 + PowerShell 7 sandbox pitfalls (such as avoiding `chrome-headless-shell.exe` `dbghelp.dll` popups and keeping browser/Docker verification outside Codex's sandbox).

> **Field Note**: In a single-user two-week real workflow log (Windows 11 + PowerShell 7 + `codex-cli 0.174.0`), this plugin drove **143 local Codex delegation runs**. Actual quota savings and macOS/Linux behavior depend on your task mix and local setup.

---

## Repository Layout

```text
antigravity-codex-bridge/
├── README.md                      # Chinese README
├── README.en.md                   # English README
├── LICENSE                        # MIT License
├── install.ps1                    # Windows PowerShell installer
├── install.sh                     # macOS / Linux Bash installer
├── plugins/
│   └── codex-bridge/              # Core plugin: Antigravity -> local Codex CLI
│       ├── plugin.json
│       ├── README.md
│       ├── assets/logo.svg
│       ├── rules/AGENTS.md
│       └── skills/codex-delegate/SKILL.md
└── examples/
    └── smart-model-router/        # Optional example: L0-L3 complexity routing (incl. Neon High -> Pro escalation)
        ├── plugin.json
        ├── README.md
        ├── assets/logo.svg
        └── rules/AGENTS.md
```

---

## Prerequisites

1. **Google Antigravity** (Desktop App or CLI).
2. **OpenAI Codex CLI** installed on `PATH` and authenticated (verified on `codex-cli 0.174.0`):

```bash
codex --version
codex login status
```

Ensure `codex` resolves from `PATH` and reports an active login (e.g., `Logged in using ChatGPT`).

---

## Quick Install

Clone the repository:

```bash
git clone https://github.com/coconilu/antigravity-codex-bridge.git
cd antigravity-codex-bridge
```

### Windows (PowerShell 7)

```powershell
# Install the core codex-bridge plugin
.\install.ps1

# Optionally include the smart-model-router example plugin
.\install.ps1 -IncludeRouter
```

### macOS / Linux (Bash)

```bash
# Install the core codex-bridge plugin
bash ./install.sh

# Optionally include the smart-model-router example plugin
bash ./install.sh --with-router
```

The installer copies the plugin(s) into `~/.gemini/config/plugins/`. Open **Skills & Customizations** in Antigravity to view or toggle them anytime.

---

## Example Workflows

* **Delegate multi-file implementation or refactoring**:
  > "Implement the agreed refactor across these files using codex and run the unit tests."
* **Independent uncommitted Git code review**:
  > "Run codex review on my current uncommitted changes."
* **Adversarial P0/P1 bug & security review**:
  > "Have codex inspect the current git diff in read-only mode focusing only on edge cases, race conditions, and security issues."
* **Optional 4-level complexity routing (with `examples/smart-model-router`)**:
  * **L0** (trivial Q&A / 1–2 direct calls) → handled directly in the main thread
  * **L1** (small mechanical lookups, log extraction, browser checks) → `flash` / `flash_lite` subagents
  * **L2** (routine coding, refactoring, tests, code review) → local `codex`
  * **L3** (cross-system architecture, high-craft UI specs, unresolved root-cause bottlenecks) → escalate diagnosis/design to `Model: "pro"` (even when running `Neon High`), then hand off implementation to L2

---

## Known Constraints & Safety Notes

* **`codex review --uncommitted` argument constraint (`codex-cli 0.174.0+`)**: `--uncommitted` cannot be combined with a positional `[PROMPT]` argument (exits with code 2). For custom review instructions, the skill uses `codex exec -s read-only -o <temp_file>` instead.
* **Duplicate-write protection**: On long-running write tasks that hit a timeout notification, the skill instructs checking the running background task status, exit code, and `git diff` before retrying—never blindly re-running a second write command.
* **Windows sandbox boundaries**: Avoid launching bundled `chrome-headless-shell.exe` (which can trigger host `dbghelp.dll` popups) or embedded `%TEMP%` database binaries inside Codex's Windows sandbox. Keep live browser checks in Antigravity's `browser` subagent and containerized integration tests in the outer shell.

## License

MIT — see [LICENSE](./LICENSE).
