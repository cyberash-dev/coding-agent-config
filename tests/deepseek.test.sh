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

# A failing assertion inside a test function does not abort it: `set -e` is
# suppressed for functions called from an `if` condition, which is how run_test
# invokes them. Assertions are chained so the first failure decides the test.
sandbox() {
  cleanup
  TMP_ROOT="$(mktemp -d)"
  AGENT_HOME="$TMP_ROOT/home"
  DSH_HOME="$TMP_ROOT/home/.dsh"
  mkdir -p "$DSH_HOME" "$AGENT_HOME"
  printf 'body\n' > "$DSH_HOME/AGENTS.md"
}

assert_contains() {
  local haystack="$1" needle="$2"
  printf '%s' "$haystack" | grep -F -- "$needle" >/dev/null
}

assert_lacks() {
  local haystack="$1" needle="$2"
  ! printf '%s' "$haystack" | grep -F -- "$needle" >/dev/null
}

test_deepseek_patch_is_created_when_missing() {
  sandbox
  install_deepseek_profile_rows 196608 >/dev/null

  [[ -f "$DSH_HOME/cordis.patch.yml" ]] \
    && assert_contains "$(cat "$DSH_HOME/cordis.patch.yml")" "# managed rows start: # coding-agent-config"
}

test_deepseek_instructions_budget_covers_the_file() {
  sandbox
  install_deepseek_profile_rows 196608 >/dev/null 2>&1 || true
  local written
  written="$(cat "$DSH_HOME/cordis.patch.yml")"

  assert_contains "$written" "id: agent-instructions" \
    && assert_contains "$written" "maxBytes: 196608"
}

test_deepseek_teams_row_mounts_the_persona() {
  sandbox
  install_deepseek_profile_rows 196608 >/dev/null
  local written
  written="$(cat "$DSH_HOME/cordis.patch.yml")"

  assert_contains "$written" "id: teams" \
    && assert_contains "$written" "name: '@deepseek-ai/dsh-system-prompt/persona'"
}

test_deepseek_reinstall_drops_retired_rows() {
  sandbox
  cat > "$DSH_HOME/cordis.patch.yml" <<'YAML'

# This block is written by scripts/install.sh of coding-agent-config.
# managed rows start: # coding-agent-config
- insert:
    - id: mcp-code-skeleton
      name: '@deepseek-ai/dsh-mcp-client'
    - id: commit-review
      name: '@deepseek-ai/dsh-user-approval/hooks'
# managed rows end: # coding-agent-config
YAML

  install_deepseek_profile_rows 196608 >/dev/null

  local written
  written="$(cat "$DSH_HOME/cordis.patch.yml")"
  assert_lacks "$written" "commit-review" \
    && assert_lacks "$written" "mcp-code-skeleton"
}

test_deepseek_rows_reproduce_the_same_file_on_reinstall() {
  sandbox
  install_deepseek_profile_rows 196608 >/dev/null
  local first
  first="$(cat "$DSH_HOME/cordis.patch.yml")"

  install_deepseek_profile_rows 196608 >/dev/null

  [[ "$(cat "$DSH_HOME/cordis.patch.yml")" == "$first" ]]
}

test_deepseek_rows_leave_the_users_own_entries_alone() {
  sandbox
  local patch="$DSH_HOME/cordis.patch.yml"
  cat > "$patch" <<'YAML'
# my own patch layer
- id: permission
  name: '@deepseek-ai/dsh-permission-presets'
  config:
    defaultPreset: read-only
YAML

  install_deepseek_profile_rows 196608 >/dev/null
  local written
  written="$(cat "$patch")"

  # Every row sits inside the block this installer owns; the user entry above
  # it is byte-identical to what the test wrote.
  assert_contains "$written" "# my own patch layer" \
    && assert_contains "$written" "defaultPreset: read-only" \
    && [[ "$(sed -n '1,5p' "$patch")" == "$(printf '%s' "# my own patch layer
- id: permission
  name: '@deepseek-ai/dsh-permission-presets'
  config:
    defaultPreset: read-only")" ]]
}

test_deepseek_rows_keep_one_blank_line_between_blocks() {
  sandbox
  install_deepseek_profile_rows 196608 >/dev/null
  install_deepseek_profile_rows 196608 >/dev/null
  local written
  written="$(cat "$DSH_HOME/cordis.patch.yml")"

  # Between the insert and the update row: their ids must not share a line,
  # which is what a missing newline would do.
  assert_contains "$written" $'you.\n\n- id: agent-instructions'
}

test_deepseek_build_writes_its_own_agents_file() {
  sandbox
  local out="$TMP_ROOT/build/AGENTS.deepseek.md"

  bash "$ROOT/scripts/build.sh" --out="$out" >/dev/null

  [[ -f "$out" ]] \
    && assert_contains "$(cat "$out")" "# Global Instructions"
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

run_test test_deepseek_patch_is_created_when_missing
run_test test_deepseek_instructions_budget_covers_the_file
run_test test_deepseek_teams_row_mounts_the_persona
run_test test_deepseek_reinstall_drops_retired_rows
run_test test_deepseek_rows_reproduce_the_same_file_on_reinstall
run_test test_deepseek_rows_leave_the_users_own_entries_alone
run_test test_deepseek_rows_keep_one_blank_line_between_blocks
run_test test_deepseek_build_writes_its_own_agents_file
