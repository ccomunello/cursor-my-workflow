#!/usr/bin/env bash
# =============================================================================
# validate-setup.sh — Verify all dependencies for the academic workflow
#
# Run this after forking the repo to confirm your environment is ready.
# Exits 0 if all required tools are found; non-zero otherwise.
# =============================================================================

set -uo pipefail

# ANSI colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BOLD='\033[1m'
RESET='\033[0m'

pass=0
warn=0
fail=0

echo ""
echo -e "${BOLD}Validating Cursor Academic Workflow setup...${RESET}"
echo ""

check_required() {
    local name="$1"
    local cmd="$2"
    local install_url="$3"
    if command -v "$cmd" >/dev/null 2>&1; then
        echo -e "  ${GREEN}✓${RESET} $name found: $("$cmd" --version 2>&1 | head -n1)"
        pass=$((pass + 1))
    else
        echo -e "  ${RED}✗${RESET} $name NOT FOUND — install: ${install_url}"
        fail=$((fail + 1))
    fi
}

check_optional() {
    local name="$1"
    local cmd="$2"
    local install_url="$3"
    if command -v "$cmd" >/dev/null 2>&1; then
        echo -e "  ${GREEN}✓${RESET} $name found: $("$cmd" --version 2>&1 | head -n1)"
        pass=$((pass + 1))
    else
        echo -e "  ${YELLOW}⚠${RESET} $name not found (optional) — install: ${install_url}"
        warn=$((warn + 1))
    fi
}

echo -e "${BOLD}Required tools:${RESET}"
check_required "git"          "git"      "https://git-scm.com/downloads"
check_required "Node.js"     "node"     "https://nodejs.org/ (for check-surface-sync.mjs)"
echo ""

echo -e "${BOLD}Recommended / workflow tools:${RESET}"
check_optional "XeLaTeX"      "xelatex"  "https://tug.org/texlive/ (or MacTeX: https://tug.org/mactex/)"
check_optional "Quarto"       "quarto"   "https://quarto.org/docs/get-started/"
check_optional "Python 3"   "python3"  "https://python.org (for check-skill-integrity.py + palette/TikZ helpers)"
check_optional "R"            "R"        "https://www.r-project.org/"
check_optional "GitHub CLI"   "gh"       "https://cli.github.com/"
check_optional "Claude Code CLI" "claude" "https://claude.ai/install (optional; not required for Cursor)"
echo ""

echo -e "${BOLD}Git configuration:${RESET}"
if command -v git >/dev/null 2>&1; then
    git_name=$(git config user.name 2>/dev/null || true)
    git_email=$(git config user.email 2>/dev/null || true)
    if [ -n "$git_name" ] && [ -n "$git_email" ]; then
        echo -e "  ${GREEN}✓${RESET} git user: $git_name <$git_email>"
        pass=$((pass + 1))
    else
        echo -e "  ${YELLOW}⚠${RESET} git user.name / user.email not set"
        echo -e "    Run: git config --global user.name \"Your Name\""
        echo -e "    Run: git config --global user.email \"you@example.com\""
        warn=$((warn + 1))
    fi
else
    echo -e "  ${YELLOW}⚠${RESET} skipped — install git first (see required tools above)"
    warn=$((warn + 1))
fi
echo ""

echo -e "${BOLD}Optional Cursor hooks:${RESET}"
hook_dir="$(dirname "$0")/../.cursor/hooks"
if [ -d "$hook_dir" ]; then
    non_exec=$(find "$hook_dir" -maxdepth 1 \( -name "*.py" -o -name "*.sh" \) ! -perm -u+x 2>/dev/null | wc -l | tr -d ' ')
    if [ "$non_exec" -eq 0 ]; then
        echo -e "  ${GREEN}✓${RESET} All optional hook scripts are executable"
        pass=$((pass + 1))
    else
        echo -e "  ${YELLOW}⚠${RESET} $non_exec hook script(s) not executable"
        echo -e "    Fix: chmod +x .cursor/hooks/*.py .cursor/hooks/*.sh"
        warn=$((warn + 1))
    fi
else
    echo -e "  ${GREEN}✓${RESET} No .cursor/hooks/ directory (expected for this template)"
    pass=$((pass + 1))
fi
echo ""

echo -e "${BOLD}Node.js (surface-sync):${RESET}"
if command -v node >/dev/null 2>&1; then
    echo -e "  ${GREEN}✓${RESET} node found ($(node --version))"
    pass=$((pass + 1))
else
    echo -e "  ${YELLOW}⚠${RESET} node not found — install Node 18+ to run scripts/check-surface-sync.mjs"
    warn=$((warn + 1))
fi
echo ""

echo -e "${BOLD}Palette sync (LaTeX ↔ SCSS):${RESET}"
palette_script="$(dirname "$0")/check-palette-sync.sh"
if [ -x "$palette_script" ]; then
    # Rely on the helper's exit code — stable contract, not text matching.
    # 0 = in sync, 1 = divergence.
    if "$palette_script" >/dev/null 2>&1; then
        echo -e "  ${GREEN}✓${RESET} Preambles/header.tex ↔ Quarto/theme-template.scss agree on the core palette"
        pass=$((pass + 1))
    else
        echo -e "  ${YELLOW}⚠${RESET} Palette drift — run ./scripts/check-palette-sync.sh for details"
        warn=$((warn + 1))
    fi
else
    echo -e "  ${YELLOW}⚠${RESET} scripts/check-palette-sync.sh missing or not executable — skipping"
    warn=$((warn + 1))
fi
echo ""

echo -e "${BOLD}Summary:${RESET} ${GREEN}${pass} passed${RESET}, ${YELLOW}${warn} warnings${RESET}, ${RED}${fail} failed${RESET}"
echo ""

# Which tools did we actually find? Gate the next-step suggestions accordingly.
# Use string flags (not command names) so shellcheck is happy and `if` bodies
# read naturally.
has_xelatex="false"; command -v xelatex >/dev/null 2>&1 && has_xelatex="true"
has_quarto="false";  command -v quarto  >/dev/null 2>&1 && has_quarto="true"
has_r="false";       command -v R       >/dev/null 2>&1 && has_r="true"

if [ "$fail" -gt 0 ]; then
    echo -e "${RED}Some required tools are missing.${RESET}"
    echo ""
    echo -e "${BOLD}Next:${RESET} install git + Node.js, then re-run this script."
    exit 1
fi

echo -e "${GREEN}Setup looks good!${RESET} Next steps:"
echo "  1. Open this repo in Cursor."
echo "  2. Read AGENTS.md and .cursor/rules/."
if [ "$has_xelatex" = "true" ]; then
    echo "  3. (Optional) Compile the sample deck with the compile-latex skill or the XeLaTeX commands in AGENTS.md."
else
    echo "  3. Install XeLaTeX to compile Beamer samples (https://tug.org/texlive/)."
fi
if [ "$has_quarto" = "true" ]; then
    echo "  4. (Optional) Run ./scripts/sync_to_docs.sh HelloWorld for the Quarto sample."
else
    echo "  4. Install Quarto to render web slides (https://quarto.org/docs/get-started/)."
fi
echo ""
exit 0
