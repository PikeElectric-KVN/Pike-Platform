# Deployment units

Tooling for [ADR-0007](../../docs/adr/0007-deployment-units-and-change-scoped-ci.md):
the repo is organized into **deployment units** so a change previews and
deploys only what it affects, not the whole tenant.

A unit is a folder under one of the unit roots (`landing-zone/`,
`subscription-vending/subscriptions/`, `connectivity/`, `workloads/`) that
contains:

- `unit.json`: the manifest ([schema](unit.schema.json))
- `main.bicepparam`: exactly one, whose `using` line points at a module
  (or at a local `main.bicep` in the same folder that composes modules)

One unit = one resource group (or one subscription / management group /
tenant-scope deployment) = one Deployment Stack.

**Status:** Phase 2 done. The repo's param files now live in units (the old
`environments/` folder is retired, and CI rejects it if it reappears).
Nothing deploys yet. Phase 3 stage 1 (dry run) is `.github/workflows/deploy-units.yml`: on every merge to `main` it publishes the deploy plan (`deploy-plan.sh`) to the job summary and deploys nothing. Stage 2 (real deploys) waits on a deploy identity (ADR-0008).

Current units:
- `workloads/field-services/nonprod/rg-pike-dev-sandbox/`: active, previewed
  by the what-if gate.
- `workloads/acme-services/nonprod/rg-acme-services-{shared,dev,qa}/`:
  **planned** (`"status": "planned"`). The subscription hasn't been vended
  yet, so there's no `subscriptionId`. Lint, `build-params` and PSRule still
  check them; the what-if gate skips them. Set the real `subscriptionId` and
  remove `status` in the PR that vends the subscription.

## Scripts

