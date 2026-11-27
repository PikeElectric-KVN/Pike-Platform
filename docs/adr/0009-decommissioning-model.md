# ADR-0009: Decommissioning — Removing Resources, Resource Groups and Subscriptions Through the Repo

**Status:** Accepted for resource groups (Joel, 2026-11-23): both open
decisions are settled (see the end) and `golden-paths/decommission`
removes one app unit's resource group (issue #536). Subscription
cancellation stays a named human step (§3a), and the general subscription
path in §3 is not built.
**Date:** 2026-09-28
**Deciders:** Joel Schrock; platform-leads / the cloud team (CODEOWNERS)
**Related:** ADR-0006 (Bicep brownfield safety model), ADR-0007 (deployment
units), ADR-0008 (pipeline identities),
`golden-paths/sandbox-decommission/`, `GAPS.md` #64

## Context

This repo is becoming the place Pike creates and changes everything in
Azure (ADR-0007, ADR-0008). Joel asked for the other half: **it should also
be how things are removed.** Today it isn't. Removal happens in the portal,
which is exactly the "no console changes, ever" problem the platform exists
to fix, and it leaves no reviewable record of what was destroyed or why.

Three things are being conflated when people say "decommission", and they
behave very differently:

| | What it is | How Azure does it |
|---|---|---|
| **A resource** | a VM, a database | deleted by a deployment that no longer declares it, if the stack is allowed to delete |
| **A resource group** | a container | deleted explicitly; deleting it takes everything inside with it |
| **A subscription** | a billing and policy boundary | **not deleted — cancelled.** Azure holds it ~90 days, then removes it permanently |

That last row matters: **there is no ARM or Bicep operation that deletes a
subscription.** Cancellation is a separate control-plane call
(`az account subscription cancel`). So a subscription can never be
decommissioned purely by removing a unit from this repo, no matter how the
rest is designed.

### What already exists

- **`golden-paths/sandbox-decommission/`** does this well, for sandboxes
  only. Two modes (`propose` then `execute`), a live management-group scope
  check with no override, an exact-display-name confirmation, and a GitHub
  issue as the durable record. It **refuses domain Non-Prod/Prod outright,
  by design.**
- **The what-if gate blocks every delete.** A removal shows up as a
  `resource-delete` finding and needs a reviewer to apply
  `what-if:allow-resource-delete`. Deletion cannot happen quietly.
- **Every unit is on `actionOnUnmanage: detachAll`** (ADR-0006). Removing a
  declaration from a unit today changes nothing in Azure.
- **Adoption-mode units never deploy** (`ci/units/lib/deploy-plan.jq`), so
  they can't destroy anything either.

The safety primitives are already here. What is missing is a deliberate way
to *use* them for removal.

## Decision (proposed)

### 1. Removal follows the same path as change: a reviewed PR with a preview

No new mechanism. To remove a resource, delete its declaration from the
unit and open a PR. The gate previews it, shows a `resource-delete`
finding, and blocks until a reviewer applies
`what-if:allow-resource-delete`. The PR is the record of what was removed
and why.

### 2. A unit must earn the right to delete

Deleting requires **all** of:

1. `mode: managed` — the unit has proven zero diff against live and been
   switched deliberately. An adoption unit can never delete, because it has
   never been shown to describe reality.
2. `stack.actionOnUnmanage: deleteResources` — set per unit, in its own
   reviewed PR, separate from the PR that removes anything. Flipping the
   safety catch and pulling the trigger are never the same change.
3. The `what-if:allow-resource-delete` label on the removal PR.

This is deliberately three separate human decisions. Deleting production
infrastructure should be harder than creating it.

`deleteAll` (which also deletes the resource group) stays unavailable at
unit level; see decision 3.

**Measured 2026-09-29 (Experiment 0001):** `actionOnUnmanage` only ever
applies to resources **the stack itself has managed**. A resource created
out of band that was never part of the stack survives a
`deleteResources` deploy untouched; only a resource the stack previously
managed and that has since been dropped from the template is deleted.
Switching a unit to `deleteResources` therefore does not put everything
else in the resource group at risk, which makes this opt-in narrower and
safer than it reads.

### 3. Resource groups and subscriptions are removed by a golden path, not by
deleting a folder

**Deleting a unit folder never deletes anything.** It only stops the repo
managing it, which is the `detachAll` behaviour and the safe default. That
keeps the destructive path explicit rather than a side effect of `rm -rf`.

Instead, extend `golden-paths/sandbox-decommission/` into a general
**`decommission`** golden path, keeping every control it already has and
adding what a non-sandbox target needs:

