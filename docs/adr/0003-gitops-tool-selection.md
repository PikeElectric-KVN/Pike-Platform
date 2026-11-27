# ADR-0003: GitOps Tool Selection for the AKS Escalation Path — Flux

**Status:** Proposed
**Date:** 2026-09-16
**Deciders:** Platform Engineering team

## Context

`AGENTS.md` §2.2 requires GitOps reconciliation for the AKS escalation
path — a workflow that pushes directly to a cluster is explicitly
called out as a bug, not a valid variation. `BACKLOG.md` `S6.4` names
ArgoCD and Flux as options without deciding between them. This ADR
makes that decision before `S6.4`'s implementation starts.

This only affects the AKS escalation path. The default Container Apps
deploy target (`api-service`, `worker` archetypes, `E14`) doesn't use
GitOps at all — it deploys via a direct CLI/Bicep update using
Container Apps' own revision model (see the `AGENTS.md` §2.2 update
that accompanies this ADR). Nothing here changes that.

## Decision

**Flux**, not ArgoCD.

Reasoning, all pointing the same direction:

- **Azure has first-party support for Flux, not ArgoCD.** AKS ships a
  managed "GitOps" cluster extension (`microsoft.flux`) that installs
  and manages Flux controllers directly, configurable via `az k8s-
  configuration flux` or a `Microsoft.KubernetesConfiguration/
  fluxConfigurations` Bicep resource — no separate Helm install, no
  separate upgrade lifecycle to own. ArgoCD has no equivalent
  first-party Azure integration; it would need to be self-installed
  and self-maintained on every AKS cluster that opts into it.
- **Consistent with this platform's existing pattern**: lean on the
  native/first-party option when one genuinely exists, rather than a
  third-party tool out of habit or familiarity (the same reasoning
  already applied to MCR-first base images in `E5` and GitHub-native
  security tooling in the `E5` epic notes). This isn't "Microsoft
  products by default" — it's "don't take on operating a whole
  additional control plane when Azure already manages one for you."
- **Lower operational overhead**, matching the same reasoning that
  made Container Apps the default over AKS in the first place
  (`docs/adr/0002-compute-target-escalation-criteria.md`): teams
  escalating to AKS are already taking on more operational
  responsibility than the default path; the GitOps layer on top of
  that shouldn't add a second thing to patch/upgrade/secure that
  Azure would otherwise manage.

**What this doesn't decide**: ArgoCD's UI and multi-cluster application
model are both genuinely nice, and teams with strong existing ArgoCD
experience may find this a real tradeoff, not a non-issue. If a team
has a specific, named reason ArgoCD serves them better, that's a
conversation for Platform Engineering (same escalation posture as
`docs/adr/0002...`'s AKS criteria) — not a reason to fork this ADR
silently.

## Options Considered

### Option A: Flux via the AKS GitOps extension (recommended, above)

### Option B: ArgoCD, self-managed

Real pros: better UI, larger community mindshare, multi-cluster/
multi-tenant application model if Pike ever needs to reconcile many
clusters from one control plane. Real cons: no Azure-managed
extension — Pike would own installing, upgrading, and securing ArgoCD
itself on every AKS cluster that uses it. Given AKS is already the
*escalation* path (fewer clusters, by design), the multi-cluster
argument doesn't carry much weight here.

### Option C: No GitOps tool — direct `kubectl apply` from CI

Rejected outright, not just deprioritized: this is exactly what
`AGENTS.md` §2.2 already calls "a bug, not a valid variation." A
CI-driven `kubectl apply` has no reconciliation loop to detect and
correct drift, and no clear audit trail of what's actually running
versus what's committed — the entire reason this platform requires
GitOps for AKS in the first place.

## Trade-off Analysis

| | Flux | ArgoCD |
|---|---|---|
| Azure-managed install/upgrade | Yes (`microsoft.flux` extension) | No |
| Operational ownership | Low — Azure manages the control plane | Higher — Pike installs/upgrades/patches it |
| UI | Minimal (CLI/kubectl-first) | Full web UI |
| Multi-cluster fleet management | Adequate for a small number of escalation clusters | Stronger, not needed at Pike's current scale |
| Consistency with existing platform pattern | Matches "native-first" (`E5`) | Would be the first non-native exception |

## Consequences

- `S6.4` implements the AKS deploy path as: a Bicep `fluxConfiguration`
  resource (or `az k8s-configuration flux create`) pointing at the
  consuming team's manifest repo/path, added to `modules/aks` or a
  companion module — not a hand-rolled controller install.
- Teams on the AKS escalation path push manifest changes to Git; Flux
  reconciles them onto the cluster. CI's job for this path is building/
  pushing the image and updating the manifest repo, not deploying
  directly.
- If Pike later needs true multi-cluster fleet management at a scale
  Flux's model strains under, that's a real trigger to revisit this
  ADR — not a reason to avoid deciding now.

## Action Items

- [ ] `S6.4`: wire the AKS GitOps deploy path using the `microsoft.flux`
      extension, not a self-managed Flux/ArgoCD install.
- [ ] Confirm with any team that escalates to AKS whether they have
      existing ArgoCD investment worth a named exception, per the
      escalation process in `docs/adr/0002-compute-target-escalation-criteria.md`.

## Related

- `docs/adr/0002-compute-target-escalation-criteria.md` — the AKS
  escalation criteria this ADR's scope depends on.
- `AGENTS.md` §2.2 — updated alongside this ADR to distinguish the
  Container Apps default (no GitOps) from the AKS escalation path
  (Flux).
- `BACKLOG.md` `E6`/`S6.4`.
