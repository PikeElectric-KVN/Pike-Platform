// pike-platform :: ai-dev-factory/orchestrator/implement.mts
//
// BACKLOG.md E23/E24 -- Sandcastle-based sandbox/branch/merge-back
// orchestration for the AI Development Factory's fulfillment step,
// replacing golden-paths/ai-agent-factory/implement-request.sh's manual
// git checkout/commit/push with Sandcastle's own proven mechanism.
//
// Default is what-if only (mirrors implement-request.sh's own
// default-safe convention). --apply actually deploys for real --
// gated by a hard pre-flight check: the host's currently active Azure
// identity MUST be exactly modules/ai-agent-factory-identity's real
// client ID (fetched live from the repo's AI_AGENT_FACTORY_CLIENT_ID
// variable, never hardcoded/assumed stale). A UAMI's OIDC federated
// credential can only authenticate from within a real GitHub Actions
// run, never an arbitrary local shell -- so --apply is only ever
// expected to succeed there, not on a developer's own broader
// personal credentials. This is deliberate, not an oversight: reusing
// a broad personal credential for a real mutating deploy would widen
// this pipeline's blast radius far beyond what modules/
// ai-agent-factory-identity was scoped for.
//
// Usage: npx tsx implement.mts <request.json> [--apply]

import { readFileSync, existsSync, mkdirSync, realpathSync } from "node:fs";
import { execFileSync } from "node:child_process";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { createSandbox, claudeCode } from "@ai-hero/sandcastle";
import { docker } from "@ai-hero/sandcastle/sandboxes/docker";

// Same tracking-UI wiring as develop.mts (ai-dev-factory/service) --
// this script had none at all until now, a real gap: only develop.mts's
// runs were ever visible there, this factory's other real orchestrator
// was invisible to the same "one place to see what every agent is
// doing" goal (BACKLOG.md E24).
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
    return null;
  }
}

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

const MODEL = "claude-sonnet-4-6";

// This script's own directory -- NOT process.cwd(). Once this
// orchestrator is extracted into its own standalone repo, it will no
// longer be invoked from inside a pike-platform checkout, so nothing
// here can assume process.cwd() is a useful anchor for anything that
// ships with the orchestrator itself.
const SCRIPT_DIR = dirname(fileURLToPath(import.meta.url));

// The prompt template is orchestrator logic (the exact, already-
// validated command sequence the agent must replay) -- it is not
// pike-platform content, so it ships with this package, not with the
// cloned target repo. It must resolve to an absolute path: Sandcastle
// documents that `promptFile` always resolves against `process.cwd()`,
// never against the sandbox's `cwd` option, so a relative path here
// would silently break the moment this script is invoked from anywhere
// other than its own directory (which, post-extraction, is always).
const PROMPT_FILE = join(SCRIPT_DIR, "prompts", "implement-prompt.md");

// --- pike-platform checkout management --------------------------------
//
// This script used to assume its own invocation cwd WAS a pike-platform
// checkout and relied on that implicitly for Sandcastle's
// `createSandbox` (no `cwd` override -- see README.md's prior note on
// why `.sandcastle/` had to live at the repo root this was invoked
// from). Once this orchestrator moves into its own standalone repo,
// that assumption no longer holds -- running it will not happen "from
// inside a pike-platform checkout" anymore. So this script now
// explicitly manages its own pinned pike-platform checkout to hand to
// Sandcastle as the sandbox's target repo, rather than assuming the
// invoking directory already is one.
const PLATFORM_REPO_URL = "https://github.com/PikeElectric/pike-platform";
const PLATFORM_REPO_REF = process.env.PLATFORM_REPO_REF || "v1";
const PLATFORM_REPO_CACHE_DIR = process.env.PLATFORM_REPO_CACHE_DIR || "/tmp/ai-dev-factory-pike-platform-checkout";

