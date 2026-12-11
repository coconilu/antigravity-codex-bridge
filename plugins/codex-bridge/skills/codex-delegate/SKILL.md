---
name: codex-delegate
description: Delegates ordinary code implementation, multi-file refactoring, read-only repository analysis, or cross-model code reviews to the local OpenAI Codex CLI (`codex`) using the user's ChatGPT subscription quota.
---

# Delegating Tasks to Local OpenAI Codex CLI (`codex`)

Use this skill via `run_command` to offload coding, refactoring, repository analysis, or independent code review to the locally installed OpenAI Codex CLI (`codex`, resolved from `PATH`).

## 0. Prerequisites Check (When Uncertain)

If `codex` fails to start or authentication is uncertain, check once:

```powershell
# PowerShell 7 (Windows) / Bash (macOS, Linux)
codex --version && codex login status
```

## 1. Execution Modes (Verified on `codex-cli 0.174.0`)

Always write Codex's final message to a **unique per-invocation temp file** with `-o` so Antigravity reads only the concise conclusion instead of noisy intermediate logs, and pass `--ephemeral` for one-off delegated runs so they do not clutter interactive Codex history.

### A. Code Implementation & Refactoring (`workspace-write`)

PowerShell 7 (Windows):
```powershell
$outFile = Join-Path ([System.IO.Path]::GetTempPath()) ("codex_out_" + [guid]::NewGuid().ToString("N") + ".md")
@'
<self_contained_prompt>
'@ | codex exec -C "<workspace_path>" -s workspace-write --skip-git-repo-check --ephemeral --color never -o $outFile -
$code = $LASTEXITCODE
if (Test-Path $outFile) { Get-Content -Path $outFile -Raw -Encoding UTF8; Remove-Item -Force $outFile }
exit $code
```

Bash (macOS / Linux):
```bash
OUT_FILE="$(mktemp)"
codex exec -C "<workspace_path>" -s workspace-write --skip-git-repo-check --ephemeral --color never -o "$OUT_FILE" - <<'EOF'
<self_contained_prompt>
EOF
CODE=$?
[ -f "$OUT_FILE" ] && cat "$OUT_FILE" && rm -f "$OUT_FILE"
exit $CODE
```

### B. Read-Only Codebase Analysis or Adversarial P0/P1 Review (`read-only`)

Use `-s read-only` for repository analysis, root-cause inspection, or focused adversarial code review (where you want custom review instructions on `git diff`):

PowerShell 7 (Windows):
```powershell
$outFile = Join-Path ([System.IO.Path]::GetTempPath()) ("codex_ro_" + [guid]::NewGuid().ToString("N") + ".md")
@'
<analysis_or_adversarial_review_prompt>
'@ | codex exec -C "<workspace_path>" -s read-only --skip-git-repo-check --ephemeral --color never -o $outFile -
$code = $LASTEXITCODE
if (Test-Path $outFile) { Get-Content -Path $outFile -Raw -Encoding UTF8; Remove-Item -Force $outFile }
exit $code
```

Bash (macOS / Linux):
```bash
OUT_FILE="$(mktemp)"
codex exec -C "<workspace_path>" -s read-only --skip-git-repo-check --ephemeral --color never -o "$OUT_FILE" - <<'EOF'
<analysis_or_adversarial_review_prompt>
EOF
CODE=$?
[ -f "$OUT_FILE" ] && cat "$OUT_FILE" && rm -f "$OUT_FILE"
exit $CODE
```

### C. Standard Uncommitted Git Review (`codex review --uncommitted`)

> **Important CLI Constraint (`codex-cli 0.174.0+`)**: `codex review --uncommitted` **cannot** be combined with a positional `[PROMPT]` argument (passing both exits with code 2). For custom focus instructions, use **Mode B (`codex exec -s read-only`)** above and instruct Codex to inspect `git diff`.
> **Directory Guard**: Always chain directory change with `&&` (never `;` in PowerShell) so `codex review` never runs against the wrong repository if the path is invalid.

PowerShell 7 (Windows):
```powershell
Set-Location -LiteralPath "<git_repo_path>" && codex review --uncommitted
```

Bash (macOS / Linux):
```bash
cd "<git_repo_path>" && codex review --uncommitted
```

## 2. Prompting, Timeout Recovery & Verification Rules

1. **Self-Contained Prompt**: Codex runs in a separate process without access to the current Antigravity chat history. Always include:
   - Exact target paths/files and constraints.
   - Expected deliverables and coding/test conventions.
   - Closing instruction: *"Keep your final message concise: list changed files, key changes, and verification commands run."*
2. **Timeouts & Failure Handling (Prevent Duplicate Writes)**:
   - Set `WaitMsBeforeAsync: 10000` and `NotificationTimeoutSeconds: 180` on `run_command`.
   - If a notification fires while the task is still running, **do not blindly launch a second write-mode `codex exec`**. First inspect the existing background task via `manage_task(Action="status")`; wait for completion or explicitly `kill` it before checking workspace state.
   - Always check the exit code. On non-zero exit, inspect `git status` and `git diff` to see whether partial edits occurred before retrying or falling back.
3. **Verify Real Diffs (Not Just `--stat`)**:
   - After any `workspace-write` run completes, inspect the actual `git diff` (or read modified hunks for non-Git directories) and run project tests/checks before reporting completion to the user.

## 3. Windows Sandbox Boundaries (Field-Tested on Windows 11 + PowerShell 7 + `codex-cli 0.174.0`)

- Scope Codex prompts to code, docs, builds, and unit tests.
- Under Codex's Windows sandbox, launching bundled headless browsers (`chrome-headless-shell.exe` under `.cache\puppeteer` or `ms-playwright`) can trigger host `dbghelp.dll` error popups, and launching embedded `%TEMP%` database binaries (such as `pgserver`) may fail inside sandboxed mounts.
- Keep live UI/layout verification in Antigravity (`browser` subagent or Chrome DevTools) and run container-based DB/integration tests (e.g. `docker compose run --rm --no-deps --build <your-test-service>`) from the outer shell rather than inside Codex. If a script genuinely needs headless Chrome inside Codex on Windows, explicitly point it to system Chrome/Edge with `--headless=new --no-sandbox`.
