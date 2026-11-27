# ADR-0011: App Teams Author Their Own Infrastructure Changes; Machines Review Non-Prod

**Status:** Accepted (2026-10-28, Joel; committed 2026-11-02). Not switched
on: nothing in this ADR takes effect for a domain until every precondition
in section 7 is met. Two of five are met (section 7 has the status).
**Date:** 2026-10-28
**Deciders:** Joel Schrock (currently the whole cloud team)
**Related:** ADR-0006 (brownfield safety, the what-if gate), ADR-0007
(deployment units), ADR-0008 (pipeline identity model, amended here),
`AGENTS.md` §2 and §6, `docs/ai-agent-access-model.md`
(Tier 1's non-prod auto-merge gate), `GAPS.md` #62, #69, #148, #181

## Context

pike-platform exists so that every change to Azure is tracked and nothing
is provisioned by hand in the portal. That part works: 80 subscriptions
are described as code, and a change lands only through a pull request,
CI checks, a what-if preview and a pipeline deploy.

Speed is what doesn't work. Today, if an app team needs infrastructure,
**the cloud team has to write the Bicep, review it and deploy it.** Pike
doesn't have enough cloud engineers for that, so provisioning takes days,
not minutes. Meanwhile, an app developer with Claude and the Azure CLI
could do about 98% of the work themselves in minutes. If the platform is
slower than doing it by hand, people will go around it, and the estate
drifts back to the portal.

The bottleneck is **who may author a change and who must review it**,
not infrastructure as code itself. Today both answers are "the cloud
team". This repo is already set up for someone else to author:
`AGENTS.md` is written for coding agents, and managed units are short
`.bicepparam` files that call platform modules. What's missing is a way
for app teams to author changes and get them merged without a cloud
engineer.

Why not let developers use Claude and the Azure CLI directly against
Azure? Because that is the portal with a faster interface. Nothing
records what changed or why, each developer needs standing write access,
the estate drifts from the code, and there is no SOC change-management
evidence. The speed has to come *through* the repo.

External practice points the same way (deep-research review,
2026-10-28). Microsoft's subscription-vending guidance and published
platform teams (InfosysIT's Backstage golden blueprints, JFrog's
Crossplane self-service) all split the work the same way:

- the platform team owns fixed, opinionated templates;
- requesters supply only a small set of inputs;
- Git and a PR-to-merge pipeline remain the system of record.

## Decision

### 1. App teams author their own changes, usually with Claude

Each domain gets a GitHub team with **write** access to pike-platform.
For the Field Services pilot, these are `field-services-developers` and
`field-services-leads` (decision B). A developer, or their Claude
following `AGENTS.md`, opens PRs that change their domain's managed
units under `workloads/<domain>/`. Agent-authored PRs keep the
attribution rule in `AGENTS.md` §6.

### 2. Path ownership decides who must review

CODEOWNERS and the merge-policy check (section 4) split the repo into
two kinds of path:

| Path | Who may approve | Auto-merge |
|---|---|---|
| `workloads/<domain>/nonprod/**`, managed units only | Nobody needs to. Machine checks only | Yes |
| `workloads/<domain>/prod/**`, managed units only | `<domain>-leads` (one approval) | No |
| The domain's shared and environment-level RGs (for Field Services: `rg-fieldservices-shared`, `rg-fieldservices-{dev,qa,uat}`), which hold its network, registry, Container Apps environments and Log Analytics workspace | Cloud team | No |
| Any unit in `mode: adoption`, and any change to `mode` itself | Cloud team | No |
| `modules/`, `policies/`, `subscription-vending/`, `landing-zone/`, `connectivity/`, `ci/`, `.github/`, `CODEOWNERS`, `AGENTS.md`, `docs/adr/` | Cloud team | No |
| Pipeline identity and role-definition modules (`modules/*-identity`, `modules/*-role`, `iac-deploy-*`) | Cloud team | No |

**RBAC stays inside modules.** App teams may call modules that create
role assignments; `app-platform-stack` already grants its own deploy
identity a fixed set of roles. A unit file in an app-team path may not
declare `Microsoft.Authorization/*` resources directly, and the merge
policy fails the PR if it does. Each module bounds what can be granted,
and only the cloud team can change a module.

**Network stays with the platform.** VNets, subnets, peering, routes and
DNS live in each domain's `shared` resource group or in `connectivity/`.
App teams consume them; they don't change them.

### 3. Non-prod merges itself when the machine checks pass

An app-team PR that touches only its own non-prod managed units merges
automatically (GitHub auto-merge) once all of these pass:

- `lint` (Bicep build), `security-scan` (PSRule for Azure), `checklist`;
- **the what-if gate**, which blocks resource deletes, property removals
  and what-if failures (ADR-0006). This becomes a required check
  (precondition 2);
- **the merge-policy check** (section 4).

No human approves. This is the speed this ADR exists for: minutes from
PR to deployed non-prod. A change the what-if gate blocks needs a
cloud-team `what-if:allow-*` label, so it is no longer auto-mergeable.

### 4. The merge-policy check runs from `main`, not from the PR

Because app teams now have write access, a PR could edit the workflow
that checks it. The merge-policy check therefore runs as an
**organization ruleset required workflow pinned to `main`**, so the PR
can't change the code that judges it. It reuses Tier 1's
`golden-paths/ai-agent-tier1/classify-file-environment.sh` and
`check-merge-gate.sh` logic. It passes only if every changed file:

1. is under a `workloads/<domain>/` path owned by the author's team;
2. belongs to a `mode: managed` unit whose `mode` is unchanged;
3. adds no `Microsoft.Authorization/*` resource;
4. is classified non-prod (for auto-merge) or has the domain lead's
   approval (for prod).

Any other file, any `prod` or unclassifiable result, or an author
outside the owning team fails the check. The PR then falls back to
normal CODEOWNERS review, all or nothing, the same rule as Tier 1.

**Amendment (G2, 2026-11-05, Joel): workload request PRs, non-prod
only.** Workload requests (ADR-0012) generate their units, so a request
PR changes `workload-requests/<domain>/<workload>.json` plus generated
files: new units with their `unit.json`, which rule 2 would otherwise
refuse. Such a PR qualifies for non-prod auto-merge, as an app-team
change, when all of these hold:

1. it adds or modifies one or more workload requests, and every other
   file it adds or modifies is byte-identical to what one of those
   requests renders through the request engine
   (`ci/units/generate-from-request.sh`, run from `main`);
2. the engine's `--check` passes on the PR's head, proving every
   generated file in the repo is exactly what its request renders;
3. each request's domain is switched on and owned by the author's team
   (rule 1), and no request renders a prod unit;
4. a request's own units aren't one of the domain's protected groups and
   don't overwrite a hand-written unit;
5. a generated contribution file inside a host unit (decision G1) is
   judged by its source request: it qualifies only when the host already
   exists as a managed non-prod unit whose `unit.json` is unchanged.

A request PR with any other file, a delete or a rename is judged by
rules 1 to 4 instead, so it goes to normal review. A request PR that
touches prod still needs cloud-team review: it doesn't move to the
leads path in section 6. A hand edit to a generated unit, with or
without its request, never qualifies. The tests in
`ci/merge-policy/merge-policy.tests.ps1` cover each case. Rollback:
revert `ci/merge-policy/check-merge-policy.sh`.

### 5. Each domain deploys with its own identity

ADR-0008 has one shared `id-iac-deploy-workloads-nonprod` with
Contributor on every granted non-prod resource group. Once app teams
trigger deploys, that identity's blast radius covers every domain. This
ADR amends ADR-0008's identity matrix: **one deploy identity per domain
and stage**, each federated to its own GitHub environment:

| Identity | GitHub environment | Scope |
|---|---|---|
| `id-iac-deploy-fieldservices-nonprod` | `fieldservices-nonprod` (main only) | Contributor on Field Services non-prod RGs only |
| `id-iac-deploy-fieldservices-prod` | `fieldservices-prod` (main only, reviewers: `field-services-leads`) | Contributor on Field Services prod RGs only |

`deploy-units` picks the environment from the unit's path, so a Field
Services merge can't reach another domain's resources, whatever the PR
contains. All pipeline identities live in a resource group that no
deploy identity can write to (GAPS #181, precondition 1).

### 6. Production: app lead approves, cloud team is not in the path

A production change from an app team needs:

- one approval from the domain's leads team on the PR;
- every required check;
- the `<domain>-prod` environment's reviewer gate at deploy time, with
  the same leads team and prevent-self-review on.

This replaces ADR-0008 §3's "cloud team on-call" reviewer for
`workloads/` prod, for domains that have a leads team. The cloud team
remains the reviewer for every protected path in section 2. This
depends on a prod deploy stage existing (GAPS #148).

### 7. Preconditions (none of this is switched on before these)

Status as of 2026-11-02:

| # | Precondition | Status |
|---|---|---|
| 1 | Identity isolation (GAPS #181) | Open. Plan to come, as an RBAC change for Joel's approval. |
| 2 | PR identity is read-only | **Met.** The PR what-if identity holds Reader + What-If Operator only (per management group), checked live 2026-11-02. |
| 3 | Required checks and code-owner review | **Met.** The `main-checks` and `main-review` rulesets went live 2026-11-02 (`.github/rulesets/`, #286). `cloud-engineers` has write, and `hexaware-write` is down to read. |
| 4 | Domain teams exist | Open. `field-services-developers` and `field-services-leads` are not created. |
| 5 | Merge policy built and tested | Open. Next in the self-service plan. |

1. **Identity isolation:** pipeline identities move out of
   `rg-pike-dev-sandbox` into a resource group no deploy identity can
   write to (GAPS #181).
2. **PR identity is read-only:** the PR what-if identity has Reader +
   What-If Operator, not Contributor (ADR-0008 decision A). Write
   access now extends beyond the cloud team, and a `pull_request` run
   executes the PR's own code.
3. **Required checks:** the what-if gate is a required check on `main`
   (GAPS #62), and `main` requires code-owner review for protected
   paths (GAPS #69).
4. **Teams exist:** `field-services-developers` and
   `field-services-leads` are created, and CODEOWNERS resolves
   (`cloud-engineers` has write access).
5. **Merge policy built and tested:** a fixture PR for every row of
   section 2's table, each producing the expected allow or deny.

### 8. Sandboxes are hands-on; everything else comes back as a PR

In a sandbox subscription, developers may use Claude and the Azure CLI
directly, inside the sandbox policy baseline and budget. Nothing in a
sandbox is promoted by hand. To take something to dev, qa, uat or prod,
the developer generates Bicep from the sandbox resource group with
`ci/units/scaffold-adoption.sh` and turns it into a managed unit in
their domain through a PR. That PR goes through sections 3 to 6 like any
other.

## Options considered

### A. Cloud team writes and reviews everything (status quo, rejected)

Safe and traceable, but it takes days, and Pike doesn't have the cloud
engineers to make it faster. That pushes teams back to the portal.

### B. Developers use Claude and the Azure CLI directly in shared environments (rejected)

Fast, but there is no record, it needs standing write access, the estate
drifts, and there is no SOC evidence. It undoes the reason this repo
exists. Allowed in sandboxes only (section 8).

### C. A request form only; the AI Dev Factory opens every PR (rejected as the only path)

App teams need no write access, but they can only make the change types
the factory supports. Today that is databases only, and its last three
runs failed. The factory can still be a second front door later, and
its PRs pass through the same merge policy.

### D. One parameterized template per workload (rejected)

This is the `pike-infra-eaas` approach: one `main.bicep` with about 20
parameters, including network ranges, VM passwords and SKUs. It moves
infrastructure knowledge onto the requester instead of removing the
bottleneck, and it has no per-unit gate or drift record.

### E. App teams author; machines review non-prod; leads approve prod (chosen)

## Consequences

- **Non-prod changes take minutes.** The cloud team's review moves from
  every change to protected paths and exceptions only.
- **Write access widens**, so protection lives in rulesets, required
  checks run from `main`, scoped deploy identities and modules that
  bound RBAC, not in "only the cloud team can push". Preconditions 1–3
  carry this weight.
- **SOC change management:** non-prod changes have no human approver.
  The evidence for each one is the PR, the passing required checks, the
  what-if report and the deploy run. Production keeps a human approver.
  Confirm with the SOC auditors that automated merges on non-prod are
  acceptable before the pilot reaches a second domain.
- **The candidates from the 2026-10-28 architecture review become
  accelerators, not prerequisites.** These are the domain topology
  lookup and the workload request file. They make Claude-written units
  smaller and stop Claude guessing resource IDs. App teams can start
  without them.
- `AGENTS.md` §2 ("everything else is gated") and §6 need updating to
  say app teams may author managed units in their own domain.

## Decisions taken (Joel, 2026-10-28)

- **A. Author path:** direct PRs by app teams, usually Claude-authored.
- **B. Field Services ownership:** new teams `field-services-developers`
  and `field-services-leads`. The pattern repeats per domain.
- **C. Non-prod:** auto-merge when every required check passes.
- **D. Prod:** one approval from the domain leads team, plus checks and
  the environment gate.
- **E. Pilot:** Field Services.
- **F. Sandboxes:** hands-on with Claude and the Azure CLI, promoted only
  through a PR.
- **G. Protected paths:** section 2's table, as recommended. Open for
  Joel's review in this PR.

## Open decisions

1. **SOC auditor sign-off** on automated non-prod merges (see
   Consequences).
2. **Who sits in `field-services-leads`**, and how many leads must exist
   before prod approval moves off the cloud team (at least two, so
   prevent-self-review can work).
3. **Required workflow mechanics:** confirm that an organization
   ruleset can require this workflow from `main` on this repo's plan,
   and that it can't be bypassed by repo admins except break-glass.
4. **Field Services shared RG:** whether app teams may add their own
   subnet requests through a narrower path later, or always ask the
   cloud team.
