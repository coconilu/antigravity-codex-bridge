# Smart Model Router (智能模型分流)

按任务复杂度自动分层调度子代理模型档位的 Antigravity 全局规则插件，配合 `Codex Bridge` 或独立运行均可使用。

## 四层复杂度路由逻辑

1. **L0 · 极简直出**：普通问答或 1～2 步已知路径操作，主对话直接完成，避免拉起子代理的冷启动开销。
2. **L1 · 零碎/机械小任务（`Model: "flash"` / `"flash_lite"`）**：3 个以上文件的只读排查、日志与文档提取、浏览器检查、批量格式化 → 自动派 `research` / `browser` / `self` 轻量子代理完成并只回传精简摘要。
3. **L2 · 常规编码与审查（优先 `Codex`，未开时回退 `flash`）**：需求明确的功能实现、多文件修改、单测与 Code Review，若已启用 `Codex Bridge` 则优先委派本地 Codex（防重复派单），否则按方案派 `flash` 子代理执行。
4. **L3 · 高复杂度攻坚（主动借调 `Model: "pro"`）**：明确界定 **`Gemini 4 Neon (High)`、`Gemini Helium`、`Hydrogen` 均不属于顶配 Carbon**——遇到跨系统架构权衡、高水准 UI 改版方案、深层并发/安全根因分析，或主模型/Codex 尝试 1 次仍未解决的难题时，主动派 `self(Model="pro")` 借调旗舰档做深度诊断或出设计方案，再交回 L2 落地。

> **平台参数说明**：Antigravity 的子代理工具 `invoke_subagent` 开放的模型档位参数为 `flash_lite` / `flash` / `pro` / `inherit`，无法在规则中硬编码指定精确的思考级别字符串（如 `carbon-high`）；通过传入 `Model: "pro"` 即可触发平台内置的最高旗舰档借调。
