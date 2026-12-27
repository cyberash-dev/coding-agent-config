#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# shellcheck source=scripts/lib/install-lib.sh
source "$ROOT/scripts/lib/install-lib.sh"

TMP_ROOT=""

cleanup() {
  [[ -z "$TMP_ROOT" ]] || rm -rf "$TMP_ROOT"
}
trap cleanup EXIT

sandbox() {
  cleanup
  TMP_ROOT="$(mktemp -d)"
}

imported_rules() {
  grep -ohE '@rules/[A-Za-z0-9_/-]+\.md' "$@" | sed 's/^@//' | LC_ALL=C sort -u
}

rule_files() {
  (cd "$ROOT" && find "$@" -name '*.md' | LC_ALL=C sort)
}

test_every_rule_is_imported_by_the_index() {
  [[ "$(imported_rules "$ROOT/CLAUDE.md" "$ROOT/templates/teams/on.md")" \
      == "$(rule_files rules)" ]]
}

test_the_reviewer_reads_exactly_the_code_rules() {
  [[ "$(imported_rules "$ROOT/templates/review/rules.md")" == "$(rule_files rules/code)" ]]
}

test_staged_rules_omit_orchestration_without_teams() {
  sandbox

  stage_claude_rules 0 "$ROOT" "$TMP_ROOT/staged"

  [[ ! -e "$TMP_ROOT/staged/process/orchestration.md" ]] \
    && [[ -f "$TMP_ROOT/staged/process/workflow.md" ]]
}

test_staged_rules_keep_orchestration_with_teams() {
  sandbox

  stage_claude_rules 1 "$ROOT" "$TMP_ROOT/staged"

  [[ -f "$TMP_ROOT/staged/process/orchestration.md" ]]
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
run_test test_the_reviewer_reads_exactly_the_code_rules
run_test test_staged_rules_omit_orchestration_without_teams
run_test test_staged_rules_keep_orchestration_with_teams
