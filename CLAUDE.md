# Global Instructions

Rules are split by topic across files in `~/.claude/rules/code/` and `~/.claude/rules/process/`. Each file is pulled in via an `@` import — Claude Code expands these at session start.

## Code conventions
- @rules/code/naming.md — naming for classes, methods, variables
- @rules/code/architecture.md — file organization, SOLID, hexagonal backend, FSD frontend
- @rules/code/python.md — Python type annotations, imports, Optional values and pytest conventions
- @rules/code/typescript.md — TypeScript type safety, async safety, specific types

## Quality
- @rules/code/tdd.md — red-green-refactor, when to apply, anti-patterns
- @rules/code/testing.md — AAA, mocking only at boundaries, fixtures vs parametrization
- @rules/code/errors.md — fail-fast, boundary validation, structured logging
- @rules/code/compatibility.md — APIs, events and metrics only grow, finding consumers
- @rules/code/reliability.md — repeated calls, races, retries and timeouts, runtime flag for breaking changes
- @rules/code/database.md — indexes behind queries, registered migrations
- @rules/code/review.md — leftovers a diff must not carry: dead code, debug output, run artifacts, out-of-sync siblings
- @rules/process/review.md — self-review checklist before commit

## Process
- @rules/process/workflow.md — task steps, pause for approval
- @rules/process/commits.md — commit message format, granularity, no AI attribution
- @rules/code/pull-requests.md — one PR per deliverable, moving files
- @rules/process/approvals.md — when to ask about a security or architecture review before coding
- @rules/code/coding-discipline.md — simplicity, size caps, surgical changes, self-documenting code
- @rules/process/coding-discipline.md — think before coding, goal-driven execution

## Orchestration
- @rules/process/orchestration.md — delegation-first defaults, background sessions, when to spawn agents, guardrails

## Output
- @rules/process/output-style.md — concise output, no filler, no emojis or em-dashes
- @rules/process/technical-answers.md — answer scope, agreed baseline, level of detail, contract deltas

## Tooling
- @rules/process/code-navigation.md — tool priority: LSP / code-skeleton / Grep / Read
