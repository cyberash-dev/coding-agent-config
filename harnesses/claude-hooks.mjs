// Runs the hooks of hooks/registrations.json the way Claude Code runs them, for
// harnesses whose hooks are JavaScript plugins (opencode).
// The hook scripts and the registry sit next to this file in the installed
// hooks directory, so every harness runs the same set of hooks.

import { spawn } from "node:child_process";
import { readFileSync } from "node:fs";
import { join } from "node:path";

const HOOK_TIMEOUT_MS = 600_000;

/**
 * The tool call as Claude Code names it: its tool name and input keys.
 * Null for a tool with no Claude Code counterpart, which no hook matches.
 */
export function claudeToolCall(tools, argumentNames, name, args) {
  const toolName = tools[name];
  if (toolName === undefined) return null;
  const toolInput = {};
  for (const [key, value] of Object.entries(args ?? {})) {
    toolInput[argumentNames[key] ?? key] = value;
  }
  return { toolName, toolInput };
}

function registeredScripts(hooksDir, event, toolName) {
  const registrations = JSON.parse(readFileSync(join(hooksDir, "registrations.json"), "utf8"));
  return (registrations[event] ?? [])
    .filter(({ matcher }) => matcher === "" || new RegExp(`^(?:${matcher})$`).test(toolName))
    .map(({ script }) => join(hooksDir, script));
}

// Through bash, as Claude Code registers these hooks with "shell": "bash": a .sh
// file cannot be spawned directly on Windows.
function run(script, payload, cwd) {
  return new Promise((resolve) => {
    const child = spawn("bash", [script], { cwd, stdio: ["pipe", "pipe", "pipe"], timeout: HOOK_TIMEOUT_MS });
    let stdout = "";
    let stderr = "";
    child.stdout.on("data", (chunk) => { stdout += chunk; });
    child.stderr.on("data", (chunk) => { stderr += chunk; });
    child.on("error", (error) => resolve({ code: null, stdout: "", stderr: String(error) }));
    child.on("close", (code) => resolve({ code, stdout, stderr }));
    child.stdin.on("error", () => {});
    child.stdin.end(JSON.stringify(payload));
  });
}

function parsedOutput(stdout) {
  try {
    const document = JSON.parse(stdout);
    return typeof document === "object" && document !== null ? document : {};
  } catch {
    return {};
  }
}

/** The decision a hook's exit code and stdout carry: a deny reason or extra context. */
function verdict({ code, stdout, stderr }) {
  if (code === 2) return { denyReason: stderr.trim() || "blocked by hook", context: null };
  const output = parsedOutput(stdout);
  const specific = output.hookSpecificOutput ?? {};
  if (output.decision === "block") return { denyReason: output.reason ?? "blocked by hook", context: null };
  if (specific.permissionDecision === "deny") {
    return { denyReason: specific.permissionDecisionReason ?? "blocked by hook", context: null };
  }
  return { denyReason: null, context: specific.additionalContext ?? null };
}

/**
 * Run every hook registered for <event> whose matcher takes <toolName>, in
 * registry order; the first deny stops the rest, as one denying hook decides
 * the call in Claude Code too.
 */
export async function runHooks(hooksDir, event, toolName, payload, cwd) {
  const contexts = [];
  for (const script of registeredScripts(hooksDir, event, toolName)) {
    const { denyReason, context } = verdict(await run(script, { hook_event_name: event, ...payload }, cwd));
    if (denyReason !== null) return { denyReason, contexts };
    if (context) contexts.push(context);
  }
  return { denyReason: null, contexts };
}
