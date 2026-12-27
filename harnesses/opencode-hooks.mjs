// opencode plugin that runs the hooks of hooks/registrations.json around its
// tool calls. The install writes a stub into ~/.config/opencode/plugins that
// calls hooksPlugin with the installed hooks directory.
//
// opencode has no Stop event: an idle session stands for it, and a blocking
// Stop hook prompts the session again with its reason. A PreToolUse context has
// no place before the call, so it is appended to the tool output.

import { claudeToolCall, runHooks } from "./claude-hooks.mjs";

const TOOLS = { bash: "Bash", read: "Read", grep: "Grep", glob: "Glob", edit: "Edit", write: "Write" };
const ARGUMENT_NAMES = {
  filePath: "file_path",
  oldString: "old_string",
  newString: "new_string",
  replaceAll: "replace_all",
  include: "glob",
};

function withContexts(text, contexts) {
  return [text, ...contexts].filter((part) => part).join("\n\n");
}

export function hooksPlugin(hooksDir) {
  return async ({ directory, client }) => {
    const preToolContexts = new Map();
    const promptedSessions = new Set();

    function payload(input, call) {
      return { session_id: input.sessionID, cwd: directory, tool_name: call.toolName, tool_input: call.toolInput,
               tool_use_id: input.callID };
    }

    return {
      "tool.execute.before": async (input, output) => {
        const call = claudeToolCall(TOOLS, ARGUMENT_NAMES, input.tool, output.args);
        if (call === null) return;
        const outcome = await runHooks(hooksDir, "PreToolUse", call.toolName, payload(input, call), directory);
        if (outcome.denyReason !== null) throw new Error(outcome.denyReason);
        if (outcome.contexts.length > 0) preToolContexts.set(input.callID, outcome.contexts);
      },

      "tool.execute.after": async (input, output) => {
        const call = claudeToolCall(TOOLS, ARGUMENT_NAMES, input.tool, input.args);
        if (call === null) return;
        const outcome = await runHooks(hooksDir, "PostToolUse", call.toolName,
          { ...payload(input, call), tool_response: output.output }, directory);
        const contexts = [...(preToolContexts.get(input.callID) ?? []), ...outcome.contexts];
        preToolContexts.delete(input.callID);
        if (outcome.denyReason !== null) contexts.push(outcome.denyReason);
        if (contexts.length > 0) output.output = withContexts(output.output, contexts);
      },

      event: async ({ event }) => {
        if (event.type !== "session.idle") return;
        const sessionID = event.properties.sessionID;
        const isActive = promptedSessions.has(sessionID);
        const outcome = await runHooks(hooksDir, "Stop", "",
          { session_id: sessionID, cwd: directory, stop_hook_active: isActive }, directory);
        if (outcome.denyReason !== null && !isActive) {
          promptedSessions.add(sessionID);
          await client.session.prompt({ path: { id: sessionID }, body: { parts: [{ type: "text", text: outcome.denyReason }] } });
          return;
        }
        promptedSessions.delete(sessionID);
      },
    };
  };
}
