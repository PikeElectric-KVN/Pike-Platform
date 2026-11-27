# Environment Standards & Implementation Approach — Vendor Call Briefing

**Prepared:** 2026-09-21, for Joel's call with Shannon's vendor on
environment standards across Dev/SIT/UAT/Prod and implementation
approach. This summarizes what Pike's own platform already has built
and real-tested, so the vendor's design can build on it rather than
propose a parallel model.

## One paragraph

Pike already has a working, real-tested infrastructure-as-code
platform (this repo) that defines subscription/environment structure,
policy baseline, RBAC, and self-service provisioning — not a proposal,
a running system with real Azure resources behind it. The environment
model below is **confirmed against live tenant data** (72 real
subscriptions audited), not designed from a blank slate. The most
useful thing this call can do is reconcile the vendor's Dev/SIT/UAT/
Prod framing against what's actually implemented, flagged explicitly
below — the terms don't map 1:1 the way a greenfield design would
assume.

## The environment model actually in use

**The subscription boundary is the domain (a business capability
area — Fleet, Business Applications, Field Services), not the
environment tier.** Confirmed against real, live examples already
running this way with zero exceptions found: `Fleet`, `KBase`, `Units
Billing`, `Boomi`, `VZW Form3`, `EDW`.

- **Maximum two subscriptions per domain**: `<Domain> - Non-Prod` and
  `<Domain> - Prod`.
- **Dev / QA / UAT are resource groups inside the Non-Prod
  subscription** — not separate subscriptions. This is the point most
  likely to need reconciling with the vendor's Dev/SIT/UAT/Prod
  framing: **where does "SIT" fit?** Nothing in this platform's real,
  audited tenant data currently uses that term — it's either a
  resource-group tier that needs adding alongside Dev/QA/UAT inside
  Non-Prod, or it's the vendor's name for a tier Pike already has
  under a different name. Worth pinning down explicitly on the call,
  not assumed.
- **Trigger for more than two subscriptions**: an actual Azure scale
  limit (RBAC assignment count, network peering count, resource
  count) — never a size preference or "this app feels important."

```
Tenant Root Group
└─ Pike Root
   ├─ Pike Enterprises
   │    ├─ Business Applications — Fleet, KBase, Units Billing, ...
   │    ├─ IT Innovations — EDW, Boomi
   │    ├─ Telecom — VZW Form3
   │    └─ (new domains created the same way, sibling groups)
   ├─ Sandbox — individual/team throwaway subscriptions
   └─ Shared Services — hub network, Identity
```

Full detail: [`docs/environment-strategy.md`](../docs/environment-strategy.md),
[`ADR-0001`](adr/0001-subscription-and-management-group-strategy.md).

## What isolates environments — and what doesn't

Worth stating plainly on the call, since it's a common point of
confusion: **isolation between environments is network, not RBAC.**
Someone can hold full Owner in a Non-Prod subscription and still be
structurally unable to reach Prod, because no network path exists
(no VNet peering from Non-Prod to Prod or the hub). Policy assignment
and budget alerting layer on top, but the hard boundary is the
network topology, not who has what role.

## What's actually built (real, not a proposal)

| Capability | Status |
|---|---|
| Subscription creation (bicep, MCA billing-scope aware) | Built, real-tested |
| Management-group placement automation | Built, real-tested |
| Policy baseline (two initiatives: baseline + sandbox) | Built, deployed |
| RBAC group pattern (`Azure - <scope> <Role>`, PIM-gated) | Confirmed as the real, working pattern (40 groups) |
| Budget alerting (subscription-scoped, alert-only) | Built, parameterized — starting figures still placeholders |
| **Sandbox decommission** (verify scope → dry-run inventory → exact-name-confirmed cancel) | Built and real-tested against live Azure this week |
| End-to-end lifecycle (create → place → grant → tag → decommission) | Real-tested against a live throwaway subscription, 2026-09-20 |

That last row is the most relevant to "implementation approach": this
isn't a diagram, it's a pipeline that was run against real Azure APIs
end to end, including the safety gates (exact-name confirmation before
any teardown, real resource inventory shown before deciding).

## Open items worth surfacing to the vendor directly

- **SIT terminology** (above) — needs a definite answer before their
  design and this platform's real tenant structure can be reconciled.
- **Field Services placement gap**: the one live domain that doesn't
  yet match this model — `Field Services - Non-Prod` still sits under
  `Sandbox` (never re-platformed from a personal sandbox), `Field
  Services - Prod` sits under `Business Applications` instead of its
  own domain group. A real, pending fix, not done yet.
- **Sandbox TTL backfill**: none of the 12 existing sandbox
  subscriptions have `ExpiryDate`/`Owner` tags set — the decommission
  tooling works today by subscription ID, but automatic "this is
  overdue" detection needs that backfill first.
- **Budget cap figures**: the module takes amount/threshold as
  parameters on purpose; actual numbers are still placeholders pending
  a decision as adoption grows.

## For the call

Good framing to open with: *"Here's the model we've already confirmed
against 72 real subscriptions and built working automation for —
let's map your Dev/SIT/UAT/Prod design onto this rather than starting
a second, parallel one."* The SIT question above is the one concrete
thing worth resolving in the room.
