# ADR-0001: Subscription & Management Group Strategy

**Status:** Proposed
**Date:** 2026-09-12 (originally) · substantially revised 2026-09-16
**Deciders:** Joel Schrock (Senior Manager, IT Applications); Shannon (VP Ops — billing/budget pieces specifically); platform/identity team

## Context

This ADR started from a narrow question: Joel held three Azure
subscriptions with no clear governing model between them. Full
tenant-wide discovery has since landed (`BACKLOG.md` E12 — Joel's
regular account now holds `Reader`/`Cost Management Reader` at Tenant
Root Group scope plus `Global Reader`), and the answer turned out to be
bigger and better than the original three-subscription view suggested.

### The real structure (confirmed 2026-09-16, full tenant read access)

**72 subscriptions, 21 management groups.** Not a blank slate — a
substantial, mostly-coherent hierarchy already exists, organized by
**department/business function**, not by environment tier:

```
Tenant Root Group
├─ Electric Code — separate governance track, 1 subscription
├─ Disabled — home for decommissioned subscriptions
├─ Pike Root
│  ├─ Pike Enterprises
│  │  ├─ IT Innovations → Enterprise Data Warehouse (4 subs), Boomi (2 subs), + 4 direct
│  │  ├─ IT Infrastructure (2 subs)
│  │  ├─ IT Security (2 subs)
│  │  ├─ Business Applications (12 subs, incl. Pike Track - Non-prod)
│  │  ├─ IT Support (1 sub)
│  │  ├─ Telecom (3 subs)
│  │  ├─ Transmission (1 sub)
│  │  ├─ Engineering (5 subs)
│  │  ├─ VDI → Vendor VDI (8 subs) + Engineering AVD
│  │  └─ 5 subs sitting directly under Pike Enterprises, uncategorized
│  ├─ Sandbox → 11 individual sandbox subscriptions, flat, + R&D and SB-IT-Infra sub-branches
│  ├─ Shared Services → the hub network subscription + an Identity subscription
│  └─ 3 subs directly under Pike Root, uncategorized
└─ 2 subscriptions orphaned directly under Tenant Root Group (ungoverned)
```

This supersedes this ADR's original premise. The question was never
"how do we build a hierarchy" — it's **"how do we extend the one that
already works, and fix its real gaps."**

### What the real pattern already proves, app by app

Every application that has matured past a single subscription follows
the same shape — **not** one subscription per environment tier:

| App | Subscriptions that exist |
|---|---|
| Fleet | `Fleet - Prod`, `Fleet - Non-Prod` |
| KBase | `KBase - Prod`, `KBase - Non-Prod` |
| Units Billing | `Units Billing - Prod`, `Units Billing - Non-Prod` |
| Boomi | `Boomi - Prod`, `Boomi - Non-Prod` |
| VZW Form3 | `VZW Form3 - Prod`, `VZW Form3 - Non-Prod` |
| Enterprise Data Warehouse | `EDW - Prod`, `EDW - Non-Prod` (+2 variants) |
| PikeTrack | `Pike Track - Non-prod` only (no prod yet) |

Confirmed directly (via PikeTrack): dev/qa/uat live *inside* the
Non-Prod subscription as resource groups, not as separate
subscriptions. **The real, validated-at-scale rule is two
subscriptions per domain — Non-Prod and Prod — never a
subscription-per-environment-tier split.**

### Other findings that still matter here

- **Azure RBAC access is *partly* granted via PIM-for-Groups** —
  `Azure - <scope> <Role>` groups (40 found), activated on demand, zero
  standing membership (confirmed via `Azure - PikeTrack Devs`). This is
  a working, mature pattern worth building on for newer work. **Correction,
  2026-09-16, from a full tenant-wide RBAC audit (2,016 role assignments
  via Resource Graph)**: this is not the universal model the original
  wording implied. Of 180 `Owner` assignments tenant-wide, 76% (136) go
  directly to individual users, not through any group — only 8% go
  through groups. 28 distinct people hold standing, non-PIM `Owner`
  somewhere. `docs/rbac-design.md`'s proposed naming convention
  (`pike-<team>-<env>-<role>`) was never implemented either way — that
  part stands. See `GAPS.md` #35 for the full audit.
- **Per-individual sandboxes are the confirmed, actual norm**: 9+
  people hold personal sandbox subscriptions, flat under the real
  `Sandbox` management group. Real practice already defaulted to
  per-individual — Shannon's still-open decision (`GAPS.md` #15) should
  formalize existing practice, not pick a fresh direction.
