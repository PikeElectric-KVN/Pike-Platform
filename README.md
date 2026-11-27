# Pike Platform Engineering

Monorepo for Pike's cloud infrastructure platform: landing zone,
provisioning modules, policy-as-code, self-service golden paths, and
the AI-agent governance layer that makes this repo usable by both
humans and coding agents.

**Start here:**
- [`AGENTS.md`](./AGENTS.md) — canonical, tool-agnostic spec for any AI
  coding agent working in this repo. Read this before touching
  anything.
- [`CLAUDE.md`](./CLAUDE.md) — Claude Code-specific supplement.
- [`BACKLOG.md`](./BACKLOG.md) — epics and stories, tracked status and
  time, until this migrates to a Jira project. The authoritative
  record of what's built, what's sized, and what's blocked.
- [`GAPS.md`](./GAPS.md) — the running list of known-incomplete,
  unvalidated, or newly-discovered items. Read before touching
  anything listed there — it's higher-risk than it looks.

## What this platform actually does today

Six self-service golden paths, real Azure infrastructure modules, a
policy-as-code baseline, and the beginning of an AI-agent access model
— all built with a consistent discipline: verify against real Azure
behavior before writing anything, test for real (not just `bicep
build`/lint), and document real gaps rather than paper over them. See
`BACKLOG.md`'s epic table for exact status and hours; the summary
below is the practitioner's view.

### Golden paths (`golden-paths/`)

| Path | What it does | Status |
|---|---|---|
| `containerize-service/` | Curated, registry-verified Dockerfile/devcontainer templates per language (dotnet/node/python), each with a Recommended and a Latest version, wired into a Trivy + attestation scan gate | In development |
| `build-deploy/` | Three deploy archetypes — `api-service`/`worker` (Azure Container Apps) and `static-frontend` (Azure Static Web Apps) — as reusable GitHub Actions workflows | In development |
| `database-request/` | Config-file-PR self-service for `sql-database`/`postgresql-flexible-server`, Entra-only by default. Includes a real, tested exception path for services that genuinely need a native password credential | In development |
| `app-identity-request/` | Config-file-PR self-service for Entra app registrations — OIDC federated credential by default, a long-lived-secret exception only when justified, with a scheduled check that catches those secrets before they expire | In development |
| `github-repo-request/` | Jira-triggered self-service GitHub repo provisioning — branch protection, secret scanning, Dependabot, and access grants applied automatically | In development |
| `new-service/` | Composes the above into one request: a new repo from an archetype template, pre-wired to the requesting domain's real infrastructure, with database/app-identity add-ons chained automatically if requested | In development |

"In development" means real, working, and tested — not yet promoted
to `AGENTS.md` §2's formal self-service catalog, which only lists a
path once it's cleared `docs/launch-readiness-checklist.md` in full
(see each path's own README for its specific remaining gaps, usually
a live-fired-alert proof and a real on-call decision, both tracked in
`BACKLOG.md`).

### Infrastructure modules (`modules/`)

Every module wraps a version-pinned Azure Verified Module (AVM) with
Pike's naming, tagging, diagnostics, and RBAC conventions — golden
paths and other modules consume these, never AVM directly.