function resolvePlatformRepoCheckout(): string {
  // Dev/test escape hatch -- point straight at an existing local
  // checkout (e.g. your own working copy) instead of cloning one. Not
  // for CI use: nothing here validates it's actually pike-platform or
  // on a trusted ref.
  const localPath = process.env.PLATFORM_REPO_LOCAL_PATH;
  if (localPath) {
    const resolved = realpathSync(resolve(localPath));
    if (!existsSync(join(resolved, ".git"))) {
      console.error(`::error::PLATFORM_REPO_LOCAL_PATH (${resolved}) is not a git checkout.`);
      process.exit(1);
    }
    console.log(`Using existing local pike-platform checkout at ${resolved} (PLATFORM_REPO_LOCAL_PATH set).`);
    return resolved;
  }

  const dir = resolve(PLATFORM_REPO_CACHE_DIR);
  if (existsSync(join(dir, ".git"))) {
    // Already cloned by a prior run -- re-pin to the configured ref
    // rather than cloning fresh every time. A shallow fetch of just
    // that one ref keeps this cheap even on a warm cache.
    console.log(`Reusing cached pike-platform checkout at ${dir}, re-pinning to ${PLATFORM_REPO_REF}...`);
    execFileSync("git", ["fetch", "--depth", "1", "origin", PLATFORM_REPO_REF], { cwd: dir, stdio: "inherit" });
    execFileSync("git", ["checkout", "--detach", "FETCH_HEAD"], { cwd: dir, stdio: "inherit" });
  } else {
    console.log(`Cloning pike-platform@${PLATFORM_REPO_REF} into ${dir}...`);
    mkdirSync(dirname(dir), { recursive: true });
    execFileSync("git", ["clone", "--depth", "1", "--branch", PLATFORM_REPO_REF, PLATFORM_REPO_URL, dir], {
      stdio: "inherit",
    });
  }
  // Resolve to the real, symlink-free path before handing it to
  // Sandcastle. Found live: on macOS, the default cache dir's `/tmp`
  // is itself a symlink (-> `/private/tmp`); `git worktree add` records
  // the new worktree's admin dir using whichever spelling it's given,
  // and when that doesn't match the path Docker Desktop's bind mount
  // resolves to, the in-container `git` sees a dangling
  // `.git/worktrees/<branch>` and fails with "not a git repository" --
  // not a Sandcastle bug, a path-identity mismatch this script was
  // creating for itself by handing out the symlinked spelling.
  return realpathSync(dir);
}

const platformRepoDir = resolvePlatformRepoCheckout();

const requestFile = process.argv[2];
const applyMode = process.argv.includes("--apply");
if (!requestFile) {
  console.error("Usage: npx tsx implement.mts <request.json> [--apply]");
  process.exit(1);
}

const request = JSON.parse(readFileSync(requestFile, "utf-8"));
if (request.kind !== "database") {
  console.error(
    `::error::kind "${request.kind}" is not implemented in this orchestrator yet -- only "database" is real today, matching implement-request.sh's own scope.`,
  );
  process.exit(1);
}

if (applyMode) {
  console.log("Real --apply requested -- verifying the active Azure identity before doing anything else...");
  // Prefer an env var the CI workflow sets directly from `vars.*` --
  // GitHub Actions' own context resolution, no API call needed. Falls
  // back to `gh api` for local dev convenience. Found live, 2026-09-25:
  // the ephemeral GITHUB_TOKEN cannot read repo Actions *variables* via
  // the API at all, regardless of declared `permissions:` (there is no
  // "variables" scope among GITHUB_TOKEN's grantable permissions) --
  // `actions: read` looked like the right fix (same bug class as
  // CodeQL's upload-sarif needing that scope) but didn't touch this at
  // all; the real fix is to never make that API call in CI in the
  // first place.
  const expectedClientId =
    process.env.AI_AGENT_FACTORY_CLIENT_ID ||
    execFileSync(
      "gh",
      ["api", "repos/PikeElectric/pike-platform/actions/variables/AI_AGENT_FACTORY_CLIENT_ID", "--jq", ".value"],
      { encoding: "utf-8" },
    ).trim();
  const activeClientId = execFileSync("az", ["account", "show", "--query", "user.name", "-o", "tsv"], {
    encoding: "utf-8",
  }).trim();
  if (activeClientId !== expectedClientId) {
    console.error(
      `::error::Refusing to run --apply. The active Azure identity (${activeClientId}) is not modules/ai-agent-factory-identity (expected ${expectedClientId}). ` +
        "A real deploy must run under that exact narrowly-scoped identity, never a broader personal/session credential -- this check exists specifically to prevent that. " +
        "Real --apply runs are only expected to work inside the ai-agent-factory-implement.yml GitHub Actions workflow, which logs in as this identity via OIDC before invoking this script.",
    );
    process.exit(1);
  }
  console.log(`Confirmed: active identity matches modules/ai-agent-factory-identity (${expectedClientId}).`);
}