- **PikeTrack has no environment-segmented RBAC** (one `Devs` group,
  no prod/staging distinction), unlike `CTT` (separate `Prod`/`UAT`
  groups) — reinforces that PikeTrack's current shape is an immature
  interim state, consistent with it being genuinely new.
- **Pike is a multi-brand conglomerate** (11+ subsidiary brands, 23
  verified domains) — the real management-group hierarchy has no
  brand/business-unit dimension, and doesn't appear to need one: it's
  organized by internal department/function instead, which already
  cuts across brands. Not reopened as a blocker, but worth naming
  explicitly rather than leaving silent.
- Container Apps is the default compute target (`GAPS.md` #20,
  `BACKLOG.md` E14) — orthogonal to subscription boundaries, but it
  reinforces the two-subscription-per-domain rule below: revisions and
  traffic-splitting inside one Container Apps environment cover most
  of what would otherwise motivate finer-grained environment
  isolation.

## Decision

**Adopt and extend the real, existing management-group hierarchy.**
Do not build a parallel `pike-root`/`pike-landing-zones` structure —
one already exists, is substantially coherent, and most new workloads
already have an obvious home in it.

### Rule 1 — subscription boundary is the domain, not the app

A **domain** is a coherent business capability area (`Fleet`,
`Business Applications`, `Engineering`, `Field Services`), not a single
application. For any new workload:

1. **Does it fit an existing domain?** → deploy as a new resource group
   inside that domain's existing subscription(s). No new subscription.
2. **Only if nothing fits** → mint a new domain subscription pair
   (Non-Prod + Prod). That pair becomes the durable home for every
   future related app in that domain — not a one-off per this single
   app.

This does not mean unwinding the ~8 existing app-level pairs (Fleet,
KBase, Units Billing, etc.) — that's a disruptive migration question
for later, not triggered by this rule. It governs *new* placement
decisions going forward.

### Rule 2 — two subscriptions per domain, maximum: Non-Prod and Prod

Matches what's already proven at scale across 7+ real domains (table
above). Dev/Test/QA/UAT are resource groups inside the Non-Prod
subscription, never separate subscriptions. The trigger for a domain
needing more than two subscriptions is an actual Azure scale limit
(RBAC assignment count, peering count, resource count) — not a size
preference, and not "this app feels important enough for its own
subscription."

### Rule 3 — networking for a domain that needs on-prem connectivity

**Adopted 2026-09-25 (Joel), platform-wide, not just Field Services**:
any new domain subscription that needs on-prem reach (via the shared
hub/ExpressRoute) follows `docs/adr/0005-shared-nonprod-vnet-pattern.md`'s
pattern — **one shared VNet per environment band** (one for Non-Prod
covering dev/qa/uat, one for Prod), each environment tier getting its
own delegated subnet within that shared VNet, rather than a separate
VNet per tier. This is the real, proven fix for a real outage class:
per-tier VNets meant per-tier spoke peerings and per-tier hub return
routes, all needing to stay exactly aligned or on-prem access silently
breaks — Field Services hit this for real (dev/qa/uat SQL connectivity
failures, root-caused to a loose aggregate return route on the hub
`GatewaySubnet` that didn't exactly match each spoke's advertised
prefix). One VNet per band means on-prem reach is granted **once**,
not per tier.

Concretely, for any new on-prem-connected domain:
1. One non-prod VNet (covering dev/qa/uat as subnets, not separate
   VNets) and one prod VNet, each peered to `vnet-hub` individually.
2. An **exact-match** return route on the hub `GatewaySubnet` for each
   spoke's advertised prefix — a loose/aggregate route is what caused
   the original outage; this must be captured in IaC going forward
   (per `ADR-0005`'s own caveat: today it's still applied via CLI in
   `rg-hub-network`, a real, known gap to close, not a template to
   repeat).
3. Address space allocated from Pike's real `10.240.0.0/16`
   hub-connected range (`GAPS.md` item 0), not an arbitrary block.

A domain with no on-prem connectivity need at all doesn't need this
pattern — it's specifically the on-prem/ExpressRoute + hub-firewall
combination that makes per-tier VNets fragile. Scope this rule to
domains that actually need that reach, not universally.

### Worked example: PikeTrack → Field Services (this ADR's pilot case)

PikeTrack is brand new and was placed in its own subscription before
this rule existed. Per Rule 1, it doesn't warrant a dedicated
`Pike Track - Prod`/`Pike Track - Non-Prod` pair. Decided 2026-09-16:
it belongs to a new **Field Services** domain — broader than `Fleet`,
matching existing field-worker tooling footprint already in the
tenant (`Fulcrum` SSO instances, `OFS AVD`, work-order apps). A new
`Field Services - Non-Prod` / `Field Services - Prod` subscription
pair will be created, and PikeTrack's resources migrate into it once
that pair exists. This pair becomes the home for future field-services
apps too, not just PikeTrack.

