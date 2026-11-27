# AI Development Factory — Sandcastle orchestrator

BACKLOG.md `E23`/`E24`. Replaces `golden-paths/ai-agent-factory/
implement-request.sh`'s manual `git checkout -b`/`commit`/`push` with
[Sandcastle](https://github.com/mattpocock/sandcastle)'s sandbox +
branch-strategy + commit-collection mechanism — a mature, MIT-licensed
library built exactly for this, rather than hand-rolled bash.

Deliberately narrow in scope: the `claudeCode()` agent running inside
the sandbox is given a tightly-scripted prompt (`prompts/
implement-prompt.md`) mirroring `implement-request.sh`'s own exact,
already-proven command sequence — it is instructed to read that script
first and follow it, not to improvise a different one. Real Azure
deployment (`--apply`, gated by an identity check) and real PR creation
are both wired and have been exercised against real Azure/GitHub (see
`BACKLOG.md`'s `S23.5` entry).

## Layout

- `.sandcastle/` lives at the **pinned pike-platform checkout's root**
  (see "Checkout management" below), not here — Sandcastle resolves
  `.env`/logs/worktrees relative to the git repo being orchestrated
  (`createSandbox()`'s `cwd`), not relative to wherever you invoke the
  script from or where this script itself lives. Found this the hard
  way, originally: nesting `.sandcastle/` under this directory while
  pointing `cwd` at the repo root meant `.env` was never found, and the
  agent failed with "Not logged in" even though the key was set
  correctly.
- `implement.mts` — the orchestration script itself. It no longer
  assumes its own invocation directory is a pike-platform checkout
  (story A3) — see "Checkout management" below. Run it from this
  directory (`npx tsx implement.mts <request.json>`) or anywhere else;
  both work identically now.
- `prompts/implement-prompt.md` — the prompt template, ships with this
  package rather than with pike-platform itself. It's orchestrator
  logic (the exact, already-validated command sequence the agent must
  replay), not pike-platform content, so it has to resolve relative to
  this script's own location, not to the (now separately managed)
  cloned target repo — see the `PROMPT_FILE` constant's comment in
  `implement.mts`.

## Checkout management (story A3)

`implement.mts` used to assume its own invocation `cwd` WAS a
pike-platform checkout, and relied on that implicitly for Sandcastle's
`createSandbox` (no `cwd` override). That broke the moment this
orchestrator is extracted into its own standalone repo (separate work)
— running it no longer happens "from inside a pike-platform checkout".
It now manages its own pinned checkout explicitly, via three env vars:

| Env var                   | Default                                      | Purpose                                                                 |
| -------------------------- | --------------------------------------------- | ------------------------------------------------------------------------ |
| `PLATFORM_REPO_LOCAL_PATH` | *(unset)*                                     | Dev/test escape hatch — point straight at an existing local checkout instead of cloning one. |
| `PLATFORM_REPO_REF`        | `v1`                                          | Ref to shallow-clone and pin to when `PLATFORM_REPO_LOCAL_PATH` is unset. |
| `PLATFORM_REPO_CACHE_DIR`  | `/tmp/ai-dev-factory-pike-platform-checkout`  | Where to clone/cache the pinned checkout. Reused (fetched + re-pinned) across runs rather than re-cloned every time. |

The `git push`/`gh pr create` steps at the end of the script still
target the real `PikeElectric/pike-platform` remote explicitly — that
part was never tied to the invocation-cwd assumption and is unchanged.

**Credentials note**: since `PLATFORM_REPO_CACHE_DIR`'s freshly-cloned
checkout never has a `.sandcastle/.env` (gitignored, only ever created
by a human's local setup, never by `git clone`), `implement.mts` passes
`ANTHROPIC_API_KEY`/`CLAUDE_CODE_OAUTH_TOKEN` through explicitly to the
`docker()` sandbox provider's own `env` option — not to the `claudeCode()`
agent's `env` option, which (found live, story A3) is only ever honored
by Sandcastle's one-shot `run()` helper, not by the `createSandbox()` +
`sandbox.run()` two-step API this script uses — `sandbox.run()` reuses
the container as already started, and `createSandbox()` hardcodes the
agent's own env to `{}` at that point.

## Local setup

```bash
cd ai-dev-factory/orchestrator
npm install
```

Copy `.env.example` to `.env` and fill in `ANTHROPIC_API_KEY` or
`CLAUDE_CODE_OAUTH_TOKEN` (and, optionally, `PLATFORM_REPO_LOCAL_PATH`
for a faster dev loop against your own checkout). `implement.mts` has
no built-in `.env` loader, so export these yourself (`set -a; source
.env; set +a`) before running it, or pass them inline.

Build the sandbox image (needs a real pike-platform checkout on disk —
your own, or let `PLATFORM_REPO_LOCAL_PATH` point at one):
```bash
npx sandcastle docker build-image --dockerfile "$PLATFORM_REPO_LOCAL_PATH/.sandcastle/Dockerfile"
```

Run against a resolved request:
```bash
npx tsx implement.mts <request.json>
```

## Real, honest limitations

- **`az` CLI fails inside the sandbox even for what-if, found live
  during story A3's validation test** (closed test PR
  `PikeElectric/pike-platform#170`): the real deploy identity's
  `~/.azure` mount is read-only (by design — see the mount's own
  comment in `implement.mts`), but `az` itself needs to write its own
  cache files (`~/.azure/versionCheck.json`,
  `~/.azure/extensionIndex.json`) even for a read-only `what-if` call,
  and fails outright when it can't. Every what-if/apply run currently
  fails on this before it ever reaches Azure — not a regression from
  story A3, but a real, pre-existing gap this test surfaced. Needs a
  fix that keeps the credential cache read-only while giving `az` a
  writable scratch location for its own bookkeeping.
- **A real, environment-specific network limitation found while
  testing, not a Sandcastle problem**: this dev sandbox's container
  network path hit a TLS-interception issue reaching both
  `claude.ai`'s installer (fixed here by installing Claude Code via
  npm instead) and `mcr.microsoft.com`'s Bicep AVM module registry
  (not fixed — the one real what-if test run failed on this, not on
  anything in the orchestration itself). Worth checking whether this
  recurs in whatever real environment eventually runs this (`E24`'s
  Container App, or GitHub Actions) before assuming it's fixed
  everywhere just because it's fixed for Claude Code's own install.