const workloadName = request.workloadName;
const branchName = applyMode
  ? `ai-agent-factory/provision-${workloadName}-${Date.now()}`
  : `ai-agent-factory/sandcastle-test-${workloadName}-${Date.now()}`;

console.log(`Creating sandbox on branch ${branchName} (apply=${applyMode})...`);

const promptArgs = {
  REQUEST_JSON: JSON.stringify(request, null, 2),
  WORKLOAD_NAME: workloadName,
  ENVIRONMENT: request.environment,
  APPLY_MODE: applyMode ? "true" : "false",
};
const promptTemplate = readFileSync(PROMPT_FILE, "utf-8");
const resolvedPrompt = Object.entries(promptArgs).reduce(
  (text, [key, value]) => text.replaceAll(`{{${key}}}`, value),
  promptTemplate,
);

const trackingJob = await trackingPost("/agent-run/start", {
  run_type: "implement",
  title: `${applyMode ? "Provision" : "What-if"}: ${request.database?.engine ?? "database"} for ${workloadName}`,
  model: MODEL,
  prompt: resolvedPrompt,
});
const trackingJobId: string | null = trackingJob?.job_id ?? null;
async function trackLog(message: string) {
  console.log(message);
  if (trackingJobId) await trackingPost(`/agent-run/${trackingJobId}/log`, { message });
}

// Sandcastle resolves credentials for the in-sandbox `claude-code` CLI
// from `.sandcastle/.env` (relative to `cwd`), falling back to
// `process.env` only for keys that `.env` file already declares. Found
// live: with `cwd` now a freshly-cloned scratch checkout (the whole
// point of this change), there IS no `.sandcastle/.env` there -- that
// file is gitignored and only ever created by a human's local setup
// inside an actual pike-platform working copy, never by `git clone` --
// so that fallback never fires. Also found live: for this two-step
// `createSandbox()` + `sandbox.run()` API (as opposed to the one-shot
// `run()` helper), the *agent* provider's own `env` option is only
// ever merged in at container-creation time, when `createSandbox()`
// hardcodes `agentProviderEnv: {}` -- `sandbox.run({ agent:
// claudeCode(MODEL, { env }) })` executes against the already-running
// container and never re-injects it. The credential has to go on the
// *sandbox* provider instead, so it's actually present in the
// container's environment when `createSandbox()` starts it.
const claudeCodeEnv: Record<string, string> = {};
if (process.env.ANTHROPIC_API_KEY) claudeCodeEnv.ANTHROPIC_API_KEY = process.env.ANTHROPIC_API_KEY;
if (process.env.CLAUDE_CODE_OAUTH_TOKEN) claudeCodeEnv.CLAUDE_CODE_OAUTH_TOKEN = process.env.CLAUDE_CODE_OAUTH_TOKEN;