`network` (with hub-spoke peering support, live-validated) ·
`key-vault` · `storage-account` · `aks` · `container-apps` ·
`container-registry` (domain-scoped, one per environment tier —
`docs/adr/0004`) · `sql-database` · `postgresql-flexible-server`
(with a real, tested native-credential exception path) ·
`action-group` · `alerts-container-apps` · `alerts-database` ·
`sandbox-budget-alert` · `platform-workbook` (Resource-Graph-backed
cross-golden-path dashboard) · `tier0-agent-identity` (the AI agent
access model's first tier) · `gitops-flux` (AKS escalation path only)

### Policy as code (`policies/`)

Five policy definitions (`require-tags`, `allowed-locations`,
`deny-public-network-prod`, `audit-diagnostic-settings`,
`sandbox-baseline`) bundled into two initiatives —
`pike-sandbox-baseline` and `pike-domain-baseline` — both built and
live-validated, not yet assigned at a real shared management-group
scope (a deliberate rollout decision, not a code gap; see `GAPS.md`
#17/#21). Every brownfield-safe assignment starts in Audit mode, never
Deny on day one — see `docs/day-one-bootstrap.md`.

### AI agent access model (`docs/ai-agent-access-model.md`)

A tiered model — Tier 0 (read-only observe) through Tier 3 (narrow,
allow-listed auto-remediation) — where autonomy is earned in stages,
each tier a separate, distinctly-scoped identity, never one credential
accumulating trust over time. Tier 0 is built (`modules/tier0-agent-
identity`); Tiers 1–3 are sized into stories, deliberately not built
yet, waiting on real non-prod activity from the golden paths above to
design against rather than build in the abstract.

### Architecture decisions (`docs/adr/`)

- **`ADR-0001`** — subscription & management-group strategy: the
  domain is the isolation boundary, not the environment tier; two
  subscriptions per domain maximum (Non-Prod, Prod), matching what
  was already proven at scale across 7+ real domains before this
  platform existed.
- **`ADR-0002`** — Container Apps is the default compute target;
  named, explicit criteria for escalating to AKS.
- **`ADR-0003`** — Flux over ArgoCD for the AKS escalation path's real
  GitOps reconciliation.
- **`ADR-0004`** — one container registry per domain per environment
  tier, extending `ADR-0001`'s model; production is promoted into via
  `az acr import`, never built into directly.

### Subscription vending & environment strategy

`subscription-vending/subscription-alias.bicep` plus
`.github/workflows/vend-subscription.yml` handle domain-and-tier
subscription creation, management-group placement, baseline policy,
budget alerting, RBAC, and TTL tagging in one pipeline. See
`docs/environment-strategy.md` for the real, live-confirmed domain
hierarchy (not the aspirational one originally drafted — reconciled
against actual tenant state, see that doc's own history) and Pike's
real Microsoft Customer Agreement billing model (`GAPS.md` #13).

## Structure

```
landing-zone/          Management group / identity foundation (placeholder — day-one-bootstrap.md)
subscription-vending/  Subscription creation (tenant-scope Bicep) — CODEOWNERS: senior review required
modules/               Bicep modules wrapping AVM — see "Infrastructure modules" above
policies/              Policy definitions + initiatives (Audit-first — active SOC 1)
                        — CODEOWNERS: senior review required
golden-paths/          Self-service capabilities — see "Golden paths" above
  _archive/             Superseded drafts, kept for history (e.g. the pre-E5-through-E18 new-service spec)
docs/                  Conventions, RBAC design, environment strategy, ADRs, runbooks,
                        launch-readiness checklist, AI agent access model, capability intake
  adr/                  Architecture decision records
  runbooks/             Per-golden-path failure-mode runbooks
workloads/             Deployment units (ADR-0007): workloads/<domain>/<nonprod|prod>/<resource-group>/
                        with unit.json + main.bicepparam, one unit per resource group.
                        Replaces the retired environments/ folder. See ci/units/README.md
ci/                    CI tooling: units/ (unit validation, affected-unit detection) and
                        what-if-gate/ (the blocking what-if check, ADR-0006)
tests/                 Placeholder — actual tests are co-located with what they test
                        (e.g. modules/modules.tests.ps1, policies/policies.tests.ps1,
                        golden-paths/*/*.tests.ps1), run via Pester
.github/workflows/     CI (lint, PSRule, test pyramid) and every golden path's real
                        fulfillment/deploy pipeline
```

## Status

Actively built, not a scaffold. `BACKLOG.md`'s epic table is the exact
source of truth — as of this writing, every epic that could be built
without waiting on an external decision or access grant has been
built and real-tested; what remains open is either a leadership
decision (Shannon — SOC 1/2 audit ownership, sandbox budget amounts),
a real infrastructure rollout step (Entra objects, a domain's actual
container registry deployment) intentionally held pending
cloud-team/security coordination rather than done unilaterally, or the
AI agent model's higher tiers, which are deliberately sequenced behind
real non-prod activity existing to design against.

## Compliance context

Pike is under active SOC 1, with SOC 2 in progress, on existing
(brownfield) Azure subscriptions. All policy assignments are
Audit-first by default — see `docs/day-one-bootstrap.md`'s brownfield
rule. See `docs/compliance-considerations.md` for detail.
