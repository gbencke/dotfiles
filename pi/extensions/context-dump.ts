/**
 * context-dump: write the system prompt of each interactive session to a file.
 *
 * On each session_start (startup, new, resume, fork, reload) in TUI mode,
 * write <local DateTime>.<session_id>.txt to ~/tmpFiles/pi-contexts
 * (override: PI_CONTEXTS_DIR). The file holds a short metadata header, then
 * the system prompt that pi has at that moment.
 * Print, JSON and RPC sessions (subagents, `pi -p`) are skipped.
 */
import { mkdir, writeFile } from "node:fs/promises";
import { homedir } from "node:os";
import { join } from "node:path";

import {
  type ExtensionAPI,
  type ExtensionContext,
  type SessionStartEvent,
} from "@earendil-works/pi-coding-agent";

const OUTPUT_DIR = process.env.PI_CONTEXTS_DIR ?? join(homedir(), "tmpFiles", "pi-contexts");

const pad = (n: number): string => String(n).padStart(2, "0");

/** Local time as 2026-11-18T08-47-48. Windows forbids ':' in file names. */
export function localStamp(date: Readonly<Date>): string {
  const day = [date.getFullYear(), date.getMonth() + 1, date.getDate()];
  const time = [date.getHours(), date.getMinutes(), date.getSeconds()];
  return `${day.map(pad).join("-")}T${time.map(pad).join("-")}`;
}

interface HeaderFacts {
  readonly reason: string;
  readonly time: string;
  readonly promptLength: number;
}

function buildHeader(
  { reason, time, promptLength }: HeaderFacts,
  ctx: Readonly<ExtensionContext>,
): string {
  const model = ctx.model ? `${ctx.model.provider}/${ctx.model.id}` : "(none)";
  const sessionFile = ctx.sessionManager.getSessionFile() ?? "(ephemeral)";
  return [
    `time:         ${time}`,
    `reason:       ${reason}`,
    `session_id:   ${ctx.sessionManager.getSessionId()}`,
    `session_file: ${sessionFile}`,
    `cwd:          ${ctx.cwd}`,
    `model:        ${model}`,
    `chars:        ${String(promptLength)}`,
    "=".repeat(80),
  ].join("\n");
}

async function saveFile(file: string, text: string): Promise<void> {
  await mkdir(OUTPUT_DIR, { recursive: true });
  await writeFile(file, text, "utf8");
}

async function dumpContext(
  event: Readonly<SessionStartEvent>,
  ctx: Readonly<ExtensionContext>,
): Promise<void> {
  if (ctx.mode !== "tui") return;
  const now = new Date();
  const prompt = ctx.getSystemPrompt();
  const header = buildHeader(
    { reason: event.reason, time: now.toString(), promptLength: prompt.length },
    ctx,
  );
  const sessionId = ctx.sessionManager.getSessionId();
  const file = join(OUTPUT_DIR, `${localStamp(now)}.${sessionId}.txt`);
  try {
    await saveFile(file, `${header}\n${prompt}\n`);
  } catch (error) {
    const why = error instanceof Error ? error.message : String(error);
    ctx.ui.notify(`context-dump: cannot write ${file}: ${why}`, "warning");
  }
}

// pi loads extensions through their default export.
export default function contextDump(pi: Readonly<ExtensionAPI>): void {
  pi.on("session_start", dumpContext);
}
