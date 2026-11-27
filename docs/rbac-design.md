# RBAC & Entra ID Design

**Reconciled 2026-09-18 (Joel): this doc originally specified a naming
convention and management-group hierarchy before real tenant discovery
happened. Neither matched what's actually there — `ADR-0001`'s
2026-09-16 audit and a live 2026-09-18 management-group query both
confirm it.** This section now describes the real, confirmed-working
pattern as the target, and says plainly where the tenant hasn't
actually reached it yet, rather than presenting an unbuilt design as
if it were close to done.

## Group structure

**Corrected naming: `Azure - <scope> <Role>`, not `pike-<team>-<env>-<role>`.**
The original convention below was never implemented — confirmed via
`ADR-0001`'s tenant-wide RBAC audit (2,016 role assignments via
Resource Graph): zero groups use `pike-<team>-<env>-<role>` naming.
What actually exists and works is `Azure - <scope> <Role>` (40 found),
e.g. `Azure - PikeTrack Devs`, `Azure - Field Services Non-Prod
Contributor` — activated via PIM-for-Groups, zero standing membership.
That's the pattern to extend, not invent a parallel one.

**Honest caveat, not glossed over**: this is the *best existing
example*, not the tenant norm. The same audit found 76% of Owner
role assignments (136 of 180) go directly to individual users, not
through any group at all — only 8% go through a group. 28 distinct
people hold standing, non-PIM `Owner` somewhere in the tenant. The
group-based, PIM-gated pattern below is real and worth building
toward, but it describes a minority of current access, not the
default.

One Entra ID group per (scope × role), matching real usage — not
strictly per (team × environment × role) as originally specified,
since real groups don't consistently split by environment either
(`Azure - PikeTrack Devs` has no prod/staging distinction, unlike
`Azure - CTT Prod`/`Azure - CTT UAT` which do — environment-splitting
is a per-team choice already in practice, not a fixed rule to impose).

Examples (real, from the tenant):
- `Azure - PikeTrack Devs` — one group, no environment split
- `Azure - Field Services Non-Prod Contributor` /
  `Azure - Field Services Prod Contributor` — environment-split,
  matching `ADR-0001`'s two-subscription-per-domain model
- Zero standing members on any prod/write-capable group; PIM
  activation only

## Role assignment cascade

Matches the **real** management-group hierarchy (`docs/
environment-strategy.md`, confirmed live 2026-09-18) — domain-based,
not environment-tier-based:

```
Tenant Root Group
└─ Pike Root
   ├─ Pike Enterprises
   │    ├─ Business Applications  (domain group — role assignments here apply
   │    │                          to every subscription in the domain)
   │    ├─ Engineering
   │    ├─ ... (one group per domain — see environment-strategy.md
   │    │        for the full real list)
   │    └─ sub pairs live directly under each domain group:
   │         <Domain> - Non-Prod, <Domain> - Prod
   ├─ Sandbox    (flat, individual/team subscriptions)
   └─ Shared Services
```

There is no `pike-platform`/`pike-landing-zones`/`pike-corp`/
`pike-online` management-group tier — role assignments for
platform-team elevated access should target `Pike Root` or `Shared
Services` directly (whichever actually holds the shared
identity/connectivity subscriptions), not a group that doesn't exist.

Team groups get their role assignment once, at the subscription (or
resource-group, for shared subscriptions) level that matches their
environment — never at the domain management-group level unless the
role genuinely must apply to every subscription in that domain.

## Built-in roles used (no custom roles at launch)

| Group role suffix | Built-in role | Notes |
|---|---|---|
| `-reader` | Reader | Standing assignment, all environments |
| `-contributor` | Contributor | Non-Prod: standing. Prod: PIM-eligible only. (No separate staging subscription — matches the real two-subscription-per-domain model, `ADR-0001`.) |
| `-secrets-officer` | Key Vault Secrets Officer | Maps to `modules/key-vault` param |
| `-secrets-reader` | Key Vault Secrets User | Maps to `modules/key-vault` param |

Custom roles are a deliberate non-goal for launch — built-ins cover the
current need, and custom roles are an ongoing maintenance burden. Revisit
only if a specific, named gap shows up in practice.

## PIM configuration (Prod only — Non-Prod contributor access is standing)

Decided by Joel, 2026-11-20, for Field Services and MDM prod:

- **PIM on the Azure role, not PIM-for-Groups.** The prod group (for
  example `Azure - Field Services Prod Contributor`) is made *eligible* for
  Contributor on the prod subscription; members activate it just in time.
  The Microsoft Graph Bicep extension has no PIM resource types, so
  PIM-for-Groups couldn't be codified.
- Activation: justification, MFA (set in the policy, on top of
  Conditional Access), an approver, and at most 8 hours.
- **Approver: Joel for now**, until a cloud team group exists.
- **Eligibility never expires.** The access review happens on group
  membership instead (an Entra access review on each group), so eligibility
  doesn't lapse and need a renewal PR every 90 days. This replaces the
  earlier "time-bound, max 90 days" rule.
- **Codified in `ci/pim/`**: one access file per scope, applied by
  `ci/pim/reconcile.py` as `id-iac-pim` through the `pim` environment
  (runbook "PIM identity"). Not Bicep: Azure rejects redeploying an
  eligibility request, and the activation policy can't be deployed at all
  (both confirmed live, 2026-11-20). The groups themselves are in
  `modules/entra-security-group`.

## What's still open

- Break-glass account process (emergency access if PIM/Conditional Access
  itself is misconfigured and locks everyone out) — standard practice, not
  yet designed for Pike specifically.
- The access review on each prod group (cadence and reviewer) isn't set up
  yet; until it is, Joel reviews membership as the group's owner.

## Commands to run (Global Admin is live as of 2026-09-18 — see `GAPS.md` #40)

```bash
# One group shown; repeat per scope/role per the real naming pattern above.
az ad group create --display-name "Azure - Checkout Non-Prod Contributor" \
  --mail-nickname "azure-checkout-nonprod-contributor"

az role assignment create \
  --assignee-object-id <group-object-id> \
  --assignee-principal-type Group \
  --role "Contributor" \
  --scope "/subscriptions/<checkout-non-prod-sub-id>"
```

PIM eligible-assignment configuration is a portal/Graph-API operation, not
a CLI one-liner — script this via Microsoft Graph once the tenant is live,
rather than doing it by hand in the portal, so it's reproducible for the
next team's onboarding.
