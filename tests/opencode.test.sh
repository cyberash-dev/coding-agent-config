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
  OPENCODE_CONFIG_JSON="$TMP_ROOT/opencode/opencode.json"
  OPENCODE_CONFIG_BACKED_UP=0
}

test_mcp_is_registered_as_a_local_command() {
  sandbox

  register_mcp_opencode abc /usr/bin/node '["server.js"]' '{}' >/dev/null

  [[ "$(jq -c '.mcp.abc' "$OPENCODE_CONFIG_JSON")" \
      == '{"type":"local","command":["/usr/bin/node","server.js"],"enabled":true}' ]]
}

test_mcp_carries_its_environment() {
  sandbox

  register_mcp_opencode abc /usr/bin/abc-mcp '[]' '{"ABC_TOKEN":"t"}' >/dev/null

  [[ "$(jq -c '.mcp.abc.environment' "$OPENCODE_CONFIG_JSON")" == '{"ABC_TOKEN":"t"}' ]]
}

test_mcp_registration_keeps_the_rest_of_the_config() {
  sandbox
  mkdir -p "$(dirname "$OPENCODE_CONFIG_JSON")"
  printf '%s' '{"model":"m","mcp":{"mine":{"type":"remote","url":"https://x"}}}' > "$OPENCODE_CONFIG_JSON"

  register_mcp_opencode abc /usr/bin/node '[]' '{}' >/dev/null

  [[ "$(jq -c '[.model, .mcp.mine.url]' "$OPENCODE_CONFIG_JSON")" == '["m","https://x"]' ]]
}

test_mcp_registration_leaves_a_config_with_comments_alone() {
  sandbox
  mkdir -p "$(dirname "$OPENCODE_CONFIG_JSON")"
  printf '%s' '{ /* mine */ "model": "m" }' > "$OPENCODE_CONFIG_JSON"

  local output
  output="$(register_mcp_opencode abc /usr/bin/node '[]' '{}' 2>&1)"

  [[ "$(cat "$OPENCODE_CONFIG_JSON")" == '{ /* mine */ "model": "m" }' ]] \
    && [[ "$output" == *"is not plain JSON"* ]]
}

test_plugin_stub_hands_the_hooks_directory_to_the_plugin() {
  local stub
  stub="$(opencode_plugin_stub /home/u/harness-hooks)"

  [[ "$stub" == *'import { hooksPlugin } from "file:///home/u/harness-hooks/opencode-hooks.mjs";'* ]] \
    && [[ "$stub" == *'export const CodingAgentConfigHooks = hooksPlugin("/home/u/harness-hooks");'* ]]
}

test_plugin_stub_encodes_a_path_with_spaces() {
  local stub
  stub="$(opencode_plugin_stub "/home/u/My Home/harness-hooks")"

  [[ "$stub" == *'from "file:///home/u/My%20Home/harness-hooks/opencode-hooks.mjs";'* ]]
}

test_file_url_keeps_the_windows_drive_colon() {
  [[ "$(native_path() { printf '%s' "$1"; }; _file_url "C:/Users/u/harness-hooks")" \
      == "file:///C:/Users/u/harness-hooks" ]]
}

test_harness_hooks_directory_holds_hooks_registry_and_plugins() {
  sandbox

  install_harness_hooks "$ROOT" "$TMP_ROOT/harness-hooks" >/dev/null

  [[ -x "$TMP_ROOT/harness-hooks/code-navigation-reminder.sh" ]] \
    && [[ -f "$TMP_ROOT/harness-hooks/registrations.json" ]] \
    && [[ -f "$TMP_ROOT/harness-hooks/claude-hooks.mjs" ]] \
    && [[ -f "$TMP_ROOT/harness-hooks/opencode-hooks.mjs" ]]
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

run_test test_mcp_is_registered_as_a_local_command
run_test test_mcp_carries_its_environment
run_test test_mcp_registration_keeps_the_rest_of_the_config
run_test test_mcp_registration_leaves_a_config_with_comments_alone
run_test test_plugin_stub_hands_the_hooks_directory_to_the_plugin
run_test test_plugin_stub_encodes_a_path_with_spaces
run_test test_file_url_keeps_the_windows_drive_colon
run_test test_harness_hooks_directory_holds_hooks_registry_and_plugins
