---
name: permission-check
description: >-
  Diagnose why Cursor is (or isn't) running terminal edits, MCP, or file tools
  as expected. Repo-local only by default — do not read the user's global
  Cursor settings or other projects unless they explicitly opt in. Use when
  the user says "why is it asking to approve?", "permission check", "tool
  blocked", "sandbox", or "MCP not working".
allowed-tools: ["Read", "Grep", "Glob"]
---

# Cursor permission diagnostic (read-only)

Cursor does not use Claude Code `settings.json` permission layers. Diagnose from **repo-local** signals first.

## Steps

1. **Confirm workspace** — The agent should run with the repo root as the workspace folder. If the user opened a parent directory, paths to `.cursor/rules` may not load as expected.

2. **Project rules** — List [`.cursor/rules/`](../../rules/). Note which files are `alwaysApply: true` vs glob-scoped. If a rule never triggers, the open files may not match `globs`.

3. **Sandbox / auto-run** — If terminal commands fail or are blocked, ask whether **Sandbox mode** or restricted command policy is enabled in Cursor settings (describe categories only; do not open global settings files unless the user explicitly agrees).

4. **MCP** — If the user expects MCP tools: confirm whether MCP servers are enabled for this workspace and whether the needed server appears in the UI (do not read API keys or unrelated MCP config without opt-in).

5. **Gitignored secrets** — Remind: never stage `.env`, tokens, or `personal-notes` under `.cursor/state/`.

## Output format

- **Likely cause** (1–3 bullets)
- **What to try next** (concrete UI or workflow steps)
- **What NOT to do** (e.g. do not disable security globally without understanding risk)

## Privacy

Per [MEMORY.md](../../../MEMORY.md) template guidance: host-global config may contain unrelated paths or secrets — **require explicit user confirmation** before reading files outside this repository.
