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
  AGENT_HOME="$TMP_ROOT/home"
  SETTINGS="$AGENT_HOME/.claude/settings.json"
  SETTINGS_BACKED_UP=0
  CURSOR_HOOKS="$AGENT_HOME/.cursor/hooks.json"
  CURSOR_HOOKS_BACKED_UP=0
  mkdir -p "$AGENT_HOME"
}

test_retired_review_hooks_are_unregistered() {
  sandbox
  install_hook "$AGENT_HOME/.claude/hooks/codex-commit-review.sh" "Bash" "PreToolUse" >/dev/null
  install_cursor_hook "$AGENT_HOME/.cursor/hooks/cursor-commit-review.sh" "beforeShellExecution" >/dev/null

  remove_retired_codex_review >/dev/null

  [[ "$(jq '.hooks.PreToolUse | length' "$SETTINGS")" == "0" ]] \
    && [[ "$(jq '.hooks.beforeShellExecution | length' "$CURSOR_HOOKS")" == "0" ]]
}

test_retired_review_skill_is_removed_from_every_skill_root() {
  sandbox
  mkdir -p "$TMP_ROOT/source"
  printf 'old\n' > "$TMP_ROOT/source/SKILL.md"
  install_tree "$TMP_ROOT/source" "$AGENT_HOME/.claude/skills/codex-cli-review" >/dev/null
  install_tree "$TMP_ROOT/source" "$AGENT_HOME/.agents/skills/code-review" >/dev/null

  remove_retired_codex_review >/dev/null

  [[ ! -e "$AGENT_HOME/.claude/skills/codex-cli-review" ]] \
    && [[ ! -e "$AGENT_HOME/.agents/skills/code-review" ]]
}

test_a_same_name_skill_the_user_wrote_is_kept() {
  sandbox
  mkdir -p "$AGENT_HOME/.claude/skills/code-review"
  printf 'mine\n' > "$AGENT_HOME/.claude/skills/code-review/SKILL.md"

  remove_retired_codex_review >/dev/null

  [[ "$(cat "$AGENT_HOME/.claude/skills/code-review/SKILL.md")" == "mine" ]]
}

test_retired_review_caches_are_removed_and_the_shared_login_is_kept() {
  sandbox
  local cache_dir="$AGENT_HOME/.cache/coding-agent-config"
  mkdir -p "$cache_dir/codex-review-home" "$cache_dir/commit-review" "$AGENT_HOME/.codex"
  printf 'login\n' > "$AGENT_HOME/.codex/auth.json"
  ln -s "$AGENT_HOME/.codex/auth.json" "$cache_dir/codex-review-home/auth.json"

  remove_retired_codex_review >/dev/null

  [[ ! -e "$cache_dir/codex-review-home" ]] \
    && [[ ! -e "$cache_dir/commit-review" ]] \
    && [[ "$(cat "$AGENT_HOME/.codex/auth.json")" == "login" ]]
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

run_test test_retired_review_hooks_are_unregistered
run_test test_retired_review_skill_is_removed_from_every_skill_root
run_test test_a_same_name_skill_the_user_wrote_is_kept
run_test test_retired_review_caches_are_removed_and_the_shared_login_is_kept
