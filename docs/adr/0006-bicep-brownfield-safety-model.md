# ADR-0006: Bicep Brownfield Safety Model (Stay on Bicep, Close the Gap with Guardrails)

**Status:** Proposed
**Date:** 2026-09-26
**Deciders:** Joel Schrock; platform-leads (CODEOWNERS)
**Related:** `AGENTS.md` §3 (Bicep + AVM only), `ci/what-if-gate/`
(PikeElectric/pike-platform#69), `GAPS.md` #61/#62, ADR-0007 (deployment
units and change-scoped CI; planned)

## Context

Pike is moving from building new platform pieces to **bringing the
existing tenant under this repo**: 72 subscriptions, 21 management groups,
618 resource groups, 99 VNets, almost all created by hand in the portal
(ADR-0001, `GAPS.md` #0/#22). From here on, this repo will increasingly
change resources that already exist and hold live configuration, not
create new ones.

That raises a question we have to answer explicitly: **does Bicep have what
we need to take over existing resources safely, or should we move to
Terraform, which does?**

### How the two tools differ on existing resources

| Concern | Terraform | Bicep / ARM |
|---|---|---|
| Record of what's managed | State file | None. Azure itself is the only record |
| Adopting an existing resource | `terraform import` / `import {}` blocks | None needed. Declaring and deploying it adopts it on the spot |
| Preview | `plan`, compared against state plus a refresh | `what-if`: comparable, noisier, and **advisory unless something enforces it** |
| Leave unmanaged attributes alone | `lifecycle { ignore_changes }` | **No equivalent** |
| Prevent destroy | `prevent_destroy` | Deployment Stacks deny settings, resource locks |

### The specific risk

Each Bicep deploy is a **full PUT** of every declared resource. A property
that's set on the live resource but missing from the template is sent as
empty or default, so **it gets removed**. The usual casualties:

- VNet subnets declared outside the VNet resource
- App Service `appsettings`, which are replaced wholesale
- Key Vault access policies, NSG rules, route tables, firewall rules
- Tags

When the pipeline creates the resource, template and live state match by
construction, so this rarely bites. When the resource was **built by hand
years ago**, it's the default outcome of a first deploy. Until
PikeElectric/pike-platform#69, `iac-ci`'s what-if job only printed its plan,
so nothing stood between a merged PR and a silently reset production
resource.

## Decision

**Stay on Bicep + AVM (`AGENTS.md` §3 unchanged). Close the adoption gap
with enforced guardrails, not a tool change.** Specifically:

1. **What-if is a blocking gate** (`ci/what-if-gate/`, #69). Every IaC PR is
   previewed, and the PR is blocked on:
   - `what-if-error`: the plan couldn't be produced. Not overridable.
   - `resource-delete`
   - `property-removal`, including array elements
   - `adoption-drift` (see 2)
   - `unverifiable`, in adoption mode

   Intentional exceptions go through a visible, reviewer-applied
   `what-if:allow-<rule>` PR label. Known what-if false positives are
   suppressed only through `noise.json`, where every entry needs a reason
   and the file is CODEOWNERS-protected.
2. **Zero-diff adoption rule (our `terraform import`).** A resource being
   codified for the first time is listed as `adoption` mode. The PR can't
   merge until what-if shows **no property changes** against live. Only
   after the first clean deploy does it move to `managed` mode, in its own
   PR. This forces the code to describe reality before it's allowed to
   change reality.
3. **Module patterns for the known reset hazards.** Modules that wrap the
   resources listed above must:
   - declare list-shaped children (subnets, rules, settings) explicitly and
     in full;
   - where a property is deliberately not managed, read the live value from
     an `existing` reference and pass it back through. That's the closest
     Bicep gets to `ignore_changes`, and it must be commented in the module;
   - merge tags (`union(existing.tags, required)`) rather than overwrite
     them. This also lets the mandatory tag set (`AGENTS.md` §3) be added
     to the 64% of RGs with no tags without wiping whatever tags exist.
4. **Deployment Stacks as the managed-resource record.** Each deployable
   unit (a subscription's foundation, a workload RG; see ADR-0007) deploys
   as a stack:
   - `actionOnUnmanage: detachAll` by default, so removing a resource from
     code never deletes it. `deleteResources` is a later, per-unit opt-in once the
     code is trusted.
   - `denySettingsMode: denyWriteAndDelete` on units in `managed` mode,
     with a documented break-glass exclusion (the existing `Azure - <scope>
     <Role>` PIM groups; the exact principals are an RBAC decision for
     platform-leads).
5. **Never `--mode Complete`.** It deletes everything in the RG not in the
   template. Stacks with `detachAll` replace it.
6. **Nightly drift detection.** The same what-if gate runs on a schedule
   against every `managed` unit. Any diff means a change made outside the
   pipeline. It opens an issue and doesn't block anything, and it's the
   change-control evidence SOC 1/SOC 2 auditors look for.
7. **Break-glass path.** An emergency portal change is allowed (deny
   settings exempt the PIM break-glass group), but it must be written back
   into code within an agreed window. The nightly drift job is how an
   un-written-back change gets noticed.

Items 1 and 2 ship in #69. Items 3 to 7 are follow-ups (see Action Items).

## Options Considered

### A. Stay on Bicep with enforced guardrails (chosen)

- **Pro:** No state file. For a SOC 1 / SOC 2 environment that removes an
  entire class of sensitive infrastructure: state can hold secrets and
  needs locking, backup, access control and audit.
- **Pro:** Day-zero support for new Azure APIs, so there's no provider lag.
- **Pro:** No rewrite. Existing modules, tests, PSRule config, golden-path
  workflows and the AI Development Factory's `bicep-impact.sh` all stay
  valid.
- **Pro:** The `existing` keyword makes partial adoption easy: code can
  reference a hand-built resource without owning it.
- **Con:** No `ignore_changes`. The workaround (read from `existing`, pass
  through) is more verbose and has to be applied deliberately.
- **Con:** What-if has more false positives than `terraform plan`, so
  `noise.json` will need curating, and that curation is a place a real diff
  could get hidden (mitigated by the required reason plus CODEOWNERS).

### B. Switch to Terraform (azurerm / azapi)

- **Pro:** More mature brownfield tooling: `import {}` blocks,
  `aztfexport`, `ignore_changes`, `prevent_destroy`, a more precise `plan`.
- **Con:** Reverses `AGENTS.md` §3. Every module, test harness, workflow
  and golden path would need rewriting mid-rollout.
- **Con:** Introduces state as SOC-relevant infrastructure (storage,
  locking, secret exposure, access reviews).
- **Con:** azurerm lags new Azure features. azapi closes that gap but gives
  up most of the typed-provider ergonomics that justified the switch.
- **Con:** Doesn't remove the underlying hazard. azurerm has its own
  inline-vs-separate child resource traps (for example inline subnets), and
  an unreviewed `apply` is just as destructive as an unreviewed Bicep
  deploy. The protection comes from an enforced plan review in either
  tool.

### C. Hybrid (Terraform for adoption, Bicep for new work)

- **Con:** Two IaC toolchains, two review models and two sets of agent
  instructions, which is exactly the fragmentation `AGENTS.md` §3 exists to
  prevent. It would also make the AI Development Factory reason across two
  languages for the same resources. Rejected.

## Trade-off Analysis

Terraform's advantage for brownfield work is real but narrow: better
*tools* for making code match reality. The actual risk is deploying
code that **doesn't** match reality without anyone noticing, and that's
closed by an enforced preview plus a zero-diff adoption rule, which works
the same way in either tool. Given that, the cost of switching (a rewrite,
state as audited infrastructure, provider lag) buys much less safety than
it seems to. What we give up by staying is convenience: `ignore_changes`
becomes a module pattern instead of a keyword.

**Revisit if:** the zero-diff rule proves unworkable in practice for a
significant class of resources (for example, what-if noise that
`noise.json` can't contain without hiding real diffs), or Azure deprecates
what-if or Deployment Stacks.

## Consequences

- Codifying an existing resource is a **two-PR process**: adopt (zero
  diff, `adoption` mode), then manage (`managed` mode, changes allowed).
  That's slower per resource, deliberately.
- Some PRs will hit the gate for legitimate reasons (intentional subnet
  removal, decommissioning). The override label makes that a visible,
  reviewed decision rather than friction to route around.
- The gate is only as good as its coverage: today only
  `rg-pike-dev-sandbox` is previewed (`GAPS.md` #62). Scaling coverage
  depends on ADR-0007's per-unit layout and per-scope what-if access, and
  each scope grant is an RBAC decision.
- The AI Development Factory inherits the same guardrails with no special
  path (`AGENTS.md` §6: no fast lane for AI-generated code). A factory PR
  that would remove a live property is blocked exactly like a human's.

## Compliance note (SOC 1 / SOC 2)

This strengthens change management rather than adding process: every IaC
change has a reviewed, blocking plan; every exception is a labelled,
attributable decision on the PR; nightly drift detection produces evidence
that production matches what was approved. No identity or RBAC scope
changes are made by this ADR itself.

## Action Items

1. [ ] Merge #69 (what-if gate) and make `iac-ci / what-if` a **required
       status check** on `main` (human repo-settings change).
2. [ ] ADR-0007: deployment units (one folder per subscription / workload
       unit), change-scoped CI (affected units computed from changed paths
       plus `bicep-impact.sh`-style module consumers), per-unit Deployment
       Stacks. Touches `landing-zone/` and `subscription-vending/`, so it
       needs explicit sign-off per `CLAUDE.md`.
3. [ ] Module audit for the reset hazards in Decision 3 (`modules/network`,
       `modules/hub-network`, `modules/key-vault`, `modules/container-apps`
       first) with a Pester test per hazard.
4. [ ] Scheduled drift workflow (Decision 6), reusing `run-gate.sh`.
5. [ ] Deployment Stacks rollout plan (Decision 4), including which
       principals get deny-settings exclusions (platform-leads decision).
6. [ ] First real `adoption`-mode target. Capture its raw what-if as a
       fixture (`GAPS.md` #62).
