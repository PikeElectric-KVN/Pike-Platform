# pike-platform

Infrastructure-as-code, policy, and golden-path source for Pike's DevOps
platform. This repo is the Phase 0/1 deliverable from
`Pike-Platform-Marching-Orders.md` — the actual code, not just the plan.

**Start here:** `GAPS.md` lists everything still unresolved — item 0 is now
the brownfield/compliance sequencing issue and gates everything else.
Read it before writing new code.

## Structure

```
Pike-Platform-Marching-Orders.md   The plan this repo implements. Read first.
GAPS.md                            Every open question, consolidated. Read second.

modules/            Bicep modules, each wrapping an Azure Verified Module (AVM)
                     with Pike's own defaults (tags, diagnostics, naming, RBAC-only
                     access). Never consume AVM directly — go through these.
  network/           VNet + subnets
  key-vault/          RBAC-only, purge protection forced on, private in prod
  storage-account/    Public blob access forced off, private in prod
  aks/                Workload Identity on, local accounts disabled, no GitOps
                       bootstrap baked in (deliberately separate — see GAPS.md #9)

policies/            Azure Policy definitions (JSON). Written and testable now;
                     assignment at management-group scope is blocked on Global
                     Admin — see docs/day-one-bootstrap.md for the sequence.

golden-paths/        Spec + eventual scaffold for each self-service "golden path."
                     new-service/SPEC.md is a draft — it has open questions,
                     not final answers. Don't build the scaffold until they're
                     answered (see GAPS.md #3).

environments/        Per-environment parameter files (dev/staging/prod).
                     dev is safe to deploy against any subscription today.
                     staging/prod use placeholder values — see GAPS.md #4.

.github/
  workflows/
    iac-ci.yml        Lint, security scan, what-if, cost estimate, policy check.
                       Runs on every PR.
    iac-deploy.yml     Dev → staging → prod, environment-gated. Prod requires a
                       GitHub Environment "required reviewers" rule configured
                       in repo settings — not in this file.
    vend-subscription.yml  Self-service subscription vending (sandbox or
                       landing-zone). Not yet functional end to end — see
                       GAPS.md #13, #17.
  CODEOWNERS           Enforces peer-review-from-outside-author on infra changes.

docs/
  naming-and-tagging.md    Naming pattern + mandatory tags every module applies.
  rbac-design.md           Entra ID group structure, PIM config, role mapping.
                           Fully specified; only the final `az` commands are
                           blocked on Global Admin.
  environment-strategy.md  Subscription-per-workload-per-environment strategy,
                           plus the sandbox pattern (network-isolated, Owner
                           granted freely, budget-capped) for team/individual
                           self-service dev environments.
  compliance-considerations.md  SOC 1 / SOC 2 implications — read before
                           touching any existing (brownfield) subscription.
  day-one-bootstrap.md     Ordered checklist for the moment Global Admin lands.
                           Now starts with a Phase -1: brownfield discovery
                           and compliance coordination, not straight to build.

infra/
  subscription-alias.bicep  Tenant-scope template creating a new subscription.
                            Backs vend-subscription.yml. Not yet deployed —
                            see GAPS.md #18.
```

## What works today, without Global Admin

- `modules/*` — build and `what-if` against any subscription you have access to
  (once compiled for real — see the note below).
- `policies/*` — validate definitions locally; assignment is the only blocked step.
- `docs/rbac-design.md` — fully designed; only the final apply is blocked.
- CI workflow — runs lint/what-if/policy-check on every PR against a test subscription.

## What's blocked until Global Admin is live

See `docs/day-one-bootstrap.md` for the full ordered sequence. Short version:
Entra ID/PIM configuration, management group hierarchy, subscription vending,
policy assignment at scope, and the real landing zone deploy.

## First thing to do with this repo

**Nothing here has touched a real Bicep compiler yet** (this was authored in
an environment without Azure CLI or network access to the Bicep module
registry). First step, in order:

```bash
git init && git add . && git commit -m "Initial platform scaffold"
az bicep build --file modules/network/main.bicep
az bicep build --file modules/key-vault/main.bicep
az bicep build --file modules/storage-account/main.bicep
az bicep build --file modules/aks/main.bicep
```

Fix whatever AVM parameter-name mismatches show up (AVM modules do rename
params between minor versions) before doing anything else. This is exactly
the kind of work to hand to Claude Code with this repo and `GAPS.md` open —
compiler-driven fixes, not design decisions.

## Conventions

See `docs/naming-and-tagging.md` before adding a new module or resource.
See `CONTRIBUTING.md` before opening a PR.
