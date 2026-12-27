#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HOOK="$ROOT/hooks/code-navigation-reminder.sh"

TMP_ROOT=""

cleanup() {
  [[ -z "$TMP_ROOT" ]] || rm -rf "$TMP_ROOT"
}
trap cleanup EXIT

setup_tmp_root() {
  cleanup
  TMP_ROOT="$(mktemp -d)"
}

source_file_with_lines() {
  local name="$1" line_count="$2"
  local path="$TMP_ROOT/$name"
  seq 1 "$line_count" | sed 's/^/x = /' > "$path"
  printf '%s' "$path"
}

read_hook_output() {
  local path="$1"
  jq -n --arg path "$path" '{tool_name: "Read", tool_input: {file_path: $path}}' | "$HOOK"
}

grep_hook_output() {
  local pattern="$1" glob="$2"
  jq -n --arg pattern "$pattern" --arg glob "$glob" \
    '{tool_name: "Grep", tool_input: {pattern: $pattern, glob: $glob}}' | "$HOOK"
}

reminder_text() {
  jq -r '.hookSpecificOutput.additionalContext' <<< "$1"
}

test_read_of_a_large_source_file_suggests_an_outline() {
  local name="$1"
  setup_tmp_root
  local path
  path="$(source_file_with_lines "$name" 201)"

  local output
  output="$(read_hook_output "$path")"

  [[ "$(reminder_text "$output")" == *"mcp__code-skeleton__get_outline"* ]]
}

test_read_of_a_short_source_file_stays_silent() {
  setup_tmp_root
  local path
  path="$(source_file_with_lines module.py 200)"

  local output
  output="$(read_hook_output "$path")"

  [[ -z "$output" ]]
}

test_read_of_a_large_non_source_file_stays_silent() {
  setup_tmp_root
  local path
  path="$(source_file_with_lines notes.md 500)"

  local output
  output="$(read_hook_output "$path")"

  [[ -z "$output" ]]
}

test_read_of_a_missing_file_stays_silent() {
  setup_tmp_root

  local output
  output="$(read_hook_output "$TMP_ROOT/absent.py")"

  [[ -z "$output" ]]
}

test_grep_for_an_identifier_in_source_files_suggests_lsp() {
  local glob="$1"

  local output
  output="$(grep_hook_output make_order_for "$glob")"

  [[ "$(reminder_text "$output")" == *"goToDefinition, findReferences"* ]]
}

test_grep_for_a_literal_stays_silent() {
  local output
  output="$(grep_hook_output 'ORDER_NOT_FOUND for customer' '*.py')"

  [[ -z "$output" ]]
}

test_grep_outside_source_files_stays_silent() {
  local output
  output="$(grep_hook_output make_order_for '*.md')"

  [[ -z "$output" ]]
}

test_reminder_leaves_the_permission_decision_to_the_agent() {
  setup_tmp_root
  local path
  path="$(source_file_with_lines module.py 300)"

  local output
  output="$(read_hook_output "$path")"

  jq -e '.hookSpecificOutput | has("permissionDecision") | not' <<< "$output" > /dev/null
}

test_disabled_reminder_stays_silent() {
  setup_tmp_root
  local path
  path="$(source_file_with_lines module.py 300)"

  local output
  output="$(jq -n --arg path "$path" '{tool_name: "Read", tool_input: {file_path: $path}}' \
    | CODE_NAV_REMINDER_DISABLED=1 "$HOOK")"

  [[ -z "$output" ]]
}

run_test() {
  if "$@"; then
    printf 'ok - %s\n' "$*"
  else
    printf 'not ok - %s\n' "$*" >&2
    exit 1
  fi
}

run_test test_read_of_a_large_source_file_suggests_an_outline module.py
run_test test_read_of_a_large_source_file_suggests_an_outline handler.go
run_test test_read_of_a_large_source_file_suggests_an_outline widget.tsx
run_test test_read_of_a_short_source_file_stays_silent
run_test test_read_of_a_large_non_source_file_stays_silent
run_test test_read_of_a_missing_file_stays_silent
run_test test_grep_for_an_identifier_in_source_files_suggests_lsp '*.py'
run_test test_grep_for_an_identifier_in_source_files_suggests_lsp '*.go'
run_test test_grep_for_an_identifier_in_source_files_suggests_lsp '*.ts'
run_test test_grep_for_a_literal_stays_silent
run_test test_grep_outside_source_files_stays_silent
run_test test_reminder_leaves_the_permission_decision_to_the_agent
run_test test_disabled_reminder_stays_silent