**This is designated the MVP pilot for the self-service platform.**
Rather than build golden paths (`E5` containerize, `E6` build/deploy,
`E7` database, `E8` app identity, `E14` Container Apps, `E15` GitHub
provisioning) in the abstract and hope they generalize, Field Services
is the first domain where app dev teams get real, working self-service
deployment capability — proving the platform against a live,
customer-facing workload (PikeTrack's API, already shared with an
external customer) rather than a synthetic test case.

**Real, unresolved dependency**: actually *creating* the new Field
Services subscription pair requires billing-scoped permission (EA
enrollment owner / MCA billing profile role) — separate from Global
Admin, and still unresolved per `GAPS.md` #13. Global Admin access
does not grant the ability to create a new subscription, no matter how
elevated.

**This is a one-time setup cost, not a permanent bottleneck.** The
correct pattern — and the one `docs/environment-strategy.md` already
described — is to delegate subscription-creator rights to the vending
pipeline's own **service principal**, once, rather than route every
future subscription request through a human with billing access.
Matches the 21+ existing GitHub Actions OIDC service principals already
in this tenant: a scoped automation identity, not a stored secret and
not a recurring manual step. Once delegated, `subscription-alias.bicep`
creates subscriptions on its own from then on — a PR-driven request,
not a ticket to a billing administrator. Field Services is blocked
until that one-time delegation happens; nothing *after* that should be.

### Sandbox and network isolation

Formalize the real `Sandbox` management group and its flat,
per-individual structure as-is — it already matches the intent
`docs/environment-strategy.md` described (network-isolated, not
RBAC-isolated). One real gap: sandbox network isolation today is
incidental (most sandbox subscriptions simply have no VNet yet), not
enforced at the hub. Hub non-peering to `Sandbox`-branch subscriptions
should be enforced structurally, not left as an accident of nobody
having built a network yet.

### Fix the real governance gaps found

- **Two subscriptions are ungoverned**: `RW - Sandbox` and
  `Azure DevTest subscription 1` sit directly under Tenant Root Group,
  outside every domain and outside `Sandbox` — no policy inheritance
  applies to them at all. These need a placement decision (most likely
  `RW - Sandbox` → `Sandbox`; `Azure DevTest subscription 1` needs
  investigation).
- **Policy assignment and hub-peering should happen automatically at
  vending time** (inherited from the management group), not manually
  per subscription. Two gaps block this, both already tracked:
  `GAPS.md` #19 (`modules/network` has no hub-spoke peering support at
  all) and `GAPS.md` #21 (none of Pike's five policy definitions are
  assigned anywhere yet).

## What this ADR does not decide

