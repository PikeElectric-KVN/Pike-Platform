# ADR-0004: Container Registry Strategy

**Status:** Proposed
**Date:** 2026-09-20
**Deciders:** Joel Schrock (Senior Manager, IT Applications); platform/identity team

## Context

Raised 2026-09-20 while comparing this platform's golden paths against
Heroku/Vercel-style self-service: the MVP is driving most workloads
into containers (`E5`/`E6`/`E14`), and neither this repo nor the real
tenant has ever made a deliberate decision about Azure Container
Registry strategy.

### The real structure (confirmed 2026-09-20, live query)

**35 ACRs exist tenant-wide**, queried directly via Azure Resource
Graph, not assumed. The pattern is not a clean "one per subscription"
as first described — it's closer to organic sprawl:

- `KBase - Non-Prod` alone holds **three** registries
  (`kbasedevacr`, `kbaseqaacr`, `kbaseuatacr`) — one per environment
  tier, despite dev/qa/uat already sharing one subscription and one
  network boundary. No isolation benefit is gained from the split;
  it's duplication.
- `KBase - Prod` has its own separate registry (`kbaseprodacr`),
  matching the real Non-Prod/Prod subscription split `ADR-0001`
  documents.
- PikeTrack alone touches five different registries across its
  various environments and subscriptions (`crpiketrackdev`,
  `crpiketrackuat`, `crpiketrackext`, `piketrackqaacr`,
  `piketrackdevacr`), consistent with the general per-app,
  per-environment sprawl found elsewhere in `E12`'s tenant-wide
  discovery (untagged resource groups, ungoverned subscriptions).

This repo's own golden path already implicitly leans toward something
simpler, without ever deciding it: `build-deploy-api-service.yml` and
`build-deploy-worker.yml` take `acr-login-server` as an opaque input,
with the example value `pikeacr.azurecr.io` — a single, consistent
name, no per-environment suffix. No `modules/container-registry`
exists; nothing in this platform provisions a registry today. The
example is an unexamined default sitting in a comment, not a
considered decision the way `ADR-0001` was for subscriptions.

### The build-twice concern (resolved, not a real cost)

A natural worry once registries are Non-Prod/Prod-scoped: does
promoting a container image to production mean building it twice? No
— the standard pattern is **build once, promote by copy**. CI builds
and scans an image once, tagged by commit SHA, pushed to the domain's
Non-Prod registry. The exact same image (by digest, not just a mutable
tag) is deployed through dev/qa/uat. Promotion to Prod is a
registry-to-registry copy (`az acr import`), not a rebuild — a
server-side blob copy, seconds not minutes, with no risk of the prod
build silently differing from what was actually tested. This copy step
doubles as the platform's explicit production-promotion gate,
consistent with how this platform already treats every other
production change (a human/gate in the loop, never implicit trust).

## Decision

**One Azure Container Registry per domain per environment tier —
one in each domain's Non-Prod subscription, one in each domain's Prod
subscription — provisioned by the platform as part of domain setup,
not left to individual teams.** This directly extends `ADR-0001`'s
already-decided model rather than introducing a new one: registries
get the same domain-scoped, two-tier-max treatment subscriptions
already have.

### Rule 1 — registry boundary matches the domain-and-tier boundary, not the app or the finer environment split

A domain's Non-Prod registry is shared by every app and every
environment (dev/qa/uat) inside that domain's Non-Prod subscription —
differentiated by repository path and tag (e.g.
`fieldservices/piketrack-api:abc1234`), not by separate registry
instances. This directly fixes the `kbasedevacr`/`kbaseqaacr`/
`kbaseuatacr` pattern found in discovery: three registries collapse to
one, with zero loss of isolation, since those three already shared a
subscription and a network boundary.

### Rule 2 — Prod is always a separate registry, promoted into, never built into directly

Matching `ADR-0001`'s Non-Prod/Prod subscription split: a domain's Prod
registry only ever receives images via the `az acr import` promotion
step from that same domain's Non-Prod registry — CI never pushes to a
Prod registry directly. This preserves the actual security property a
shared registry would lose: a compromised or misbehaving Non-Prod
pipeline cannot make an image implicitly available to production.

### Rule 3 — not a single org-wide registry, even for Non-Prod

Considered and rejected (see Option B below). A single shared registry
would be the one resource type in this platform inconsistent with
everything else `ADR-0001` already decided, would concentrate 100+
engineers' build/pull load onto one registry's real Azure throughput
and webhook quotas, and would make one domain's incident a
tenant-wide one. Domain-scoping costs nothing in developer experience
once provisioning is automated — a developer never creates a registry
either way, they just get `acr-login-server` populated for their
domain automatically.

### Worked example: Field Services (this platform's MVP pilot)

Under this decision, Field Services gets exactly two registries,
matching its existing subscription pair: one in
`Field Services - Non-Prod` (shared by whatever PikeTrack environments
land there, and any future Field Services app), one in
`Field Services - Prod`. `E16`'s golden-path validation work
(`S16.6`/`S16.7`) becomes the first real test of this pattern, the
same way it's already the first real test of `E5`/`E6`/`E7`/`E8`/`E14`/
`E15`.

