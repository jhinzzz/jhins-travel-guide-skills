#!/usr/bin/env bash
# check-all.sh — run every skill-hygiene and validator check. Fails if any check fails.
#
# Run this before every release bump and in CI. Checks:
#   1. check-links.sh        — cross-file links, section anchors, skill-boundary isolation
#   2. check-provenance.sh   — test-prompts.json rule_refs resolve + provenance.md in sync
#   3. check-version.sh      — VERSION vs SKILL.md (body + frontmatter) / plugin.json / marketplace.json
#   4. check-size.sh         — SKILL.md / reference .md under line, byte, and line-density budgets
#   5. JSON syntax           — .claude-plugin/*.json + evals/*/*.json parse cleanly
#   6. validate.js           — --selftest + template.html mechanical validation

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

red()   { printf '\033[0;31m%s\033[0m' "$1"; }
green() { printf '\033[0;32m%s\033[0m' "$1"; }

checks=(check-links.sh check-provenance.sh check-version.sh check-size.sh)
total=$(( ${#checks[@]} + 2 ))
failed=0

for c in "${checks[@]}"; do
  printf '\n════ %s ════\n' "$c"
  if ! "$SCRIPT_DIR/$c"; then
    failed=$((failed + 1))
  fi
done

printf '\n════ json-syntax ════\n'
if node -e '
  const fs = require("fs");
  const files = process.argv.slice(1);
  for (const f of files) {
    JSON.parse(fs.readFileSync(f, "utf8"));
    console.log("  OK  " + f);
  }
' "$ROOT"/.claude-plugin/*.json "$ROOT"/evals/*/*.json; then
  printf '%s All JSON manifests and eval files valid.\n' "$(green '✓')"
else
  failed=$((failed + 1))
fi

printf '\n════ validate.js (--selftest + template.html) ════\n'
if node "$ROOT/skills/jhins-trip-planner/assets/validate.js" --selftest \
   && node "$ROOT/skills/jhins-trip-planner/assets/validate.js" "$ROOT/skills/jhins-trip-planner/assets/template.html"; then
  printf '%s Validator selftest and template.html passed.\n' "$(green '✓')"
else
  failed=$((failed + 1))
fi

printf '\n==================================\n'
if [ "$failed" -eq 0 ]; then
  printf '%s All %d checks passed.\n' "$(green '✓')" "$total"
  exit 0
else
  printf '%s %d of %d checks failed.\n' "$(red '✗')" "$failed" "$total" >&2
  exit 1
fi
