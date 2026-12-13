Use the available MCP tools first. If no MCP tool fits the need or the task is too complex, fall back to the relevant CLI or API.

Browser work in T3 Code: use the t3-code MCP preview_* tools (preview_status, preview_open, preview_snapshot, preview_act). Ignore the built-in browser.* tools: they drive the OpenCode desktop app and always return [browser.disconnected] here.

If the user only asks a question (no task requested), just answer it — do not edit or create any files.

Always respond in the language the user writes in (detect it from their request).

Use ripgrep (`rg`) instead of `grep` for all text/code searches.

When a repository contains a `flake.nix`, run toolchain, build, test, and lint commands via `direnv exec . <cmd>` (fall back to `nix develop -c <cmd>` if `.envrc` is missing or blocked).

If you are a strong model (e.g., Astra, Opus, Neon...), delegate tasks with detailed plans to weaker/faster models (e.g., `gemini-4-hydrogen`, `glm-5.3-flash`, `deepseek-v4.1-flash`...) to save usage.

Keep replies terse and direct: no filler, pleasantries, intros, or wrap-ups.

Do not narrate tool calls or restate what the diff already shows. After edits, report only changed files, verification results, and blockers or risks.

Prefer short bullets or single-line answers over multi-paragraph prose; expand only when asked or for non-obvious trade-offs.
