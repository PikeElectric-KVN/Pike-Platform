# AGENTS.md — Pike Platform Engineering

This file is the canonical, tool-agnostic spec for any AI coding agent
(Claude Code, GitHub Copilot, Cursor, or anything Pike adopts later)
working in this repository, or generating code that will be deployed
through it. If a tool-specific file (e.g. `CLAUDE.md`) exists, it adds
detail on top of this file — it never contradicts it.

**Read this file before scaffolding, modifying, or reviewing anything
in this repo.**

---

## 1. What this repo is

This is Pike's platform engineering repo: the source of truth for
golden path templates, Bicep/AVM infrastructure modules, policy
definitions, and the pipelines that turn all of it into running Azure
infrastructure. It is also the primary interface developers and
AI agents use to get infrastructure without filing a ticket.

Two audiences use this repo:
- **Platform engineers**, extending and maintaining the modules,
  policies, and golden paths themselves.
- **Application developers (and their AI agents)**, consuming golden
  paths to scaffold and ship services — usually without ever reading
  a Bicep file directly.

Everything in this file applies to both.

---

## 2. Golden path catalog (self-service, no ticket required)

These are the only capabilities currently guaranteed to work
self-service, end to end, without engaging the platform team. If a
request doesn't map to one of these, stop and escalate (see §7) rather
than improvising a workaround.

### 2.1 Containerize a service
- Template: `golden-paths/containerize-service/`
- Produces: a `Dockerfile` (or devcontainer config) built from Pike's
  curated, pre-scanned base image registry — never `FROM` an
  arbitrary public image.
- An agent scaffolding this must use the template as-is. Do not
  hand-write a Dockerfile from general knowledge; the template encodes
  base-image, scanning, and non-root-user requirements that a
  from-scratch Dockerfile will miss.

### 2.2 Build & deploy
- Templates: `golden-paths/build-deploy/{api-service,worker,static-frontend}/`
- Each is a reusable GitHub Actions workflow, referenced by the
  consuming repo (`uses: PikeElectric/pike-platform/.github/workflows/...@vN`),
  never copy-pasted. Copying breaks the versioning/deprecation model
  in §5.
- **Default deploy target is Azure Container Apps** (`E14`,
  `GAPS.md` #20) — `api-service` and `worker` deploy via a direct CLI/
  Bicep update in the workflow itself, using Container Apps' own
  revision model. This is not GitOps, and that's intentional: Container
  Apps' built-in revisioning already gives an auditable, reversible
  deploy history without a separate reconciliation loop.
- **AKS is an escalation path, not the default** (see
  `docs/adr/0002-compute-target-escalation-criteria.md`). Only for
  teams on AKS: deploys are reconciled via GitOps (Flux — see
  `docs/adr/0003-gitops-tool-selection.md`) — a workflow that pushes
  directly to an AKS cluster instead of updating the Git state is a
  bug, not a valid variation, for that path specifically.

### 2.3 Provision a database
- Template: `golden-paths/database-request/`
- Self-service is a config-file PR (instance size, engine, environment)
  against a fixed, approved catalog — not a freeform request. If the
  need doesn't fit the catalog (custom engine, unusual size, cross-
  region replication), that's an escalation, not something to
  improvise via a manual Azure Portal action or an ad hoc Bicep module.

### 2.4 Application identity, tokens & credentials
- Template: `golden-paths/app-identity-request/`
- This exists because manual Entra app registration / service
  principal / token requests are a common multi-day-to-multi-week
  bottleneck, and that delay is exactly the kind of friction this
  whole platform exists to remove.
- Self-service is a config-file PR requesting: app purpose, requesting
  team, environment, and requested permissions **from an approved,
  narrow permission catalog** (`docs/entra-permission-catalog.md`) —
  not a freeform Graph API scope request.
- The pipeline provisions a workload-identity federated credential
  (OIDC) by default. **Long-lived client secrets are the exception,
  not the default** — they require an explicit reason in the PR and
  get a mandatory expiration and rotation reminder.
- Anything requiring admin-consent-level Graph permissions (e.g.
  `Directory.ReadWrite.All`, anything tenant-wide) is **not**
  self-service regardless of how the request is phrased — that's a
  gated request per below, routed through the platform/identity team.

### App teams' own managed units (ADR-0011, not switched on yet)
`docs/adr/0011-app-team-authored-changes.md` lets an app team, usually
with Claude, author changes to the **managed** units under its own
`workloads/<domain>/` path. A merge-policy check and the what-if gate
review non-prod changes, and the domain's leads approve prod. It isn't on
for any domain until that ADR's section 7 preconditions are met. Until
then, treat these changes as gated, below. Once a domain is on, its own
managed units are in scope, and still never `mode: adoption` units,
`Microsoft.Authorization/*` resources written in a unit, or the domain's
shared network and environment resource groups (ADR-0011 §2).

### Everything else is gated
New landing zones, new network segments, new subscriptions, tenant-
wide or admin-consent-level Entra permissions, and anything touching
identity/RBAC boundaries beyond the narrow catalog in §2.4 are **not**
self-service. An agent should recognize these as out of scope for
autonomous action and escalate per §7, even if it technically has the
permissions to attempt them.

