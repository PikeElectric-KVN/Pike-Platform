# ADR-0008: Pipeline Identity Model for a Team-Owned IaC Repo

**Status:** Accepted by Joel Schrock, 2026-09-26: all five recommendations
in section 7 (A–E), benchmarked against Microsoft's Azure Landing Zones
accelerator and Entra guidance. The PR's CODEOWNERS review (platform-leads)
remains the merge gate. This ADR records decisions; it grants nothing
itself. Each identity, role and grant is created later, by its own reviewed
change, per section 6.
**Date:** 2026-09-26
**Deciders:** Joel Schrock; platform-leads / the cloud team (CODEOWNERS)
**Related:** ADR-0001 (management groups, two subscriptions per domain),
ADR-0006 (safety model), ADR-0007 (deployment units; this resolves its open
decision 1), `docs/rbac-design.md`, `docs/ai-agent-access-model.md`,
`GAPS.md` #40/#44/#61/#62

## Context

**This repo is being handed to Pike's cloud team** as *the* place the
organization creates, changes and maintains everything in Azure (Joel,
2026-09-26). That changes the identity question from "what does this
pipeline need today?" to "what does a team-owned system of record for the
whole tenant need, run safely for years by people who didn't build it?"

Where things stand:

- **One pipeline identity touches Azure from `iac-ci`:**
  `modules/iac-ci-whatif-identity`, with Contributor on one resource group
  (`rg-pike-dev-sandbox`), trusting only `pull_request` OIDC tokens. It
  previews; it can't deploy, and it can't sign in from a push to `main`.
- **Golden-path pipelines have their own per-purpose identities**
  (`build-deploy-api-service-identity`, `tier0/tier1-agent-identity`,
  `ai-agent-factory-identity`), each a user-assigned managed identity
  (UAMI) with a federated credential and narrow scope, per `GAPS.md` #44's
  "stop sharing one client ID across workflows".
