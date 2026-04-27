# Cursor Academic Workflow Template

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Changelog](https://img.shields.io/badge/See-CHANGELOG-blue.svg)](CHANGELOG.md)
[![Contributing](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](.github/CONTRIBUTING.md)

> **Fork of the upstream academic workflow.** This repo is a **fork of [pedrohcgs/claude-code-my-workflow](https://github.com/pedrohcgs/claude-code-my-workflow)** by **Pedro H. C. Sant'Anna**. It is **reworked to run in Cursor** with `.cursor/` rules, skills, and agents, and to work with **whatever chat model you select in Cursor** (any provider/model Cursor supports for Agent — not tied to a single vendor CLI). **For full user guidance**, the long-form walkthrough, and the Claude Code–oriented upstream docs, start from the **[original repository](https://github.com/pedrohcgs/claude-code-my-workflow)** and Pedro’s **[published guide site](https://psantanna.com/claude-code-my-workflow/)**; this fork keeps the LaTeX / Quarto / R / `quality_reports` machinery aligned but documents Cursor-first workflows here (`README.md`, [`AGENTS.md`](AGENTS.md)). See [CHANGELOG.md](CHANGELOG.md) for changes on this branch.

**This fork on GitHub:** [ccomunello/cursor-my-workflow](https://github.com/ccomunello/cursor-my-workflow)  
**Upstream + canonical guide:** [github.com/pedrohcgs/claude-code-my-workflow](https://github.com/pedrohcgs/claude-code-my-workflow) · [psantanna.com/claude-code-my-workflow](https://psantanna.com/claude-code-my-workflow/)

A ready-to-fork foundation for AI-assisted academic work in Cursor. 

---

## Quick Start (5–10 minutes, plus ~30 min for first-time installs)

> **Before you start:** **Cursor** + git are the minimum. To run the included `HelloWorld` demos end-to-end you also need XeLaTeX (Beamer sample) and Quarto (Quarto sample). R and the GitHub CLI are recommended. [Node.js](https://nodejs.org/) runs the `check-surface-sync` helper; Python 3 is optional for `check-palette-sync.py` / `check-tikz-prevention.py` on some setups. Full list in [Prerequisites](#prerequisites) below. Fastest path: clone first, then run `./scripts/validate-setup.sh` — it reports what is missing with install links.
>
> **Only need Python/R/markdown?** You don't need XeLaTeX or Quarto. The agents, rules, skills, and orchestration patterns work for any text/code artifact. Skip the `HelloWorld` demos and ask the agent to run the **data-analysis**, **review-paper**, **lit-review**, or **review-r** workflows from [`.cursor/skills/`](.cursor/skills/).
>
> **Session 2 onwards:** [MEMORY.md](MEMORY.md) (committed) collects generic `[LEARN]` entries; optional machine-specific notes can live in `.cursor/state/personal-notes.md` (gitignored — create if you want). Governance ideas are in [`.cursor/rules/academic-core.mdc`](.cursor/rules/academic-core.mdc) (meta-governance section).

### 1. Fork & Clone

```bash
# Fork this repo on GitHub (click "Fork" on the repo page), then:
git clone https://github.com/YOUR_USERNAME/cursor-my-workflow.git my-project
cd my-project
./scripts/validate-setup.sh        # reports missing tools with install links
```

Replace `YOUR_USERNAME` with your GitHub username.

### 2. Open in Cursor and run a starter prompt

1. Open this repository as a **workspace folder** in Cursor.
2. Read [AGENTS.md](AGENTS.md) and skim [`.cursor/rules/`](.cursor/rules/).
3. In Agent chat, paste something like:

> I am starting **[PROJECT NAME]** in this repo. **[2–3 sentence description.]** Please read `AGENTS.md` and `.cursor/rules/`, fill placeholders, and propose a short plan before editing.

**What this does:** The agent loads project rules and skills, fills in `AGENTS.md` placeholders, and follows the orchestrator pattern inside each workflow skill. There are **no slash commands** — describe the task in natural language (see the skills table in `AGENTS.md`).

> **Use this repo as a GitHub Template:** Settings → *Template repository* → "Use this template" on GitHub. Then clone your new repo and open it in Cursor.

### 3. Verify Your Setup

Before building real lectures, confirm your environment works:

```bash
./scripts/validate-setup.sh        # Checks XeLaTeX, Quarto, Python, git, etc.
```

Then ask the agent to **compile** `Slides/HelloWorld.tex` (XeLaTeX 3-pass) and **deploy** `HelloWorld` via `./scripts/sync_to_docs.sh HelloWorld`, or run those commands yourself using the snippets in [AGENTS.md](AGENTS.md).

If both succeed, delete `Slides/HelloWorld.tex` and `Quarto/HelloWorld.qmd` and start on your real work.

---

## How It Works

### Contractor Mode

You describe a task. For complex or ambiguous requests, the agent creates a requirements specification with MUST/SHOULD/MAY priorities and clarity status (CLEAR/ASSUMED/BLOCKED). You approve the spec, then the agent plans and runs the right **skill** workflow (e.g. create-lecture, qa-quarto, review-paper with `--adversarial`). That workflow implements the orchestrator pattern — implement, verify, review, fix, re-verify, score — and returns a summary when the work meets quality standards. Commits still require explicit user intent (see the **commit** skill).

### Specialized Agents

Instead of one general-purpose reviewer, 14 focused agents each check one dimension. A representative sample:

- **proofreader** — grammar/typos
- **slide-auditor** — visual layout
- **pedagogy-reviewer** — teaching quality
- **r-reviewer** — R code quality
- **domain-reviewer** — field-specific correctness, slides (template — customize for your field)
- **domain-referee** / **methods-referee** / **editor** — manuscript peer-review pipeline (review-paper skill, `--peer` mode)

Each is better at its narrow task than a generalist would be. The **slide-excellence** skill runs slide-review agents in parallel; **review-paper** with `--peer` runs the paper-review pipeline. The same pattern extends to any academic artifact — manuscripts, data pipelines, proposals.

### Adversarial QA

Two agents work in opposition: the **critic** reads both Beamer and Quarto and produces harsh findings. The **fixer** implements exactly what the critic found. They loop until the critic says "APPROVED" (or 5 rounds max). This catches errors that single-pass review misses.

### Quality Review

Every artifact gets a score (0–100). Scores below threshold halt the workflow and surface the findings — the user decides whether to fix or explicitly override:

- **80** — commit threshold
- **90** — PR threshold
- **95** — excellence (aspirational)

> **Framing honesty:** Thresholds are advisory at the harness level — the **commit** skill runs quality checks and halts on failure, but there is no pre-commit git hook that blocks a direct `git commit`. If you bypass the skill, you bypass the review. For hard enforcement, configure a git pre-commit hook.

### Context Survival

Plans, specifications, and session logs should be written to `quality_reports/` on disk. Cursor chats can compact or reset — **do not rely on Claude Code hooks** (this template ships **0** hook scripts). Follow the checklist in [AGENTS.md](AGENTS.md). [MEMORY.md](MEMORY.md) accumulates learning across sessions.

---

## The Guide

For a comprehensive walkthrough, read the **[upstream full guide](https://psantanna.com/claude-code-my-workflow/workflow-guide.html)** (or see the [source](guide/workflow-guide.qmd) in this fork — Cursor-specific notes may differ from the live site until re-published).

It covers:
1. **Why This Workflow Exists** — the problem and the vision
2. **Getting Started** — fork, open in Cursor, paste a starter prompt
3. **The System in Action** — specialized agents, adversarial QA, quality scoring
4. **The Building Blocks** — AGENTS.md, `.cursor/rules`, skills, agents, memory
5. **Workflow Patterns** — slides, research, reproducibility, presentation rhetoric, sequential adversarial audits, and more
6. **The Ecosystem** — extensions by clo-author, claudeblattman, MixtapeTools, autoresearch, ClaudeCodeTools, and a growing community
7. **Customizing for Your Domain** — creating your own reviewers and knowledge bases

### Cursor vs. Claude Code

This fork is **Cursor-first**: project rules live in [`.cursor/rules/*.mdc`](.cursor/rules/), workflows in [`.cursor/skills/`](.cursor/skills/), specialist prompts in [`.cursor/agents/`](.cursor/agents/). Claude Code-only features (CLI `claude`, bundled permission `settings.json`, PreCompact/Stop hooks) are **not** shipped here — use Cursor settings, optional [Cursor Hooks](https://docs.cursor.com/), and the manual checklist in `AGENTS.md` instead.

---

## Use Cases

| Academic Task | How This Workflow Helps |
|---------------|----------------------|
| Lecture slides (Beamer/Quarto) | Full creation, translation, multi-agent review, deployment |
| Research papers | Literature review, manuscript review, simulated peer review |
| Data analysis | End-to-end R pipelines, replication verification, publication-ready output |
| Replication packages | AEA-compliant packaging, reproducibility audit trails |
| Presentations | Rhetoric of decks principles, visual audit, cognitive load review |
| Research proposals | Structured drafting with adversarial critique |

---

## What's Included

<details>
<summary><strong>14 agents, 28 skills, 7 rules, 0 hooks</strong> (click to expand)</summary>

### Agents (`.cursor/agents/`)

| Agent | What It Does |
|-------|-------------|
| `proofreader` | Grammar, typos, overflow, consistency review |
| `slide-auditor` | Visual layout audit (overflow, font consistency, spacing) |
| `pedagogy-reviewer` | 13-pattern pedagogical review (narrative arc, notation density, pacing) |
| `r-reviewer` | R code quality, reproducibility, and domain correctness |
| `tikz-reviewer` | Merciless TikZ diagram visual critique |
| `beamer-translator` | Beamer-to-Quarto translation specialist |
| `quarto-critic` | Adversarial QA comparing Quarto against Beamer benchmark |
| `quarto-fixer` | Implements fixes from the critic agent |
| `verifier` | End-to-end task completion verification |
| `domain-reviewer` | **Template** for your field-specific substance reviewer |

### Skills (`.cursor/skills/`)

There are **no slash commands** in Cursor — ask in chat. Each row is a folder under `.cursor/skills/` with a `SKILL.md`.

| Skill folder | What it does |
|-------|-------------|
| `compile-latex` | 3-pass XeLaTeX + bibtex |
| `deploy` | Render Quarto + sync to GitHub Pages |
| `extract-tikz` | TikZ → PDF → SVG |
| `proofread` | Proofreader pass |
| `visual-audit` | Slide layout audit |
| `pedagogy-review` | Pedagogy review |
| `review-r` | R code review |
| `qa-quarto` | Adversarial critic–fixer loop |
| `slide-excellence` | Combined slide review |
| `translate-to-quarto` | Beamer → Quarto translation |
| `validate-bib` | Bibliography cross-check |
| `devils-advocate` | Design stress-test |
| `create-lecture` | New lecture workflow |
| `commit` | Stage, commit, PR, merge |
| `lit-review` | Literature synthesis |
| `research-ideation` | Research questions / strategies |
| `interview-me` | Interactive research spec |
| `review-paper` | Manuscript review (+ adversarial / peer modes) |
| `data-analysis` | End-to-end R pipeline |
| `learn` | Capture a new skill |
| `context-status` | Context hygiene tips |
| `deep-audit` | Repo-wide audit |
| `permission-check` | Cursor permission diagnostics |
| `audit-reproducibility` | Numbers vs code |
| `new-diagram` | TikZ scaffold from gallery |
| `respond-to-referees` | R&R response draft |
| `seven-pass-review` | Seven-lens manuscript review |
| `verify-claims` | CoVe fact-check |

### Research Workflow

| Feature | What It Does |
|---------|-------------|
| Exploration folder | Structured `explorations/` sandbox with graduate/archive lifecycle |
| Fast-track workflow | 60/100 quality threshold for rapid prototyping |
| Simplified orchestrator | implement → verify → score → done (no multi-round reviews) |
| Enhanced session logging | Structured tables for changes, decisions, verification |
| Merge-only reporting | Quality reports at merge time only |
| Math line-length exception | Long lines acceptable for documented formulas |
| Workflow quick reference | Use [AGENTS.md](AGENTS.md) + skill `SKILL.md` files as the live cheat sheet |

### Rules (`.cursor/rules/*.mdc`)

Legacy Claude **per-file** rules are **consolidated** into seven bundles (see each file's YAML `globs` / `alwaysApply`):

| File | Scope (summary) |
|------|-----------------|
| `academic-core.mdc` | Planning, orchestrator, quality gates, verification, session logging, governance |
| `slides-latex.mdc` | Beamer + Quarto sync, SSOT, proofreading, no `\pause` |
| `tikz.mdc` | TikZ prevention, measurement, visual quality |
| `quarto-web.mdc` | Summary/body parity for release surfaces |
| `r-and-analysis.mdc` | R conventions, replication, cross-artifact, invariants |
| `research-writing.mdc` | PDF handling, post-flight verification, knowledge base |
| `explorations.mdc` | Exploration sandbox protocols |

### Templates (`templates/`)

| Template | What It Does |
|----------|-------------|
| `session-log.md` | Structured session logging format |
| `quality-report.md` | Merge-time quality report format |
| `exploration-readme.md` | Exploration project README template |
| `archive-readme.md` | Archive documentation template |
| `requirements-spec.md` | MUST/SHOULD/MAY requirements framework with clarity status |
| `constitutional-governance.md` | Template for defining non-negotiable principles vs. preferences |
| `skill-template.md` | Academic skill creation template with domain-specific examples |

</details>

---

## Prerequisites

| Tool | Required For | Install |
|------|-------------|---------|
| [Cursor](https://cursor.com) | AI editing + terminal | [cursor.com](https://cursor.com) |
| Node.js 18+ | Running `scripts/check-surface-sync.mjs` via `check-surface-sync.sh` | [nodejs.org](https://nodejs.org) |
| git | Clone + version control | [git-scm.com](https://git-scm.com/downloads) |
| Python 3 (3.9+) | Internal checkers (palette sync, TikZ prevention) | Preinstalled on macOS/Linux; [python.org](https://www.python.org/) for Windows |
| XeLaTeX | LaTeX compilation (Beamer `HelloWorld`, real lectures) | [TeX Live](https://tug.org/texlive/) or [MacTeX](https://tug.org/mactex/) |
| [Quarto](https://quarto.org) | Web slides (Quarto `HelloWorld`, real lectures) | [quarto.org/docs/get-started](https://quarto.org/docs/get-started/) |
| R | Figures and analysis (`data-analysis` skill, `scripts/R/` template) | [r-project.org](https://www.r-project.org/) |
| pdf2svg | TikZ → SVG for Quarto (`extract-tikz` skill) | `brew install pdf2svg` (macOS), `apt install pdf2svg` (Debian) |
| [gh CLI](https://cli.github.com/) | PR / issue workflow | `brew install gh` (macOS), `apt install gh` (Debian) |

**Minimum to fork this template:** Cursor + git + Node.js (for surface-sync).

**Minimum to run the included HelloWorld demos end-to-end:** add XeLaTeX and Quarto (see [AGENTS.md](AGENTS.md) command snippets).

**Your real lectures may need more** — R for `scripts/R/` analyses, pdf2svg if you use TikZ extraction, gh CLI if you use the PR-based commit workflow. `./scripts/validate-setup.sh` reports which of these are installed and what each unlocks.

---

## Adapting for Your Field

1. **Fill in the knowledge base** (see `knowledge-base-template` section inside [`.cursor/rules/research-writing.mdc`](.cursor/rules/research-writing.mdc)) with your notation, applications, and design principles
2. **Customize the domain reviewer** ([`.cursor/agents/domain-reviewer.md`](.cursor/agents/domain-reviewer.md)) with review lenses specific to your field
3. **Update the color palette** — this is a **two-surface contract**: change the HEX values at the top of **both** [`Preambles/header.tex`](Preambles/header.tex) (Beamer/TikZ) **and** [`Quarto/theme-template.scss`](Quarto/theme-template.scss) (Quarto slides) so they agree. Then run `./scripts/check-palette-sync.sh` to verify. Forgetting one surface silently produces mismatched Beamer vs. Quarto renderings. See [`Preambles/README.md`](Preambles/README.md) for the full contract and the TikZ style library.
4. **Add field-specific R pitfalls** inside [`.cursor/rules/r-and-analysis.mdc`](.cursor/rules/r-and-analysis.mdc) (R conventions section)
5. **Fill in the lecture mapping** in [`.cursor/rules/slides-latex.mdc`](.cursor/rules/slides-latex.mdc) (Beamer ↔ Quarto sync section)
6. **Customize** [AGENTS.md](AGENTS.md) with your non-negotiables and preferences
7. **Set up the exploration folder** (`explorations/`) for experimental work

---

## Additional Resources

- [Cursor documentation](https://docs.cursor.com/)
- [Project rules](https://docs.cursor.com/context/rules-for-ai) — `.cursor/rules`

---

## Origin

This infrastructure was extracted from **Econ 730: Causal Panel Data** at Emory University, developed by Pedro Sant'Anna using Claude Code over 6+ sessions. The course produced 6 complete PhD lecture decks with 800+ slides, interactive Quarto versions with plotly charts, and full R replication packages — all managed through this multi-agent workflow. The patterns are domain-agnostic: the same agents, rules, and orchestrator work for any academic project. **This repository** is a Cursor-oriented fork of Pedro’s public template; credit and upstream history belong with **[pedrohcgs/claude-code-my-workflow](https://github.com/pedrohcgs/claude-code-my-workflow)**.

---

## Community & Extensions

As of March 2026, **15+ research groups** across economics, energy, political science, and engineering have forked and adapted this workflow. The infrastructure (orchestrator, hooks, quality gates) transfers without modification.

**Extended workflows:**

- **[clo-author](https://github.com/hugosantanna/clo-author)** by Hugo Sant'Anna (UAB) — Paper-centric research workflows with 17 specialized agents (6 worker-critic pairs plus referees, data-engineer, verifier), simulated blind peer review, AEA replication compliance, and full research lifecycle management. **The `/review-paper --peer <journal>` pipeline in this template is adapted from clo-author with Hugo's permission** (pipeline shape, 6-way disposition taxonomy, journal-calibration schema, paper-type branching). Thanks, Hugo.
- **[claudeblattman](https://github.com/chrisblattman/claudeblattman)** by Chris Blattman (U Chicago) — Comprehensive guide for non-technical academics: executive assistant workflows, proposal writing, agent debates, and self-improving configuration
- **[MixtapeTools](https://github.com/scunning1975/MixtapeTools)** by Scott Cunningham (Baylor) — The Rhetoric of Decks: philosophy and practice of beautiful, rhetorically effective academic presentations
- **[autoresearch](https://github.com/karpathy/autoresearch)** by Andrej Karpathy — Constraint-based autonomous research with `program.md` as constitutional document
- **[ClaudeCodeTools](https://github.com/aspi6246/ClaudeCodeTools)** — "The Editor" persona: seven-audit sequential paper review protocol

See the [guide's ecosystem section](https://psantanna.com/claude-code-my-workflow/workflow-guide.html#sec-ecosystem) for detailed descriptions, design principles, and more resources.

---

## Versioning & Contributing

- **What's new:** see [CHANGELOG.md](CHANGELOG.md). We follow loose semver — breaking changes get major bumps so you can decide when to pull updates.
- **How to contribute:** see [.github/CONTRIBUTING.md](.github/CONTRIBUTING.md). PRs welcome for generalizable improvements; fork-specific work stays in your fork.
- **Pin to a version:** `git checkout v1.3.0` (current as of 2026-04-13).

---

## License

MIT License. See [LICENSE](LICENSE).
