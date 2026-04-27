#!/usr/bin/env node
/**
 * Count assertions vs .cursor/ ground truth (Node — no Python required).
 * Exit: 0 clean, 1 drift, 2 missing surface file.
 */
import fs from "fs";
import path from "path";
import { fileURLToPath } from "url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const REPO = path.resolve(__dirname, "..");

function countSkills(dir) {
  if (!fs.existsSync(dir)) return 0;
  return fs.readdirSync(dir).filter((n) => fs.existsSync(path.join(dir, n, "SKILL.md"))).length;
}

const hooksDir = path.join(REPO, ".cursor", "hooks");
let hooks = 0;
if (fs.existsSync(hooksDir)) {
  hooks = fs
    .readdirSync(hooksDir)
    .filter((f) => f.endsWith(".py") || f.endsWith(".sh")).length;
}

const GROUND_TRUTH = {
  skills: countSkills(path.join(REPO, ".cursor", "skills")),
  agents: fs.existsSync(path.join(REPO, ".cursor", "agents"))
    ? fs.readdirSync(path.join(REPO, ".cursor", "agents")).filter((f) => f.endsWith(".md")).length
    : 0,
  rules: fs.existsSync(path.join(REPO, ".cursor", "rules"))
    ? fs.readdirSync(path.join(REPO, ".cursor", "rules")).filter((f) => f.endsWith(".mdc")).length
    : 0,
  hooks,
};

const SURFACES = [
  "README.md",
  "AGENTS.md",
  "CLAUDE.md",
  "guide/workflow-guide.qmd",
  "docs/workflow-guide.html",
  "docs/index.html",
  "templates/skill-template.md",
].map((f) => path.join(REPO, f));

/** @type {[string, [number, string][]][]} */
const COMPOUND_PHRASINGS = [
  [
    "(\\d+)\\s+agents?,\\s+(\\d+)\\s+skills?,\\s+(\\d+)\\s+rules?,\\s+(\\d+)\\s+hooks?",
    [
      [1, "agents"],
      [2, "skills"],
      [3, "rules"],
      [4, "hooks"],
    ],
  ],
  [
    "(\\d+)\\s+agents?,\\s+(\\d+)\\s+skills?,?\\s+and\\s+(\\d+)\\s+rules?",
    [
      [1, "agents"],
      [2, "skills"],
      [3, "rules"],
    ],
  ],
  [
    "(\\d+)\\s+agents?,\\s+(\\d+)\\s+skills?,\\s+(\\d+)\\s+rules?(?!\\s*,)",
    [
      [1, "agents"],
      [2, "skills"],
      [3, "rules"],
    ],
  ],
  [
    "(\\d+)\\s+skills?,\\s+(\\d+)\\s+specialized\\s+agents?,\\s+(\\d+)\\s+rules?",
    [
      [1, "skills"],
      [2, "agents"],
      [3, "rules"],
    ],
  ],
  [
    "(\\d+)\\s+slash\\s+commands?\\s*\\+\\s*(\\d+)\\s+context-aware\\s+rules?",
    [
      [1, "skills"],
      [2, "rules"],
    ],
  ],
];

/** @type {[string, string][]} */
const SINGULAR_PHRASINGS = [
  ["this template's\\s+(\\d+)\\b", "skills"],
  ["\\((\\d+)\\s+skills?\\s+for\\b", "skills"],
];

function scanFile(filePath) {
  /** @type [number, string, number, string][] */
  const hits = [];
  if (!fs.existsSync(filePath)) return hits;
  const lines = fs.readFileSync(filePath, "utf8").split(/\n/);
  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];
    const lineno = i + 1;
    for (const [pat, groupKinds] of COMPOUND_PHRASINGS) {
      const re = new RegExp(pat, "gi");
      const mm = line.matchAll(re);
      for (const m of mm) {
        for (const [gi, kind] of groupKinds) {
          const n = parseInt(m[gi], 10);
          if (!Number.isNaN(n)) hits.push([lineno, kind, n, m[0]]);
        }
      }
    }
    for (const [pat, kind] of SINGULAR_PHRASINGS) {
      const re = new RegExp(pat, "gi");
      for (const m of line.matchAll(re)) {
        const n = parseInt(m[1], 10);
        if (!Number.isNaN(n)) hits.push([lineno, kind, n, m[0]]);
      }
    }
  }
  return hits;
}

function rel(p) {
  return path.relative(REPO, p).replace(/\\/g, "/");
}

const missing = SURFACES.filter((p) => !fs.existsSync(p));
if (missing.length) {
  for (const p of missing) console.error(`ERROR: surface file missing: ${rel(p)}`);
  process.exit(2);
}

console.log("Ground truth (counted from disk):");
for (const [k, v] of Object.entries(GROUND_TRUTH)) {
  console.log(`  ${k.padEnd(8)} ${v}`);
}
console.log();

const drift = [];
let total = 0;
for (const filePath of SURFACES) {
  const hits = scanFile(filePath);
  total += hits.length;
  for (const [lineno, kind, asserted, raw] of hits) {
    const expected = GROUND_TRUTH[kind];
    if (asserted !== expected) {
      drift.push(
        `  ${rel(filePath)}:${lineno}  asserts ${asserted} ${kind} (actual: ${expected})  [matched: ${JSON.stringify(raw)}]`,
      );
    }
  }
}

if (drift.length) {
  console.error("DRIFT DETECTED:");
  for (const d of drift) console.error(d);
  console.error(
    "\nFix by updating the asserted counts, or if the assertion is a false positive, change the phrasing.",
  );
  process.exit(1);
}

console.log(
  `All ${total} count assertions match ground truth across ${SURFACES.length} surfaces.`,
);
process.exit(0);
