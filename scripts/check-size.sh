#!/usr/bin/env bash
# check-size.sh — skill files should not balloon past rule-fatigue thresholds
# (measured in BOTH lines and bytes, plus single-line length to prevent packing).
#
# Thresholds:
#   SKILL.md                   > 250 lines OR > 20000 bytes   → ERROR
#   skills/*/references/*.md   > 220 lines OR > 18500 bytes   → WARN
#                              > 260 lines OR > 22000 bytes   → ERROR
#   skills/*/references/deep/  > 400 lines OR > 24000 bytes   → WARN
#                              > 500 lines OR > 32000 bytes   → ERROR
#   Any single line            > 900 chars                    → WARN
#
# Exit 0 on clean or warn-only; exit 1 on any error.

set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

SKILL_MAX_LINES=250
SKILL_MAX_BYTES=20000
REF_WARN_LINES=220
REF_ERR_LINES=260
REF_WARN_BYTES=18500
REF_ERR_BYTES=22000
DEEP_WARN_LINES=400
DEEP_ERR_LINES=500
DEEP_WARN_BYTES=24000
DEEP_ERR_BYTES=32000
MAX_SINGLE_LINE=900

red()    { printf '\033[0;31m%s\033[0m' "$1"; }
yellow() { printf '\033[0;33m%s\033[0m' "$1"; }
green()  { printf '\033[0;32m%s\033[0m' "$1"; }

errors=0
warnings=0

printf 'Thresholds:\n'
printf '  SKILL.md      > %d lines or > %d bytes = ERROR\n' "$SKILL_MAX_LINES" "$SKILL_MAX_BYTES"
printf '  reference     > %dL/%dB warn · > %dL/%dB error\n' "$REF_WARN_LINES" "$REF_WARN_BYTES" "$REF_ERR_LINES" "$REF_ERR_BYTES"
printf '  deep          > %dL/%dB warn · > %dL/%dB error\n' "$DEEP_WARN_LINES" "$DEEP_WARN_BYTES" "$DEEP_ERR_LINES" "$DEEP_ERR_BYTES"
printf '  single line   > %d chars = WARN\n\n' "$MAX_SINGLE_LINE"

check_file() {
  local path="$1"
  local warn_l="$2"
  local err_l="$3"
  local warn_b="$4"
  local err_b="$5"
  [ -f "$path" ] || return 0

  local lines bytes max_line
  lines=$(wc -l < "$path" | tr -d ' ')
  bytes=$(wc -c < "$path" | tr -d ' ')
  max_line=$(awk 'length > m { m = length } END { print m + 0 }' "$path")

  if [ "$lines" -gt "$err_l" ] || [ "$bytes" -gt "$err_b" ]; then
    printf '  %-55s %4dL %6dB  max=%4d  %s\n' "$path" "$lines" "$bytes" "$max_line" "$(red 'ERROR')"
    errors=$((errors + 1))
  elif [ "$lines" -gt "$warn_l" ] || [ "$bytes" -gt "$warn_b" ] || [ "$max_line" -gt "$MAX_SINGLE_LINE" ]; then
    printf '  %-55s %4dL %6dB  max=%4d  %s\n' "$path" "$lines" "$bytes" "$max_line" "$(yellow 'WARN')"
    warnings=$((warnings + 1))
  else
    printf '  %-55s %4dL %6dB  max=%4d  %s\n' "$path" "$lines" "$bytes" "$max_line" "$(green 'OK')"
  fi
}

for sd in skills/*/; do
  [ -d "$sd" ] || continue
  check_file "${sd}SKILL.md" "$SKILL_MAX_LINES" "$SKILL_MAX_LINES" "$SKILL_MAX_BYTES" "$SKILL_MAX_BYTES"

  if [ -d "${sd}references" ]; then
    for ref in "${sd}references"/*.md; do
      [ -f "$ref" ] || continue
      check_file "$ref" "$REF_WARN_LINES" "$REF_ERR_LINES" "$REF_WARN_BYTES" "$REF_ERR_BYTES"
    done
  fi

  if [ -d "${sd}references/deep" ]; then
    for ref in "${sd}references/deep"/*.md; do
      [ -f "$ref" ] || continue
      check_file "$ref" "$DEEP_WARN_LINES" "$DEEP_ERR_LINES" "$DEEP_WARN_BYTES" "$DEEP_ERR_BYTES"
    done
  fi
done

printf '\n==================================\n'
if [ "$errors" -eq 0 ] && [ "$warnings" -eq 0 ]; then
  printf '%s All files within line, byte, and line-density budgets.\n' "$(green '✓')"
  exit 0
elif [ "$errors" -eq 0 ]; then
  printf '%s %d warning(s), no errors.\n' "$(yellow '!')" "$warnings"
  exit 0
else
  printf '%s %d error(s), %d warning(s)\n' "$(red '✗')" "$errors" "$warnings" >&2
  exit 1
fi