## Options Considered

### Option A: One registry per domain per environment tier (recommended, above)

| Dimension | Assessment |
|---|---|
| Complexity | Low-moderate — needs a new `modules/container-registry` and an `az acr import` promotion step, both straightforward, neither novel |
| Cost | Slightly higher registry count than Option B, but each is lightly loaded — no forced Premium-tier upgrade for throughput the way a shared registry would eventually need |
| Scalability | High — load shards naturally by domain, matching how subscriptions/networks already shard |
| Compliance fit | Strong — Non-Prod/Prod registry separation gives SOC 1/2 evidence of a real promotion gate, not an implicit-trust shared store |
| Team familiarity | High — directly extends `ADR-0001`'s already-adopted domain model |

**Pros:** consistent with every other resource type's isolation model in this platform; fixes the real sprawl found in discovery (three registries collapsing to one per domain's Non-Prod tier); the promotion-copy step is a feature (an explicit prod gate), not a workaround.
**Cons:** more registries to provision than a single shared pair — mitigated entirely by automating provisioning as part of domain setup, the same way subscriptions and networks already are.

### Option B: Two registries total, org-wide (one Non-Prod, one Prod, shared by every domain)

| Dimension | Assessment |
|---|---|
| Complexity | Lowest short-term — nothing to provision per domain |
| Cost | Lowest registry count, but real risk of hitting per-registry throughput/webhook quotas at scale, forcing an early Premium-tier upgrade anyway |
| Scalability | Poor — every domain's build/pull traffic contends for the same registry's real Azure limits |
| Compliance fit | Weak — a shared Non-Prod registry blurs which domain's pipeline touched what; a single point of compromise affects every domain, not one |
| Team familiarity | Low — the one resource type in this platform that would contradict `ADR-0001`'s domain-scoped model rather than extend it |

**Cons:** trades away real isolation for a simplicity developers wouldn't actually feel, since registry provisioning is invisible to them either way once automated; inconsistent with everything else already decided.

### Option C: Continue as-is — no registry strategy, teams provision their own

**Cons:** this is what produced 35 ACRs and the `kbasedevacr`/`qaacr`/`uatacr` triplication already found; doesn't improve with scale, and directly contradicts the MVP's goal of minimizing self-service friction.

## Trade-off Analysis

This mirrors `ADR-0001`'s own trade-off almost exactly: Option A isn't
a novel design competing on its own merits, it's the direct extension
of a domain-scoped isolation model this platform already committed to
for every other resource type. The only genuine cost is the one-time
work of building `modules/container-registry` and the `az acr import`
promotion step — both are small, well-understood pieces, not open
design questions.

## Consequences

- **Easier**: a developer never provisions or names a registry —
  `acr-login-server` is populated automatically for their domain,
  the same way `logAnalyticsWorkspaceId` already is; production
  promotion becomes an explicit, auditable copy step instead of an
  implicit shared-registry trust assumption.
- **Harder / new work required**: `modules/container-registry` doesn't
  exist yet and needs building; `build-deploy-api-service.yml`/
  `build-deploy-worker.yml` need a promotion job added
  (`az acr import`) and their `acr-login-server` input's example
  default replaced with real per-domain wiring; the existing
  `kbasedevacr`/`kbaseqaacr`/`kbaseuatacr`-style triplication across
  ~10+ domains is a real, separate cleanup question this ADR doesn't
  resolve on its own.
- **Revisit when**: a domain's registry genuinely hits Azure's
  per-registry throughput or webhook limits — the trigger is a real
  scale limit, not a size preference, matching `ADR-0001`'s own
  revisit-trigger philosophy.

## Action Items

1. [ ] Engineering: build `modules/container-registry` (AVM wrapper,
   matching this platform's existing module conventions), provisioned
   as part of a domain's initial setup alongside `modules/network`.
2. [ ] Engineering: add an `az acr import` promotion job to
   `build-deploy-api-service.yml`/`build-deploy-worker.yml`, with its
   own narrowly-scoped automation identity (pull on Non-Prod, push on
   Prod) — not a reused credential.
3. [ ] Engineering: replace `acr-login-server`'s example default
   (`pikeacr.azurecr.io`) with real per-domain wiring once the module
   exists.
4. [ ] Platform team: use Field Services (`E16`) as the first real
   validation of this pattern, same as its other golden-path
   validation work.
5. [ ] Platform team (not urgent): assess whether the existing
   `kbasedevacr`/`kbaseqaacr`/`kbaseuatacr`-style per-environment
   registry triplication across other domains is worth consolidating —
   a real cleanup question, not a blocker to adopting this model for
   new domains.

## Related

- `docs/adr/0001-subscription-and-management-group-strategy.md` — the
  domain-scoped isolation model this ADR directly extends
- `GAPS.md` — item 42
- `BACKLOG.md` — `E5`/`E6`/`E14` (containerize/build-deploy/Container
  Apps golden paths), `E16` (Field Services validation)
