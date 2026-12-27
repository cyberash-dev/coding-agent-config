import assert from "node:assert/strict";
import { chmodSync, mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { test } from "node:test";

import { claudeToolCall, runHooks } from "../harnesses/claude-hooks.mjs";

function aHooksDir(hooks, registrations) {
  const dir = mkdtempSync(join(tmpdir(), "claude-hooks-"));
  for (const [name, body] of Object.entries(hooks)) {
    const path = join(dir, name);
    writeFileSync(path, `#!/usr/bin/env bash\n${body}\n`);
    chmodSync(path, 0o755);
  }
  writeFileSync(join(dir, "registrations.json"), JSON.stringify(registrations));
  return dir;
}

const HARNESS_TOOLS = { bash: "Bash", grep: "Grep" };

test("claudeToolCall names the tool and its input the way Claude Code does", () => {
  const call = claudeToolCall(HARNESS_TOOLS, { include: "glob", filePath: "file_path" }, "grep",
    { pattern: "x", path: "/a", include: "*.py" });

  assert.deepEqual(call, { toolName: "Grep", toolInput: { pattern: "x", path: "/a", glob: "*.py" } });
});

test("claudeToolCall is null for a tool Claude Code has no counterpart for", () => {
  const call = claudeToolCall(HARNESS_TOOLS, {}, "todo_write", { todos: [] });

  assert.equal(call, null);
});

test("runHooks denies with the reason of a hook that blocks", async () => {
  const dir = aHooksDir(
    { "block.sh": `cat >/dev/null; echo '{"decision":"block","reason":"too broad"}'` },
    { PreToolUse: [{ matcher: "Bash|Grep", script: "block.sh" }] });

  const outcome = await runHooks(dir, "PreToolUse", "Grep", { tool_name: "Grep" }, "/tmp");

  assert.equal(outcome.denyReason, "too broad");
});

test("runHooks runs a hook script through bash, as Claude Code does, without its executable bit", async () => {
  const dir = aHooksDir(
    { "block.sh": `cat >/dev/null; echo '{"decision":"block","reason":"too broad"}'` },
    { PreToolUse: [{ matcher: "Grep", script: "block.sh" }] });
  chmodSync(join(dir, "block.sh"), 0o644);

  const outcome = await runHooks(dir, "PreToolUse", "Grep", { tool_name: "Grep" }, "/tmp");

  assert.equal(outcome.denyReason, "too broad");
});

test("runHooks denies with the reason of a hook that refuses permission", async () => {
  const dir = aHooksDir(
    { "deny.sh": `cat >/dev/null; echo '{"hookSpecificOutput":{"permissionDecision":"deny","permissionDecisionReason":"no"}}'` },
    { PreToolUse: [{ matcher: "Bash", script: "deny.sh" }] });

  const outcome = await runHooks(dir, "PreToolUse", "Bash", { tool_name: "Bash" }, "/tmp");

  assert.equal(outcome.denyReason, "no");
});

test("runHooks denies with stderr of a hook that exits 2", async () => {
  const dir = aHooksDir(
    { "exit2.sh": `cat >/dev/null; echo "stop here" >&2; exit 2` },
    { PreToolUse: [{ matcher: "Bash", script: "exit2.sh" }] });

  const outcome = await runHooks(dir, "PreToolUse", "Bash", { tool_name: "Bash" }, "/tmp");

  assert.equal(outcome.denyReason, "stop here");
});

test("runHooks collects the additional context of every matching hook", async () => {
  const dir = aHooksDir(
    {
      "a.sh": `cat >/dev/null; echo '{"hookSpecificOutput":{"additionalContext":"first"}}'`,
      "b.sh": `cat >/dev/null; echo '{"hookSpecificOutput":{"additionalContext":"second"}}'`,
    },
    { PreToolUse: [{ matcher: "Read", script: "a.sh" }, { matcher: "Read|Grep", script: "b.sh" }] });

  const outcome = await runHooks(dir, "PreToolUse", "Read", { tool_name: "Read" }, "/tmp");

  assert.deepEqual(outcome, { denyReason: null, contexts: ["first", "second"] });
});

test("runHooks skips a hook whose matcher names another tool", async () => {
  const dir = aHooksDir(
    { "a.sh": `cat >/dev/null; echo '{"decision":"block","reason":"wrong tool"}'` },
    { PreToolUse: [{ matcher: "Bash", script: "a.sh" }] });

  const outcome = await runHooks(dir, "PreToolUse", "Read", { tool_name: "Read" }, "/tmp");

  assert.deepEqual(outcome, { denyReason: null, contexts: [] });
});

test("runHooks hands the hook the payload on stdin", async () => {
  const dir = aHooksDir(
    { "echo.sh": `jq -c '{hookSpecificOutput:{additionalContext:.tool_input.command}}'` },
    { PreToolUse: [{ matcher: "Bash", script: "echo.sh" }] });

  const outcome = await runHooks(dir, "PreToolUse", "Bash",
    { tool_name: "Bash", tool_input: { command: "ls" } }, "/tmp");

  assert.deepEqual(outcome.contexts, ["ls"]);
});

test("runHooks runs a Stop hook regardless of the tool", async () => {
  const dir = aHooksDir(
    { "stop.sh": `cat >/dev/null; echo '{"decision":"block","reason":"broken step"}'` },
    { Stop: [{ matcher: "", script: "stop.sh" }] });

  const outcome = await runHooks(dir, "Stop", "", { session_id: "s" }, "/tmp");

  assert.equal(outcome.denyReason, "broken step");
});
