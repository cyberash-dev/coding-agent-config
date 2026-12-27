#!/usr/bin/env bash
# PreToolUse hook on Grep|Read. The reminders follow
# rules/process/code-navigation.md: LSP for a Grep by identifier, the
# code-skeleton MCP for a Read of a large source file. It never blocks and never
# decides the permission.
#
# Stdin format: {"tool_name":"Read|Grep","tool_input":{...}}

[[ "$CODE_NAV_REMINDER_DISABLED" == "1" ]] && exit 0
command -v jq >/dev/null 2>&1 || exit 0

INPUT=$(cat)
TOOL=$(jq -r '.tool_name // empty' <<< "$INPUT")
FILE_PATH=$(jq -r '.tool_input.file_path // .tool_input.path // empty' <<< "$INPUT")
GLOB=$(jq -r '.tool_input.glob // empty' <<< "$INPUT")
PATTERN=$(jq -r '.tool_input.pattern // empty' <<< "$INPUT")

# rules/process/code-navigation.md sends a file over 200 lines to an outline first.
OUTLINE_MIN_LINES=201

emit() {
  jq -n --arg reminder "$1" '{
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      additionalContext: $reminder
    }
  }'
}

case "$TOOL" in
  Read)
    # The languages code-skeleton-mcp parses.
    case "$FILE_PATH" in
      *.py|*.pyi|*.go|*.ts|*.tsx|*.js|*.jsx) ;;
      *) exit 0 ;;
    esac
    [[ -f "$FILE_PATH" ]] || exit 0
    [[ "$(wc -l < "$FILE_PATH")" -ge "$OUTLINE_MIN_LINES" ]] || exit 0
    emit "Reminder: this file is over 200 lines. If you are reading it to understand its structure (an outline, one function body, class signatures), prefer mcp__code-skeleton__get_outline / get_function / get_class, then Read the part you need with offset/limit. Read the whole file when you are about to Edit it."
    ;;
  Grep)
    case "$GLOB" in
      *.py|*.pyi|*.go|*.ts|*.tsx|*.js|*.jsx|*.rs|*.java|*.kt|*.kts) ;;
      *) exit 0 ;;
    esac
    # A literal (TODO, log message, error text) is a text search LSP cannot answer.
    [[ -z "$PATTERN" || "$PATTERN" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]] || exit 0
    emit "Reminder: for semantic questions (where is X defined / who calls Y / type of Z) prefer the builtin LSP: goToDefinition, findReferences, hover, documentSymbol. Text/literal search is fine as Grep."
    ;;
esac
exit 0
