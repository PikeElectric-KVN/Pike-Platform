# Golden path: Sandbox Decommission

**Status: in development.** Closes a real gap named in
`docs/environment-strategy.md` but never built: "an automated check
that flags inactive sandboxes for renewal or decommission." This is
that check, plus the actual teardown action.

## Scope — deliberately narrow, no exceptions

**Sandboxes only.** This tool will never decommission a domain's
Non-Prod or Prod subscription — those can hold real apps and real
data, and "ephemeral" was never meant to describe them. The scope
check (`verify-sandbox.sh`) queries the subscription's real
management-group ancestry live, every run, and refuses outright if
it's not under `Sandbox`. There is no override flag, no `--force`
that bypasses this specific check, by design.

## Why two modes, not one

Mirrors this platform's what-if/deploy split everywhere else —
propose, then confirm:

- **`propose`** — verification + a real resource inventory (resource
  groups, resource types and counts). Always safe. No destructive
  action, ever, in this mode. Run this anytime to check what's
  actually in a sandbox before deciding anything.
- **`execute`** — repeats the same verification and inventory, then
  requires `confirm_subscription_name` to match the subscription's
  **real display name exactly** — not fuzzy, not case-insensitive.
  Copy it from a `propose` run's summary; don't retype from memory. A
  mismatch fails closed, not open.

## What actually happens on execute

1. Verify it's really a sandbox (live query, no override).
2. Show what's in it (resource groups, resource types/counts).
3. Require the exact-name confirmation.
4. `az account subscription cancel` — **this is not instant, irreversible
   deletion.** Azure holds a cancelled subscription in a ~90-day grace
   period before permanent deletion.
5. File a GitHub issue as a durable audit record: who, when, why.

## Usage

```bash
gh workflow run sandbox-decommission.yml \
  -f subscription_id=<subscription-id> \
  -f action=propose \
  -f reason="Checking what's in this before deciding"
```

Review the run's summary, copy the exact display name, then:

```bash
gh workflow run sandbox-decommission.yml \
  -f subscription_id=<subscription-id> \
  -f action=execute \
  -f confirm_subscription_name="<exact name from the propose run>" \
  -f reason="Past its TTL, owner confirmed it's no longer needed"
```

## Real, live-tested — not just written

`verify-sandbox.sh` was run against a real sandbox (correctly
identified) and a real domain subscription (correctly refused, with
the real reason echoed) — confirmed via `az account management-group
entities list`, not assumed. `dry-run-summary.sh` was run against a
real sandbox with 53 real resources across 14 resource groups,
including live databases and Key Vaults — a concrete example of
exactly why the confirmation gate matters. 5 Pester tests cover both
scripts, all passing.

**One real finding from testing**: no existing sandbox subscription
currently has its `ExpiryDate`/`Owner` tags set (confirmed live,
`GAPS.md`) — the TTL convention `docs/environment-strategy.md`
describes has never actually been applied to real sandboxes. This
tool handles that gracefully (treats missing metadata the same as
"not expired" — always requires explicit confirmation), but it's a
real, separate gap worth closing: `vend-subscription.yml` already
tags new sandboxes with `ExpiryDate` going forward, but nothing has
backfilled it onto the ones that already exist.

## Recommended, not yet configured (needs a real org owner)

`execute` runs should go through a GitHub Environment with required
reviewers — the same "a human is genuinely in the loop for anything
irreversible" principle this platform already applies elsewhere
(`docs/ai-agent-access-model.md`'s Tier 2/3 boundary). Not wired up
here since environment/reviewer configuration is an org-level setting,
not something this workflow file can do for itself.

## Escape hatch

If a subscription needs decommissioning and genuinely isn't under
`Sandbox` (a domain being fully retired, say), that's not self-service
— route it through `docs/capability-intake.md`. This tool's scope
check has no exception path on purpose.
