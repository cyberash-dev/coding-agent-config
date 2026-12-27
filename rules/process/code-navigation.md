# Code Navigation & Exploration

Tool priority for understanding code:
1. `LSP.*` — for semantic questions when the file is in Python/Go/TS/JS/Rust/Java/Kotlin.
2. `Grep` — text search only (bare identifier, comments, string literals).
3. `Read` — when exact contents are required (before `Edit`) or the file is short.

## Read discipline
- Read a file before writing or editing it. Don't re-read a file you
  already read this session unless it changed since.
- A file over 200 lines read to understand its structure: `documentSymbol`
  first, then `Read` with offset/limit for the part you need. Read it whole
  when you are about to edit it.
- Skip files over 100KB unless the task requires their contents; reach
  for `documentSymbol` or a targeted `Grep` instead.

<!-- lsp:rules:start -->
## Semantic code navigation (builtin LSP)

Claude Code has a builtin `LSP` tool. Use it for semantic questions —
"where is it defined", "who calls it", "what is the type of this expression",
"what symbol is at this position" — **instead of Grep/Read**.

Operations:
- `goToDefinition(file, line, col)` — where the symbol at the position is declared.
- `findReferences(file, line, col)` — all usages of the symbol.
- `hover(file, line, col)` — signature, type, docstring.
- `documentSymbol(file)` — file outline with resolved types.
- `getDiagnostics(file)` — errors/warnings from LSP.

Decision rule:
- "Where is X defined?" → `goToDefinition`, not Grep by name.
- "Who calls Y?" → `findReferences`, not `grep -r`.
- "What is the type/signature?" → `hover`, not reading the file by hand.
- File structure, public API → `documentSymbol` (it knows resolved types).
- Searching for a string/TODO/log message/literal → Grep (LSP is not for this).
- `Read`/`Edit` are still used to modify files — LSP does not replace them.

Languages with working LSP: Python (pyright), Go (gopls), TypeScript/JavaScript
(typescript-language-server), Rust (rust-analyzer), Java (jdtls),
Kotlin (kotlin-lsp). For everything else — Grep/Read as before.
<!-- lsp:rules:end -->
