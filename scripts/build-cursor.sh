#!/usr/bin/env bash
# Build Cursor rules from the same rule set CLAUDE.md imports: one .mdc per
# rule, since Cursor ignores plain .md files in a rules directory.
#
# Usage: build-cursor.sh [--lang=ru|en]
#
# --lang  Pin the reply language emitted as language.mdc. Defaults to the
#         operator's own language when omitted.
#
# Source of truth: <repo>/CLAUDE.md, <repo>/rules/{code,process}/*.md,
#                  <repo>/templates/language/*.md.
# Output:          <repo>/build/cursor/rules/*.mdc (always rebuilt).

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# shellcheck source=lib/install-lib.sh
source "$REPO_ROOT/scripts/lib/install-lib.sh"

LANG_MODE=default
while [[ $# -gt 0 ]]; do
  case "$1" in
    --lang=*)
      LANG_MODE="${1#--lang=}"
      case "$LANG_MODE" in default|ru|en) ;; *) echo "build-cursor.sh: invalid --lang: $LANG_MODE" >&2; exit 2 ;; esac
      shift
      ;;
    *) echo "build-cursor.sh: unexpected arg: $1" >&2; exit 2 ;;
  esac
done

SRC="$REPO_ROOT/CLAUDE.md"
OUT_DIR="$REPO_ROOT/build/cursor/rules"

if [[ ! -f "$SRC" ]]; then
  echo "build-cursor.sh: source not found: $SRC" >&2
  exit 1
fi

rm -rf "$OUT_DIR"
mkdir -p "$OUT_DIR"

build_cursor_rules "$SRC" "$REPO_ROOT" "$OUT_DIR"

LANGUAGE_BODY="$(mktemp)"
language_section "$LANG_MODE" "$REPO_ROOT/templates/language" > "$LANGUAGE_BODY"
write_cursor_rule "$OUT_DIR/language.mdc" "the language the agent replies in" "$LANGUAGE_BODY"
rm -f "$LANGUAGE_BODY"

echo "build-cursor.sh: wrote $OUT_DIR"
