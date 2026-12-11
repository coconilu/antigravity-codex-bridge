# Gemini + OpenAI Codex CLI Hybrid Collaboration Policy

While `codex-bridge` is enabled, the user authorizes offloading ordinary coding, refactoring, and independent code-review workloads to the local OpenAI Codex CLI (`codex`, authenticated via ChatGPT subscription) via the `codex-delegate` skill:

1. **When to Delegate to Local Codex (`codex-delegate`)**:
   - **Ordinary Coding & Implementation (Default Executor)**: Routine feature implementation, multi-file edits, refactoring, boilerplate/unit tests, and documentation edits once requirements or a plan are clear.
   - **Independent Cross-Model Code Review**: Reviewing uncommitted Git changes (`codex review --uncommitted`) or running adversarial P0/P1 bug reviews (`codex exec -s read-only`).
   - **Explicit Invocation Request**: When the user explicitly asks to execute, code, analyze, or review a task with Codex. Do **not** invoke Codex merely because the user asks a conceptual or configuration question that mentions the word "codex".

2. **When to Keep Work in Antigravity (Gemini)**:
   - **Tiny / Trivial Tasks**: Quick Q&A, 1–2 trivial direct reads/edits, or lightweight mechanical lookups (handled directly or via `flash` / `flash_lite` subagents if `smart-model-router` is enabled).
   - **High-Complexity Architecture / Escalation & Multimodal**: Cross-system architecture design, high-craft UI/visual redesign specs, subtle concurrency/security root-cause bottlenecks (escalate diagnosis/design to `Model: "pro"` when appropriate, then hand implementation to Codex), multimodal/image generation, and live browser UI verification (`browser` subagent).

3. **Anti-Conflict Priority (Coexistence with `smart-model-router`)**:
   - Assign each subtask to **at most one** executor—never run the same implementation or review concurrently in both Codex and a Gemini subagent.
   - Priority order: ordinary coding & code review → Codex; tiny mechanical lookups/formatting/browser checks → `flash`/`flash_lite`; high-complexity architecture or unresolved root-cause bottlenecks → `pro`.
