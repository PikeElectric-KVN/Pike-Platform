# CLAUDE.md — Claude Code supplement (Pike Platform)

This file is Claude Code-specific. It assumes you've already read and
are following **`AGENTS.md`** in this repo's root — that file is the
canonical spec (golden path catalog, conventions, testing requirements,
agent scope). This file only adds detail specific to working as
Claude Code in this repo. If anything here seems to conflict with
`AGENTS.md`, `AGENTS.md` wins — flag the conflict rather than picking
one silently.

---

## Before you touch anything

1. Read `AGENTS.md` in full.
2. Read `GAPS.md` — the running list of known-incomplete or
   unvalidated items in this repo. If you're about to touch something
   listed there, treat it as higher-risk than it looks.
3. Check `docs/` for the specific golden path or module you're working
   on before writing from general Azure/Bicep knowledge. This repo's
   conventions frequently diverge from generic best-practice defaults
   (see §3 and §4 of `AGENTS.md`) — a technically valid Bicep pattern
   that ignores Pike's tagging or RBAC conventions is still wrong.

## Working style for this repo

- **Small, reviewable PRs.** One golden path, one module, or one
  policy definition per PR. Don't bundle an infra change with a
  template version bump unless they're genuinely inseparable.
- **Tests travel with the change, in the same PR** — this is stated in
  `AGENTS.md` §4 and repeated here because it's the single easiest
  rule to accidentally skip under time pressure. If you find yourself
  about to open a PR without the corresponding test, stop and write
  the test first.
- **Commit messages and PR descriptions state what changed and why**,
  not just what file changed. Since agent-authored changes are
  attributed (`AGENTS.md` §6), a vague commit message defeats the
  purpose of that attribution.
- **Run local validation before proposing a PR**, not after:
  `bicep lint`, PSRule for Azure, and any existing module tests.
  Catching a lint failure in your own pass is strictly better than
  making a human or CI catch it.

## What to do when something is ambiguous

Prefer asking a specific, narrow question over guessing — especially
for anything touching:
- RBAC scope or role assignment
- Network topology or address space
- Anything under `landing-zone/` or `subscription-vending/`

For golden path scaffolding (containerize, build/deploy, database
provisioning — `AGENTS.md` §2), proceed without asking; these are
explicitly designed to be self-service, and asking permission for them
defeats the point.

## Known context you should assume, not re-derive

- Pike is brownfield (existing Azure subscriptions), not greenfield.
  Do not assume empty subscriptions or a clean landing zone unless a
  file in `docs/` says otherwise.
- Pike is under active SOC 1, with SOC 2 in progress. This affects
  sequencing and change-management expectations for anything touching
  identity, policy assignment scope, or existing subscriptions — but
  it is not a reason to gold-plate MVP-stage work. If in doubt, build
  for speed and flag the compliance consideration in the PR
  description rather than blocking on it yourself.
- Tenant discovery (what actually exists today) is still pending.
  Don't infer current-state facts (existing IP ranges, existing RBAC,
  existing resource inventory) — treat them as unknown until `docs/`
  is updated.

## Escalation

If a task falls outside what `AGENTS.md` §2 defines as self-service,
say so plainly and point to `docs/capability-intake.md` rather than
finding a way to accomplish it anyway with elevated scope.