- Sandbox budget cap dollar amounts and budget-breach behavior
  (`GAPS.md` #14, #16) — needs Shannon's sign-off.
- Billing agreement type (EA vs. MCA) and who holds
  subscription-creator rights (`GAPS.md` #13) — directly blocks
  provisioning the new Field Services subscription pair, not just a
  future concern.
- AKS vs. Container Apps as default compute target — already decided
  separately (`GAPS.md` #20, `BACKLOG.md` E14); cross-referenced here.
- Whether Synapse Analytics (`GAPS.md` #28) needs landing-zone
  treatment under this hierarchy or stays a separate initiative.
- Disposition of the 5+3 uncategorized subscriptions sitting directly
  under `Pike Enterprises`/`Pike Root` — flagged, not resolved.

## Options Considered

### Option A: Adopt and extend the real existing hierarchy (recommended, above)

| Dimension | Assessment |
|---|---|
| Complexity | Low — the hierarchy already exists and mostly works; the work is filling real gaps, not building from scratch |
| Cost | Neutral — subscriptions are free; cost is in governance discipline (policy assignment, peering automation) |
| Scalability | High — already proven across 7+ real domains at 72-subscription scale |
| Compliance fit | Strong — subscription-level boundary per domain maps cleanly to SOC 1/2 scoping |
| Team familiarity | High — this is already how Pike operates; formalizing it, not introducing something new |

**Pros:** matches what's already real and working across the entire tenant, not just PikeTrack; the domain-grouping rule prevents future sprawl without disrupting what exists; resolves the original three-subscription ambiguity with hard evidence instead of a fresh design.
**Cons:** the ~8 existing per-app pairs (Fleet, KBase, etc.) are arguably more granular than the domain rule would produce today — not fixed by this ADR, a legitimate future cleanup question.

### Option B: One shared subscription per environment tier (all apps share one non-prod, one prod)

| Dimension | Assessment |
|---|---|
| Complexity | Lower short-term, higher long-term (RBAC/quota isolation recreated by hand at RG level) |
| Cost | Marginally lower subscription count; real quota-contention risk between apps |
| Scalability | Poor — subscription-level quotas shared across every domain |
| Compliance fit | Weak — resource-group-level reasoning instead of a clean subscription line |
| Team familiarity | Low — contradicts what's already running successfully |

**Cons:** directly contradicts the real, working pattern already proven across 7+ domains — adopting this would mean *undoing* something that already works, not formalizing it.

### Option C: No formal model — continue ad hoc

**Cons:** this is what produced the original three-subscription confusion and the two currently-ungoverned subscriptions; doesn't improve with scale.

## Trade-off Analysis

This is no longer a close call the way it was in the original draft.
Full discovery removed the guesswork: Option A isn't a proposal
competing against alternatives, it's a description of what's already
proven at scale, with two concrete rules (domain-grouping,
two-subscriptions-max) added to prevent the drift that produced both
the original ambiguity and the ~8 existing per-app pairs that are
arguably more granular than necessary. The only real open cost is
whether Pike invests in the automation (policy inheritance, hub-peering
support, subscription-creation rights) that makes new domain
provisioning as clean as the existing ones already are.

## Consequences

- **Easier**: new workload placement has a clear, two-step decision
  rule instead of ambiguity; the Field Services pilot gives the
  platform a real, customer-facing proving ground instead of a
  synthetic test case; sandbox model just needs formalizing, not
  redesigning.
- **Harder / new work required**: `modules/network` needs hub-spoke
  peering support (`GAPS.md` #19); Pike's policy definitions need
  actual assignment (`GAPS.md` #21); the Field Services subscription
  pair can't be created until billing-scoped subscription-creator
  rights are resolved (`GAPS.md` #13); the two orphaned subscriptions
  need a placement decision; PikeTrack's migration into Field Services
  is itself a real, sequenced piece of work, not a config change.
- **Revisit when**: the ~8 existing per-app pairs' fit against the
  domain-grouping rule is worth a deliberate look once Field Services
  proves the pattern — not urgent, but worth not forgetting.

## Action Items

1. [ ] Shannon: resolve billing agreement type (EA vs. MCA), then
   **delegate subscription-creator rights to the vending pipeline's
   service principal** (`GAPS.md` #13) — a one-time delegation, not a
   recurring approval. This directly blocks creating the Field Services
   subscription pair, and permanently unblocks self-service subscription
   creation for every domain after it.
2. [ ] Platform team: once billing rights resolve, create
   `Field Services - Non-Prod` and `Field Services - Prod`, placed
   under `Pike Enterprises` alongside the other domain branches.
3. [ ] Joel/engineering: sequence PikeTrack's migration into the new
   Field Services subscription pair once it exists.
4. [ ] Joel/engineering: use the Field Services pilot to validate
   `E5`/`E6`/`E7`/`E8`/`E14`/`E15` end-to-end against a real workload.
5. [ ] Shannon: sign off on per-individual sandbox default (formalizing
   existing practice, not choosing fresh) plus budget cap amounts and
   budget-breach behavior (`GAPS.md` #14–16).
6. [ ] Platform/identity team: place the two ungoverned subscriptions
   (`RW - Sandbox`, `Azure DevTest subscription 1`) under the correct
   branch.
7. [ ] Engineering: add hub-spoke peering support to `modules/network`
   (`GAPS.md` #19).
8. [ ] Engineering: assign Pike's policy definitions at the appropriate
   management-group scope (`GAPS.md` #21).
9. [ ] Confirm whether Synapse Analytics (`GAPS.md` #28) needs
   landing-zone treatment under this hierarchy or stays separate.

## Related

- `docs/environment-strategy.md` — original design this ADR now supersedes with real evidence
- `docs/rbac-design.md` — matching role-assignment cascade (naming convention not actually implemented — see `GAPS.md` #25)
- `docs/adr/0005-shared-nonprod-vnet-pattern.md` — Rule 3's full technical detail (real network shape, the on-prem fix, IaC ownership)
- `GAPS.md` — items 0, 13–17, 19–22, 25–28, 34, 58
- `BACKLOG.md` — E7 (subscription vending), E12 (Phase -1 discovery, now in progress), E13 (Shannon decisions), E14 (Container Apps module), E15 (GitHub provisioning)
