# ADR-0007: Deployment Units and Change-Scoped CI

**Status:** Accepted and substantially implemented (corrected
2026-10-23 — this line had been stale since the decision was actually
made; verified against the real repo state, not assumed). Phases 1-3
of "Migration" below are done: `ci/units/` (schema, validator,
`affected-units.sh`) is the live model enforced on every PR,
`environments/` is gone, `targets.json` is retired, and
`workloads/`-scoped deploy-on-merge is how every unit in this repo
ships today. Phase 4 (subscription units, adoption mode) is in
progress — most known subscriptions are onboarded, but `domains.json`
generation (Open decision 4 below) is still outstanding. Phases 5
(`landing-zone/`) and 6 (tag remediation) haven't started —
`landing-zone/` is still empty. See "Open decisions" for the one item
that's genuinely unresolved.
**Date:** 2026-09-26
**Deciders:** Joel Schrock; platform-leads (CODEOWNERS)
**Related:** ADR-0001 (two subscriptions per domain), ADR-0006 (Bicep
brownfield safety model), `ci/what-if-gate/`
(PikeElectric/pike-platform#69), `ai-dev-factory/orchestrator/bicep-impact.sh`,
`golden-paths/new-service/domains.json`, `GAPS.md` #61/#62

## Context

This repo is about to go from managing a handful of deployments to
managing the existing tenant: 72 subscriptions under 21 management groups
(ADR-0001), adopted incrementally under ADR-0006's zero-diff rule. Both
platform engineers and the AI Development Factory will be changing it.

Today's layout doesn't scale to that:

- **`environments/` mixes two models.** `environments/{dev,staging,prod}/`
  is the environment-tier split ADR-0001 rejected;
  `environments/acme-services/` is the domain-based model it adopted. There
  is no place for subscription-level, management-group-level or
  tenant-level code at all (`landing-zone/` is empty).
- **CI is hand-wired.** `iac-ci`'s what-if gate previews exactly the
  targets listed in `ci/what-if-gate/targets.json` (one today). Every new
  deployment means editing CI config. Nothing works out which deployments
  a given change actually affects.
- **Nothing deploys on merge.** Deploys are manual or per-golden-path
  (`database-request.yml`, `build-deploy-*.yml`). A draft `iac-deploy.yml`
  exists but isn't merged, and it hardcodes one step per environment.
- **Subscription facts live in a golden-path file.**
  `golden-paths/new-service/domains.json` is effectively the
  domain→subscription registry, but it's owned by one golden path and
  covers one domain.
- **No blast-radius boundary.** Nothing in the layout says "this change
  can only affect Fleet Non-Prod." For the AI factory especially, the
  repo layout is the agent's working scope, and today that scope is
  "everything."

The question: **how do we organize the repo so a developer or an agent can
change one existing subscription, or add a new one, and have CI test and
deploy only that, not the whole tenant?**

## Decision

### 1. The deployment unit

A **deployment unit** is a folder containing:

- `unit.json`: a manifest (schema below)
- exactly one `main.bicepparam`, whose `using` line points at a module in
  `modules/` (or at a local `main.bicep` that composes modules)

One unit = **one deployment at one scope = one Deployment Stack**
(ADR-0006 Decision 4). The folder is the boundary for review, preview,
deploy, ownership and blast radius. Units don't nest: a folder is either a
unit or a grouping folder, never both.

### 2. Layout

```
landing-zone/                                  # platform-leads only
  management-groups/                 unit      # tenant scope: the 21-MG tree (ADR-0001)
  policy-assignments/<mg-slug>/      unit      # managementGroup scope
  rbac/<mg-slug>/                    unit      # MG-scope PIM-group role assignments

subscription-vending/                          # platform-leads only
  subscription-alias.bicep                     # (exists) the vending module
  subscriptions/<sub-slug>/          unit      # one per subscription: alias, MG placement,
                                               #   budget, mandatory tags, diagnostics

connectivity/
  hub/                               unit      # hub network (Shared Services subscription)

workloads/                                     # platform-owned shared infra per domain
  <domain>/                                    # one unit per resource group (decision 3)
    nonprod/
      rg-<domain>-shared/            unit      # e.g. ADR-0005 shared VNet, registry
      rg-<domain>-dev/               unit      # target model for NEW subscriptions:
      rg-<domain>-qa/                unit      #   dev/qa/uat as RGs in Non-Prod
      rg-<domain>-uat/               unit
    prod/
      rg-<domain>-.../               unit
  <legacy-domain>/
    nonprod/
      <whatever-rg-exists-today>/    unit      # existing subscriptions: mirrored as-is

modules/        # reusable, versioned, tested. Not units.
policies/       # definitions + fixtures. Not units (assignments are, above).
```

**Existing subscriptions are codified as they are, not restructured.**
Decided 2026-09-26 (Joel). The target model, for **new** subscriptions,
is a Non-Prod subscription containing dev, qa and uat (ADR-0001), plus
Prod. An existing subscription that doesn't follow that shape today keeps
its shape: its unit folders mirror its real structure, and adoption
(ADR-0006, zero diff) never renames, moves or reorganizes live resources.
Bringing a legacy subscription into the target shape is a separate,
explicit per-domain migration decision, never a side effect of codifying
it.

**Granularity: one unit per resource group.** Decided 2026-09-26 (Joel).
Each subscription also has one subscription-scope unit under
`subscription-vending/subscriptions/`. This is the only granularity that
fits the rule above without special cases: whatever RGs a legacy
subscription has become its units, while new subscriptions naturally get
shared/dev/qa/uat units. See decision 3 for the options considered.
Consequences:

- **Resource groups themselves are declared by the subscription unit**
  (name, location, mandatory tags), since an RG can only be created by a
  subscription-scope deployment. Each RG unit declares the RG's
  *contents* and lists the subscription unit in `dependsOn`.
- **An RG with several components gets a local `main.bicep`** in its unit
  folder that composes the modules it needs (§1), with one
  `main.bicepparam`. Per-tier units (dev/qa/uat) can share one template
  with a different `main.bicepparam` each, which is how promotion works.
- **Every resource belongs to exactly one unit**, the one for the RG it
  lives in. A CI check fails if two units target the same RG.
- **A large legacy RG is one large unit at first.** Splitting it into
  smaller RGs later is a normal, reviewed change once it's under code,
  and it's never a prerequisite for adoption.

**What does *not* go in `workloads/`:** app-owned resources (a team's
Container App revision, its database, its app identity) stay in the golden
paths and app repos (`AGENTS.md` §2). `workloads/` holds the
**platform-owned, shared-per-domain** layer that those golden paths deploy
onto. This keeps the platform repo from turning into a monolith that owns
every app.

### 3. `unit.json`

```json
{
  "name": "acme-services-nonprod-network",
  "scope": "resourceGroup",
  "subscriptionId": "<guid>",
  "resourceGroup": "rg-acme-services-network-nonprod",
  "location": "eastus2",
  "mode": "adoption",
  "stack": { "actionOnUnmanage": "detachAll", "denySettingsMode": "none" },
  "stage": "nonprod",
  "dependsOn": ["acme-services-nonprod-subscription"]
}
```

- `scope`: `tenant | managementGroup | subscription | resourceGroup`, plus
  the matching `managementGroupId` / `subscriptionId` / `resourceGroup`.
  `location` is required for non-RG scopes.
- `mode`: `adoption | managed`. This is the same meaning as the what-if
  gate's modes, and `unit.json` **replaces `ci/what-if-gate/targets.json`**.
- `stack`: ADR-0006 defaults (`detachAll`; deny settings off until a unit is
  `managed` and has a break-glass exclusion agreed).
- `stage`: `nonprod | prod | global`, which drives promotion order (§5).
- `dependsOn`: other unit names that must deploy first (the subscription
  before anything inside it). Must be acyclic; CI rejects cycles.

A test validates every `unit.json` against a JSON Schema checked into
`ci/units/unit.schema.json`: required fields, a unique `name`, `using`
resolving to a real module, no nesting, and no two units targeting the
same resource group.

**`unit.json` becomes the source of truth for subscription facts.**
`golden-paths/new-service/domains.json` is regenerated from the units by a
script, with a CI consistency test, so the `new-service` golden path keeps
its current input contract unchanged (`AGENTS.md` §5: no silent break for
existing consumers).

### 4. Change-scoped CI: computing the affected units

On every PR, a new `ci/units/affected-units.sh` computes:

```
affected = units whose folder contains a changed file
         ∪ units whose main.bicepparam `using` target, followed transitively
           through `module` references, includes a changed .bicep file
         ∪ units whose `dependsOn` includes a unit whose unit.json changed its scope/IDs
```

The module-consumer walk is exactly what
`ai-dev-factory/orchestrator/bicep-impact.sh` already does (static read of
`using` / `module` references, no compiler, bash 3.2-safe). It moves to
`ci/units/` as the shared implementation, and the factory calls the same
script, so "what does my change affect" has one answer for humans, agents
and CI.

**Global triggers** (`bicepconfig.json`, the gate's own code and
`noise.json`, unit discovery and validation including `unit.schema.json`)
mark **every** unit affected for lint, PSRule and what-if, but never for
deploy.

*Amended 2026-10-30: a trigger is global only if it can change a unit's
what-if output or verdict.* `ps-rule.yaml` became a **static trigger**:
every unit is re-checked by PSRule (and listed in the report), but none
is previewed, since PSRule configuration can't change what Azure would
do. Docs, Pester tests and fixtures under `ci/`, the scaffold-adoption
scripts and the deploy-plan scripts are not triggers at all. Why: PR #259
changed one PSRule waiver and two MDM units; the gate previewed all 617
units for 56 minutes and was blocked by unrelated portal drift in an EDW
unit. Drift across the estate is ADR-0010's scheduled job, not something
an unrelated PR should be gated on. The same change replaced the gate's
fixed batches with a rolling window, so the full previews that remain
(a few a week, mostly `noise.json` edits) take ~12 minutes instead of ~55.
SOC note: this narrows what a PR previews, not what deploys. Every unit a
PR can deploy is still previewed before merge and re-checked before
deploy (§5). **Caveat:** ADR-0010's scheduled drift run is still off
(`DRIFT_DETECT_ENABLED`, waiting on the `id-iac-plan-main` identity), so
until it is on, estate-wide drift surfaces only when a PR touches the
unit or a global change previews everything, a little less often than
before this amendment.

**Wide blast radius is surfaced, not hidden.** If a PR affects more than
a threshold of units (start at 10) or any `landing-zone/` unit, CI adds a
`wide-blast-radius` label and the PR comment lists every affected unit.
Branch protection plus CODEOWNERS then require platform-leads review.

`iac-ci` runs lint, PSRule and the what-if gate as a **matrix over affected
units**. A PR touching only `workloads/fleet/nonprod/network/` previews
exactly one deployment.

### 5. Deploy on merge

A new `iac-deploy.yml` (replacing the draft):

1. Recomputes affected units for the merge commit.
2. Orders them topologically by `dependsOn`, then by layer: `landing-zone/`
   → `subscription-vending/` → `connectivity/` → `workloads/`.
3. Deploys `nonprod` and `global` units first. `prod` units wait on a
   GitHub environment with required reviewers.
4. **Re-runs the what-if gate for each unit immediately before deploying
   it.** If the result is blocked (live state drifted since the PR was
   reviewed), that unit stops and is not deployed. What gets deployed is
   what was reviewed, or nothing.
5. Deploys via `az stack <scope> create` with the unit's `stack` settings.
   Never `az deployment ... create --mode Complete` (ADR-0006).

Adding a new subscription = adding one `subscription-vending/subscriptions/
<slug>/` folder (plus its `workloads/<domain>/` folders). CI previews and
deploys only those.

### 6. Ownership

CODEOWNERS is set per layer and per domain:

| Path | Owners |
|---|---|
| `landing-zone/`, `subscription-vending/`, `connectivity/` | platform-leads |
| `workloads/<domain>/` | platform-engineering, plus that domain's team once known |
| `ci/units/`, `ci/what-if-gate/` | platform-leads |

### 7. The AI Development Factory

- **The unit folder is the agent's scope.** A factory request resolves to
  a set of unit folders, and the factory's PR should touch only those
  (plus any new module). A factory PR that touches `landing-zone/`,
  `subscription-vending/` or `connectivity/` is an escalation per
  `AGENTS.md` §7, not something the factory proceeds on.
- **"New domain" becomes scaffolding.** Two subscription units plus the
  standard `workloads/<domain>/{nonprod,prod}/` units, generated from a
  template, with `mode: managed` for new resources.
- **Adopting an existing subscription** is also scaffolding: generate the
  unit folders from the Resource Graph inventory with `mode: adoption`,
  then iterate until the gate shows zero diff. Mechanical work, well suited
  to an agent, and fully bounded by the gate.

**Adoption-mode units never deploy.** An `adoption` unit exists to prove the
code matches live; deploying it would take ownership of live resources. The
deploy planner skips them with that reason, and a unit only becomes
deployable when it is switched to `mode: managed` in its own reviewed PR.

### 8. Brownfield tagging exception (adoption only)

**Decided 2026-09-26 (Joel).** `AGENTS.md` §3 requires the mandatory tag set
(`CostCenter`, `Environment`, `Owner`, `Application`) on every resource, and
the repo's modules enforce it. Existing resources mostly don't have it: 64%
of resource groups have no tags at all, and the rest use inconsistent
spellings (`GAPS.md` #22). Adoption requires zero diff against live
(ADR-0006), so enforcing the tags at adoption would block almost every
existing resource from ever being codified.

**The exception:**

1. **Adopting:** a unit in `mode: adoption` declares each resource's tags
   **exactly as they are live**, even if they're missing, misspelled or
   inconsistent. Codifying something never changes it. Repo modules that
   build the mandatory tag set get an optional parameter to supply tags
   as-is, added module by module as adoption needs them. Unit-local
   templates may also use AVM modules directly.
2. **Remediating, later (Phase 6):** once everything is in code, a
   separate, reviewed tag-remediation pass adds the mandatory tags. It
   **merges** with existing tags (`union(existingTags, mandatoryTags)`,
   ADR-0006) rather than overwriting, one unit (or one domain) per PR, in
   managed mode.

**Limits:**
- **New resources are not covered.** Anything the repo creates, and any
  resource added to an adopted unit, gets the mandatory tags from day one.
- **It covers adopted resources only**, until their unit is remediated. A
  remediated unit loses the exception.
- **Policy guardrail:** `policies/require-tags.json` defaults to **Deny**.
  Wherever `pike-domain-baseline` is assigned over adopted subscriptions,
  `require-tags` must use **Audit** until those subscriptions are
  remediated. Otherwise Azure rejects the adopted units' own deploys. The
  Audit results double as the remediation worklist. This matches
  `docs/day-one-bootstrap.md`'s existing "Audit first" plan.
- **Measure remediation** by the four mandatory keys in their exact
  PascalCase form. Exclude auto-generated tag keys (`aca-managed-env-id`,
  `hidden-link:*` and similar, `GAPS.md` #22).

The AI factory and reviewers should treat an untagged resource in an
adoption-mode unit as expected, not as a bug. An untagged *new* resource is
still a bug.

**PSRule findings on adoption units: reported, not enforced.** Decided
2026-09-28 (Joel), for the same reason. The first adopted units (Field
Services - Non-Prod) raised 44 PSRule findings: tags, Key Vault firewall and
logging, Container Apps ingress and replicas, subnets without NSGs. Those
are the **live** estate's posture, and adoption can't fix them without
changing live infrastructure. `iac-ci`'s security-scan therefore still runs
PSRule on adoption-mode units, but posts their findings to the job summary
as that unit's remediation list instead of failing. A unit is fully
enforced once it switches to `mode: managed`. Modules, managed units and
planned units are always enforced. Fixing the findings is part of the same
post-adoption remediation pass as tagging (Phase 6).

## Migration

Each phase is its own PR, with its own tests (`AGENTS.md` §4).

1. **Unit tooling, no moves.** Add `ci/units/` (schema, validator,
   `affected-units.sh` promoted from `bicep-impact.sh`) with Pester tests.
   Point the what-if gate at `unit.json` discovery instead of
   `targets.json`.
2. **Move existing param files into units.** Done in two PRs
   (PikeElectric/pike-platform#73, #74):
   - **2a, first:** the Tier 1 auto-merge classifier learns the unit
     layout. Its defense-in-depth check keyed on the `environments/prod/`
     path, which a prod unit's param file would otherwise have silently
     lost.
   - **2b:** `environments/dev/network.bicepparam` →
     `workloads/field-services/nonprod/rg-pike-dev-sandbox/` (active; the
     RG lives in Field Services - Non-Prod, so it's filed under that
     domain). acme-services → three units on the target model
     (`rg-acme-services-shared`, `-dev`, `-qa`), with **`"status":
     "planned"`**, because its subscription hasn't been vended. Planned
     units omit `subscriptionId`, are still linted and PSRule-scanned, and
     are skipped by the what-if gate and deploys (decided 2026-09-26,
     Joel). `environments/{staging,prod}/` are archived as legacy-layout
     classifier fixtures (resolved decision 2). `targets.json` is retired,
     `environments/` is removed, and CI fails if it reappears. PSRule and
     lint now use unit discovery. The AI factory's prompts write planned
     units instead of `environments/<domain>/`.
3. **Deploy on merge** (§5) for `workloads/` only, with stacks in `detachAll`
   mode.
4. **Subscription units, adoption mode.** Start with the subscriptions
   already known in this repo (Field Services Non-Prod/Prod, PikeTrack
   Non-prod), then work through the rest by management group.
   `domains.json` switches to generated.
5. **`landing-zone/`**: the management group tree first (small, high
   value), then policy assignments and MG-scope RBAC. Each needs its own
   what-if identity at MG/tenant scope (open decision).
6. **Tag remediation** (§8), after the tenant is in code: add the mandatory
   tags unit by unit in managed mode, merging with existing tags. Then flip
   `require-tags` from Audit to Deny for each management group whose
   subscriptions are fully remediated.

## Options Considered

### A. Scale the current layout: environment folders, hand-listed CI targets (rejected)

Every change previews and deploys every listed target. Cost and review
noise grow with the tenant, a Fleet change can fail on an unrelated PikeTrack
drift, and there's no blast-radius boundary for agents. It also keeps the
environment-tier model that ADR-0001 rejected.

### B. Unit folders plus change-scoped CI (chosen)

Blast radius, review scope and CI cost all scale with the size of the
change, not the size of the tenant. The cost is up-front tooling (the unit
schema, affected-unit computation, a matrix deploy) and discipline about
`dependsOn`.

### C. Repo per domain or per subscription (rejected for now)

The strongest possible isolation, but modules would have to be published
and version-pinned across dozens of repos. Cross-cutting changes (a tag
standard, a policy assignment) become dozens of PRs, and the factory would
work across many repos. Revisit if a domain team needs to fully own its
platform layer with its own release cadence. The unit layout makes that
split mechanical later: a unit folder moves as-is.

### D. Adopt the Azure Landing Zones Bicep accelerator wholesale (rejected)

Its scope-mirrored layout informed §2, but it brings its own opinionated
MG hierarchy and policy set. Pike already has a working hierarchy that
ADR-0001 chose to extend, not replace. Borrow the structure, not the
content.

## Consequences

- Adding or changing a subscription or domain is a small, local PR whose
  CI cost and review burden scale with the change.
- Module changes correctly fan out to every consumer. A widely used module
  PR will be expensive and loud by design (`wide-blast-radius`).
- The what-if gate's coverage grows with each unit added, but only as far
  as CI's identities can reach (`GAPS.md` #62). Coverage and identity scope
  are coupled, which is why identity is the first open decision.
- `environments/` goes away, and every path reference to it has to move in
  the Phase 2 PR (iac-ci PSRule scan, docs, factory prompts).
- The factory gets a precise, enforceable working scope, and its
  "new domain" and "adopt subscription" flows become template scaffolding.

## Compliance note (SOC 1 / SOC 2)

Per-unit stacks, per-unit previews and deploy-time what-if re-checks give a
precise record of what each change touched and proof that what was
deployed matches what was approved. Prod units deploy only after a GitHub
environment approval. The identity model (open decision 1) is the part
auditors will focus on and should be decided before Phase 3.

## Open decisions (need answers before the related phase)

1. ~~**CI/deploy identity split.**~~ **Resolved 2026-09-26 by ADR-0008**
   (accepted by Joel): one identity per layer × stage × purpose (plan or
   deploy), each a UAMI federated to a GitHub environment. Workload deploy
   identities get Contributor only on each unit's RG, granted by the
   subscription unit that creates it. Plan identities are read-only
   (Reader + a custom What-If Operator role). See
   `docs/adr/0008-pipeline-identity-model.md`.
2. ~~**`environments/{staging,prod}/network.bicepparam`**~~. **Resolved
   2026-09-26 (Joel):** Pike's tiers are dev/qa/uat inside a Non-Prod
   subscription, plus Prod. There's no staging tier. Both files describe
   an example `checkout` workload referenced only by the unmerged draft
   `iac-deploy.yml`, so they're archived in Phase 2.
3. ~~**Unit granularity.**~~ **Resolved 2026-09-26 (Joel): B, one unit per
   resource group** (see §2 for the consequences). Options considered,
   using acme-services Non-Prod as the example:

   | | A. Per component (`network/`, `registry/`, `container-apps-dev/`) | **B. Per resource group (chosen)** (`rg-…-shared/`, `rg-…-dev/`, `rg-…-qa/`, `rg-…-uat/`) | C. Per subscription (one composed `main.bicep`) |
   |---|---|---|---|
   | A dev change can affect | That component | Only dev | All of Non-Prod |
   | Existing subs as they are | Awkward: splits live RGs into components | Natural: one unit per existing RG, any shape | Easy, but one huge unit |
   | dev/qa/uat model | Indirect | Direct: one unit per tier | Tiers not separable |
   | Promotion dev → qa → uat | Per component | Same template, per-tier params | Hard to promote one tier at a time |
   | Unit count across the tenant | Highest | Moderate (~618 RGs today, fewer after cleanup) | Lowest (~72) |
   | Deny settings / locks | Per component | Per RG (Azure's natural scope) | Whole subscription |
   | Preview size and noise | Smallest | Medium | Largest |

   Accepted trade-off: a large legacy RG becomes one large unit. It can be split
   later as a normal change once it's under code; splitting isn't a
   prerequisite for adoption.
4. **`domains.json` (before Phase 4).** Confirm it becomes generated from
   `unit.json`, rather than staying hand-maintained alongside it.
