# Environment & Subscription Strategy

Extends `docs/rbac-design.md`'s management-group hierarchy with the actual
subscription strategy: how many, who gets one, and how sandboxes work.
Everything here lives under the single Pike tenant — that's normal, not a
compromise. A tenant scales to many subscriptions by design.

**Reconciled 2026-09-18 (Joel): the hierarchy and rule below were
written before real tenant discovery, and described a structure that
turned out not to exist.** `ADR-0001` already did the real discovery
(2026-09-16, full tenant read access) and made the actual decision —
this section now matches it instead of describing a parallel,
never-built model. See `ADR-0001` for the full audit and reasoning;
this doc restates the parts that affect subscription vending.

## The rule of thumb (corrected)

**The subscription boundary is the domain, not the app or the
environment tier — maximum two subscriptions per domain (Non-Prod and
Prod).** A domain is a coherent business capability area (`Fleet`,
`Business Applications`, `Field Services`), not a single application.
Dev/QA/UAT are resource groups *inside* the Non-Prod subscription, not
separate subscriptions — confirmed directly against PikeTrack's real
layout. This is validated at scale already: `Fleet`, `KBase`, `Units
Billing`, `Boomi`, `VZW Form3`, and `EDW` all follow exactly this
shape today, with zero exceptions found. The old "one subscription per
workload per environment" framing here was never actually true of this
tenant and is retired.

Trigger for a domain needing more than two subscriptions: an actual
Azure scale limit (RBAC assignment count, network peering count,
resource count) — not a size preference, and not "this app feels
important enough for its own subscription."

## The real management group hierarchy

Confirmed live 2026-09-18 via `az account management-group list` and
`az account management-group show --recurse` — this is what actually
exists today, not a target state:

```
Tenant Root Group
└─ Pike Root (mg-pikeroot)
   ├─ Pike Enterprises (mg-pikeenterprises)
   │    ├─ IT Innovations (mg-itinnovations)
   │    │    ├─ Enterprise Data Warehouse (mg-edw) — EDW - Prod/Non-Prod (+2 legacy variants)
   │    │    ├─ Boomi (mg-boomi) — Boomi - Prod/Non-Prod
   │    │    └─ Bot Team, Dynamics, Dotkonnekt Dev, Dotkonnekt UAT (direct subs)
   │    ├─ IT Infrastructure (mg-itinfrastructure)
   │    ├─ IT Security (mg-itsecurity)
   │    ├─ Business Applications (mg-businessapps) — Fleet, KBase, Units Billing,
   │    │    HCM Automations, Telecom File Automation, Pike Track - Non-prod, etc.
   │    ├─ IT Support (mg-itsupport)
   │    ├─ Telecom (mg-telecom) — Telecom Engineering, VZW Form3 - Prod/Non-Prod
   │    ├─ Transmission (mg-transmission)
   │    ├─ Engineering (mg-engineering)
   │    ├─ VDI (mg-rootvdi) → Vendor VDI (mg-vendorvdi)
   │    └─ 5 direct subs, uncategorized (Marketplace Procurement, Pike Electric, etc.)
   ├─ Sandbox (mg-sandbox) — flat, ~13 individual/team sandbox subscriptions,
   │    plus two sub-branches (R&D, SB IT Infrastructure)
   ├─ Shared Services (mg-sharedservices) — hub network + Identity subscriptions
   └─ 3 direct subs, uncategorized (Power Contracting, Lift and Shift Migration x2)
```

