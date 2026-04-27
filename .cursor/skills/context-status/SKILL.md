---
name: context-status
description: >-
  Give practical guidance on context usage in Cursor: when to save plans,
  which files to @-include, and how to avoid losing thread on long sessions.
  Use when the user asks about "context", "running out of context", or
  "what should I save before compacting".
allowed-tools: ["Read", "Glob"]
---

# Context status (Cursor)

There is no Claude Code session JSON to read. Instead, give **actionable** guidance:

## Checklist to report

1. **Working set** — List the smallest set of files the user should @-mention for the next step (e.g. active `Slides/*.tex`, matching `Quarto/*.qmd`, `AGENTS.md`).
2. **Disk anchors** — Remind: `quality_reports/plans/`, `quality_reports/session_logs/`, and [MEMORY.md](MEMORY.md) survive chat compaction.
3. **Next action** — One sentence: what to do first when resuming (e.g. "Re-run `scripts/validate-setup.sh` then open latest plan").
4. **Risk** — If the thread is very long, suggest starting a fresh agent chat with @-attached plan + diff summary.

## Do not claim

- Exact token counts or hidden "compression percent" unless the product UI exposes them.
- Access to legacy CLI session files on disk unless the user explicitly opts in and names the path.
