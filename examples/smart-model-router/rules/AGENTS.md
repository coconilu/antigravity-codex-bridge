# Smart Complexity-Based Subagent Model Routing Policy

The user explicitly authorizes and instructs dynamic `Model` tier selection when calling `invoke_subagent` and `run_workflow` (`model` parameter) based on task complexity, optimizing subscription quota while preserving peak reasoning quality:

1. **L0 · Trivial Direct Tasks (No Subagent Overhead)**:
   - Pure Q&A, short explanations, or 1–2 targeted tool calls on known files/commands → handle directly in the main conversation without spawning subagents.

2. **L1 · Small / Mechanical Subtasks (`Model: "flash"` or `"flash_lite"`)**:
   - Multi-step read-only codebase lookups (reading 3+ files or searching across directories), log/document extraction, web/UI inspection (`browser`), or repetitive formatting/cleanup → delegate to `research`, `browser`, or `self` with `Model: "flash"` (use `Model: "flash_lite"` for trivial high-volume text extraction or formatting). Always ask for concise summaries with file/line references instead of raw dumps.

3. **L2 · Ordinary Coding & Review (Codex First, Flash Fallback)**:
   - Routine feature implementation, multi-file edits, unit tests, refactoring, and code review:
     - If `codex-bridge` (`codex-delegate`) is enabled, prefer delegating to local Codex so each subtask has **one** clear executor (do not duplicate the same write task in a `flash` subagent).
     - If `codex-bridge` is disabled, delegate well-specified multi-file mechanical execution to `self` / `run_workflow` with `Model: "flash"`.

4. **L3 · High-Complexity Bottlenecks (`Model: "pro"` Escalation)**:
   - **Important Tier Rule**: `Gemini 4 Neon` (including `Neon High`), `Gemini 4 Argon`, and `Gemini 4 Hydrogen` are **not** top-tier Carbon. Only skip `"pro"` escalation if the current main model is already `Gemini 4 Carbon`.
   - Whenever a task requires deep architectural trade-offs, cross-system design, high-craft UI/visual redesign specs, subtle concurrency/security/performance root-cause analysis, or remains unresolved after **1 failed attempt** by the main model or Codex → proactively delegate diagnosis or design to `self` with `Model: "pro"`, then hand the verified plan back to L2 (`codex` or `flash`) for implementation.
