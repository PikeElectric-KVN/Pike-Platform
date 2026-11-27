// pike-platform :: ai-dev-factory/orchestrator/develop.mts
//
// BACKLOG.md E25 -- the AI Development Factory's real "developer
// agent," extending the factory beyond implement.mts's narrow,
// deterministic database-provisioning replay. This runs a claudeCode()
// agent with genuine read/write/explore latitude inside a Sandcastle
// sandbox -- real code authorship, not template composition -- gated
// by the same safety net as everything else in this repo: the agent
// commits to a dedicated branch, a real PR is opened, and a human
// reviews and merges. It never merges its own work.
//
// This is a deliberate scope expansion from implement.mts's own
// "execute this exact, already-known sequence" design, confirmed
// directly with Joel: dogfood the factory to build the factory's own
// remaining work (E25's Bicep module porting/adaptation), rather than
// authoring it interactively in a chat session.
//
// Reports live progress to ai-dev-factory/service's tracking UI (found
// missing live, 2026-09-26 -- watching a run meant tailing a raw log
// file, not real visibility) -- best-effort only: if that service
// isn't running, this still works, it just isn't visible anywhere but
// the terminal/log file.
//
// Usage: npx tsx develop.mts <task-description-file> [branch-name]
// task-description-file: a plain text/markdown file describing the
// real task (what to port/build/fix, source references, acceptance
// criteria). branch-name: optional, defaults to a generated name.

import { readFileSync } from "node:fs";
import { execFileSync } from "node:child_process";
import { join } from "node:path";
import { createSandbox, claudeCode } from "@ai-hero/sandcastle";
import { docker } from "@ai-hero/sandcastle/sandboxes/docker";

const TRACKING_UI_URL = process.env.TRACKING_UI_URL || "http://localhost:8090";

async function trackingPost(path: string, body: unknown): Promise<any> {
  try {
    const resp = await fetch(`${TRACKING_UI_URL}${path}`, {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: JSON.stringify(body),
      signal: AbortSignal.timeout(2000),
    });
    return await resp.json();
  } catch {
    // Best-effort only -- the tracking UI not running must never fail
    // the actual development task.
    return null;
  }
}

// A single named constant, not a string literal buried in the
// sandbox.run() call below -- reused for the tracking UI's "model"
// field so it can never silently drift out of sync with what's
// actually invoked.
const MODEL = "claude-sonnet-4-6";
const PROMPT_FILE = ".sandcastle/develop-prompt.md";

const taskFile = process.argv[2];
if (!taskFile) {
  console.error("Usage: npx tsx develop.mts <task-description-file> [branch-name]");
  process.exit(1);
}

const taskDescription = readFileSync(taskFile, "utf-8");
const branchName = process.argv[3] || `ai-dev-factory/develop-${Date.now()}`;

console.log(`Creating sandbox on branch ${branchName}...`);

// Resolve the real prompt text the agent will actually see -- same
// {{TASK_DESCRIPTION}} substitution Sandcastle does internally
// (substitutePromptArgs), done here independently so the tracking UI
// can show the literal, real prompt rather than just the task
// description fragment.
const promptTemplate = readFileSync(PROMPT_FILE, "utf-8");
const resolvedPrompt = promptTemplate.replaceAll("{{TASK_DESCRIPTION}}", taskDescription);

function summarizeUsage(iterations: Array<{ usage?: Record<string, number> }>) {
  const withUsage = iterations.filter((it) => it.usage);
  if (withUsage.length === 0) return null;
  const totals = { inputTokens: 0, outputTokens: 0, cacheCreationInputTokens: 0, cacheReadInputTokens: 0 };
  for (const it of withUsage) {
    totals.inputTokens += it.usage?.inputTokens ?? 0;
    totals.outputTokens += it.usage?.outputTokens ?? 0;
    totals.cacheCreationInputTokens += it.usage?.cacheCreationInputTokens ?? 0;
    totals.cacheReadInputTokens += it.usage?.cacheReadInputTokens ?? 0;
  }
  return totals;
}

const trackingJob = await trackingPost("/agent-run/start", {
  run_type: "develop",
  title: taskDescription.split("\n")[0].slice(0, 80),
  model: MODEL,
  prompt: resolvedPrompt,
});
const trackingJobId: string | null = trackingJob?.job_id ?? null;
async function trackLog(message: string) {
  console.log(message);
  if (trackingJobId) await trackingPost(`/agent-run/${trackingJobId}/log`, { message });
}