There is no `pike-platform`, `pike-landing-zones`, `pike-corp`, or
`pike-online` anywhere in the real tenant — those names never existed
outside this doc. The real structure is organized by
department/business function (a domain group directly under `Pike
Enterprises`, holding that domain's Non-Prod/Prod subscription pair),
not by environment tier. `Sandbox` is a sibling of `Pike Enterprises`
under `Pike Root`, which is the one part of the original diagram that
was already correct in spirit.

**New domains are created the same way**, per `ADR-0001` Rule 1: check
whether an existing domain group already fits before minting a new
one. Field Services is the first new domain created under this rule
(see `ADR-0001`'s worked example) — sibling to `Business Applications`,
`Engineering`, etc., directly under `Pike Enterprises`, holding
`Field Services - Non-Prod`/`Field Services - Prod` as its subscription
pair.

**Known live gap, not yet fixed**: as of 2026-09-18, neither Field
Services subscription is actually placed per this model — `Field
Services - Non-Prod` still sits under `Sandbox` (it's the renamed
former `Joel Schrock Non-Prod`, never re-platformed) and `Field
Services - Prod` sits under `Business Applications` rather than its
own domain group. Confirmed live via `az account management-group
entities list`; a placement fix (create an `mg-fieldservices` domain
group, move both subscriptions under it) is a real, pending action,
not done as part of this reconciliation.

## What makes a sandbox safe to hand out Owner on

**Isolation is network, not RBAC.** This is the core idea and it's worth
stating plainly: someone can be a full subscription Owner in their sandbox
and still be unable to reach production, because the network path doesn't
exist.

- No VNet peering from any sandbox subscription to the hub or to any
  landing-zone VNet. Enforced at the hub's peering configuration, not by
  policy in the sandbox (nothing in the sandbox should be trusted to
  self-enforce this).
- Policy assignment happens at the **subscription** level for sandboxes,
  not inherited from `Pike Root`/`Pike Enterprises` wholesale — lighter
  rule set, on purpose (see Microsoft CAF: "sandboxes have a less
  restrictive policy set").
- Mandatory tags still apply (cost tracking doesn't stop being useful just
  because it's a sandbox).
- Budget alert via Action Group (`modules/sandbox-budget-alert`,
  `GAPS.md` #14/#16), alert-only — nothing auto-disables or deletes
  resources. **Decided 2026-09-17 (Joel)**: early in rollout there's
  less concern about someone running up a large bill; as more people
  and teams onboard, the actual budget amounts and threshold
  aggressiveness are expected to tighten deliberately, not stay fixed.
  Confirmed 2026-09-17: zero budgets exist on any of the 12 real
  sandbox subscriptions today — this has never been wired up before.
  **Decided 2026-09-21 (Joel)**: **$200/month individual, $500/month
  team** are the real starting figures, not placeholders — the module
  still takes amount and thresholds as parameters so they can change
  without a template edit as adoption grows, matching the tightening
  expectation above. Applying these to the 12 existing sandboxes is a
  separate, not-yet-done backfill (`GAPS.md` #14).
- Owner role is a **standing** assignment to the requester (individual or
  team group) — not PIM-gated. The safety mechanism here is network
  isolation and budget, not an access review on every session.
- TTL tag set at creation (default 90 days) by `vend-subscription.yml`.
  **The decommission side is built and real-tested** (`golden-paths/
  sandbox-decommission`, 2026-09-20): a propose/execute workflow that
  verifies a subscription is actually under `Sandbox` (no override),
  shows a real resource inventory, and requires an exact display-name
  match before cancelling — this is the direct fix for "nobody
  remembers why this subscription exists." **Real gap found while
  building it**: none of the existing sandbox subscriptions actually
  have their `ExpiryDate`/`Owner` tags set (confirmed live) — the TTL
  convention was never backfilled onto sandboxes that predate
  `vend-subscription.yml`'s tagging step. Worth a one-time backfill,
  not done here.

## Per-individual vs. per-team — decided

**Decided 2026-09-17 (Joel): both, self-service, not either/or.**
Individuals and teams should both be able to create their own sandbox
through the same pipeline. Rationale: the goal is giving people a real
playground to build proficiency with Azure and cloud tooling
(individual), and giving teams a place to push on new ideas before
they're mature enough for a non-prod environment (team) — these are
two genuinely different needs, not two ways of meeting the same one.
This is consistent with real, existing practice (`GAPS.md` #25:
9 people already hold personal sandbox subscriptions today) rather
than a reversal of it — team sandboxes are a new, equally-supported
addition, not a replacement for what individuals already have.

## Subscription vending pipeline — what it does, end to end

This becomes one of the golden paths (see `golden-paths/new-service/SPEC.md`
— "new environment" was already flagged as a top candidate; this is what
it does under the hood):

1. Request comes in (portal, once it exists; in the meantime, a PR adding
   the domain's deployment units under `workloads/<domain>/`, per ADR-0007).
2. Pipeline calls the Azure subscription-creation API
   (`subscription-vending/subscription-alias.bicep`). **This needs a
   permission separate from tenant Global Admin**: Contributor (or the
   narrower "Azure subscription creator" billing role) on the target
   Invoice Section of Pike's billing account. **Corrected 2026-09-18
   (checked directly, not assumed)**: Pike's live billing account is a
   **Microsoft Customer Agreement**, not an Enterprise Agreement —
   the 2026-09-17 conclusion relied on `subscriptionPolicies.quotaId`
   (`EnterpriseAgreement_2014-09-01`), which turns out to be a legacy
   artifact preserved on subscriptions created before Pike's account
   moved to MCA, not a live indicator. Confirmed via the
   `Microsoft.Billing/billingAccounts` API directly (`agreementType:
   "MicrosoftCustomerAgreement"`, `hasReadAccess: true`). There is no
   Enrollment Account or `SubscriptionCreator` role under MCA — the
   billing hierarchy is Billing Account → Billing Profile → Invoice
   Section, and Pike's account has two Invoice Sections ("Pike
   Enterprises, LLC" and "Information Technology"). Joel's `-adm`
   account was granted Billing Account **Contributor** 2026-09-18,
   which cascades to both sections and is sufficient on its own —
   no further delegation needed. **Decided 2026-09-18 (Joel), against
   real precedent, not guessed**: "Information Technology" is the
   target Invoice Section — checked which section every existing
   subscription actually bills against, and all 12 sandbox
   subscriptions plus every IT/engineering-owned subscription already
   live there; the other section holds general business/vendor
   subscriptions only. See `GAPS.md` #13 for the resource ID.
3. New subscription is moved under the correct management group —
   `Sandbox` for sandbox types, or the target domain's group (e.g.
   `mg-fieldservices` once it exists, matching `ADR-0001` Rule 1/2) for
   a domain's Non-Prod/Prod pair — via `az account management-group
   subscription add`. There is no `pike-landing-zones` node to place
   anything under; see the real hierarchy above.
4. Baseline policy initiative assigned at the subscription (sandbox) or
   inherited from the domain management group (domain subscriptions).
5. Budget + Action Group configured.
6. RBAC: Owner (sandbox) or the environment-appropriate role from
   `docs/rbac-design.md` (domain subscription) assigned to the requesting
   group.
7. TTL tag set (sandbox only — a domain subscription is permanent);
   renewal/decommission automation picks it up from there.

## What's still open (added to GAPS.md too)

- ~~Which billing agreement Pike is on~~ — **corrected 2026-09-18**:
  Microsoft Customer Agreement, confirmed directly via the
  `Microsoft.Billing/billingAccounts` API, superseding the
  2026-09-17 EA conclusion (based on a legacy per-subscription
  `quotaId` field, not the account's live agreement type) —
  (`GAPS.md` #13). ~~Which of Pike's two Invoice Sections to bill
  against~~ — **decided 2026-09-18**: "Information Technology",
  confirmed against real subscription-to-section precedent
  (`GAPS.md` #13). Still open: granting the vending pipeline's
  automation identity Contributor on it, once that identity exists.
- ~~Sandbox budget cap amounts and threshold percentages~~ — **decided
  2026-09-21 (Joel)**: $200/month individual, $500/month team are the
  real figures now, not placeholders (`GAPS.md` #14) — expected to
  tighten deliberately as adoption grows, via the module's existing
  parameters, not a template edit. Still open: backfilling these onto
  the 12 pre-existing sandboxes that predate this decision.
- **Field Services management-group placement** — neither real
  subscription is under the domain group `ADR-0001` calls for. Needs:
  create `mg-fieldservices` under `Pike Enterprises`, move `Field
  Services - Non-Prod` out of `Sandbox` and `Field Services - Prod`
  out of `Business Applications` into it. A real infra change, not
  done as part of this reconciliation pass.
- **Neither Field Services subscription has this platform's own
  governance applied yet** — no tags, no policy assignment, no budget/
  Action Group on either one, confirmed live 2026-09-18. They weren't
  created through `vend-subscription.yml`; both are renamed/repurposed
  pre-existing subscriptions. Running the pipeline's post-creation
  governance job against their real subscription IDs would close this
  without needing the still-pending automation identity.
