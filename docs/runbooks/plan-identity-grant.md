# Proposal: One Read Grant for the Plan Identity — Scope Undecided

**Status:** Open, deferred for discussion (Joel, 2026-09-29). Nothing
granted. **The original `mg-pikeroot` recommendation below is superseded by
"Revised position" — read that first.**
**Date:** 2026-09-29, revised the same day
**Related:** `GAPS.md` #64 (the scoping rule and current grants), #69
(review enforcement), #70 (drift detection is off), ADR-0008, ADR-0010

## The problem this solves

Adoption has now hit the same wall three times in one day. The CI identity
can only preview subscriptions it has been granted read on, so every new
management group needs its own grant before its units can be verified:

| Management group | Status |
|---|---|
| `mg-businessapps` | granted 2026-09-29, 16 subscriptions |
| `mg-telecom` | **not granted** — #117 merged with 12 units CI cannot read |
| `mg-itinnovations` | **not granted** — #119 will fail the same way |
| `mg-edw`, `mg-boomi`, `mg-engineering`, `mg-sharedservices`, … | queued behind the same problem |

The failure mode is not obvious from the outside. Azure returns
`Subscription '...' not found` — not "access denied" — so an unscoped
identity looks like a spelling mistake. On #117 that produced twelve
identical failures while all 130 pre-existing units passed.

**The cost is not the red tick.** Units CI cannot read are also invisible
to ADR-0010's drift detection, which runs as the same identity. A
subscription that is mirrored but unreadable is **mirrored and then never
checked again** — the repo claims to describe it while nothing verifies
that claim. That is a worse state than not adopting it.

## Proposal

**Grant Reader + Pike IaC What-If Operator once, at `mg-pikeroot`, to the
plan identity — not to the PR identity.**

### Coverage

`mg-pikeroot` covers **82 of 89 subscriptions**. The seven outside it:

| Scope | Subscriptions |
|---|---|
| tenant root, no management group | `RW - Sandbox`, `Azure DevTest subscription 1`, and three `Claude UI Verification Test … - Delete Me` |
| `mg-electriccode` | `ElectricCode` |
| `mg-disabled` | `Ayan Mullick Sandbox` |

Five of those seven are cleanup candidates rather than adoption targets —
`ADR-0001` action item 6 already flags the first two as ungoverned. So the
practical coverage of a single grant is effectively everything worth
mirroring.

### Why the plan identity and not the PR identity

`GAPS.md` #64 deliberately declined a tenant-wide grant, and that decision
was right **for the identity it was about**. The reasoning was:

> a `pull_request` workflow runs the PR branch's own code, so this
> identity's token is reachable by anyone with repo write access
> (ADR-0008 §5); tenant-wide metadata read is not worth it at 11 of 66
> subscriptions.

Both halves of that have changed:

- **It is a different identity.** `id-iac-plan-main` (ADR-0008) is bound to
  `environment:plan` and runs only from `main`. It is not reachable from a
  pull request, which is the specific exposure #64 was avoiding. The PR
  identity's scope does **not** change under this proposal.
- **The ratio has moved.** 11 of 66 has become 32 of 77 mirrored, heading
  for most of the tenant. The argument "not worth it for a fraction" weakens
  as the fraction becomes the majority.

### What the grant is, exactly

Two role assignments, both read-only:

- **Reader** — read resource properties. No write, no data-plane access, no
  Key Vault secrets, no storage keys.
- **Pike IaC What-If Operator** (`bd618c3b-cec0-59dc-949d-0f4f5eb32452`) —
  exactly two actions, `Microsoft.Resources/deployments/whatIf/action` and
  `deployments/validate/action`, with empty `notActions` and `dataActions`.

Neither can create, modify or delete anything. What-if is a preview: ARM
computes a diff and returns it.

## What this does not do

- **It does not let anything deploy.** Deploy identities are separate
  (ADR-0008) and still do not exist.
- **It does not replace per-subscription grants for writes.** Those remain
  scoped at the subscription or resource group, as now.
- **It does not fix review enforcement.** `GAPS.md` #69 stands: `main`
  requires zero approvals and `what-if` is not a required check, so a green
  gate is still advisory. Worth fixing alongside, since a check nobody is
  required to pass is weak justification for widening read.

## Honest objections

**It is broad.** Metadata read across 82 subscriptions is real access, and
"read-only" is not "harmless" — resource names, network topology and tags
are useful to an attacker. The counter is that the identity is
main-branch-only and holds no data-plane rights, and the alternative is
roughly a dozen grants that drift out of sync and get forgotten.