const sandbox = await createSandbox({
  branch: branchName,
  sandbox: docker({
    imageName: "sandcastle:pike-platform",
    // Found live via PR #170 (closed, what-if only): mounting the real
    // ~/.azure directly at /home/agent/.azure read-only broke every
    // what-if (and --apply) run before it ever reached Azure -- az CLI
    // itself needs to WRITE to its own cache (versionCheck.json,
    // extensionIndex.json) on effectively every invocation, even a
    // read-only `az deployment group what-if`, and failed with
    // "[Errno 30] Read-only file system" before making any API call.
    // Fix: mount the real, host ~/.azure read-only at a *different*
    // path (never written to, preserving the original no-write-back-
    // of-the-OIDC-token intent), then the sandbox.onSandboxReady hook
    // below seeds an ordinary writable container path with a copy of
    // it -- that copy lives only inside this ephemeral container and
    // is destroyed with it, so the host's real credential cache is
    // still never mutated.
    mounts: [{ hostPath: "~/.azure", sandboxPath: "/home/agent/.azure-ro", readonly: true }],
    env: claudeCodeEnv,
  }),
  hooks: {
    sandbox: {
      onSandboxReady: [
        {
          // Found live retesting this exact fix: copying the host's
          // ~/.azure/bin/* verbatim carries over the *host's* native
          // `bicep` binary (e.g. macOS arm64 Mach-O) into a Linux
          // container, which then fails every what-if with "Exec
          // format error" -- a second real bug the original Errno 30
          // failure had been masking entirely. `bin/` is excluded from
          // the copy so az CLI re-downloads a Linux-native bicep into
          // the writable copy on first use instead.
          command:
            "mkdir -p /home/agent/.azure && cp -r /home/agent/.azure-ro/. /home/agent/.azure/ && rm -rf /home/agent/.azure/bin && chmod -R u+w /home/agent/.azure",
        },
      ],
    },
  },
  // Explicit `cwd` -- the pinned pike-platform checkout this script
  // just ensured exists, NOT this process's own invocation directory
  // (which, post-extraction, is no longer a pike-platform checkout at
  // all). Sandcastle anchors `.sandcastle/worktrees/`, `.sandcastle/.env`,
  // `.sandcastle/logs/`, and its git operations here -- see README.md
  // for why `.sandcastle/` must live at this repo's root.
  cwd: platformRepoDir,
});

let result;
try {
  result = await sandbox.run({
    agent: claudeCode(MODEL, { env: claudeCodeEnv }),
    promptFile: PROMPT_FILE,
    promptArgs,
    maxIterations: 3,
    idleTimeoutSeconds: applyMode ? 900 : 300, // real deploys take longer -- matches this session's own measured ~7-9min real Postgres deploys
    logging: {
      type: "file",
      path: join(platformRepoDir, ".sandcastle", "logs", `ai-agent-factory-implement-${Date.now()}.log`),
      onAgentStreamEvent: (event: any) => {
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
  // Same fix as develop.mts (found live, 2026-09-26): without this, a
  // hard crash here leaves the tracking UI job stuck at "running" forever.
  if (trackingJobId) await trackingPost(`/agent-run/${trackingJobId}/finish`, { status: "failed" });
  throw err;
} finally {
  await sandbox.close();
}

console.log(`Iterations: ${result.iterations.length}`);
console.log(`Commits: ${JSON.stringify(result.commits)}`);
console.log(`Branch: ${branchName}`);
console.log(`Completion signal matched: ${result.completionSignal ?? "(none -- check logs)"}`);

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
// `cwd: platformRepoDir` -- the branch's commits live in the pinned
// checkout's git database (the sandbox worktree shares it), not
// necessarily in this process's own invocation directory. The `-u
// origin` target itself is intentionally still the real
// PikeElectric/pike-platform remote, same as always.
execFileSync("git", ["push", "-u", "origin", branchName], { cwd: platformRepoDir, stdio: "inherit" });

await trackLog("Opening PR...");
const title = applyMode
  ? `AI Development Factory: provision ${request.database.engine} for ${workloadName}`
  : `Sandcastle mechanics test: ${workloadName} (what-if only, no real deploy)`;
const body = applyMode
  ? `Opened automatically by the AI Development Factory agent (\`S23.5\`'s Sandcastle orchestrator) -- BACKLOG.md \`E22\`/\`E23\`.\n\n**Already deployed for real** into \`Field Services - Non-Prod\` (this PR documents it, it does not gate it).\n\n🤖 Generated with [Claude Code](https://claude.com/claude-code)`
  : `Real test of \`S23.5\`'s Sandcastle-based orchestrator (\`ai-dev-factory/orchestrator/\`), not a real capability request. This proves the sandbox/branch/commit/PR mechanics -- the committed record is a what-if result only, no \`az deployment group create\` was run, and no Azure resource was created. Safe to close without merging.\n\n🤖 Generated with [Claude Code](https://claude.com/claude-code)`;

const prUrl = execFileSync(
  "gh",
  ["pr", "create", "--repo", "PikeElectric/pike-platform", "--base", "main", "--head", branchName, "--title", title, "--body", body],
  { encoding: "utf-8" },
).trim();

console.log(`PR: ${prUrl}`);
if (trackingJobId) await trackingPost(`/agent-run/${trackingJobId}/finish`, { status: "done", pr_url: prUrl, usage });
