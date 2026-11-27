# ADR-0002: Compute Target Selection — Container Apps Default, Explicit AKS Escalation Criteria

**Status:** Proposed
**Date:** 2026-09-16
**Deciders:** Joel Schrock (Senior Manager, IT Applications); Platform Engineering team (owns whether an escalation request is approved)

## Context

`GAPS.md` #20 already decided (2026-09-12) that Azure Container Apps is
the default self-service compute target, with AKS (`modules/aks`) as a
validated escalation path — not the default assumption. `BACKLOG.md`
`E14` has since built and fully validated `modules/container-apps`
(real `what-if` tested, zero errors).

Since then, team feedback has surfaced genuine interest in exploring
AKS more than Container Apps. That's worth taking seriously — but it's
also worth being explicit about what leaning into AKS actually costs
Pike *right now*, so the decision is made on real tradeoffs, not
familiarity alone.

### What actually leaning into AKS costs today, concretely

- **The GitOps/progressive-delivery layer doesn't exist yet**
  (`GAPS.md` #9) — no ArgoCD/Flux, no Argo Rollouts. Without it, teams
  either build ad hoc CI/CD that pushes straight to the cluster —
  which `AGENTS.md` §2.2 explicitly calls "a bug, not a valid
  variation" — or the platform team has to build this layer first.
  Real, non-trivial work, not a config toggle.
- **`modules/aks` carries 5 waived PSRule findings, 3 of them real
  security gaps** (`docs/psrule-waivers.md`): no Entra ID-integrated
  Kubernetes RBAC (`Azure.AKS.ManagedAAD`/`AzureRBAC` — needs real
  admin-group object IDs), no API server IP allowlisting
  (`Azure.AKS.AuthorizedIPs`), no agreed maintenance window
  (`Azure.AKS.MaintenanceWindow`). Shipping clusters without
  AAD-bound Kubernetes RBAC is a real audit finding waiting to happen
  for a company under active SOC 1/SOC 2 — not a nitpick.
  **Update**: `BACKLOG.md` `E12` (Phase -1 discovery) is now complete
  with real tenant-wide IP address data (`GAPS.md` #34) — the
  `AuthorizedIPs` waiver is more solvable today than it was a week ago,
  worth revisiting specifically.
- **Meaningfully higher ongoing operational burden** — node OS
  patching, cluster version upgrades, a standing minimum of 3 nodes per
  `modules/aks`'s own default — versus Container Apps' consumption
  model. `AGENTS.md` §2 is explicit that Platform Engineering is a
  small, scoped team (5–15 people) owning "the ~20% of capabilities
  that make everyone else faster." Two co-equal "first-class" compute
  paths roughly doubles the golden-path surface a small team has to
  build and support well — ingress, cert-manager, GitOps, node-pool
  lifecycle, on top of everything Container Apps already needs.
- **Only one proven real workload exists today** (PikeTrack), and it's
  on Container Apps.

None of this means AKS is wrong for every workload. It means the real
cost of treating it as co-equal with Container Apps, right now, is
higher than it looks — and the platform needs an honest, named answer
for *which* workloads justify that cost, rather than "let's use what
we're familiar with."

## Decision

**Container Apps remains the default. AKS is available, but only via
an explicit escalation with named technical justification and
Platform Engineering sign-off — not an open choice.**

### Criteria that justify escalating to AKS

A workload can request AKS if it has one or more of:

1. **Custom Kubernetes operators or CRDs** the workload genuinely
   depends on (e.g., a specific data-platform operator, a
   Kubernetes-native queue/scheduler).
2. **Stateful orchestration** beyond what Container Apps' storage/volume
   model supports (e.g., StatefulSets with per-replica identity and
   ordered scaling guarantees).
3. **Fine-grained network policy or service mesh** requirements
   (mTLS-everywhere, complex east-west traffic control) beyond
   Container Apps' Dapr/basic networking model.
4. **Specialized hardware scheduling** (GPU node pools, specific
   instance-type bin-packing) Container Apps doesn't support.
5. **The requesting team already operates other production AKS
   clusters** with mature GitOps/operational practice of their own —
   genuinely lower incremental cost for *that specific team*, not a
   general argument. Must be named explicitly, not assumed.
6. **Direct control over node OS / kubelet / privileged DaemonSets**
   is a real requirement (e.g., specific security or monitoring
   agents that require host-level access).

### Explicitly not sufficient, on their own

- Familiarity or preference alone.
- "We might need Kubernetes-specific features later" — escalate when
  the need is real, not preemptively.
- Wanting to avoid learning Container Apps.

### The escalation process

1. A short written justification, citing which specific criterion
   applies — matching the spirit of `docs/capability-intake.md`, not a
   rubber stamp.
2. **Platform Engineering sign-off is required**, and approval is not
   just "yes, use `modules/aks`" — it triggers the prerequisite
   hardening work below, sequenced *before* that workload reaches
   production, not after:
   - The GitOps/progressive-delivery bootstrap (`GAPS.md` #9) must
     exist before the workload deploys through it.
   - The three real security waivers on `modules/aks`
     (`ManagedAAD`/`AzureRBAC`, `AuthorizedIPs`, `MaintenanceWindow`)
     must be resolved for that workload's real deployment, not left
     waived — real admin-group object IDs, real IP ranges (now
     available per `GAPS.md` #34), and an agreed maintenance window.
   - `AGENTS.md` §4's testing gate applies identically — no exception
     for "we're in a hurry to try AKS."
3. The first team to legitimately escalate becomes the forcing
   function for this prerequisite work — that's a real cost to that
   team (they wait for real hardening, not a config flip), and an
   honest one: AKS isn't past the launch-readiness gate (`E9`) yet,
   Container Apps effectively is.

## Options Considered

### Option A: Named criteria + Platform Engineering sign-off (recommended, above)

**Pros:** protects the small platform team's capacity for the default path; gives teams with genuine AKS needs a real, legitimate route instead of "no"; forces the real prerequisite work (GitOps, security hardening) to happen deliberately rather than being skipped under deadline pressure.
**Cons:** the first legitimate escalation carries real friction (has to wait for prerequisite work) — an honest cost, not a hidden one.

### Option B: Open access — any team can choose AKS

**Cons:** recreates the fragmentation risk this ADR exists to avoid; doesn't force the GitOps/security prerequisite work, meaning a team could ship an AKS workload with the same real gaps (no AAD RBAC, no IP allowlisting) that are currently, deliberately, waived rather than shipped to production.

### Option C: Container Apps only, no AKS path at all

**Cons:** genuinely blocks legitimate use cases (stateful operators, service mesh, GPU scheduling) that some future workload will likely need — too rigid, and contradicts `modules/aks` already being a validated, working module worth keeping available.

## Trade-off Analysis

This isn't really A vs. B vs. C as competing philosophies — it's
whether Pike wants AKS adoption to be deliberate (A) or ad hoc (B), and
C is a false economy since the module already exists and works. The
real tension is between "give teams what they're asking for" and "a
small platform team can't support two first-class compute paths at
once, safely, for a company under active SOC 1/SOC 2." Option A
resolves that by making AKS available but not free — the cost of
choosing it becomes visible and paid deliberately (GitOps, RBAC, IP
allowlisting) rather than invisible and skipped.

## Consequences

- **Easier**: teams with a genuine, named technical need for AKS have
  a real path, not a "no" or an ungoverned "sure, go ahead."
  Container Apps stays the well-supported default for the majority of
  workloads, matching the one proven real workload today.
- **Harder / new work required**: the first legitimate AKS escalation
  triggers real, sequenced work — the GitOps bootstrap (`GAPS.md` #9)
  and resolving the three security waivers on `modules/aks` for real,
  not left waived. This is genuine platform-team capacity that needs
  to be planned for when (not if) an escalation is approved.
- **Revisit when**: a real escalation request comes in — this ADR's
  criteria should be tested against an actual case, not just
  theorized. If the criteria prove too strict or too loose in
  practice, revise them with that evidence.

## Action Items

1. [ ] Joel/Platform Engineering: when team feedback about AKS becomes
   an actual request, run it through the criteria above explicitly —
   don't let it default to "sure" without the written justification.
2. [ ] Engineering: revisit the `Azure.AKS.AuthorizedIPs` waiver now
   that real tenant-wide IP data exists (`GAPS.md` #34) — this one may
   already be resolvable, independent of any specific escalation.
3. [ ] Engineering: scope the GitOps/progressive-delivery bootstrap
   (`GAPS.md` #9) as real, estimated work — currently unscoped, and it
   becomes a hard blocker the moment an escalation is approved.
4. [ ] Platform Engineering: decide the AAD admin-group and maintenance
   window questions in `docs/psrule-waivers.md`'s `modules/aks` section
   ahead of the first real escalation, not reactively during one.

## Related

- `GAPS.md` — items 9, 20, 34
- `docs/psrule-waivers.md` — `modules/aks` section (the 5 waived findings)
- `BACKLOG.md` — `E14` (Container Apps, done), `E9` (launch readiness per golden path), `E6` (build & deploy, still not started)
- `docs/capability-intake.md` — the general escalation-request pattern this mirrors