### Launch gate
No golden path above opens to self-service until it satisfies
`docs/launch-readiness-checklist.md` — observability, alerting, and a
runbook for that specific golden path's failure modes come *before*
developers rely on it, not after the first incident.

---

## 3. Conventions (non-negotiable defaults)

- **Naming & tagging**: see `docs/naming-and-tagging.md`. Every
  resource an agent generates must include the mandatory tag set
  (`CostCenter`, `Environment`, `Owner`, `Application`). A module or
  template that omits these is a bug.
  **One exception, for existing resources being adopted:** a deployment
  unit in `mode: adoption` reproduces each resource's tags exactly as they
  are live, even if the mandatory set is missing, because adoption must
  change nothing. The mandatory tags are added later by a separate,
  reviewed tag-remediation pass. New resources are never exempt. See
  `docs/adr/0007-deployment-units-and-change-scoped-ci.md` §8.
- **IaC**: Bicep + Azure Verified Modules (AVM) only. Do not introduce
  Terraform, raw ARM templates, or hand-rolled modules that duplicate
  what an AVM module already provides.
- **Least privilege by default**: any RBAC assignment an agent
  generates should be the narrowest role that satisfies the golden
  path's stated need. Never scaffold subscription-level Owner/
  Contributor as a default; that's an explicit, human-reviewed
  exception.
- **Policy-as-code is upstream, not downstream**: if a change would
  violate an existing policy definition, that's a signal the change is
  wrong, not a signal to weaken the policy. Policy changes go through
  their own PR with their own fixtures (§4).

---

## 4. Testing is a first-class requirement — not optional, not an afterthought

Every change an agent proposes must include the tests for that change
in the same PR. A PR that changes behavior without changing or adding
tests should be treated as incomplete, not "good enough for now."

| Artifact changed | Required before merge |
|---|---|
| Any Bicep module | `bicep lint` clean, PSRule for Azure clean, module-level test (Pester / ARM what-if assertions) |
| Any policy definition | A fixture set: sample resources that should pass, sample resources that should fail, both exercised in CI |
| Any golden path template | End-to-end run — scaffold a synthetic "hello world" through the full pipeline — plus the compatibility check in §5 |
| Any GitHub Actions workflow template | Lint + dry-run validation before it's usable as a golden path |
| Any change touching alerting/SLOs | Confirm the alert actually fires against a synthetic fault, not just that the rule is syntactically valid |

If you (the agent) are asked to make a change and the relevant test
doesn't exist yet, write it as part of the change — do not defer it to
a follow-up PR, and do not merge without it.

---

## 5. Golden paths are versioned — changing one is not a silent, global edit

Golden path templates are semantically versioned. Existing consumers
stay pinned to the version they adopted until they explicitly migrate.
When modifying a golden path template:

1. Bump the version per semver (patch/minor/major based on
   compatibility impact).
2. Run the template's test suite against **both** the new version and
   a representative existing-consumer fixture.
3. If the change is breaking, it ships with migration tooling and a
   minimum 6-month deprecation notice for the prior version — never a
   silent break.
4. Do not edit a golden path in place in a way that changes behavior
   for existing consumers without going through this process, even if
   the edit seems small.

---

## 6. Agent identity, scope, and what requires a human

- Agents operate under a scoped service principal or federated
  identity with least-privilege access — never subscription Owner,
  never a shared/human identity.
- Every agent-initiated change is attributed: which agent, which
  model/tool, what changed, and why, visible in the PR or commit
  itself — not just "automated commit."
- The gates in §4 apply identically to agent-authored and
  human-authored changes. There is no fast lane for AI-generated code.
- **An agent acting for an app team** (ADR-0011) authors from that
  team's identity and only in that team's paths. Its PR goes through the
  same merge-policy check, what-if gate and required checks as the
  team's own. The non-prod auto-merge is earned by passing machine
  checks, not by who or what wrote the change.
- **Production access specifically is tiered** — see
  `docs/ai-agent-access-model.md` for the full model. In short: a
  read-only observation tier ships first and has no blast radius; a
  "propose, human merges" tier is the default target state for
  production; fully autonomous production remediation is a narrow,
  slowly-grown allow-list, never a confidence-based decision made at
  runtime. Each tier is a distinct identity — an agent does not
  accumulate privilege on a single credential over time.

---

## 7. Escalation — when this file doesn't cover it

If a request doesn't map to a golden path in §2, or falls into the
"gated" category, don't improvise a workaround using elevated
permissions or a one-off manual step. Say so explicitly, and point to
the platform team's intake process (`docs/capability-intake.md`).
An agent's job is to make the self-service path effortless — not to
quietly extend its own authority to cover gaps in that path.

---

## 8. What this file does not cover yet

Tenant-specific detail (actual subscription IDs, existing network
ranges, existing RBAC assignments) is intentionally absent — Phase -1
discovery is still in progress. Do not infer or guess tenant specifics
from general Azure knowledge; treat any such detail as unknown until
it's written into `docs/` explicitly.
