# Coding Discipline

Behavioral defaults for coding tasks. Bias toward caution and minimalism over
speed. Use judgment for trivial work.

## Think Before Coding
Don't assume. Don't hide confusion. Surface tradeoffs.
- On ambiguity, first try to resolve it yourself from the code, docs, and
  history. If it still needs the user's decision, ask right away, before
  implementing: the earlier it is resolved, the cheaper. Otherwise state the
  assumption and continue.
- If multiple interpretations exist, present them — don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- Don't guess APIs, versions, flags, commit SHAs, or package names.
  Verify by reading the code or docs before asserting. Don't trust a name
  either: open the import or definition before acting on it (a class called
  `...V1` may live in `v2.py`). The same holds for a reviewer's finding: trace
  it in the code before changing anything because of it.
- Find where the needed value already lives before building a way to get it.
  Trace who produces it today, where it is stored, and who reads it. Ask
  whether the task needs a new state or just a value that already exists.
  Build a new channel (event consumer, poller, cross-service call) only after
  proving no existing source has it.
- Examine any existing mechanism the task itself names, even in its caveats,
  before writing code. It may already be the solution.
- A task brief states the outcome, not the method. When the prescribed method
  needs new infrastructure, a change in code another team owns, a data
  migration, or an access request, stop and look for a simpler path, and show
  the user the choice before coding.
- Prove claims about existing behaviour or data flow. When you assert a
  behaviour is already on the main branch, or that a value reaches an
  endpoint/consumer, cite the exact commit or `file:line` and back an end-to-end
  claim with a passing test — a claim still red in CI is not done. If the
  resulting diff contradicts what the task says it does (e.g. tests-only under
  an "add X" task), reconcile it, don't wave it through.
- A red CI test is not flaky or "infra" by default. Pull the actual failing
  assertion and the revision/environment that produced it before concluding the
  code is correct; a test running against a deployed stand exercises deployed
  code, not your diff. Don't ship repeated blind fixes — reproduce the failure
  first.

## Simplicity First
- Check the plan's size before coding. If it touches more than one service or
  team, adds infrastructure, or spans far more files than the core change,
  write a short note on why it is needed and whether a simpler path exists,
  and show it to the user first.

## Goal-Driven Execution
Define success criteria. Loop until verified.

Transform tasks into verifiable goals:
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

For multi-step tasks, state a brief plan:
```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

Strong success criteria let you loop independently. Weak criteria
("make it work") require constant clarification.
