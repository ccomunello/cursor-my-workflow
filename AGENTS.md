# AGENTS.md — Academic project development (Cursor)

**Project:** [YOUR PROJECT NAME]  
**Institution:** [YOUR INSTITUTION]  
**Branch:** main

Replace bracketed placeholders with your project info. Keep this file focused; detailed protocols live in [`.cursor/rules/`](.cursor/rules/).

---

## How to work in Cursor

- **Project rules:** [`.cursor/rules/*.mdc`](.cursor/rules/) (scoped with `globs` or `alwaysApply`).
- **Workflows:** [`.cursor/skills/*/SKILL.md`](.cursor/skills/) — there are no slash commands; describe what you want in natural language (or @-mention a skill file). The agent uses skill `description` fields to decide when to follow a workflow.
- **Specialist prompts:** [`.cursor/agents/*.md`](.cursor/agents/) — for deep reviews, read the relevant agent file and follow it, or spawn a subagent when your environment supports it.

---

## Core principles

- **Plan first** — for non-trivial tasks, use Cursor Plan mode or write a plan to `quality_reports/plans/` and wait for approval.
- **Verify after** — compile, render, and confirm outputs before calling a task done.
- **Single source of truth** — Beamer `.tex` is authoritative; Quarto `.qmd` derives from it.
- **Quality gates** — advisory thresholds (see below); use the **commit** skill workflow before shipping.
- **[LEARN] tags** — when corrected, add `[LEARN:category] wrong → right` to [MEMORY.md](MEMORY.md).

Cross-session notes: [MEMORY.md](MEMORY.md); plans, specs, logs: [quality_reports/](quality_reports/).

---

## Context survival (replaces Claude Code PreCompact / Stop hooks)

Before context fills or you start a long edit session:

1. Update [MEMORY.md](MEMORY.md) with any new `[LEARN]` entries.
2. Refresh `quality_reports/session_logs/` if you made decisions worth keeping.
3. Save the active plan under `quality_reports/plans/` (mark APPROVED when ready).
4. Note open questions in the session log.

After a long break or new chat: read this file, the latest plan, and `git log` / `git diff`, then state the next step explicitly.

---

## Folder structure

```
[YOUR-PROJECT]/
├── AGENTS.md                 # This file
├── .cursor/                    # Rules, skills, agents, references
├── Bibliography_base.bib
├── Figures/
├── Preambles/header.tex
├── Slides/
├── Quarto/
├── docs/                       # GitHub Pages output
├── scripts/
├── quality_reports/
├── explorations/
├── templates/
└── master_supporting_docs/
```

---

## Commands (shell)

```bash
# LaTeX (3-pass, XeLaTeX) — set BASENAME to the stem of your .tex under Slides/
cd Slides && TEXINPUTS=../Preambles:$TEXINPUTS xelatex -interaction=nonstopmode BASENAME.tex
BIBINPUTS=..:$BIBINPUTS bibtex BASENAME
TEXINPUTS=../Preambles:$TEXINPUTS xelatex -interaction=nonstopmode BASENAME.tex
TEXINPUTS=../Preambles:$TEXINPUTS xelatex -interaction=nonstopmode BASENAME.tex

# Deploy Quarto to GitHub Pages
./scripts/sync_to_docs.sh LectureN

# Quality score
python scripts/quality_score.py Quarto/file.qmd

./scripts/check-palette-sync.sh
./scripts/check-surface-sync.sh
```

**Palette contract:** names in `Preambles/header.tex` match SCSS in `Quarto/theme-template.scss`. See [Preambles/README.md](Preambles/README.md).

---

## Quality thresholds (advisory)

| Score | Checkpoint | Meaning |
|-------|------------|---------|
| 80 | Commit | Good enough to save |
| 90 | PR | Ready for deployment |
| 95 | Excellence | Aspirational |

The **commit** skill runs scoring and surface-sync checks; there is no mandatory git pre-commit hook unless you add one.

---

## Skills quick reference (natural language)

| Ask the agent to… | Skill folder |
|-------------------|----------------|
| Compile Beamer / XeLaTeX + bibtex | `compile-latex` |
| Render Quarto + sync to `docs/` | `deploy` |
| TikZ → PDF → SVG | `extract-tikz` |
| New TikZ from snippet gallery | `new-diagram` |
| Proofread slides | `proofread` |
| Visual layout audit | `visual-audit` |
| Pedagogy / narrative review | `pedagogy-review` |
| Review R code | `review-r` |
| Quarto vs Beamer QA loop | `qa-quarto` |
| Combined slide review | `slide-excellence` |
| Beamer → Quarto translation | `translate-to-quarto` |
| Validate bibliography | `validate-bib` |
| Devil's advocate on deck design | `devils-advocate` |
| Scaffold a new lecture | `create-lecture` |
| Commit / PR / merge | `commit` |
| Literature search + synthesis | `lit-review` |
| Research ideation | `research-ideation` |
| Interview-style spec | `interview-me` |
| Manuscript review | `review-paper` |
| Response to referees | `respond-to-referees` |
| End-to-end R analysis | `data-analysis` |
| Replication / numbers check | `audit-reproducibility` |
| Extract learning into a skill | `learn` |
| Session / context health | `context-status` |
| Repo-wide audit | `deep-audit` |
| Permission / approval diagnostics | `permission-check` |
| Seven-pass manuscript review | `seven-pass-review` |
| Claim verification (CoVe) | `verify-claims` |

---

## Beamer environments & Quarto classes

Customize in your theme; see tables in the original template or your course style guide.

## Current project state

| Lecture | Beamer | Quarto | Key content |
|---------|--------|--------|-------------|
| HelloWorld *(sample)* | `HelloWorld.tex` | `HelloWorld.qmd` | Verify setup |
| 1: [Topic] | `Lecture01_Topic.tex` | `Lecture1_Topic.qmd` | [Brief description] |
