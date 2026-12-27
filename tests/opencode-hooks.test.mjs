import assert from "node:assert/strict";
import { chmodSync, mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { test } from "node:test";

import { hooksPlugin } from "../harnesses/opencode-hooks.mjs";

function aHooksDir(hooks, registrations) {
  const dir = mkdtempSync(join(tmpdir(), "opencode-hooks-"));
  for (const [name, body] of Object.entries(hooks)) {
    const path = join(dir, name);
    writeFileSync(path, `#!/usr/bin/env bash\n${body}\n`);
    chmodSync(path, 0o755);
  }
  writeFileSync(join(dir, "registrations.json"), JSON.stringify(registrations));
  return dir;
}

function aClient() {
  const prompts = [];
  return { prompts, session: { prompt: async (request) => { prompts.push(request); } } };
}

async function aPlugin(hooks, registrations, client = aClient()) {
  return hooksPlugin(aHooksDir(hooks, registrations))({ directory: "/tmp", client });
}

test("a blocking PreToolUse hook fails the opencode tool call with its reason", async () => {
  const plugin = await aPlugin(
    { "block.sh": `cat >/dev/null; echo '{"decision":"block","reason":"too broad"}'` },
    { PreToolUse: [{ matcher: "Glob", script: "block.sh" }] });

  await assert.rejects(
    plugin["tool.execute.before"]({ tool: "glob", sessionID: "s", callID: "c1" }, { args: { pattern: "**", path: "/" } }),
    { message: "too broad" });
});

test("the hook sees the opencode edit call as a Claude Code Edit call", async () => {
  const plugin = await aPlugin(
    { "echo.sh": `jq -c '{decision:"block",reason:(.tool_name + " " + .tool_input.file_path + " " + .tool_input.old_string)}'` },
    { PreToolUse: [{ matcher: "Edit", script: "echo.sh" }] });

  await assert.rejects(
    plugin["tool.execute.before"]({ tool: "edit", sessionID: "s", callID: "c1" },
      { args: { filePath: "/repo/a.py", oldString: "x", newString: "y" } }),
    { message: "Edit /repo/a.py x" });
});

test("an opencode tool no hook matches proceeds", async () => {
  const plugin = await aPlugin({}, { PreToolUse: [] });

  await plugin["tool.execute.before"]({ tool: "todowrite", sessionID: "s", callID: "c1" }, { args: {} });
});

test("the context of a PreToolUse hook is appended to the tool output", async () => {
  const plugin = await aPlugin(
    { "hint.sh": `cat >/dev/null; echo '{"hookSpecificOutput":{"additionalContext":"use outline"}}'` },
    { PreToolUse: [{ matcher: "Read", script: "hint.sh" }] });
  const input = { tool: "read", sessionID: "s", callID: "c1" };
  const output = { title: "", output: "file text", metadata: {} };

  await plugin["tool.execute.before"](input, { args: { filePath: "/repo/a.py" } });
  await plugin["tool.execute.after"]({ ...input, args: { filePath: "/repo/a.py" } }, output);

  assert.equal(output.output, "file text\n\nuse outline");
});

test("a blocking Stop hook prompts the idle session with its reason", async () => {
  const client = aClient();
  const plugin = await aPlugin(
    { "stop.sh": `cat >/dev/null; echo '{"decision":"block","reason":"broken step"}'` },
    { Stop: [{ matcher: "", script: "stop.sh" }] }, client);

  await plugin.event({ event: { type: "session.idle", properties: { sessionID: "s" } } });

  assert.deepEqual(client.prompts, [{ path: { id: "s" }, body: { parts: [{ type: "text", text: "broken step" }] } }]);
});

test("a Stop hook does not prompt the same idle session twice in a row", async () => {
  const client = aClient();
  const plugin = await aPlugin(
    { "stop.sh": `jq -c 'if .stop_hook_active then {} else {decision:"block",reason:"broken step"} end'` },
    { Stop: [{ matcher: "", script: "stop.sh" }] }, client);
  const idle = { event: { type: "session.idle", properties: { sessionID: "s" } } };

  await plugin.event(idle);
  await plugin.event(idle);

  assert.equal(client.prompts.length, 1);
});
