# Orchestration

Delegation is a default execution mode, not an escalation. This file is
installed only when the operator asks for it, and its presence **is** their
standing request for background sessions, sub-agents, delegation, and parallel
agent work: start them when the work fits the shape below, without asking first.

Delegating does not move responsibility. The result you hand back is yours,
including everything a session or an agent did on your behalf.

This rule overrides the harness default of reaching for the `Agent` /
`spawn_agent` tool whenever work can run in parallel. Where the harness has
background sessions, that tool is the fallback described below, not the first
choice.

## Decide the split before the first edit

Before the first edit or the first long command of a task, list its parts and
give each one a verdict in your answer: **session**, **sub-agent**, or
**local**, with a one-line reason taken from the sections below. A one-part task
says so in one line. Skipping this step is the very failure this rule exists to
prevent.

A task that touches several deliverables (`pull-requests.md` → One PR, one
deliverable) has at least one part per deliverable. Two or more parts with a
result of their own (a branch, a PR, a report) mean background sessions.

## Background sessions first

The unit of parallel work is a background session in its own git worktree, not a
sub-agent. A sub-agent runs inside the parent session and shares its limits; a
background session stands on its own, outlives the parent, and the operator can
attach to it.

Start a background session for every independent part:

- A change that ends in its own commit, branch, or PR.
- A review, audit, or investigation that takes more than a few minutes and ends
  in a report.
- A reproduction, benchmark, or long check that runs while you continue.
- A side task the operator mentions in passing while you stay on the main one.

How to run one:

1. Create the worktree and its branch:
   `git worktree add ../<repo>-<task> -b <branch>`.
2. Start the session from that worktree with a self-contained brief (see the
   harness mapping below) and note its id.
3. Continue your own work. Check the session when its result is needed, without
   waiting for the operator to remind you.
4. Read the report, verify it, and integrate the result.
5. Remove the worktree with `git worktree remove <path>` only when the work is
   saved: the branch is merged or pushed and there are no local edits. Use
   `--force` only on the operator's explicit request.

## Sub-agents only where a session is overkill

Use a sub-agent when a separate session would be absurd, or when the harness has
no background sessions:

- Your immediate next step needs the answer and it takes a minute or two: one
  search, a handful of files, the output of one command.
- Read-only work over the uncommitted state of this worktree, which another
  worktree cannot see.
- A fan-out of short lookups whose results you merge right away.

Anything beyond that moves to a background session.

## When to keep it local

- The whole task is one edit, one command, or one answer.
- The part is too coupled to the rest to state as a self-contained brief.
- Instructions that govern your own behaviour (rules, skills, specs): read
  them yourself. Never delegate reading, summarizing, or interpreting them.
- The operator said to do it yourself. That cancels delegation for that task.

## How to delegate

- The brief stands alone: goal, paths in scope, the exact output you need back,
  where to put it, and the write scope it owns. Sessions and agents do not
  inherit your conversation.
- One concrete deliverable per session or agent. "Explore the codebase" is not a
  task.
- An implementation brief opens with an approach check: confirm the
  prescribed path is needed and look for an existing mechanism that already
  does the job. If a simpler path exists, the agent stops and reports
  instead of building.
- Start the whole independent set in one round, then continue with local work
  that does not overlap it.
- Never redo delegated work. Read what comes back, integrate it, verify it.
- Treat a report as evidence, not as proof. A claim that tests pass is checked
  by running them.

## Guardrails

- **Depth 1.** A background session, a sub-agent, or a teammate does the work
  itself. It starts no sessions or agents of its own.
- **One worktree, one session.** Two sessions never share a worktree or a
  branch, and the sets of files they write do not overlap. The same holds for
  two sub-agents: if the split cannot be made disjoint, it is one task, not two.
- **Bounded fan-out.** Two to four background sessions at a time. More means more
  coordination and permission prompts, not more throughput.
- **Heavy commands run one at a time.** Builds, full test suites, and evals run
  in one session at a time on this machine, never in several at once.
- **The same rules downstream.** A background session follows the parent's rules
  on commits and pushes: it stops before the commit and reports.
- **Say what you started.** Name the sessions and agents in your answer, with
  their ids, worktrees, and scopes.

## Harness mapping

|             | Claude Code                                             | Codex                                     |
|-------------|---------------------------------------------------------|-------------------------------------------|
| Background session | `claude --bg "<brief>"` from the worktree; `claude agents`, `claude logs <id>`, `claude attach <id>`, `claude stop <id>` | `codex exec -C <worktree> "<brief>"` in the background |
| Sub-agent   | `Agent`; with a `name` it becomes a teammate when agent teams are on | `spawn_agent`                |
| Message     | `SendMessage`                                            | `send_message`                            |
| Await       | the agent's result, or its idle notification             | `wait_agent`, only on the critical path   |
| Reusable roles | `~/.claude/agents/*.md`                               | `~/.codex/agents/*.toml`, built-in `worker` / `explorer` |

Claude Code spawns teammates only in an interactive session: under `-p`
(headless, SDK) a named sub-agent runs as an ordinary sub-agent.
