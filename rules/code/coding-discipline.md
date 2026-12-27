# Coding Discipline

Behavioral defaults for coding tasks. Bias toward caution and minimalism over
speed. Use judgment for trivial work.

## Simplicity First
Minimum code that solves the problem. Nothing speculative.
- No features beyond what was asked.
- No abstractions for single-use code, unless another rule requires the split
  (one function, one responsibility; size caps; linter limits).
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- Use the minimal base/abstraction the work needs — don't inherit a heavier base
  class or switch on capabilities (DB access, replica reads) an operation never uses.
- Reuse what already exists. Before adding a new type, error, DTO, schema, or
  setting, look for an existing one that serves the purpose and reuse it; don't
  create a parallel single-purpose duplicate.
- One function, one responsibility. Split a function that mixes distinct
  concerns (parsing, validation, assembly, I/O) into separate, independently
  testable helpers — even when it is under the line cap.
- If you write 200 lines and it could be 50, rewrite it.

Hard size caps (enforced mechanically by the shared ESLint config; exceeding one
means split or refactor, never raise the limit):
- A function body stays under 80 non-blank lines.
- A function takes at most 7 parameters; past that, pass an object.
- A class or interface exposes at most 10 public methods and 10 public properties.

Sanity check: "Would a senior engineer call this overcomplicated?" If yes, simplify.

## Surgical Changes
Touch only what you must. Clean up only your own mess.
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- Delete dead code you come across, pre-existing included, once it is proven
  unused (no references, not part of a public API). Put the deletion in its
  own commit (`commits.md` → Granularity) and don't report it in the answer.
- Don't rewrite existing test bodies when the task didn't ask for it — adding new
  test cases is fine, but leave the bodies of tests you weren't asked to touch as
  they were.

When your changes create orphans:
- Remove imports/variables/functions that YOUR changes made unused.

Test: every changed line should trace directly to the user's request or to
dead-code removal.

## Self-Documenting Code
Code should explain itself through clear names and structure. Comments are a
last resort, not a default.
- No comments that describe WHAT the code does — well-named identifiers do that.
- No comments restating the obvious, marking sections (`# Arrange`,
  `// --- helpers ---`), or narrating changes ("added for X", "used by Y",
  "fixes bug Z") — that belongs in commit messages. This holds everywhere,
  tests included: separate blocks with blank lines.
- No docstrings or block comments on trivial functions.
- Tests get the same rule — no narrating comments in test bodies. Strip the
  explanatory comments YOU added; leave pre-existing comments you did not add
  (removing those is an out-of-scope edit — see Surgical Changes).
- No code snippets or usage examples inside comments — those belong in tests
  or external docs.
- Comment syntax and length limits are language-specific and follow the
  project's linter config (see the language files, e.g. `typescript.md`).
- Keep any surviving comment short: a few lines of prose at most. Needing more
  means the code wants restructuring, not a longer comment.
- If a comment feels needed, first try: better name, smaller function,
  extracted variable. Comment only if those don't resolve the confusion.

Leave a comment ONLY for genuinely non-obvious WHY: a hidden constraint,
a subtle invariant, a workaround for a specific external bug, behavior that
would surprise a careful reader. When in doubt — don't.