- **A lot of the work so far ran under Joel's personal accounts**,
  including `JSchrock-adm` (Global Admin eligible, standing Owner in
  places, `GAPS.md` #43/#45). That's fine for bootstrapping and
  unacceptable for a handed-off system.
- **Deploy on merge (ADR-0007 Phase 3) is built as a dry run**
  (`deploy-units.yml`). Real deploys and the pre-deploy what-if re-check
  both wait on this ADR.
- **The repo's layers have very different blast radii:**
  - `workloads/`: one resource group per unit
  - `connectivity/`: the shared hub
  - `subscription-vending/`: whole subscriptions
  - `landing-zone/`: management groups, tenant-wide policy and RBAC

## Decision (proposed)

### 1. Principles

1. **No person's account is ever a pipeline identity**, and no pipeline
   depends on a person's access. Everything a pipeline uses is declared in
   this repo and owned by the cloud team.
2. **UAMI + federated credential, no secrets.** This is the pattern the
   repo already uses. There are no client secrets to rotate or leak.
   Creating a UAMI needs ordinary Azure RBAC, not Graph admin consent
   (`GAPS.md` #40).
3. **One identity per layer × stage × purpose (plan or deploy).** Never
   one identity for everything; privilege is set by blast radius (layer),
   production separation (stage), and read versus write (purpose). This
   extends `docs/ai-agent-access-model.md`'s rule that no single identity
   accumulates privilege.
4. **Federated to GitHub *environments*, not branches.** Each deploy
   identity trusts only `repo:PikeElectric/pike-platform:environment:<name>`.
   The credential only works inside a job GitHub has allowed into that
   environment, so the environment's protection rules (required reviewers,
   `main`-only deployment branches, no self-approval) are enforced before
   Azure will issue a token. This is the pattern
   `build-deploy-api-service-identity` already uses.
5. **Grants are codified where the scope is created.** A subscription unit
   that creates resource groups also grants the workload deploy identity
   access to exactly those RGs. Access follows the code, and a PR review
   covers both.
6. **Humans use PIM groups, not pipeline identities**, following
   `docs/rbac-design.md` (`Azure - <scope> <Role>`, standing in Non-Prod,
   PIM-eligible in Prod).

### 2. Identity matrix

| Identity | Used by | Trusts (OIDC subject) | Scope and role | Blast radius |
|---|---|---|---|---|
| `id-iac-plan-pr` | `iac-ci` what-if on PRs | `pull_request` | Reader + custom **IaC What-If Operator** role (decision A), eventually at `Pike Root` | Read-only |
| `id-iac-plan-main` | `deploy-units` pre-deploy re-check; nightly drift | `environment:plan` | Same as above | Read-only |
| `id-iac-deploy-workloads-nonprod` | `deploy-units`, nonprod wave | `environment:nonprod` | **Contributor on each `workloads/` Non-Prod unit's RG**, granted by that subscription's unit (principle 5) | One Non-Prod RG per unit |
| `id-iac-deploy-workloads-prod` | `deploy-units`, prod wave | `environment:prod` | Same, for Prod RGs | One Prod RG per unit |
| `id-iac-deploy-connectivity` | `connectivity/` units | `environment:platform` | Network Contributor on the hub RG | Shared hub |
| `id-iac-deploy-subscriptions` | `subscription-vending/` units | `environment:platform` | Subscription creator on the MCA invoice section; Management Group Contributor on the target domain MGs; custom **Resource Group Creator** role plus RBAC Administrator **with an ABAC condition** limiting it to granting Contributor to the workload deploy identities (decision B) | Whole subscriptions |
| `id-iac-deploy-landing-zone` | `landing-zone/` units | `environment:landing-zone` | Management Group Contributor and Resource Policy Contributor at `Pike Root`; RBAC Administrator (conditioned) at `Pike Root` | Tenant-wide |

The workload identities never get subscription-level Contributor, which is
the `AGENTS.md` §3 default. The only identities above resource-group scope
are the three platform layers, and each sits behind its own protected
environment.

### 3. GitHub environments

| Environment | Deployment branches | Required reviewers (GitHub **teams**, never individuals) | Prevent self-review |
|---|---|---|---|
| `plan` | `main` | none (read-only; exists so the main-branch plan identity is environment-bound) | n/a |
| `nonprod` | `main` | none (the PR review and the what-if re-check are the controls) | n/a |
| `prod` | `main` | 1, from the cloud team on-call rotation team | on |
| `platform` | `main` | 1, from the cloud team leads team | on |
| `landing-zone` | `main` | **2**, from the cloud team leads team | on |

Naming teams rather than people means the cloud team inherits this without
editing it (decision C).

### 4. Where identities live and how they're bootstrapped

- **Location:** a dedicated, locked-down RG in a **platform management
  subscription**, separate from every workload (decision D), e.g.
  `rg-platform-iac-identities`. That way no workload's owners can modify
  the identity that deploys them.
- **Declared as a unit:** `landing-zone/pipeline-identities/`, deployed by
  `id-iac-deploy-landing-zone`, so adding or changing an identity or grant
  is a reviewed PR like everything else.
- **Bootstrap is the one manual step.** The landing-zone identity can't
  create itself. A cloud team lead deploys `landing-zone/pipeline-identities/`
  once, by hand, under their own PIM-activated access, following a runbook
  (`docs/runbooks/pipeline-identities.md`, bootstrap section, to be written with the
  first implementation). From then on the pipeline maintains it, and
  re-running the bootstrap is the documented break-glass path if the
  landing-zone identity itself breaks.

### 5. What happens to today's identities

- `iac-ci-whatif-identity` becomes `id-iac-plan-pr`: same trust, but its
  **Contributor** grant is replaced by the What-If Operator role (decision
  A). This is the most urgent change in this ADR. A `pull_request` workflow
  runs the PR branch's own code, so anyone with write access to the repo
  can edit `iac-ci.yml` in a PR and use this identity's token. Today that
  token can write to `rg-pike-dev-sandbox`.
- Golden-path identities (`build-deploy-*`, tier agents, the AI factory)
  are app-pipeline identities, **not** part of this model. They stay as
  they are, and they must never be granted any of the roles above.
- **Joel's personal access is removed from every pipeline path** before
  handoff. Anything that only works because of his access gets an owner
  and a line in `GAPS.md`.
- The `policy-fixtures` test identity (`GAPS.md` #61) is a separate
  *test* identity scoped to a throwaway subscription, not a landing-zone
  identity.

### 6. Rollout: smallest grant first

1. **Phase 3 stage 2 needs only two identities**, both scoped to what
   exists today:
   - `id-iac-plan-main`, with Reader + What-If Operator on
     `rg-pike-dev-sandbox` (and the same change applied to the PR identity)
   - `id-iac-deploy-workloads-nonprod`, with Contributor on
     `rg-pike-dev-sandbox` only

   It also needs the `plan` and `nonprod` environments. That's a
   deliberately tiny first grant. It exercises the whole mechanism (OIDC
   environment trust, the re-check, `az stack`) against one inert sandbox RG.
2. Workload grants grow **one unit at a time**, as subscriptions are
   adopted (ADR-0007 Phase 4) and their subscription units start granting
   RG access (principle 5).
3. The `prod` identity and environment come with the first Prod unit.
4. The platform-layer identities come last, one per layer, each with its
   own ADR-0007 phase.

### 7. Decisions (A–E accepted by Joel, 2026-09-26)

"Evidence" is what each decision was checked against, not general
best-practice folklore.

#### A. Plan identity permissions: custom What-If Operator role (decided)

**Decision:** Reader plus a custom role containing only
`Microsoft.Resources/deployments/whatIf/action` and
`Microsoft.Resources/deployments/validate/action`, assigned broadly
(eventually at `Pike Root`, which also makes tenant-wide nightly drift
detection possible). Plan identities never get write access.

- **Evidence:** Microsoft's ALZ accelerator ships exactly this. In
  `Azure/accelerator-bootstrap-modules`, `alz/github/variables.tf` defines a
  custom "Management Group What If" role with those two actions, paired
  with Reader for the plan identity.
- **Required implementation detail:** with this role, what-if must run
  with `--validation-level providerNoRbac` (az CLI 2.75 or later). Normal
  validation also checks the caller could *deploy*, which a read-only
  identity can't. `ci/what-if-gate/run-gate.sh` needs that flag, in its own
  small PR once this decision is accepted.
- **Why it's urgent for Pike:** see section 5. The current PR identity's
  write access is available to anyone who can open a PR from a branch in
  this repo.
- **Why a custom role is justified:** `docs/rbac-design.md` avoids custom
  roles until there's a specific, named gap. This is one: no built-in role
  grants what-if without write.

#### B. Subscription layer: narrow custom role + constrained delegation (decided)

**Decision:** no subscription-level Contributor for
`id-iac-deploy-subscriptions`. Instead:

1. A custom **Resource Group Creator** role (resource group read/write and
   tag write) on the subscriptions it vends.
2. **RBAC Administrator with an ABAC condition**, so it can only assign
   *Contributor*, and only to the workload deploy identities.

- **Evidence:** Microsoft's subscription-vending pattern (the AVM
  `sub-vending` pattern module and ALZ vending guidance) creates the
  subscription, its RGs and its role assignments as one reviewed
  deployment. Azure role-assignment conditions exist for exactly this kind
  of constrained delegation: limiting which roles a principal may assign,
  and to whom.
- **Verify on the first real vend:** the principal that creates a
  subscription through the alias API typically ends up as its Owner. The
  vending unit should remove that standing Owner as its last step, leaving
  only the narrow grants above. Confirm the behaviour on Pike's MCA billing
  setup rather than assume it.

#### C. Approvals: humans where the blast radius is (decided)

**Decision:** section 3's table. No approval for `plan` or
`nonprod`; one approver for `prod` and `platform`; two for `landing-zone`.
Always GitHub teams, with "prevent self-review" on.

- **Evidence:** ALZ's accelerator takes a list of apply approvers, and can
  create a dedicated approval team for them. The two-person ("four-eyes")
  rule on production changes is the standard control SOC/SOX auditors test.
  Here it comes from two distinct approvals: the PR review (CODEOWNERS) and
  the environment approval, with the author blocked from the second.
- **Deliberately no approval on low-risk paths:** approval gates on
  everything train people to rubber-stamp. The what-if gate is the control
  for nonprod.
- This also answers `docs/rbac-design.md`'s open question on the prod
  approver pool: the cloud team on-call rotation team.

#### D. Location: a platform management subscription, not "Identity" (decided)

**Decision:** a dedicated RG (e.g. `rg-platform-iac-identities`) in
a **platform management subscription**, protected by:
- a `CanNotDelete` lock;
- Deployment Stack deny settings;
- access for cloud-team leads only, through PIM;
- activity logs sent to security monitoring.

- **Evidence:** ALZ's accelerator deploys its pipeline identities into a
  separate bootstrap subscription (usually the management subscription),
  apart from all workloads.
- **Correction to this ADR's first draft**, which suggested the existing
  Shared Services → Identity subscription. In ALZ terms, the "Identity"
  landing zone usually hosts identity *infrastructure* such as domain
  controllers, not pipeline identities, and tenant discovery didn't record
  what Pike's contains. If it hosts domain controllers, vend a small
  platform management subscription instead. That's also the natural home
  for self-hosted runners and platform logs later.

#### E. Break-glass for people: Entra emergency-access accounts (decided)

**Decision:** follow Microsoft Entra's emergency-access guidance.

- **Two** cloud-only accounts on the `*.onmicrosoft.com` domain, tied to
  no person, with **permanent** Global Admin. Not through PIM, since PIM
  may be what's broken.
- **Phishing-resistant authentication** (FIDO2 keys, stored physically
  apart). Excluded from at least one Conditional Access policy, so a bad
  policy can't lock everyone out.
- **Every sign-in alerts** to whoever is on call. Any use is an incident.
- **Tested quarterly.** After any use, a short post-incident review, with
  portal changes reconciled back into code (the nightly drift check will
  surface them).
- **Pipeline identities** get their own break-glass: the section 4
  bootstrap runbook.

#### Also adopt (not decisions, just the standard)

- **Immutable-ID OIDC subjects** for every federated credential
  (`repo:PikeElectric@<orgId>/pike-platform@<repoId>:environment:<name>`).
  `modules/iac-ci-whatif-identity` already does this. It stops a renamed
  or recreated repo from inheriting trust.
- **Pin third-party Actions to commit SHAs** in every workflow that holds
  a deploy identity. That's the standard supply-chain control for CI with
  cloud credentials.
- **Alert on role-assignment changes** made by anything other than the
  pipeline identities. Access drift is the drift that matters most.

## Options considered

- **One powerful pipeline identity (for example Owner at `Pike Root`)**:
  rejected. A single leaked token or a bad merge could do anything,
  anywhere. It contradicts `AGENTS.md` §3/§6 and every existing identity
  module in this repo.
- **App registrations with client secrets**: rejected. They mean secrets
  to rotate and leak, and creating them needs Graph admin consent
  (`GAPS.md` #40). UAMIs with federated credentials need neither.
- **Branch-based OIDC subjects (`ref:refs/heads/main`)**: rejected for
  deploy identities. Anything that runs on `main` could use them, whereas
  environment subjects put GitHub's protection rules in front of Azure's
  token.
- **Per-unit identities**: considered. They give the narrowest blast
  radius, but the identity count grows with the number of units (hundreds).
  Per-layer × stage identities with per-RG *grants* get most of the benefit
  (a workload identity can only touch RGs that were explicitly granted) at
  a manageable scale. Revisit if a domain needs hard isolation.

## Consequences

- **The cloud team inherits a system with no personal dependencies.** Every
  identity and grant is in the repo, reviewed like code, and owned by
  CODEOWNERS.
- **Access grows only through PRs.** A workload identity can deploy an RG
  only after a subscription unit grants it, and that grant is visible in
  review and in what-if.
- **Real deploys need a human-approved environment for anything above
  Non-Prod workloads**, and GitHub records who approved each deploy.
- **The cost is up-front setup:** seven identities, five environments,
  two small custom roles (What-If Operator, Resource Group Creator), one
  bootstrap runbook, and two emergency-access accounts. All of it is
  one-time.

## Compliance note (SOC 1 / SOC 2)

- **Separation of duties:** PR review, plus environment approval with
  "prevent self-review".
- **Least privilege:** per-layer, per-stage identities with per-RG grants.
- **No shared or personal credentials** in automation, and no secrets.
- **Every privileged action is attributable:** GitHub deployment history
  plus the Azure activity log under a named identity.
- **Periodic access review:** PIM for humans; identity grants are
  code-reviewed.

A to E are decided (section 7). The first changes, in order, each a reviewed
PR: (1) `--validation-level providerNoRbac` in the what-if gate, which is
safe under today's Contributor grant too; (2) the What-If Operator role, and
switching the PR identity to it (section 5); (3) section 6's rollout step 1.