**It has not been proven necessary at this scope.** Three management groups
is a pattern, not a crisis; we could keep granting per-MG. The counter is
that each one is a manual step nobody tracks, and a missed one fails
silently as "not found" rather than "not permitted".

**The plan identity does not exist yet**, so this cannot be actioned today.
It is written now because the decision should be made deliberately rather
than at the point where somebody is blocked and wants it quickly.

## To action, once `id-iac-plan-main` exists

```bash
PRINCIPAL=<the plan identity's principalId>
SCOPE=/providers/Microsoft.Management/managementGroups/mg-pikeroot

az role assignment create --assignee-object-id "$PRINCIPAL" \
  --assignee-principal-type ServicePrincipal --role Reader --scope "$SCOPE"

az role assignment create --assignee-object-id "$PRINCIPAL" \
  --assignee-principal-type ServicePrincipal \
  --role bd618c3b-cec0-59dc-949d-0f4f5eb32452 --scope "$SCOPE"
```

Then remove the now-redundant `mg-businessapps` grant **only if it is held
by the same identity** — it is currently held by the PR identity, which
keeps its narrower scope.

Verify:

```bash
az role assignment list --scope "$SCOPE" \
  --query "[?principalId=='$PRINCIPAL'].roleDefinitionName" -o tsv
```

## Revised position (2026-09-29, same day)

Two things were checked after this was written, and both change the answer.

### `mg-pikeroot` is wider than the estate

**All 38 adopted subscriptions sit under `mg-pikeenterprises`.** Not one is
outside it. The remaining targets break down as:

| Where | Count | Notes |
|---|---|---|
| under `mg-pikeenterprises` | 16 | includes IT Infrastructure and Microsoft Azure Enterprise |
| under `mg-pikeroot`, outside it | 5 | Shared Services, Identity, Power Contracting, 2x Lift-and-Shift |
| sandbox subtree | 23 | mostly personal, several `- Delete Me` |
| outside `mg-pikeroot` | 7 | ElectricCode, RW - Sandbox, DevTest, 4x test |

So a `mg-pikeroot` grant is roughly **50% wider than anything we intend to
adopt**, and most of the excess is personal sandboxes and decommissioning
candidates. `mg-pikeenterprises` covers the estate; Shared Services and
Identity deserve their own deliberate grant, since one holds the hub and
the other holds identity.

### The control this depends on does not exist yet

The argument for granting to the plan identity rather than the PR identity
is that the plan identity runs only from `main`. That protection is
currently notional:

```
required approvals:         0
require_code_owner_reviews: false
required checks:            checklist, lint, security-scan  (what-if absent)
teams with push:            hexaware-write (a vendor partner)
```

Anyone with write access can push a workflow change to `main` unreviewed
and use that identity. Reader across 54 subscriptions is not data-plane
access, but it is reconnaissance -- topology, address spaces, peerings,
naming, which subscription holds what -- and that is what is useful early
in an intrusion. **Granting it before `GAPS.md` #69 is fixed is the wrong
order.**

### An argument in the original that does not hold

It claimed one grant is easier to audit than a dozen. Arguably the reverse:
narrow grants that each match an adopted management group are
self-documenting -- they show what the platform actually manages. One broad
grant hides that. The genuine operational argument is only about *silent
failure* (`Subscription not found` reads like a typo) and about the set
drifting out of sync with what is adopted.

### Recommended sequence

1. Fix `GAPS.md` #69 -- `cloud-engineers` write, at least one required
   approval, `require_code_owner_reviews`, and `what-if` as a required
   check. Repo settings; costs nothing; makes every other control real.
2. Then grant at **`mg-pikeenterprises`**, not `mg-pikeroot`.
3. Keep Shared Services and Identity as separate, deliberate grants.
4. **Until then, keep granting per management group.** Five or six more
   commands is cheap next to broad read behind an unlocked door.

### On reversibility

A role assignment is a single object at the management-group scope. It
writes nothing to subscriptions or resources, and inheritance is evaluated
at access time rather than stamped anywhere. Removing it is one command,
effective immediately, leaving no residue -- the identity simply stops
being able to read. That makes this one of the few decisions here that is
fully reversible, which is a reason not to agonise, but not a reason to
skip the sequencing.

## Decision needed

1. **What scope?** Original proposal was `mg-pikeroot`; the revised
   recommendation is **`mg-pikeenterprises`**, after `GAPS.md` #69.
   Deferred for discussion 2026-09-29; per-management-group grants
   continue meanwhile.
2. **Does the PR identity's scope change?** Proposal: **no.** It keeps
   `mg-businessapps` plus its existing subscription and resource-group
   grants. Widening the PR-reachable identity is the thing #64 was right
   to avoid.
