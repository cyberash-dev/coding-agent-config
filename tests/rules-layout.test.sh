#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

imported_rules() {
  grep -ohE '@rules/[A-Za-z0-9_/-]+\.md' "$@" | sed 's/^@//' | LC_ALL=C sort -u
}

rule_files() {
  (cd "$ROOT" && find "$@" -name '*.md' | LC_ALL=C sort)
}

test_every_rule_is_imported_by_the_index() {
  [[ "$(imported_rules "$ROOT/CLAUDE.md")" == "$(rule_files rules)" ]]
}

run_test() {
  local name="$1"
  if "$name"; then
    printf 'ok - %s\n' "$name"
  else
    printf 'not ok - %s\n' "$name" >&2
    exit 1
  fi
}

run_test test_every_rule_is_imported_by_the_index