const sandbox = await createSandbox({
  branch: branchName,
  sandbox: docker({
    imageName: "sandcastle:pike-platform",
    // Real GitHub network access (reading source files from other real
    // repos, e.g. pike-trac-webservice) -- sourced from this host's own
    // already-authenticated gh session, not a new credential. No Azure
    // mount here: development tasks verify with `az bicep build`
    // (offline, no credentials needed) and real what-if/PSRule runs in
    // CI after the PR opens -- this script does not grant Azure
    // deployment access, on purpose. A task needing a live what-if
    // should say so in its own summary as unverified, per the prompt's
    // own honesty rule.
    env: { GH_TOKEN: execFileSync("gh", ["auth", "token"], { encoding: "utf-8" }).trim() },
  }),
  hooks: {
    sandbox: {
      // Build a fresh code graph for this exact checked-out commit before
      // the agent starts exploring -- gives it real call/import/blast-
      // radius answers (via the gitnexus MCP server, .mcp.json) instead of
      // grep/read alone. --index-only skips gitnexus's own AGENTS.md/
      // CLAUDE.md/skills file injection, so this never touches files the
      // agent might otherwise commit by accident. Every sandboxed run gets
      // a brand-new container (~/.gitnexus starts empty each time), so
      // there's no stale-index risk and nothing to persist/reuse --
      // indexing this repo takes ~3s.
      onSandboxReady: [{ command: "gitnexus analyze . --index-only" }],
    },
  },
});

let result;
try {
  result = await sandbox.run({
    agent: claudeCode(MODEL),
    promptFile: PROMPT_FILE,
    promptArgs: { TASK_DESCRIPTION: taskDescription },
    maxIterations: 15,
    idleTimeoutSeconds: 600,
    logging: {
      type: "file",
      // Sandcastle only fills this in when `logging` itself is omitted --
      // since we need `onAgentStreamEvent` for the tracking UI, we have to
      // supply `path` ourselves or FileDisplay.layer(undefined) throws
      // ERR_INVALID_ARG_TYPE before the sandbox ever starts (found live,
      // 2026-09-26, job 28e36ec6 on the acme-services test dispatch).
      path: join(process.cwd(), ".sandcastle", "logs", `ai-dev-factory-develop-${Date.now()}.log`),
      onAgentStreamEvent: (event: any) => {
        // Fire-and-forget -- errors here must never break the run
        // (matches Sandcastle's own documented guarantee for this hook).
        if (event.type === "text" || event.type === "toolCall") {
          const text = event.type === "toolCall" ? `[tool] ${event.name ?? "call"}` : String(event.text ?? "").slice(0, 300);
          if (text.trim() && trackingJobId) {
            trackingPost(`/agent-run/${trackingJobId}/log`, { message: text }).catch(() => {});
          }
        }
      },
    },
  });
} catch (err) {
  // Without this, a real crash here (docker/agent failure, not just a
  // graceful non-zero completion signal) exits the process without ever
  // POSTing /agent-run/{id}/finish -- the tracking UI job is left showing
  // "running" forever, contradicting the whole point of this live-visibility
  // wiring. Found in review, 2026-09-26.
  if (trackingJobId) await trackingPost(`/agent-run/${trackingJobId}/finish`, { status: "failed" });
  throw err;
} finally {
  await sandbox.close();
}

console.log(`Iterations: ${result.iterations.length}`);
console.log(`Commits: ${JSON.stringify(result.commits)}`);
console.log(`Branch: ${branchName}`);
console.log(`Completion signal matched: ${result.completionSignal ?? "(none -- check logs)"}`);
console.log(`--- Agent's final output ---`);
console.log(result.stdout.slice(-4000));

const usage = summarizeUsage(result.iterations);

if (!result.completionSignal || result.commits.length === 0) {
  await trackLog("No completion signal and/or no commits -- refusing to push or open a PR.");
  if (trackingJobId) await trackingPost(`/agent-run/${trackingJobId}/finish`, { status: "failed", usage });
  console.error(
    "::error::No completion signal and/or no commits -- refusing to push or open a PR. Check the log file for what actually happened.",
  );
  process.exit(1);
}

await trackLog(`Pushing ${branchName}...`);
execFileSync("git", ["push", "-u", "origin", branchName], { stdio: "inherit" });

await trackLog("Opening PR (draft -- a human reviews and completes this, the agent never merges its own work)...");
const prUrl = execFileSync(
  "gh",
  [
    "pr",
    "create",
    "--repo",
    "PikeElectric/pike-platform",
    "--base",
    "main",
    "--head",
    branchName,
    "--draft",
    "--title",
    `AI Development Factory: ${taskDescription.split("\n")[0].slice(0, 60)}`,
    "--body",
    `Opened by the AI Development Factory's developer agent (\`ai-dev-factory/orchestrator/develop.mts\`) -- real exploration/authorship, not template replay. A human must review, verify CI, and merge -- this is a draft PR on purpose.\n\n## Task given\n\n${taskDescription}\n\n## Agent's own summary\n\n${result.stdout.slice(-3000)}\n\n🤖 Generated with [Claude Code](https://claude.com/claude-code)`,
  ],
  { encoding: "utf-8" },
).trim();

console.log(`PR (draft): ${prUrl}`);
if (trackingJobId) await trackingPost(`/agent-run/${trackingJobId}/finish`, { status: "done", pr_url: prUrl, usage });
