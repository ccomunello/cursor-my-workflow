# Troubleshooting

Common failure modes and fixes. Run `./scripts/validate-setup.sh` — it reports what is missing (git and Node are required; XeLaTeX, Quarto, Python, R are optional depending on what you use).

## Environment / setup

### Cursor / editor

**Rules or skills seem ignored:** Confirm the folder is opened as a **workspace root** (not a parent directory). Project rules live under `.cursor/rules/`; the high-level contract is [`AGENTS.md`](AGENTS.md). In Cursor, enable **project rules** for this workspace if you have disabled them.

**Too many tool-approval prompts:** Adjust Cursor’s agent permissions for this workspace (trust the folder, allow terminal/file edits where appropriate). There is no committed hook layer — behavior is editor + rule driven.

### `xelatex: command not found`

Install TeX Live or MacTeX. Until then, the **compile-latex** and **extract-tikz** workflows need a local TeX install. Quarto-only paths still work if you have Quarto.

### `quarto: command not found`

Install Quarto from [quarto.org/docs/get-started](https://quarto.org/docs/get-started/). Without it, **deploy** and **qa-quarto** cannot render.

### `pdf2svg: command not found`

Required for **extract-tikz**. Examples: `brew install pdf2svg` (macOS), `apt install pdf2svg` (Debian/Ubuntu).

### `node: command not found`

[Node.js](https://nodejs.org/) is required for `./scripts/check-surface-sync.sh` (via `scripts/check-surface-sync.mjs`). Install Node and re-run `validate-setup.sh`.

## Compilation / rendering

### `Undefined citation` in Beamer

The `.bib` key is missing from `Bibliography_base.bib`. Run the **validate-bib** skill to cross-check. A full 3-pass XeLaTeX + bibtex sequence only resolves keys that exist.

### `Overfull \hbox` warnings

Text exceeds the slide width — shorten, wrap TikZ `text width=...`, or use `\resizebox`. **visual-audit** and **proofread** skills flag these.

### Quarto render fails with `No valid input files`

Run `quarto render` from the **repository root** (or the directory that contains the target `.qmd`). The **deploy** skill and `sync_to_docs.sh` assume the right working directory.

### HelloWorld.tex fails to compile

Run `./scripts/validate-setup.sh`. If XeLaTeX is installed, try a clean checkout — local edits to the sample deck are the usual cause. HelloWorld is meant to compile on a fresh clone.

### TikZ prevention pre-check halts **extract-tikz**

The pre-check caught a ranked violation (for example bare `scale=` or a missing directional keyword on an edge label). Fix the line in the Beamer source and re-run. Prevention rules are consolidated in [`.cursor/rules/tikz.mdc`](.cursor/rules/tikz.mdc).

## Git / CI / quality gates

### Surface-sync or integrity check fails

`./scripts/check-surface-sync.sh` compares documented counts (README, `AGENTS.md`, `CLAUDE.md` stub, guide, `docs/index.html`, templates) to files under `.cursor/skills/`, `.cursor/agents/`, `.cursor/rules/`, and optional `.cursor/hooks/`. Update every surface the script names. When Python 3 is available, the script also runs `check-skill-integrity.py`.

### **commit** skill stops on `quality_score.py`

The script reported issues in changed files. Fix them, or explicitly tell the agent to proceed with a logged override and reason (the skill documents this — there is no separate `--skip` flag).

## Palette / theming

### Beamer and Quarto use different colors

Run `./scripts/check-palette-sync.sh`. Align names and hex values in `Preambles/header.tex` and `Quarto/theme-template.scss`. See `Preambles/README.md`.

## R / data analysis

### `here::here()` resolves to the wrong directory

Ensure a project root marker exists (`.here`, `.git`, `DESCRIPTION`, or `.Rproj`). Add an empty `.here` at the repo root if needed.

### `sessionInfo.txt` not updated after analysis changes

Prefer the pipeline entrypoint (`00_run_all.R`) so the session snapshot is written last.

## Peer-review pipeline

### **review-paper** with `--peer` says journal not found

Add the venue to [`.cursor/references/journal-profiles.md`](.cursor/references/journal-profiles.md) using [`templates/journal-profile-template.md`](templates/journal-profile-template.md).

### Referees return near-identical reports

The editor step should pick **two different** dispositions from the taxonomy. If the paper is very narrow, try a stress / adversarial pairing if your skill variant supports it.

## Surface-sync gate

### "Count drift detected"

Match the numbers on disk under `.cursor/` to prose in all surfaces listed by the script. Do not silence the gate without fixing the docs.

## Pre-Flight reports

### Skill halts at "Pre-Flight Report failed — inputs not readable"

Confirm paths in the error message exist and are readable. Do not strip Pre-Flight checks from skills.

## Post-Flight / **verify-claims**

### Verifier times out or errors

Treat the draft as **provisional**. Retry with a narrower `--source`, or attach a PDF under `master_supporting_docs/`. Skills document `--no-verify` where supported.

### Verifier marks `cannot-verify`

Often paywalled sources, vague claims, or missing canonical citations. Supply a DOI, arXiv ID, or repo path, or accept the flag and verify manually.

### Integration skill hangs at Post-Flight

Check network, MCP availability, and whether the verifier agent is reachable in your environment. Use documented `--no-verify` only when appropriate.

## `check-skill-integrity` failures

Mechanical checks on `.cursor/skills/*/SKILL.md`: frontmatter `allowed-tools` vs body, `argument-hint` vs documented flags, internal `#anchors`, and related consistency. Fix P0/P1/P2 as the script describes. If a finding is a false positive, tune `scripts/check-skill-integrity.py` (for example strip code fences before link regexes).

## Scheduling autonomous work

This template is **Cursor-first**. Long-running or scheduled jobs belong in **CI** (GitHub Actions), **cron/Task Scheduler** on your OS, or another runner — not in the chat session. Anything tied to a single editor session stops when the session ends.

## Still stuck?

- See the [guide troubleshooting section](https://psantanna.com/claude-code-my-workflow/workflow-guide.html#troubleshooting) (may still mention legacy Claude Code in places — prefer this file and `AGENTS.md` when they conflict).
- Open an issue at <https://github.com/pedrohcgs/claude-code-my-workflow/issues>.