| Script | What it does |
|---|---|
| `validate-units.sh [--json]` | Finds and validates every unit: schema (read from `unit.schema.json`), scope IDs (planned units may omit `subscriptionId`), `main.bicepparam`/`using`, unique names, no nesting, one unit per RG, one subscription unit per subscription, `dependsOn` exists and is acyclic. Runs in `iac-ci`'s lint job, which also runs `az bicep build-params` and PSRule on every unit. |
| `affected-units.sh --base <ref>` | Lists the units a change affects, and why: files changed in the unit folder, a module it uses changed (followed through composing modules), a `dependsOn` unit's manifest changed, a global file changed (gate or unit tooling, `noise.json`, `bicepconfig.json`: preview only), or `ps-rule.yaml` changed (`staticOnly`: lint and PSRule, no what-if). Docs, tests and fixtures under `ci/` affect nothing. Flags `wideBlastRadius`. |
| `deploy-plan.sh --units <affected.json>` | The ordered deploy plan for a merge: which affected units would deploy (active `workloads/` RG units only in Phase 3), in dependsOn order, nonprod before prod (prod marked as needing approval), with the exact `az stack group create` command for each. Everything skipped is listed with a reason. Never runs anything. |
| `prod-release.sh --check-tag \| --previous \| --affected \| --filter \| --commits` | The prod release steps of `deploy-prod.yml` (plan PS-3): refuses a tag that isn't `prod/YYYY.MM.DD-N` on a commit on `main`; finds the last `prod/` tag that deployed successfully (the diff base; none means first-ever, every granted unit); keeps only the prod wave's units on `granted-prod-units.txt` (missing file = empty); lists the commits whose PRs' `what-if:allow-` labels carry forward. git and jq only. Runbook: `docs/runbooks/deploy-to-prod.md`. |
| `provider-preflight.sh --units <deploy-units.json>` | Before a deploy, checks that every resource provider each unit's template uses (derived from the compiled ARM, nested deployments included: `lib/required-providers.jq`; a module the unit's parameter file certainly switches off, such as `if (!empty(x))` with `x` unset, doesn't count, and any condition it can't resolve still does) is registered on the unit's subscription, with read-only `az provider show`. One error per subscription names the missing providers and the `az provider register` commands to ask the cloud team for. [`required-providers.json`](required-providers.json) says which namespaces to check and why the rest aren't. Runs in `iac-ci`'s what-if job (blocks the PR) and before `deploy-units`' what-if re-check. |
| `scaffold-adoption.sh <subscription\|resource-group>` | Scaffolds **draft** `mode: adoption` units for an existing subscription (ADR-0007 Phase 4). `subscription` works from an inventory snapshot (`ci/inventory/`): it declares the subscription's resource groups and subscription tags exactly as live, and skips and reports RGs that Azure manages (`managedBy`). `resource-group` works from an `az group export` (ARM JSON or Bicep): the export becomes a draft `main.bicep` that `dependsOn` the subscription unit. It never overwrites a unit and needs no Azure access. Iterate each draft until the what-if gate shows zero diff. |
| `generate-from-request.sh <request>… \| --all \| --check \| --resolve <request>` | [ADR-0012](../../docs/adr/0012-workload-request-files.md): expands `workload-requests/<domain>/<workload>.json` into `modules/app-platform-stack` units, one per environment, using `domains/<domain>.json` for topology. Generated params carry a `GENERATED` header, and it never overwrites a hand-written unit. `--check` (in `iac-ci`'s lint job) fails if a generated unit is missing, stale, hand-edited or has lost its request. `--resolve` looks up the GitHub repo ID and Entra object IDs once and writes them into the request, so generation and checks are offline. A thin wrapper around the request engine, [`platform-mcp/pike_request_engine`](../../platform-mcp/pike_request_engine/__init__.py), so it needs `uv`. See [workload-requests/](../../workload-requests/README.md). |
| `bicep-impact.sh --module <path>` | "Who consumes this module?" Moved here from `ai-dev-factory/orchestrator/`; the old path still works. |

`iac-ci`'s what-if job runs `affected-units.sh` and passes the result to the
[what-if gate](../what-if-gate/README.md), which previews each affected unit
in that unit's own `mode`.

## Adopting an existing subscription (Phase 4)

1. **Snapshot** the tenant (`ci/inventory/`).
2. **Subscription unit:**

   ```bash
   bash ci/units/scaffold-adoption.sh subscription --inventory <snapshot-dir> \
     --subscription-id <id> --domain <slug> --stage <nonprod|prod>
   ```
3. **For each resource group:** export it as **ARM JSON**, then scaffold its
   unit. `--skip-all-params` keeps values literal, so the draft matches live.
   JSON, not Bicep, because the scaffolder **curates** JSON exports: it
   drops platform defaults, Azure-managed state and secrets
   (`lib/export-curation.jq`), which were ~90% of the first real export,
   and reports what it dropped:

   ```bash
   az group export --name <rg> --subscription <id> --skip-all-params > <rg>.json
   ```

   ```bash
   bash ci/units/scaffold-adoption.sh resource-group --export <rg>.json \
     --subscription-id <id> --resource-group <rg> --domain <slug> --stage <nonprod|prod>
   ```
4. **Open a PR** and iterate until the what-if gate shows zero diff.
   Exports are drafts: expect what-if noise and resource types export can't
   handle. Record genuine noise in `ci/what-if-gate/noise.json`, with a
   reason.

⚠️ **Export needs more than Reader.** `az group export` requires
`Microsoft.Resources/subscriptions/resourceGroups/exportTemplate/action`,
which Reader doesn't include. So the read-only plan identity (ADR-0008) can't
export today. For the pilot, a person with the right access runs the export.
Automating it means either adding that one action to the What-If Operator
role or a separate export role: an RBAC decision.

## Example `unit.json`

```json
{
  "$schema": "../../../../ci/units/unit.schema.json",
  "name": "acme-services-nonprod-rg-acme-services-dev",
  "scope": "resourceGroup",
  "subscriptionId": "00000000-0000-0000-0000-000000000000",
  "resourceGroup": "rg-acme-services-dev",
  "mode": "adoption",
  "stage": "nonprod",
  "stack": { "actionOnUnmanage": "detachAll", "denySettingsMode": "none" },
  "dependsOn": ["acme-services-nonprod-subscription"]
}
```

`mode: adoption` is for existing resources being codified. The what-if gate
requires zero diff against live before merge, so adopting a resource never
changes it. `stack` values are the real `az stack` options; ADR-0006 says
use `detachAll` and `none` until a unit is `managed` and trusted.

## Running locally

```bash
bash ci/units/validate-units.sh
```

```bash
bash ci/units/affected-units.sh --base origin/main | jq .
```

```bash
pwsh -c "Invoke-Pester ci/units/units.tests.ps1 -Output Detailed"
```