| Step | Behaviour |
|---|---|
| `propose` | Live inventory of what would be destroyed, from Resource Graph. Never destructive. |
| Scope check | The sandbox-only rule is replaced by a **tier check**: `prod`-stage targets require a second approver (ADR-0008's `prod`/`landing-zone` environments). The existing hard refusal is not simply removed; it is replaced by a stronger gate. |
| Preconditions | Refuse if the target still has a unit in this repo declaring it. **Remove it from code first**, so the repo never claims to manage something being destroyed. |
| Confirmation | Exact display name, as today. |
| Execute | Delete resource groups, then `az account subscription cancel` for a subscription. **Needs Owner** -- see below. |
| Record | A GitHub issue: who, when, why, and the `propose` inventory. |

### 3a. The requester usually cannot finish the job

Found 2026-09-29, attempting the first real decommission (`Pike Track -
Non-prod`, whose workload moved to Field Services):

**`az account subscription cancel` requires Owner on the subscription.**
Joel requested that subscription and deployed everything in it, and holds
only **Contributor** -- enough to delete every resource inside it, not
enough to cancel it. The sole Owner was a different admin.

That asymmetry is the wrong way round, and it shapes the design:

- **Contributor can do the irreversible half** (delete resources) and
  **cannot do the reversible half** (cancel, which Azure holds ~90 days).
  Left as-is, the path of least resistance is destruction without a safety
  net, followed by a blocked subscription that lingers anyway.
- **Deleting resources first does not remove the Owner dependency**, it
  just defers it. The subscription still needs cancelling.

So the golden path must either run as an identity holding Owner at the
target, or **stop and escalate by name** rather than doing the half it can.
It must not delete resources when it cannot also cancel: that converts a
reversible decommission into an irreversible one and still leaves the
subscription behind.

Open: whether the deploy identity for `landing-zone/` should hold Owner (or
a custom role with
`Microsoft.Subscription/cancel/action`) at the scopes it may decommission,
or whether cancellation stays a named human step. Proposal: **keep
cancellation human** -- it is rare, it is the single most destructive
operation in the platform, and ~90-day reversibility is only a safety net
if somebody deliberately chooses to use it.

### 4. Order of operations, and why

1. **Remove the unit** (PR). The repo stops managing it. Nothing is
   destroyed.
2. **Run `decommission propose`**. See exactly what exists.
3. **Check the rights before touching anything.** If the operator cannot
   cancel, stop here (§3a). Do not delete resources you cannot follow with
   a cancellation.
4. **Run `decommission execute`** with confirmation and approval.
5. **Cancellation is reversible for ~90 days.** Azure's grace period is the
   real safety net, and the runbook should say so plainly so nobody
   believes a mistake is unrecoverable and panics.
6. **Clean up what the subscription does not own.** Peerings are the known
   case: `vnet-hub` in Shared Services holds `hub-to-vnet-<spoke>` peerings
   that go `Disconnected` when a spoke is removed, and they live in a
   *different subscription* that the decommission never touches. Pike Track
   - Non-prod alone would strand two. Key Vaults also enter soft-delete and
   keep their names reserved until purged.

Removing the unit *first* is the important ordering. It means the repo is
never the authority for something that is being torn down, and a later
`what-if` can't try to recreate it.

### 5. What this does NOT cover

- **Emptying a subscription but keeping it.** That is decision 2's path:
  managed unit, `deleteResources`, reviewed removal.
- **Management groups and policy assignments** — ADR-0007 Phase 5 work.
- **Anything Azure owns** (`managedBy` resource groups, AVD session hosts,
  Arc machines). Curation already excludes them; they're removed by
  deleting their owner, not directly.

## Options considered

### A. Delete by removing the unit folder, with stacks set to delete (rejected)
The tidiest-looking model: the repo is the source of truth, so removing a
folder removes the infrastructure. Rejected because it makes deletion a
side effect of an ordinary file operation. A bad merge, a revert, or a
mis-scoped `git rm` becomes a production outage, and the blast radius is
invisible in the diff. It also can't cancel a subscription, so it would
only ever be half the answer.

### B. Reviewed PR for resources, golden path for containers (chosen)
Matches how Azure actually works, keeps the destructive step explicit and
attributable, and reuses controls that already exist and have been live
tested.

### C. Portal, as today (rejected)
No preview, no review, no record. The thing this platform exists to replace.

## Consequences

- **Removal becomes reviewable.** "Delete this subscription" turns into a
  PR with a preview of precisely what disappears, plus an approval.
- **It is deliberately slower than creating.** Three separate decisions
  before a unit can delete anything. That is the point.
- **The sandbox path gets stricter, not looser.** It currently refuses
  non-sandboxes outright; the general path replaces that with a
  tier-based gate and a second approver for prod.
- **`deleteResources` will need care at scale.** Every unit that opts in is
  a unit where a mistaken removal now destroys. Expect that to stay rare.

## Compliance note (SOC 1 / SOC 2)

Destruction is the highest-risk change type and currently has the weakest
trail. This gives each removal a preview, a named approver, and a durable
record, and keeps the ~90-day cancellation grace period as a real recovery
window. Worth confirming with whoever owns the SOC relationship that the
GitHub issue plus PR history satisfies their evidence requirements.

## Decisions (Joel, 2026-11-23)

1. **Who approves a prod decommission?** Joel, alone for now, through the
   `prod` environment's required reviewer, as for prod deploys (the same
   SOC exception). It becomes **two approvers**, matching `landing-zone`,
   once `cloud-engineers` exist. The proposal stands as the target.
2. **Does removing a unit require proof the target is empty?** **No.** A
   unit's removal may merge while the group still holds resources, since it
   changes nothing by itself. The teardown path refuses while any unit still
   declares the group, so the order is always: remove the unit, then tear
   down. The golden path's README says so.
3. **Scope of the teardown path.** Resource groups only: plan, typed
   confirmation (`destroy-<resource-group>`), lock check (refused, never
   removed), a `PikeState=Deleting` tag, the delete, a report of what Azure
   keeps (soft-deleted vaults, never purged), and an issue as the record.
   It runs as the existing plan and deploy identities, with no new roles.
   Cancelling a subscription needs Owner and stays human (§3a).
