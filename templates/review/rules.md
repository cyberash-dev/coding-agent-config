# Review Rules

The rules a change is reviewed against: all of `rules/code/`. Every one of them
is checkable from a diff and the files it touches.

`rules/process/` is deliberately absent: a read-only reviewer drives no
workflow, writes no commit, and talks to no operator, so carrying those rules
would only re-send tokens on every turn.

## Code conventions
- @rules/code/naming.md
- @rules/code/architecture.md
- @rules/code/python.md
- @rules/code/typescript.md

## Quality
- @rules/code/tdd.md
- @rules/code/testing.md
- @rules/code/errors.md
- @rules/code/compatibility.md
- @rules/code/reliability.md
- @rules/code/database.md
- @rules/code/review.md

## Discipline
- @rules/code/coding-discipline.md
- @rules/code/pull-requests.md

The rules above are already loaded. Do not go looking for them again in the
tree under review.
