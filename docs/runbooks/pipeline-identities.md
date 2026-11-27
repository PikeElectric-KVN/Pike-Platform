# Runbook: Pipeline Identities (ADR-0008)

Manual procedures for the pipeline identities defined in
[ADR-0008](../adr/0008-pipeline-identity-model.md). These are the few steps
that can't run through the pipeline itself, because they create or change
the identities and roles the pipeline runs as. Each one is a gated change
(`AGENTS.md` §2): a cloud team lead runs it under their own PIM-activated
access, never under a pipeline identity and never under an agent.

Once `landing-zone/` units deploy (ADR-0007 Phase 5), these become a
`landing-zone/pipeline-identities/` unit, and this runbook shrinks to the
bootstrap and break-glass sections.

---

## Make the PR plan identity read-only (ADR-0008 decision A)

**What:** replace the PR what-if identity's **Contributor** grant on
`rg-pike-dev-sandbox` with **Reader + Pike IaC What-If Operator**.

**Why it's urgent:** a `pull_request` workflow runs the PR branch's own
code, so anyone with write access to the repo can edit `iac-ci.yml` in a
PR and use this identity's token. Today that token can write to the RG.

**Blast radius:** one inert sandbox RG, plus one tenant-level custom role
definition. There's no change to any workload or existing subscription.

### Before you start

- [ ] **#78 is merged** (the what-if gate uses `--validation-level
      providerNoRbac`). Without it, what-if fails as soon as the identity
      loses Contributor, because default validation checks deploy
      permission.
- [ ] This change (the two modules) is merged.
- [ ] You can activate, through PIM:
  - at the management group you deploy the role to: a role that allows
    `Microsoft.Authorization/roleDefinitions/write` (Owner, User Access
    Administrator, or Role Based Access Control Administrator);
  - on `rg-pike-dev-sandbox`: a role that allows role assignment
    write/delete (the same roles, at that scope).
- [ ] Decide the management group. ADR-0008 says **Pike Root**, so the same
      role definition later covers every subscription. Use its management
      group **ID**, not its display name:

```bash
az account management-group list --query "[].{id:name, displayName:displayName}" -o table
```

Set these for the steps below:

```bash
MG_ID="<pike-root-management-group-id>"
SUB_ID="03614ca2-2e7d-4eb7-b2ec-293e243f9dc3"   # Field Services - Non-Prod (rg-pike-dev-sandbox)
RG="rg-pike-dev-sandbox"
IDENTITY="id-iac-ci-whatif-dev-eastus2-001"
```

### 1. Create the What-If Operator role (once per tenant)

Preview it first, then deploy:

```bash
az deployment mg what-if --management-group-id "$MG_ID" --location eastus2 \
  --template-file modules/iac-whatif-operator-role/main.bicep
```

```bash
az deployment mg create --management-group-id "$MG_ID" --location eastus2 \
  --name iac-whatif-operator-role \
  --template-file modules/iac-whatif-operator-role/main.bicep
```

Capture the role GUID:

```bash
ROLE_GUID=$(az deployment mg show --management-group-id "$MG_ID" --name iac-whatif-operator-role \
  --query properties.outputs.roleDefinitionGuid.value -o tsv); echo "$ROLE_GUID"
```

**Expected:** what-if shows exactly one **Create**, a
`Microsoft.Authorization/roleDefinitions` resource with two actions
(`deployments/whatIf/action`, `deployments/validate/action`).

### 2. Redeploy the identity with the new roles

Reuse the identity's **current** tag values, so the redeploy doesn't change
them:

```bash
az identity show -g "$RG" -n "$IDENTITY" --subscription "$SUB_ID" --query tags -o json
```

Then preview and deploy, filling the three tag parameters from that output:

```bash
az deployment group what-if -g "$RG" --subscription "$SUB_ID" \
  --template-file modules/iac-ci-whatif-identity/main.bicep \
  --parameters githubOrgId=2332488 githubRepoId=1383830109 \
    costCenter="<CostCenter tag>" owner="<Owner tag>" applicationName="<Application tag>" \
    whatIfOperatorRoleDefinitionGuid="$ROLE_GUID"
```

**Expected:** two **Create**s (the Reader and What-If Operator role
assignments), and the identity itself **NoChange**. If the identity or its
federated credential shows **Modify** or **Delete**, stop: the parameters
don't match what's deployed. A changed identity could change its client ID,
and that would break `vars.AZURE_CLIENT_ID`.

```bash
az deployment group create -g "$RG" --subscription "$SUB_ID" --name iac-ci-whatif-identity-readonly \
  --template-file modules/iac-ci-whatif-identity/main.bicep \
  --parameters githubOrgId=2332488 githubRepoId=1383830109 \
    costCenter="<CostCenter tag>" owner="<Owner tag>" applicationName="<Application tag>" \
    whatIfOperatorRoleDefinitionGuid="$ROLE_GUID"
```

### 3. Remove the old Contributor assignment

Incremental deploys never delete, so step 2 did **not** remove Contributor.
Remove it explicitly:

```bash
PRINCIPAL_ID=$(az identity show -g "$RG" -n "$IDENTITY" --subscription "$SUB_ID" --query principalId -o tsv)
```

```bash
az role assignment delete --assignee "$PRINCIPAL_ID" --role Contributor \
  --scope "/subscriptions/$SUB_ID/resourceGroups/$RG"
```

### 4. Verify

```bash
az role assignment list --assignee "$PRINCIPAL_ID" --all \
  --query "[].{role:roleDefinitionName, scope:scope}" -o table
```

**Expected:** exactly two rows, **Reader** and **Pike IaC What-If
Operator**, both on `rg-pike-dev-sandbox`. No Contributor, and nothing
anywhere else.

Then re-run `iac-ci` on any open IaC PR, for example with an empty commit or
by re-running the job. The `what-if` job should pass, with the same plan as
before (4 create, 1 ignore for the sandbox unit).

### Rollback

If the `what-if` job fails with an authorization error after step 3,
restore the old grant immediately, then investigate:

```bash
az role assignment create --assignee-object-id "$PRINCIPAL_ID" --assignee-principal-type ServicePrincipal \
  --role Contributor --scope "/subscriptions/$SUB_ID/resourceGroups/$RG"
```

Likely causes:
- #78 isn't on the branch the PR ran from (no `providerNoRbac`);
- the What-If Operator assignment is on the wrong scope;
- role propagation hasn't finished (it can take a few minutes).

### Known side effect

`iac-ci`'s `policy-fixtures` job uses this same identity to create policy
definitions. It already fails today for lack of subscription-scope rights
(`GAPS.md` #61), and it will keep failing. ADR-0008 §5 gives it its own
*test* identity instead. This change doesn't make it worse.

---

## Grant the plan identity read access on adopted subscriptions

So CI can run what-if on units the repo has adopted. Both roles are
read-only, so this cannot change anything.

**id-iac-plan-main's grants are in code** (2026-11-05):
`modules/iac-plan-read-grants`, one instance per identity under
`instances/`. To grant a newly adopted subscription or management group,
add it to the instance and apply with the command in the instance's
header. The commands below are still how `id-iac-plan-pr`'s grants are
made; moving those into the module means removing its hand-made
assignments first (they'd collide on name).

**Scoping rule:** grant at a **management group once every subscription
under it is adopted**; otherwise grant per subscription. That stops the
assignment count growing with the estate, without ever granting read beyond
what is adopted. Check before granting:

```bash
az account management-group show --name <mg> --expand --query "children[].displayName" -o tsv
```

**The grant** (repeat per scope; `<principal>` is the plan identity's
principalId):

```bash
az role assignment create --assignee-object-id <principal> --assignee-principal-type ServicePrincipal --role "Reader" --scope <scope>
```

```bash
az role assignment create --assignee-object-id <principal> --assignee-principal-type ServicePrincipal --role "Pike IaC What-If Operator" --scope <scope>
```

**Verify** (expect exactly those two roles, and nothing wider):

```bash
az role assignment list --scope <scope> --query "[?principalId=='<principal>'].roleDefinitionName" -o tsv
```

`GAPS.md` #64 records which scopes are granted today and why, including
why this is not assigned at `mg-pikeroot` yet.

**A subscription or management group outside `mg-pikeroot`'s subtree**
(e.g. one sitting directly under the tenant root) cannot be granted
`Pike IaC What-If Operator` at all -- its `assignableScopes` is limited to
`mg-pikeroot`, and Azure does not allow widening a role's
`assignableScopes` from a deployment scope outside the new scope, nor
reusing the role's name at a second scope. For exactly this case, a
second role definition, `Pike IaC What-If Operator (Tenant Root)`
(`0e163610-d75f-57a6-a935-917ed52e4d05`, `assignableScopes: [tenant
root]`), was deployed from
`modules/iac-whatif-operator-role/main.bicep` with `roleName` overridden:

```bash
az deployment mg create --management-group-id <tenant-root-id> --location eastus2 \
  --name iac-whatif-operator-role-tenantroot \
  --template-file modules/iac-whatif-operator-role/main.bicep \
  --parameters assignableScopes='["/providers/Microsoft.Management/managementGroups/<tenant-root-id>"]' \
    roleName="Pike IaC What-If Operator (Tenant Root)"
```

Use this role (paired with Reader, same as always) only for scopes
genuinely outside `mg-pikeroot`'s subtree -- everything else keeps using
the original, narrower role. See `GAPS.md` #64 for the current grant list
and the reasoning.

## Bootstrap stage 2: id-iac-plan-main and id-iac-deploy-workloads-nonprod (ADR-0008 §6 step 1)

**What:** create the two identities ADR-0008 §6 says stage 2 needs first,
both scoped to `rg-pike-dev-sandbox` only — the same inert RG
`id-iac-plan-pr` already targets. `id-iac-deploy-workloads-nonprod` is the
first write-capable pipeline identity in this tenant; keeping it scoped to
one throwaway RG (decided 2026-09-30, not the default in ADR-0008 §6,
which only says "scoped to what exists today") proves the whole
mechanism — environment-scoped OIDC, the pre-deploy what-if re-check,
`az stack group create` — before any real workload RG is granted access.

**Blast radius:** one inert sandbox RG. No change to any real workload or
subscription. `rg-pdf-extractor-{dev,qa,uat}` (same subscription) are
deliberately NOT granted here — `ci/units/granted-nonprod-units.txt` keeps
`deploy-units.yml`'s deploy job from attempting them until a later,
separate, reviewed change grants this identity Contributor there too
(ADR-0008 principle 5).

### Before you start

- [ ] `modules/iac-plan-main-identity` and `modules/iac-deploy-workloads-nonprod-identity`
      are merged.
- [ ] You can activate, through PIM, a role that allows role assignment
      write on `rg-pike-dev-sandbox` (Owner, User Access Administrator, or
      Role Based Access Control Administrator).

```bash
SUB_ID="03614ca2-2e7d-4eb7-b2ec-293e243f9dc3"   # Field Services - Non-Prod (rg-pike-dev-sandbox)
RG="rg-pike-dev-sandbox"
```

### 1. Deploy id-iac-plan-main

```bash
az deployment group what-if -g "$RG" --subscription "$SUB_ID" \
  --template-file modules/iac-plan-main-identity/main.bicep \
  --parameters githubOrgId=2332488 githubRepoId=1383830109 \
    costCenter="<CostCenter tag>" owner="<Owner tag>" applicationName="<Application tag>" \
    whatIfOperatorRoleDefinitionGuid="<role GUID from modules/iac-whatif-operator-role>"
```

**Expected:** three **Create**s (the identity, its Reader assignment, its
What-If Operator assignment).

```bash
az deployment group create -g "$RG" --subscription "$SUB_ID" --name iac-plan-main-identity \
  --template-file modules/iac-plan-main-identity/main.bicep \
  --parameters githubOrgId=2332488 githubRepoId=1383830109 \
    costCenter="<CostCenter tag>" owner="<Owner tag>" applicationName="<Application tag>" \
    whatIfOperatorRoleDefinitionGuid="<role GUID from modules/iac-whatif-operator-role>"
```

Capture the client ID for the GitHub repo variable below:

```bash
az deployment group show -g "$RG" --subscription "$SUB_ID" --name iac-plan-main-identity \
  --query properties.outputs.clientId.value -o tsv
```

### 2. Deploy id-iac-deploy-workloads-nonprod

```bash
az deployment group what-if -g "$RG" --subscription "$SUB_ID" \
  --template-file modules/iac-deploy-workloads-nonprod-identity/main.bicep \
  --parameters githubOrgId=2332488 githubRepoId=1383830109 \
    costCenter="<CostCenter tag>" owner="<Owner tag>" applicationName="<Application tag>"
```

**Expected:** two **Create**s (the identity, its Contributor assignment on
`rg-pike-dev-sandbox` — nowhere else).

```bash
az deployment group create -g "$RG" --subscription "$SUB_ID" --name iac-deploy-workloads-nonprod-identity \
  --template-file modules/iac-deploy-workloads-nonprod-identity/main.bicep \
  --parameters githubOrgId=2332488 githubRepoId=1383830109 \
    costCenter="<CostCenter tag>" owner="<Owner tag>" applicationName="<Application tag>"
```

```bash
az deployment group show -g "$RG" --subscription "$SUB_ID" --name iac-deploy-workloads-nonprod-identity \
  --query properties.outputs.clientId.value -o tsv
```

### 3. Create the GitHub environments

Per ADR-0008 §3: neither `plan` nor `nonprod` needs required reviewers —
the PR review and the what-if re-check are the controls for these two.
Those controls live in `deploy-units.yml` on `main`, so both
environments must also be restricted to `main` — otherwise a workflow on
any pushed branch can declare the environment and get the identity's
token without either control (`GAPS.md` #140). `platform` (subscription
vending) additionally requires a reviewer.

```bash
R=repos/PikeElectric/pike-platform/environments
for e in plan nonprod; do
  echo '{"deployment_branch_policy":{"protected_branches":false,"custom_branch_policies":true}}' \
    | gh api -X PUT "$R/$e" --input -
  gh api -X POST "$R/$e/deployment-branch-policies" -f name=main -f type=branch
done
echo '{"reviewers":[{"type":"User","id":<reviewer-github-user-id>}],"prevent_self_review":false,
       "deployment_branch_policy":{"protected_branches":false,"custom_branch_policies":true}}' \
  | gh api -X PUT "$R/platform" --input -
gh api -X POST "$R/platform/deployment-branch-policies" -f name=main -f type=branch
```

Check with `gh api "$R/<env>" --jq '.protection_rules'`: every
environment should show a `branch_policy` rule, and `platform` a
`required_reviewers` rule too. Re-running a bare `PUT` without the body
above can clear these settings.

### 4. Set repo variables

```bash
gh variable set AZURE_PLAN_CLIENT_ID --body "<id-iac-plan-main client ID>"
gh variable set AZURE_DEPLOY_CLIENT_ID --body "<id-iac-deploy-workloads-nonprod client ID>"
gh variable set DEPLOY_WHATIF_ENABLED --body "true"
```

`AZURE_TENANT_ID` should already be set (the PR what-if gate uses it too).

### 5. Verify

Merge any change that affects `rg-pike-dev-sandbox` (or push an empty
commit) and check the `deploy-units` run: `whatif-recheck` should pass
under `environment: plan`, and `deploy` should show the sandbox unit
**deploying** and the three `rg-pdf-extractor-*` units **skipped** (not on
`ci/units/granted-nonprod-units.txt` yet) in its job summary.

### Granting a real workload RG later

When a unit is ready for real deploys: (1) add a Contributor role
assignment for `id-iac-deploy-workloads-nonprod`'s `principalId` to that
RG's own subscription unit (ADR-0008 principle 5 — never to this
identity's own module), (2) add the unit's name to
`ci/units/granted-nonprod-units.txt`, in the same PR. Never add a name to
the allowlist before the grant it depends on is actually live.

Prefer the template below to hand-typed commands, especially when the
unit reaches outside its own RG.

### Grant a workload RG from code

**What:** `modules/iac-deploy-workloads-nonprod-rg-grant` gives
`id-iac-deploy-workloads-nonprod` everything it needs to deploy one
workload RG, as one subscription-scope deployment. Each RG has its own
reviewed parameter file under `instances/`. It grants:

- Contributor plus a conditioned RBAC Grantor on the app RG;
- optionally, a conditioned Grantor on each shared RG the unit assigns
  roles in (`sharedResourceGroups`: AcrPush and AcrPull on a registry,
  Container Apps Contributor on an environment RG), with no Contributor
  there;
- Pike IaC Deploy Network Joiner on a shared RG's VNet and on each
  private DNS zone the unit uses;
- Reader and What-If Operator for `id-iac-plan-main` on the app RG and,
  unless a shared RG sets `plan: false`, the shared RGs, for the
  pre-deploy what-if re-check.

Every unit in `ci/units/granted-nonprod-units.txt` has an instance named
after it (`instances/<unit name>.bicepparam`), and
`modules/pipeline-identity.tests.ps1` fails the PR otherwise. The one
exception is `rg-pike-dev-sandbox`, which the identity modules grant
themselves. **Adding a unit:** copy the closest instance, set its RGs and
allowlists (the roles the unit's templates assign), preview, deploy, and
add the unit to the list in the same PR.

**Adopting grants made by hand:** Azure refuses a second assignment of
the same role to the same principal at the same scope. So an RG granted
by hand is codified with its live assignment names (`appAssignmentNames`,
and `assignmentNames` per shared RG), read with `az role assignment list`;
the what-if must show no creates. Field Services' six instances were
codified this way on 2026-11-03.

The first instance is `mdm-nonprod-rg-mdm-dev.bicepparam`. Decided
2026-10-30: the pipeline deploys `rg-mdm-dev`, and `rg-mdm-shared` (VNet,
hub peering, DNS links, registry) stays a cloud-team deploy, the same
split as Field Services.

**Who:** a cloud team lead, under their own access: Owner or User Access
Administrator on the subscription, plus role-assignment write on each
zone's RG. Never a pipeline identity.

1. **Create the Network Joiner role (once per tenant).** Its GUID is
   fixed: `guid(mg-pikeroot, roleName)`, which is the value the instances
   pass.

   ```bash
   az deployment mg create --management-group-id mg-pikeroot --location eastus2 \
     --name iac-deploy-network-joiner-role \
     --template-file modules/iac-deploy-network-joiner-role/main.bicep
   ```

   **Expected:** one Create, `Pike IaC Deploy Network Joiner`, GUID
   `c633f96c-2bfc-5e9d-b624-624da7fa3026`.

2. **Preview the grant, then deploy it.** Run this in the app RG's
   subscription:

   ```bash
   SUB_ID="ad482d17-e1b7-496f-9d97-f56b905c6530"   # Master Data Platform - Non-Prod
   INSTANCE="modules/iac-deploy-workloads-nonprod-rg-grant/instances/mdm-nonprod-rg-mdm-dev.bicepparam"
   ```

   ```bash
   az deployment sub what-if --subscription "$SUB_ID" --location eastus2 --name mdm-dev-deploy-grant \
     --template-file modules/iac-deploy-workloads-nonprod-rg-grant/main.bicep --parameters "$INSTANCE"
   ```

   **Expected for MDM:** 9 Creates and nothing else:
   - on `rg-mdm-dev`: Contributor and the conditioned Grantor for the
     deploy identity, plus Reader and What-If Operator for the plan
     identity;
   - on `rg-mdm-shared`: the same three, except Contributor (the
     conditioned Grantor for the deploy identity, Reader and What-If
     Operator for the plan identity);
   - Network Joiner on `vnet-mdm-dev-eastus2-001` and on the hub's
     `privatelink.postgres.database.azure.com`.

   ```bash
   az deployment sub create --subscription "$SUB_ID" --location eastus2 --name mdm-dev-deploy-grant \
     --template-file modules/iac-deploy-workloads-nonprod-rg-grant/main.bicep --parameters "$INSTANCE"
   ```

3. **Verify**, then add the unit to `ci/units/granted-nonprod-units.txt`
   in the same PR as the instance:

   ```bash
   az role assignment list --assignee ad0f642c-9314-4de3-a409-c43085552016 --all \
     --query "[?contains(scope,'$SUB_ID') || contains(scope,'privateDnsZones')].{role:roleDefinitionName, scope:scope, conditioned:condition!=null}" -o table
   ```

   **Expected:** each Grantor row has `conditioned` True.

**Rollback:** delete the role assignments the deployment created. Their
IDs are in `az deployment sub show --name mdm-dev-deploy-grant` and its
nested deployments. Then remove the unit from the allowlist.

### Grant a domain Service Bus namespace (plan A4)

**When:** a domain tier gets a Service Bus namespace
(`domains/<domain>.json` `tiers.<tier>.serviceBus`) in a resource group
the unit's deploy identity has no Contributor on, and a request's
`messaging` section is about to deploy queues, topics or grants onto it.
Not needed when the namespace sits in the unit's own RG (MDM dev today).

**What it grants** (`namespace-grants.bicep`, decided with Joel
2026-11-06):
- Contributor on the **namespace resource** only, so the unit's
  `modules/service-bus/entities.bicep` call can create entities;
- the RBAC Grantor on the namespace, conditioned to Azure Service Bus
  Data Sender (`69a216fc-…`) and Data Receiver (`4f6d3b9b-…`), fixed in
  the template, not per instance;
- Pike IaC Deploy Deployment Records on the namespace's **resource
  group**: Bicep writes the cross-RG module's deployment record there.
  Deployments run with the caller's own permissions, so this adds no
  resource access. Not the Grantor at RG scope: it also carries
  `workspaces/sharedkeys/action`, and a domain's workspace may share
  that RG.

Contributor on the namespace also reaches the namespace itself: the deploy
identity could change its settings (including `disableLocalAuth`, which
`modules/service-bus` pins to true), list its SAS keys or delete it. The
pipeline only runs reviewed templates, and the namespace's owning unit
puts its settings back on its next deploy. Accepted with Joel as the
price of namespace scope; entity-level scope can't create new entities.

1. **Create the Deployment Records role (once per tenant):**

   ```bash
   az deployment mg create --management-group-id mg-pikeroot --location eastus2 \
     --name iac-deploy-deployment-records-role \
     --template-file modules/iac-deploy-deployment-records-role/main.bicep
   ```

   **Expected:** one Create, `Pike IaC Deploy Deployment Records`. Read
   its GUID from the deployment's `roleDefinitionGuid` output.

2. **Add the namespace to the unit's instance** and preview:

   ```bicep
   param deploymentRecordsRoleGuid = '<GUID from step 1>'
   param serviceBusNamespaces = [
     {
       resourceGroupName: '<tiers.<tier>.serviceBus.resourceGroupName>'
       namespaceName: '<tiers.<tier>.serviceBus.namespaceName>'
     }
   ]
   ```

   **Expected what-if:** 3 Creates per namespace (Contributor and the
   conditioned Grantor on the namespace, Deployment Records on its RG)
   and nothing else. Deploy with `az deployment sub create`, as above.

**Rollback:** delete those three assignments (their IDs are in the
`grant-deploy-<namespace>` nested deployment), then remove the entry from
the instance. Entities and data-plane grants already deployed stay; the
next messaging deploy fails `AuthorizationFailed` until it's back.

### Make a domain tier's storage account requestable (plan S-3)

**When:** a domain tier's account (`modules/app-storage`, in a cloud-team
unit) is deployed with its private endpoint and blob zone link, and the
tier is about to get its `storage` block in `domains/<domain>.json`
(S-1). Unlike Service Bus, a request's grant instance is **rendered** by
the engine for each storage unit, so nothing is hand-written per unit:
what's left is once per tenant and once per domain.

**What a rendered grant gives** (`storage-grants.bicep`):
- Pike IaC Deploy Blob Containers on the **account** only: container
  read and write, no data actions, no account settings, no keys, no
  delete. Never Contributor on the account;
- the RBAC Grantor on the account, conditioned to Storage Blob Data Reader
  (`2a2b9908-…`) and Contributor (`ba92f5b4-…`), fixed in the template;
- Pike IaC Deploy Deployment Records on the account's **resource group**,
  for the cross-RG module's deployment record.

1. **Create the two roles (once per tenant)**, if not yet there:

   ```bash
   az deployment mg create --management-group-id mg-pikeroot --location eastus2 \
     --name iac-deploy-blob-containers-role \
     --template-file modules/iac-deploy-blob-containers-role/main.bicep
   az deployment mg create --management-group-id mg-pikeroot --location eastus2 \
     --name iac-deploy-deployment-records-role \
     --template-file modules/iac-deploy-deployment-records-role/main.bicep
   ```

   **Expected:** one Create each. Read the GUIDs from their
   `roleDefinitionGuid` outputs.

2. **Let the onboarding identity assign them.** The rendered instance is
   applied as id-iac-onboard-nonprod, whose conditioned Grantor
   (`modules/iac-onboard-nonprod-grant`) allows only Contributor, the RBAC
   Grantor, Reader and What-If Operator today. It needs the Blob
   Containers and Deployment Records roles too, to the deploy identity
   only. That's a change to the onboarding roles' allowlist: an L3 RBAC
   PR of its own, previewed and deployed by a cloud team lead.

3. **Add both GUIDs to the domain's `onboarding` block**
   (`deploymentRecordsRoleGuid`, `blobContainersRoleGuid`) in the same PR
   as the first `storage` block. Without them, a storage request stays
   blocked.

**Expected what-if of a rendered storage grant:** 3 Creates per account
(Blob Containers and the conditioned Grantor on the account, Deployment
Records on its RG) beside the instance's usual grants.

**Rollback:** remove the tier's `storage` block (new storage requests are
blocked again), and delete the three assignments from the
`grant-deploy-<account>` nested deployment of each applied instance.
Containers and blob grants already deployed stay.

### Rollback

```bash
az role assignment delete --assignee "<id-iac-deploy-workloads-nonprod principalId>" \
  --role Contributor --scope "/subscriptions/$SUB_ID/resourceGroups/$RG"
gh variable set DEPLOY_WHATIF_ENABLED --body "false"
```

## Prod deploy identity and grants: id-iac-deploy-workloads-prod (prod stage PS-1, PS-2)

**What:** the identity `deploy-prod.yml` deploys prod units as, and the
grants on each prod app resource group
([prod-stage plan](../plans/prod-stage.md), decided 2026-11-11). A prod
deploy runs only for a `prod/` tag on a `main` commit, after approval on
the `prod` GitHub environment. The identity trusts only
`environment:prod`. It has no roles of its own; each prod app resource
group's grant instance gives it Contributor there.

**Who:** a cloud team lead, by hand, under their own access (plan D2: prod
RBAC stays a human step, ADR-0008 decision C). Never a pipeline identity,
never an agent.

**Order:** (1) the identity, once; (2) a PR that puts its principal ID in
each prod grant instance and removes the instance's `PENDING-IDENTITY`
first line; (3) the grant, once per prod app; (4) the identity's client
ID into the `prod` environment (plan PS-4). `deploy-prod.yml` deploys
only the units in `ci/units/granted-prod-units.txt`, and the grant must be
live before the first `prod/` tag that includes the unit.

**Location (plan D1):** `rg-pike-dev-sandbox` in Field Services - Non-Prod,
next to the non-prod identities, moving to the platform management
subscription later (ADR-0008 decision D). Anyone who can write role
assignments or federated credentials on `rg-pike-dev-sandbox` can reach
this identity. That's weaker isolation than a prod subscription, and it's
recorded in the plan.

### 1. Deploy the identity (once)

The module creates the identity and its federated credential and assigns
no roles, so Contributor on `rg-pike-dev-sandbox` is enough.

```bash
SUB_ID="03614ca2-2e7d-4eb7-b2ec-293e243f9dc3"   # Field Services - Non-Prod (rg-pike-dev-sandbox)
RG="rg-pike-dev-sandbox"
```

```bash
az deployment group what-if -g "$RG" --subscription "$SUB_ID" \
  --template-file modules/iac-deploy-workloads-prod-identity/main.bicep \
  --parameters githubOrgId=2332488 githubRepoId=1383830109 \
    costCenter=eng-platform owner=team-platform applicationName=pike-platform-ci
```

**Expected:** two **Create**s: `id-iac-deploy-workloads-prod-prod-eastus2-001`
and its credential `github-oidc-environment-prod`. No role assignments.
(The tags are the non-prod identities' live tags.)

```bash
az deployment group create -g "$RG" --subscription "$SUB_ID" --name iac-deploy-workloads-prod-identity \
  --template-file modules/iac-deploy-workloads-prod-identity/main.bicep \
  --parameters githubOrgId=2332488 githubRepoId=1383830109 \
    costCenter=eng-platform owner=team-platform applicationName=pike-platform-ci
```

```bash
az deployment group show -g "$RG" --subscription "$SUB_ID" --name iac-deploy-workloads-prod-identity \
  --query "properties.outputs.{principalId:principalId.value, clientId:clientId.value}" -o table
```

Check the trust:

```bash
az identity federated-credential list -g "$RG" --subscription "$SUB_ID" \
  --identity-name id-iac-deploy-workloads-prod-prod-eastus2-001 --query "[].subject" -o tsv
```

**Expected:** exactly
`repo:PikeElectric@2332488/pike-platform@1383830109:environment:prod`.

### 2. Put the principal ID in the grant instances (a PR)

In each `modules/iac-deploy-workloads-prod-rg-grant/instances/*.bicepparam`,
set `deployPrincipalId` to the `principalId` above and delete the
`// PENDING-IDENTITY:` first line. `modules/pipeline-identity.tests.ps1`
fails if the line is gone and the placeholder is still there. Merge it, so
what you apply in step 3 is what was reviewed.

### 3. Grant a prod workload RG (once per prod app)

`modules/iac-deploy-workloads-prod-rg-grant` is the non-prod grant module
cut down for prod (same `rg-grants.bicep`). For one prod app it:

- creates the app resource group with the unit's tags;
- gives the deploy identity Contributor and the RBAC Grantor, conditioned
  to the roles `app-platform-stack` assigns (Key Vault Secrets User and
  Officer, Contributor), on it;
- gives the deploy identity the Grantor, conditioned, on the domain's shared
  prod groups: AcrPull and AcrPush on the registry's group, Container Apps
  Contributor on the environment's group (which also holds the Log
  Analytics workspace, whose shared-keys read the Grantor role includes);
- gives the deploy identity Pike IaC Deploy Network Joiner (read and join,
  no write) on the VNet a shared group names (`vnetName`) and on each of
  `privateDnsZoneIds`, for the app's private endpoints
  (`docs/plans/prod-vault-private-endpoint.md` PV-1);
- gives the deploy identity Pike IaC Deploy Environment Storage (read the
  environment and manage its storage registrations, nothing else) on the
  Container Apps environment a shared group names (`managedEnvironmentName`),
  for the app's NFS session share (`docs/plans/app-session-share.md` SS-1);
- gives `id-iac-plan-main` Reader and What-If Operator on the app group, for
  the pre-deploy what-if re-check.

You need role assignment write on the subscription (Owner, User Access
Administrator or RBAC Administrator, through PIM). pdf-extractor:

```bash
SUB_ID="368a720d-0c06-465b-aefe-9d5645f77283"   # Field Services - Prod
INSTANCE="modules/iac-deploy-workloads-prod-rg-grant/instances/field-services-prod-rg-pdf-extractor-prod.bicepparam"
```

```bash
az deployment sub what-if --subscription "$SUB_ID" --location eastus2 --name fs-prod-pdf-extractor-deploy-grant \
  --template-file modules/iac-deploy-workloads-prod-rg-grant/main.bicep --parameters "$INSTANCE"
```

**Expected for pdf-extractor:** 7 **Create**s and nothing else
(previewed 2026-11-11 with a dummy deploy principal):
- the resource group `rg-pdf-extractor-prod`;
- on it: Contributor and the conditioned Grantor for the deploy identity,
  Reader and What-If Operator for the plan identity;
- the conditioned Grantor on `rg-fieldservices-shared-prod` and on
  `rg-fieldservices-prod`.

A second Field Services prod app shows only its own group's five Creates:
the two shared Grantor assignments have one name per group and already
exist.

**Expected re-apply after PV-1 (pdf-extractor):** 2 **Create**s and the
seven assignments above unchanged: Network Joiner for the deploy identity on
`vnet-fieldservices-prod-eastus2-001` and on the hub-resolved
`privatelink.vaultcore.azure.net` zone (RG `vNet-DevTest-EDW`, Microsoft
Azure Enterprise). Applying it needs role assignment write in both Field
Services - Prod and Microsoft Azure Enterprise.

**Expected re-apply after SS-1 (pdf-extractor, #349):** first create the
Environment Storage role, once per tenant, under your own access. Its GUID
is fixed: `guid(mg-pikeroot, roleName)`.

```bash
az deployment mg create --management-group-id mg-pikeroot --location eastus2 \
  --name iac-deploy-environment-storage-role \
  --template-file modules/iac-deploy-environment-storage-role/main.bicep
```

One Create, `Pike IaC Deploy Environment Storage`, GUID
`93ca469d-0dec-553a-9d4b-e185fefef202`. Then the grant's what-if shows 2
**Create**s and the nine assignments above unchanged: Environment Storage
for the deploy identity on `cae-fieldservices-prod-eastus2-001`, and Network
Joiner on core-shared's `privatelink.file.core.windows.net` zone (Microsoft
Azure Enterprise).

```bash
az deployment sub create --subscription "$SUB_ID" --location eastus2 --name fs-prod-pdf-extractor-deploy-grant \
  --template-file modules/iac-deploy-workloads-prod-rg-grant/main.bicep --parameters "$INSTANCE"
```

Verify:

```bash
az role assignment list --assignee "<prod deploy principalId>" --all \
  --query "[].{role:roleDefinitionName, scope:scope, conditioned:condition!=null}" -o table
```

### Non-prod session shares (#349 SS-5)

pdf-extractor's dev, qa and uat units now deploy their NFS session shares
(`modules/app-session-share/nonprod.bicep`). Before the PR merges, so
deploy-units doesn't fail on the first deploy, a cloud team lead, under
their own access:

1. Updates Network Joiner. It gains
   `virtualNetworks/subnets/joinViaServiceEndpoint/action`, because the
   share's firewall allows `snet-cae-<tier>` by service endpoint.

   ```bash
   az deployment mg create --management-group-id mg-pikeroot --location eastus2 \
     --name iac-deploy-network-joiner-role \
     --template-file modules/iac-deploy-network-joiner-role/main.bicep
   ```

   **Expected:** one Modify, the actions list, on GUID
   `c633f96c-2bfc-5e9d-b624-624da7fa3026`.

2. Applies the three grant instances in Field Services - Non-Prod. Each
   what-if shows one Create (Pike IaC Deploy Environment Storage on that
   tier's environment) and no other change.

   ```bash
   for t in dev qa uat; do
     az deployment sub create --subscription 03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 --location eastus2 \
       --name fs-nonprod-pdf-extractor-$t-deploy-grant \
       --parameters modules/iac-deploy-workloads-nonprod-rg-grant/instances/field-services-nonprod-rg-pdf-extractor-$t.bicepparam
   done
   ```

**Expected:** Contributor on `rg-pdf-extractor-prod` only, and each Pike IaC
Deploy RBAC Grantor row `conditioned` True.

**Adding a prod app:** a workload request with `prod` in its environments
renders the instance (its first line is the GENERATED header, and its
second block says `APPLIED BY HAND, NEVER BY A PIPELINE`) and its line in
`granted-prod-units.txt`'s generated block (F4). For a hand-written prod
unit, copy the closest instance, set its group, tags and allowlists, and
add the unit to the hand-written part of `granted-prod-units.txt`, in the
same PR. Either way, preview and apply it after merge, as above. Nothing
applies a prod instance for you.

**Expected for UnitTrack and ops-request-assistant (F4, 2026-11-16),**
each with a database, after pdf-extractor's is live:
- 5 **Create**s in its own group (the group, Contributor and the
  conditioned Grantor for the deploy identity, Reader and What-If Operator
  for the plan identity);
- 1 **Create** for the first of them only: Network Joiner for the deploy
  identity on the hub's `privatelink.postgres.database.azure.com` zone
  (`rg-dns-privatelink`, Shared Services `dd3b0df5-…`). The second shows it
  unchanged (one deterministic name per zone and principal);
- unchanged: the Grantor on `rg-fieldservices-shared-prod` and
  `rg-fieldservices-prod`, Network Joiner on
  `vnet-fieldservices-prod-eastus2-001` and on the vault zone.

Applying needs role assignment write in Field Services - Prod, Microsoft
Azure Enterprise (the vault zone's assignment is re-sent unchanged) and
Shared Services (the Postgres zone).

```bash
for app in unittrack ops-request-assistant; do
  az deployment sub what-if --subscription "$SUB_ID" --location eastus2 --name fs-prod-$app-deploy-grant \
    --template-file modules/iac-deploy-workloads-prod-rg-grant/main.bicep \
    --parameters modules/iac-deploy-workloads-prod-rg-grant/instances/field-services-prod-rg-$app-prod.bicepparam
done
```

Then the same with `az deployment sub create`.

**Expected for ofs-spl (#502, 2026-11-19),** no database: 5 **Create**s in
its own group (as above) and nothing else; the Grantor on
`rg-fieldservices-shared-prod` and `rg-fieldservices-prod`, and Network
Joiner on `vnet-fieldservices-prod-eastus2-001` and the vault zone, show
unchanged. Same commands with `app=ofs-spl`.

### 4. Hand the client ID to the `prod` environment

Set `AZURE_DEPLOY_PROD_CLIENT_ID` on the `prod` GitHub environment to the
`clientId` from step 1 (plan PS-4, its own PR and settings).

### Rollback

Delete the role assignments a grant deployment created (their IDs are in
`az deployment sub show --name <deployment>` and its nested deployments),
then remove the unit from `ci/units/granted-prod-units.txt`. Removing the
identity: `az identity delete -g rg-pike-dev-sandbox --subscription 03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 -n id-iac-deploy-workloads-prod-prod-eastus2-001`.
Neither deletes `rg-pdf-extractor-prod`.

## PIM identity: id-iac-pim (PIM eligibility and activation policy)

**What:** the identity `ci/pim/reconcile.py` applies `ci/pim/*.json`
access files as. It makes groups eligible for Azure roles (PIM for Azure
resources) and sets each role's activation policy. It has one role, Pike
IaC PIM Operator, on each subscription that has an access file. That role
reaches only PIM eligibility and activation policy: no standing role
assignments, no resource writes, no data.

**Why not Bicep:** confirmed live on 2026-11-20. Azure rejects a second
PUT of an eligibility request name, even after its scope is deleted, so
an eligibility in a unit breaks every redeploy after the first. And
`roleManagementPolicies` can't be deployed at all ("Not implemented";
current Bicep types mark it existing-only). The reconciler reads live
state and sends only the missing change.

**Risk, stated plainly:** eligibility requests take no ABAC condition, so
wherever the role is assigned the identity could make anyone eligible for
any role. The guardrails are the `pim` GitHub environment (main only,
approval required) and reviewed access files.

**Who:** a cloud team lead, by hand, under their own access (prod RBAC
stays a human step, ADR-0008 decision C). Never a pipeline identity,
never an agent.

**Order:** (1) the role, once per tenant; (2) the identity, once; (3) a
PR that puts the principal ID and role GUID in each grant instance and
deletes its `PENDING-IDENTITY` first line; (4) each grant; (5) the `pim`
environment.

### 1. Create the PIM Operator role (once per tenant)

```bash
az deployment mg what-if --management-group-id mg-pikeroot --location eastus2 \
  --template-file modules/iac-pim-operator-role/main.bicep
az deployment mg create --management-group-id mg-pikeroot --location eastus2 \
  --name iac-pim-operator-role --template-file modules/iac-pim-operator-role/main.bicep
az deployment mg show --management-group-id mg-pikeroot --name iac-pim-operator-role \
  --query properties.outputs.roleDefinitionGuid.value -o tsv
```

**Expected:** what-if shows one **Create**: a role definition with the ten
actions listed in the module, none of them `roleAssignments`.

### 2. Deploy the identity (once)

Same place as the other pipeline identities; it assigns no roles, so
Contributor on `rg-pike-dev-sandbox` is enough.

```bash
SUB_ID="03614ca2-2e7d-4eb7-b2ec-293e243f9dc3"   # Field Services - Non-Prod (rg-pike-dev-sandbox)
az deployment group what-if -g rg-pike-dev-sandbox --subscription "$SUB_ID" \
  --template-file modules/iac-pim-identity/main.bicep \
  --parameters githubOrgId=2332488 githubRepoId=1383830109 \
    costCenter=eng-platform owner=team-platform applicationName=pike-platform-ci
az deployment group create -g rg-pike-dev-sandbox --subscription "$SUB_ID" --name iac-pim-identity \
  --template-file modules/iac-pim-identity/main.bicep \
  --parameters githubOrgId=2332488 githubRepoId=1383830109 \
    costCenter=eng-platform owner=team-platform applicationName=pike-platform-ci
az deployment group show -g rg-pike-dev-sandbox --subscription "$SUB_ID" --name iac-pim-identity \
  --query "properties.outputs.{principalId:principalId.value, clientId:clientId.value}" -o table
```

**Expected:** two **Create**s, `id-iac-pim-prod-eastus2-001` and its
credential `github-oidc-environment-pim`, whose subject is exactly
`repo:PikeElectric@2332488/pike-platform@1383830109:environment:pim`.

### 3. Put the principal ID and role GUID in the grant instances (a PR)

In each `modules/iac-pim-operator-grant/instances/*.bicepparam`, set
`pimPrincipalId` and `pimOperatorRoleGuid` and delete the
`// PENDING-IDENTITY:` first line. `modules/pipeline-identity.tests.ps1`
fails if the line is gone and a placeholder is still there. Merge it, so
what you apply next is what was reviewed.

### 4. Grant each subscription

Each instance's second line is its apply command, for example:

```bash
az deployment sub create --subscription 368a720d-0c06-465b-aefe-9d5645f77283 --location eastus2 \
  --name iac-pim-operator-grant --template-file modules/iac-pim-operator-grant/main.bicep \
  --parameters modules/iac-pim-operator-grant/instances/field-services-prod.bicepparam
```

**Expected:** one role assignment, Pike IaC PIM Operator, at the
subscription.

### 5. Create the `pim` GitHub environment

Deployment branches: `main` only. Required reviewer: Joel (the approver
for now). Variable `AZURE_PIM_CLIENT_ID` = the `clientId` from step 2.

### Rollback

Delete the grant (`az role assignment delete --assignee <principalId>
--role "Pike IaC PIM Operator" --scope /subscriptions/<id>`), then the
identity (`az identity delete -g rg-pike-dev-sandbox --subscription
03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 -n id-iac-pim-prod-eastus2-001`).
Eligibilities and policies it already applied stay until an access file
removes them or someone removes them in PIM.

## Onboarding identity: id-iac-onboard-nonprod (new-app onboarding)

**What:** the identity deploy-units' `onboard` job uses to apply a new
non-prod unit's rendered grant instance before the unit deploys. The
instance creates the unit's resource group and grants the deploy and plan
identities on it. It also re-applies a rendered instance a merge changed
(O7, 2026-11-08), such as a role the engine added to the allowlist, even
when the unit doesn't deploy. That change goes through the same
`nonprod-onboarding` approval as a new one. A re-applied grant isn't
handed off again: `app-outputs` only lists instances the merge added.
Hand-written instances stay a manual apply, except one whose first line is
the `PIPELINE-APPLIED` marker (rg-mdm-dev's, 2026-11-09): the onboard job
applies it when a merge changes it, never as new, and the cloud team
reviews that PR (see "Pipeline-applied hand-written instances" below).
Decided with Joel on 2026-11-06:

| Decision | Choice |
|---|---|
| D1 | The cloud team approves the rendered grant (merge-policy verdict `nonprod-onboarding`) |
| D2 | One identity, assigned per domain non-prod subscription |
| D3 | Custom roles with no delete, not RBAC Administrator |
| D7 | The identity lives in `rg-pike-dev-sandbox` |

| Piece | Module | Scope |
|---|---|---|
| Pike IaC Resource Group Creator, Pike IaC Onboarding Grantor | `modules/iac-onboard-nonprod-roles`, `instances/roles.bicepparam` | Deployed once at subscription scope in Field Services Non-Prod (GUIDs keep the `mg-pikeroot` seed); assignable only in Field Services and MDM Non-Prod |
| `id-iac-onboard-nonprod-dev-eastus2-001` | `modules/iac-onboard-nonprod-identity` | `rg-pike-dev-sandbox` |
| Its two role assignments, plus the Activity Log alert | `modules/iac-onboard-nonprod-grant`, `instances/<domain>-nonprod.bicepparam` | Each domain's non-prod subscription |

The Onboarding Grantor assignment carries an ABAC condition. It allows a
role assignment write only when both hold:
- the role is Contributor, Pike IaC Deploy RBAC Grantor, Reader or Pike IaC
  What-If Operator;
- the principal is `id-iac-deploy-workloads-nonprod` or `id-iac-plan-main`.

**Developer read (2026-11-16, Joel).** An instance with
`developerWorkspaces` (Field Services) adds two narrow allowances, for a
workload request's `developers` group:
- a third clause on the subscription-wide condition: Reader, to a principal
  of type Group only (the app resource group the rendered instance creates);
- the Onboarding Grantor on each listed Log Analytics workspace, conditioned
  to Log Analytics Reader, to a group only (`workspace-grantor.bicep`).

No user or service principal, no write, data-plane, Key Vault or secret
role. The domain file's `onboarding.developerRead` tells the request engine
this is live; set it in the same PR as `developerWorkspaces`, and deploy
the instance (step 3) before any request uses `developers`.

**Residual risk:** that condition can't require the *new* assignment to
carry its own condition. Mitigations:
- only code on `main` drives the identity;
- it applies only approved rendered instances;
- the tests pin each rendered Grantor's condition;
- the alert reports every role assignment it writes.

**Who:** a cloud team lead under their own access. Never a pipeline
identity, never an agent.

1. **Roles (once per tenant).**

   ```bash
   az deployment sub what-if --subscription 03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 --location eastus2 \
     --name iac-onboard-nonprod-roles --template-file modules/iac-onboard-nonprod-roles/main.bicep \
     --parameters modules/iac-onboard-nonprod-roles/instances/roles.bicepparam
   ```

   **Expected:** two Creates, nothing else:
   - Pike IaC Resource Group Creator, GUID `df859566-852b-5783-911a-d531c68c10c5`;
   - Pike IaC Onboarding Grantor, GUID `e5a21f7f-07ac-5739-a7fb-8d1e2f1c37cf`.

   Each has exactly two `assignableScopes`:
   - `/subscriptions/03614ca2-2e7d-4eb7-b2ec-293e243f9dc3` (Field Services Non-Prod);
   - `/subscriptions/ad482d17-e1b7-496f-9d97-f56b905c6530` (Master Data Platform - Non-Prod).

   If either lists `mg-pikeroot` or any other scope, stop: the parameter
   file wasn't used. The template has no default, so leaving `--parameters`
   off fails instead of falling back to the whole tenant. Making the roles
   assignable in another domain's subscription is a deliberate one-line
   addition to that parameter file, reviewed like any RBAC change.

   The instances already pass these GUIDs. Then run the same command with
   `create` in place of `what-if`.

2. **Identity.**

   ```bash
   az deployment group what-if -g rg-pike-dev-sandbox --subscription 03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 \
     --name iac-onboard-nonprod-identity --template-file modules/iac-onboard-nonprod-identity/main.bicep \
     --parameters githubOrgId=2332488 githubRepoId=1383830109 \
       costCenter=eng-platform owner=team-platform applicationName=pike-platform-ci
   ```

   **Expected:** one Create, the identity with one federated credential
   (`environment:nonprod-onboarding`) and no role assignments. Then run it
   with `create` in place of `what-if`, and read the client ID:

   ```bash
   az deployment group show -g rg-pike-dev-sandbox --subscription 03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 \
     --name iac-onboard-nonprod-identity --query properties.outputs.clientId.value -o tsv
   ```

3. **Its roles in each domain's non-prod subscription** (Field Services today).

   ```bash
   az deployment sub what-if --subscription 03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 --location eastus2 \
     --name iac-onboard-nonprod-grant --template-file modules/iac-onboard-nonprod-grant/main.bicep \
     --parameters modules/iac-onboard-nonprod-grant/instances/field-services-nonprod.bicepparam
   ```

   **Expected:** three Creates:
   - Resource Group Creator at the subscription;
   - Onboarding Grantor at the subscription, with its condition;
   - the Activity Log alert in `rg-pike-dev-sandbox`.

   On an existing instance, a change shows as a Modify of the Grantor's
   condition and a Create per new `vnetJoins` or `developerWorkspaces`
   entry. Developer read (2026-11-16): the condition gains the
   `PrincipalType ... {'Group'}` clause for Reader, and one Onboarding
   Grantor appears on each of `log-fieldservices-{dev,qa,uat}-eastus2-001`.

   Then run it with `create` in place of `what-if`.

4. **GitHub.**
   - **Environment:** create `nonprod-onboarding` on pike-platform, with
     deployment branches limited to `main` and no required reviewers. The
     approval happens on the PR (D1).
   - **Variable:** set `AZURE_ONBOARD_CLIENT_ID` to the client ID from step 2.

5. **Verify.**

   ```bash
   az role assignment list --assignee "<principalId>" --all \
     --query "[].{role:roleDefinitionName, scope:scope, conditioned:condition!=null}" -o table
   ```

   **Expected:** exactly two rows, both at the subscription; the Onboarding
   Grantor row has `conditioned` True.

   Not yet verified: that the Activity Log records a managed identity's
   operations with its principal ID as `caller`. Check it on the first
   onboard run, and fix `alert.bicep` if the alert doesn't fire.

### Pipeline-applied hand-written instances (rg-mdm-dev, 2026-11-09)

Joel chose option A on 2026-11-09. `mdm-nonprod-rg-mdm-dev.bicepparam`
carries the `PIPELINE-APPLIED` header, so a merged change to it (such as a
role added to its allowlist) is applied by the onboard job. Its three hub
DNS-zone joins moved to
`modules/iac-deploy-workloads-nonprod-rg-grant/zone-instances/mdm-nonprod-rg-mdm-dev.bicepparam`
(`zone-joins.bicep`), which stays a cloud team lead's deploy. The
onboarding identity gets nothing in the hub's subscriptions.

In Master Data Platform - Non-Prod, the identity gets the same four roles
as in Field Services, plus Network Joiner. Network Joiner is allowed on
`vnet-mdm-dev-eastus2-001` only, and only for the deploy identity
(`vnet-grantor.bicep`). It's the VNet join rg-mdm-dev's `rg-mdm-shared`
entry makes.

**Who:** a cloud team lead (L3), after steps 1 to 4 above. **When:**
before the PR that adds the header merges. The merge applies the
instance, so the onboard job fails without these steps.

1. **The identity's roles in Master Data Platform - Non-Prod.**

   ```bash
   az deployment sub what-if --subscription ad482d17-e1b7-496f-9d97-f56b905c6530 --location eastus2 \
     --name iac-onboard-nonprod-grant --template-file modules/iac-onboard-nonprod-grant/main.bicep \
     --parameters modules/iac-onboard-nonprod-grant/instances/mdm-nonprod.bicepparam
   ```

   **Expected:** four Creates, nothing else:
   - Resource Group Creator at the subscription;
   - Onboarding Grantor at the subscription, with the four-role condition;
   - Onboarding Grantor on `vnet-mdm-dev-eastus2-001`, conditioned to
     Network Joiner (`c633f96c-...`) and the deploy identity
     (`ad0f642c-...`);
   - the Activity Log alert in `rg-mdm-shared`.

   Then run it with `create` in place of `what-if`.

2. **The zone joins (no change).** This needs rights in the hub's two
   subscriptions.

   ```bash
   az deployment sub what-if --subscription ad482d17-e1b7-496f-9d97-f56b905c6530 --location eastus2 \
     --name zone-joins-mdm-nonprod-rg-mdm-dev \
     --template-file modules/iac-deploy-workloads-nonprod-rg-grant/zone-joins.bicep \
     --parameters modules/iac-deploy-workloads-nonprod-rg-grant/zone-instances/mdm-nonprod-rg-mdm-dev.bicepparam
   ```

   **Expected:** three NoChange (Network Joiner on the postgres,
   azurecontainerapps and blob zones). No Create and no Delete. A Create
   means an ID's casing changed the assignment's name; fix the instance,
   don't deploy. Applying it is optional, since it changes nothing.

3. **Check the pipeline-applied instance (what the onboard job will do).**

   ```bash
   az deployment sub what-if --subscription ad482d17-e1b7-496f-9d97-f56b905c6530 --location eastus2 \
     --name onboard-mdm-nonprod-rg-mdm-dev \
     --template-file modules/iac-deploy-workloads-nonprod-rg-grant/main.bicep \
     --parameters modules/iac-deploy-workloads-nonprod-rg-grant/instances/mdm-nonprod-rg-mdm-dev.bicepparam
   ```

   **Expected:**
   - **NoChange** on eight assignments:
     - Contributor and Grantor for the deploy identity on `rg-mdm-dev`;
     - Reader and What-If Operator for the plan identity on `rg-mdm-dev`;
     - Grantor for the deploy identity on `rg-mdm-shared`;
     - Network Joiner on the VNet;
     - Reader and What-If Operator for the plan identity on `rg-mdm-shared`.
   - **Modify:** the `rg-mdm-dev` Grantor's condition, only for roles
     added to the allowlist since it was last applied.
   - **Delete:** none. The zone joins aren't in this template, and an
     incremental deployment doesn't remove what it omits.

Rollback: delete the identity's three assignments in this subscription
(the subscription Grantor, the Creator and the VNet Grantor). Remove the
header to make the instance a manual apply again.

**Rollback:**
- **Stop it:** delete the two role assignments, which stops the identity at once.
- **Remove it:** delete the identity and the alert.
- **Undo what it made:** an RG and grants it applied are deleted by the
  cloud team. It can't delete them itself.

## Request resolve identity: id-iac-request-resolve (G8)

`.github/workflows/workload-request-pr.yml` opens the PR for a workload
request sent by ops-request-assistant through the requests GitHub App
(`workload-requests/requests-app.md`). Its `open-pr` job runs
`generate-from-request.sh --resolve`, which looks up the request's
`secretsOfficers` in Entra. This identity does those lookups (Joel,
2026-11-09).

| | |
|---|---|
| Module | `modules/iac-request-resolve-identity` (`main.bicepparam`) |
| Identity | `id-iac-request-resolve-dev-eastus2-001` in `rg-pike-dev-sandbox` (Field Services - Non-Prod) |
| Permissions | Microsoft Graph `Group.Read.All` and `User.Read.All` (application), only. Read-only; Tier 3 in `docs/entra-permission-catalog.md` |
| Azure RBAC | None. The workflow signs in with `allow-no-subscriptions` |
| Trust | One federated credential, `environment:platform-requests` (deployment branch: `main` only) |

**Who:** Joel, under adm, with Privileged Role Administrator (to assign
Graph app roles) and write on `rg-pike-dev-sandbox`. Never a pipeline
identity, never an agent.

**Admin consent is part of applying it.** Assigning a Graph application
permission to a managed identity *is* the tenant admin consent: there's
no consent prompt for a managed identity, so the deploy's two
`appRoleAssignedTo` resources are the grant. That's why it needs
Privileged Role Administrator, and why it's a hand apply.

1. **Preview.**

   ```bash
   az deployment group what-if --subscription 03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 \
     -g rg-pike-dev-sandbox --name iac-request-resolve-identity \
     --template-file modules/iac-request-resolve-identity/main.bicep \
     --parameters modules/iac-request-resolve-identity/main.bicepparam
   ```

   **Expected: 0 Modify, 0 Delete.** It creates:
   - `id-iac-request-resolve-dev-eastus2-001`, with the five pipeline tags;
   - its one federated credential, `github-oidc-environment-platform-requests`,
     subject `repo:PikeElectric@2332488/pike-platform@1383830109:environment:platform-requests`.

   These may show as a nested deployment's Create, or as two Creates.
   What-if doesn't preview Microsoft Graph extension resources, so the two
   app role assignments may be listed as unsupported, or not at all.
   Step 3 checks them.

2. **Apply** (this assigns the Graph roles, which is the admin consent).
   Run the same command with `create` in place of `what-if`.

3. **Check the Graph grants: exactly two, both read-only.**

   ```bash
   pid=$(az deployment group show --subscription 03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 -g rg-pike-dev-sandbox \
     --name iac-request-resolve-identity --query properties.outputs.principalId.value -o tsv)
   az rest --url "https://graph.microsoft.com/v1.0/servicePrincipals/$pid/appRoleAssignments" \
     --query "value[].appRoleId" -o tsv
   ```

   **Expected:** exactly
   - `5b567255-7703-4780-807c-7be8301ae99b` (Group.Read.All);
   - `df021288-bdef-4463-88db-98f22de89214` (User.Read.All).

   In the portal, the identity's Enterprise application → Permissions shows
   both as granted by an admin. It should have no Azure role assignments:
   `az role assignment list --all --assignee "$pid"` returns `[]`.

4. **Give the workflow its client ID.** The `platform-requests`
   environment must exist first (`workload-requests/requests-app.md`).

   ```bash
   gh variable set AZURE_REQUEST_RESOLVE_CLIENT_ID --repo PikeElectric/pike-platform --env platform-requests \
     --body "$(az deployment group show --subscription 03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 -g rg-pike-dev-sandbox \
       --name iac-request-resolve-identity --query properties.outputs.clientId.value -o tsv)"
   ```

**Rollback:** delete the identity. Its federated credential and both Graph
app role assignments go with it.

```bash
az identity delete --subscription 03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 -g rg-pike-dev-sandbox -n id-iac-request-resolve-dev-eastus2-001
```

To keep the identity and remove only the Graph access, delete its two app
role assignments (`az rest --method DELETE` on each
`servicePrincipals/$pid/appRoleAssignments/<id>`). Then remove
`AZURE_REQUEST_RESOLVE_CLIENT_ID`. The workflow's `open-pr` job then fails
at login, before anything is pushed.

## Bootstrap: id-iac-deploy-subscriptions (ADR-0008 identity matrix, platform layer)

**What:** create the platform-layer identity for `vend-subscription.yml`.
Narrower than ADR-0008 decision B's original design (confirmed with
Joel, 2026-10-12, GAPS.md #102): no RBAC Administrator, no custom
Resource Group Creator role — just the three built-in roles this
identity's actual current job needs (place a subscription under a
management group, assign its baseline policy, tag it), scoped to
`mg-itinnovations` only. Add RBAC-grantor rights
(`modules/iac-deploy-rbac-grantor-role`) later, when a real case needs
the workload-identity handoff (ADR-0008 principle 5) — not pre-emptively.

**Blast radius:** the identity itself lives in `rg-pike-dev-sandbox`
(same bootstrap RG as `id-iac-plan-main`/`id-iac-deploy-workloads-
nonprod`), no change to any real subscription. Its working grants are
at `mg-itinnovations` only — Management Group Contributor, Resource
Policy Contributor, Tag Contributor — nowhere near `mg-pikeroot` or any
other domain's management group.

### Before you start

- [ ] `modules/iac-deploy-subscriptions-identity` and
      `modules/iac-deploy-subscriptions-mg-grant` are merged.
- [ ] You can activate, through PIM, a role that allows role assignment
      write on `rg-pike-dev-sandbox` (Owner, User Access Administrator,
      or Role Based Access Control Administrator) **and** on
      `mg-itinnovations` (Owner or User Access Administrator at that
      management group, or above).
- [ ] Separately, outside this Bicep (a different control plane — see
      "Billing delegation" below): someone with a billing role on
      Pike's MCA billing account can grant Subscription Creator-
      equivalent rights on the target Invoice Section.

```bash
SUB_ID="03614ca2-2e7d-4eb7-b2ec-293e243f9dc3"   # Field Services - Non-Prod (rg-pike-dev-sandbox)
RG="rg-pike-dev-sandbox"
MG_ID="mg-itinnovations"
```

### 1. Deploy the identity

```bash
az deployment group what-if -g "$RG" --subscription "$SUB_ID" \
  --template-file modules/iac-deploy-subscriptions-identity/main.bicep \
  --parameters githubOrgId=2332488 githubRepoId=1383830109 \
    costCenter="<CostCenter tag>" owner="<Owner tag>" applicationName="<Application tag>"
```

**Expected:** two **Create**s (the identity, its federated credential).

```bash
az deployment group create -g "$RG" --subscription "$SUB_ID" --name iac-deploy-subscriptions-identity \
  --template-file modules/iac-deploy-subscriptions-identity/main.bicep \
  --parameters githubOrgId=2332488 githubRepoId=1383830109 \
    costCenter="<CostCenter tag>" owner="<Owner tag>" applicationName="<Application tag>"
```

Capture both outputs — the client ID for the GitHub repo variable below,
and the principal ID for the next step:

```bash
az deployment group show -g "$RG" --subscription "$SUB_ID" --name iac-deploy-subscriptions-identity \
  --query properties.outputs.clientId.value -o tsv
az deployment group show -g "$RG" --subscription "$SUB_ID" --name iac-deploy-subscriptions-identity \
  --query properties.outputs.principalId.value -o tsv
```

### 2. Grant it Management Group Contributor / Resource Policy Contributor / Tag Contributor on mg-itinnovations

```bash
az deployment mg what-if --management-group-id "$MG_ID" --location eastus2 \
  --template-file modules/iac-deploy-subscriptions-mg-grant/main.bicep \
  --parameters principalId="<principalId from step 1>"
```

**Expected:** three **Create**s (the three role assignments, all at
`mg-itinnovations` scope).

```bash
az deployment mg create --management-group-id "$MG_ID" --location eastus2 --name iac-deploy-subscriptions-mg-grant \
  --template-file modules/iac-deploy-subscriptions-mg-grant/main.bicep \
  --parameters principalId="<principalId from step 1>"
```

### 3. Billing delegation (separate control plane, not Azure RBAC)

Grant the identity's **client ID** (its app's service principal)
Contributor — or the narrower "Azure subscription creator" role — on
the target MCA Invoice Section, via the Azure Portal's Cost Management +
Billing blade or `az billing role-assignment create`. The correct
Invoice Section (GAPS.md #13): `/providers/Microsoft.Billing/
billingAccounts/726ad558-8f14-412f-948f-b72f60fcab84:70d9d9d3-7d7e-472a-
a71b-6c9fda3812db_2019-05-31/billingProfiles/BAV6-LCFY-BG7-PGB/
invoiceSections/FXTT-WJYR-PJA-PGB` ("Information Technology" — matches
100% of existing sandbox/IT subscription precedent).

### 4. Create the GitHub environment

Per ADR-0008 §3: `platform` needs 1 required reviewer, from the cloud
team leads team (not yet created as a real GitHub team — use a
placeholder reviewer until it exists, and revisit).

```bash
gh api -X PUT repos/PikeElectric/pike-platform/environments/platform
```

### 5. Set repo variables

```bash
gh variable set AZURE_SUBSCRIPTION_VENDING_CLIENT_ID --body "<id-iac-deploy-subscriptions client ID>"
gh variable set AZURE_BILLING_SCOPE --body "/providers/Microsoft.Billing/billingAccounts/726ad558-8f14-412f-948f-b72f60fcab84:70d9d9d3-7d7e-472a-a71b-6c9fda3812db_2019-05-31/billingProfiles/BAV6-LCFY-BG7-PGB/invoiceSections/FXTT-WJYR-PJA-PGB"
```

`vend-subscription.yml` must be updated to read
`vars.AZURE_SUBSCRIPTION_VENDING_CLIENT_ID` instead of the shared
`vars.AZURE_CLIENT_ID` it reads today (GAPS.md #44 — this workflow's own
header comment has said not to share that variable since 2026-09-17;
never actually fixed) — a separate, small PR, not bundled with this
bootstrap.

### 6. Verify

Run `vend-subscription.yml` with `subscription_type: internal-tooling`,
a real `display_name`, and no `requester_group_id` (nothing to grant
yet). Confirm: the subscription is created, lands under
`mg-itinnovations` (not `mg-sandbox`/`mg-businessapps`), gets the
`pike-domain-baseline` policy initiative assigned, and is tagged
`ManagedBy=pike-platform` with no `ExpiryDate`.

### Rollback

```bash
az role assignment delete --assignee "<id-iac-deploy-subscriptions principalId>" \
  --scope "/providers/Microsoft.Management/managementGroups/mg-itinnovations" --all
gh variable set AZURE_SUBSCRIPTION_VENDING_CLIENT_ID --body ""
```

## Grant RBAC-grantor rights for app-platform-stack's inline role assignments

**What:** `modules/app-platform-stack` relies on inline role assignments
as its core pattern — granting each app's UAMI `Key Vault Secrets User`
on its own vault (same RG the deploy identity already has Contributor
on), an ops group `Key Vault Secrets Officer` on that same vault, and —
cross-RG, into `rg-fieldservices-shared` — the UAMI `AcrPull` on the
shared registry (`modules/container-registry/acr-pull-assignment.bicep`).

**None of these work on Contributor alone, in any RG.** Found
2026-10-01/02, first real deploy attempts
(`field-services-nonprod-rg-pdf-extractor-{dev,qa,uat}`): Contributor
structurally excludes `Microsoft.Authorization/*/write` **everywhere,
including within its own granted scope** — a deliberate, standard Azure
distinction between Contributor and Owner, not a configuration gap.
This isn't narrow to the cross-RG AcrPull case; the Key Vault's own
*same-RG* role assignments hit the identical wall.

**Decision (2026-10-02, after both gaps surfaced on the same real
deploy):** one generalized custom role
(`modules/iac-deploy-rbac-grantor-role`, renamed from the earlier
AcrPull-only version), granting `roleAssignments/write`+`/read` and
`Microsoft.Resources/deployments/write`+`/read` — nothing else. Every
assignment of this role MUST carry an ABAC condition restricting the
`roleAssignments/write` to an explicit allowlist of role definitions;
the allowlist differs by scope (below). This is ADR-0008 decision B's
constrained-delegation pattern (the one already used for
`id-iac-deploy-subscriptions`), generalized rather than reinvented per
gap.

**Why this role, not a built-in one:** a built-in role like RBAC
Administrator would fix the symptom but let this identity assign *any*
role to *any* principal wherever it's assigned — a real widening beyond
what ADR-0008 intended. The ABAC condition is the actual control; the
role's action list just makes the condition meaningful by not also
granting write access to every other resource type.

**Why `deployments/write` is unconditioned.** Bicep's cross-RG nested
module call (`scope: resourceGroup(...)`) materializes as a
`Microsoft.Resources/deployments` resource **at the resource group**,
not under whatever the nested template targets — a role assignment
scoped to a child resource can never satisfy it, which is why the
cross-RG grant has to be at `rg-fieldservices-shared` itself, not the
registry. `deployments/write` alone is comparatively low-risk — it only
creates/reads deployment *records* in that RG; the one thing any nested
template actually does of consequence is the role assignment, and
that's what the condition narrows.

**Is this narrow to Field Services, or does it generalize?** It
generalizes, by the identity's own design: `id-iac-deploy-workloads-nonprod`
is a single, tenant-wide identity per ADR-0008's own identity matrix
(no domain qualifier), already meant to accumulate per-RG grants as
more domains onboard units. The role definition here is deployed once,
tenant-wide, at a management group — the same mechanism already works
for a second Field Services app or a first app in any other nonprod
domain; only the per-RG assignment (step 2 below) repeats. The one
thing that doesn't generalize automatically: `id-iac-deploy-workloads-prod`
doesn't exist yet, and when it does, this same pattern needs its own
deliberate pass — not a copy-paste — through prod's human-approval
environment gate.

**The allowlist is a living list, not solved forever.** Today it covers
exactly what `app-platform-stack` needs: Key Vault Secrets User, Key
Vault Secrets Officer, AcrPull, AcrPush, (added 2026-10-02, per-app-RG
scope only — see below) Contributor, and (added 2026-10-02, per-tier
shared-Container-Apps-environment scope only — §4b) Container Apps
Contributor. A future
module needing a different role means extending the condition at the
relevant scope — a small, reviewable PR each time, same bar as any
other change here. Keep the allowlist to what's actually needed;
resist growing it preemptively.

```
Key Vault Secrets User:     4633458b-17de-408a-b874-0445c86b69e6
Key Vault Secrets Officer:  b86a8fe4-44ce-4948-aee5-eccb2c155cd7
AcrPull:                    7f951dda-4ed3-4680-a7ca-43fe172d538d
AcrPush:                    8311e382-0749-4cb8-b61a-304f252e45ec
Contributor:                b24988ac-6180-42a0-ab88-20f7382dd24c
Container Apps Contributor: 358470bc-b998-42bd-ab17-a7e34c199c0f
```

**Contributor is the widest role on this allowlist — know what that
means before extending it elsewhere.** Added 2026-10-02 when
`app-platform-stack` started granting each app's own UAMI Contributor
on its own resource group (PR #148, see `modules/app-platform-stack`'s
own header comment for why). The ABAC condition only restricts *which
role* the grantor identity can assign, not *which principal* it assigns
it to — so within an app's own RG, the grantor identity can now grant
Contributor to any principal it chooses, not just that app's UAMI. The
accepted mitigation is scope: this condition is only ever assigned at
one app's own isolated RG at a time (never tenant- or
subscription-wide), so the worst case of a compromised grantor
credential is privilege escalation within that one app's own RG, not
beyond it. Only allowlist Contributor at a scope you're comfortable
with under that same reasoning — do not reuse this per-app-RG
condition string as a template for a broader scope (e.g. §3's registry
RG, which stays AcrPull-only) without re-deriving the blast radius for
that scope specifically.

**Blast radius:** per assignment — deployment records in the scoped RG,
plus only the allowlisted role(s), never a general RBAC-admin grant.

**Repeatability note:** the *role definition* is a one-time, tenant-wide
deploy (step 1). The *assignment* is paired with every new app's
Contributor grant going forward (step 2) — one more command alongside
Contributor each time a new app RG onboards, not a new category of
toil. The `rg-fieldservices-shared` grant (step 3) is separately
one-time and covers every future app automatically, since the shared
registry doesn't change per app.

### Before you start

- [ ] `modules/iac-deploy-rbac-grantor-role` is merged.
- [ ] You can activate, through PIM, a role that allows
      `Microsoft.Authorization/roleDefinitions/write` (for step 1) and
      role-assignment write with conditions (for steps 2-3), at or
      above every scope you're granting at.
- [ ] **Validate the ABAC condition strings below against
      [Microsoft's documented "constrain role assignments" pattern](https://learn.microsoft.com/azure/role-based-access-control/conditions-role-assignments-methods)
      before running them** — `az role assignment create` will reject a
      malformed condition outright (fails closed), but confirm the
      attribute name and operator still match current Azure CLI/ABAC
      syntax rather than trusting this runbook alone; this pattern is
      new to this repo as of 2026-10-01 and hasn't been exercised
      outside Field Services.

```bash
MG_ID="mg-pikeroot"
SUB_ID="03614ca2-2e7d-4eb7-b2ec-293e243f9dc3"
GRANTOR_PRINCIPAL_ID="<id-iac-deploy-workloads-nonprod principalId>"
KV_SECRETS_USER_GUID="4633458b-17de-408a-b874-0445c86b69e6"
KV_SECRETS_OFFICER_GUID="b86a8fe4-44ce-4948-aee5-eccb2c155cd7"
ACR_PULL_ROLE_GUID="7f951dda-4ed3-4680-a7ca-43fe172d538d"
```

### 1. Create (or update) the RBAC Grantor role (once per tenant)

```bash
az deployment mg what-if --management-group-id "$MG_ID" --location eastus2 \
  --template-file modules/iac-deploy-rbac-grantor-role/main.bicep
```

**Expected:** one **Create** (or one **Modify**, if an earlier version
of this role already exists), a `Microsoft.Authorization/roleDefinitions`
resource. The exact action list lives in
`modules/iac-deploy-rbac-grantor-role/main.bicep`'s `actions` array —
check there rather than here, which would otherwise need updating every
time a future gap adds one more narrow action (already happened twice:
Log Analytics shared-keys read, then deployment-operation-status read,
both 2026-10-02).

```bash
az deployment mg create --management-group-id "$MG_ID" --location eastus2 \
  --name iac-deploy-rbac-grantor-role \
  --template-file modules/iac-deploy-rbac-grantor-role/main.bicep
```

```bash
GRANTOR_ROLE_GUID=$(az deployment mg show --management-group-id "$MG_ID" --name iac-deploy-rbac-grantor-role \
  --query properties.outputs.roleDefinitionGuid.value -o tsv); echo "$GRANTOR_ROLE_GUID"
```

If an older `iac-deploy-acrpull-grantor-role` assignment/deployment
exists from before 2026-10-02, remove its role assignment (see
Rollback) before proceeding — this role replaces it.

### 2. Per app RG: assign it, conditioned to the Key Vault roles + Contributor

Run once per app's own resource group — i.e., alongside every
`Contributor` grant for a new app onboarding, present and future.
Contributor joined this allowlist 2026-10-02 (PR #148) — see the blast
radius note above before reusing this exact condition at any other
scope.

**Preferred: use `modules/app-platform-stack/onboard-deploy-identity.sh`**
— added 2026-10-02 after onboarding the first real app this way took
most of a day, re-deriving these same two grants by hand under time
pressure. It runs both grants below as one call, verifies the result,
and adds the unit's name to `ci/units/granted-nonprod-units.txt` for
you:

```bash
DEPLOY_PRINCIPAL_ID="$GRANTOR_PRINCIPAL_ID" GRANTOR_ROLE_GUID="$GRANTOR_ROLE_GUID" \
  ./modules/app-platform-stack/onboard-deploy-identity.sh \
  --subscription "$SUB_ID" --resource-group rg-pdf-extractor-dev --unit-name field-services-nonprod-rg-pdf-extractor-dev
```

The manual commands it runs, for reference or if you need to do this
by hand:

```bash
APP_RG="rg-pdf-extractor-dev"   # repeat for -qa, -uat, and every future app RG
CONTRIBUTOR_GUID="b24988ac-6180-42a0-ab88-20f7382dd24c"

az role assignment create --assignee-object-id "$GRANTOR_PRINCIPAL_ID" --assignee-principal-type ServicePrincipal \
  --role "$GRANTOR_ROLE_GUID" --scope "/subscriptions/$SUB_ID/resourceGroups/$APP_RG" \
  --condition-version "2.0" \
  --condition "(
    (!(ActionMatches{'Microsoft.Authorization/roleAssignments/write'}))
    OR
    (@Request[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {$KV_SECRETS_USER_GUID, $KV_SECRETS_OFFICER_GUID, $CONTRIBUTOR_GUID})
  )"
```

### 3. Once per tenant: assign it on the shared registry's RG, conditioned to AcrPull + AcrPush

AcrPush joined this allowlist 2026-10-02: the app's own UAMI uses the same
identity to both push the image it just built (CI) and pull it at runtime
(Container App), so the grantor needs to be able to assign either.

```bash
RG="rg-fieldservices-shared"
ACR_PUSH_ROLE_GUID="8311e382-0749-4cb8-b61a-304f252e45ec"

az role assignment create --assignee-object-id "$GRANTOR_PRINCIPAL_ID" --assignee-principal-type ServicePrincipal \
  --role "$GRANTOR_ROLE_GUID" --scope "/subscriptions/$SUB_ID/resourceGroups/$RG" \
  --condition-version "2.0" \
  --condition "(
    (!(ActionMatches{'Microsoft.Authorization/roleAssignments/write'}))
    OR
    (@Request[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {$ACR_PULL_ROLE_GUID, $ACR_PUSH_ROLE_GUID})
  )"
```

Note what's *not* conditioned in either step: `Microsoft.Resources/deployments/write`
applies unconditioned at whichever RG scope — see "Why `deployments/write`
is unconditioned" above.

### 4. Once per tier: shared-keys read on that tier's Log Analytics workspace

Found 2026-10-02: wiring a Key Vault's `diagnosticSettings` to the shared,
cross-RG Log Analytics workspace (`rg-fieldservices-{dev,qa,uat}`, one per
tier) needs `Microsoft.OperationalInsights/workspaces/sharedkeys/action`
on that workspace specifically. This is not a `roleAssignments` write, so
the ABAC condition mechanism doesn't apply — scope tightly to the one
workspace resource instead (not its RG), and leave it unconditioned,
since there's nothing to condition. One-time per tier, same as the
AcrPull grant: every app in that tier shares the same workspace, so this
never repeats per app.

```bash
LAW_RESOURCE_ID="/subscriptions/$SUB_ID/resourceGroups/rg-fieldservices-dev/providers/Microsoft.OperationalInsights/workspaces/log-fieldservices-dev-eastus2-001"   # repeat for -qa, -uat

az role assignment create --assignee-object-id "$GRANTOR_PRINCIPAL_ID" --assignee-principal-type ServicePrincipal \
  --role "$GRANTOR_ROLE_GUID" --scope "$LAW_RESOURCE_ID"
```

### 4b. Once per tier: Container Apps Contributor on that tier's shared Container Apps environment

Found 2026-10-02/03, first real end-to-end app deploy, three rounds. Round 1:
the app repo's own `app.bicep` joins the shared, cross-RG Container Apps
environment (`rg-fieldservices-{dev,qa,uat}`, one per tier) via an `existing`
resource reference, which needs `Microsoft.App/managedEnvironments/read` —
Contributor on the app's own RG never reaches a resource in a different RG.
Round 2 (confirmed by the app repo's own session after round 1's fix
shipped): joining a managed environment is gated by a *separate*
"linked resource authorization" check, `managedEnvironments/join/action` —
a distinct action verb that built-in **Reader** (`*/read` only) does not
cover. Built-in **Container Apps Contributor** does include
`managedEnvironments/join/action` (confirmed live via `az role definition
list --name "Container Apps Contributor"` — don't trust a remembered GUID,
verify it); it also grants broader `containerApps/*` actions, but those are
inert at the CAE resource's own scope — a managedEnvironment is not a parent
of containerApps in ARM's resource hierarchy, so scoping the app's UAMI
assignment to the one environment resource (not its RG) never reaches any
containerApps resource through them, here or elsewhere.

Round 3 (found immediately after #151 merged, deploy-units.yml's first real
run): **the grantor's OWN condition must be assigned at the `rg-fieldservices-{tier}`
RG scope, not the CAE resource's own scope** — same structural ARM lesson as
§2/§3's `deployments/write` note above. The cross-RG module invocation's own
ARM deployment *record* (`deploy-cae-join-<app>-<tier>`) is created at the RG
being deployed into, not at the child resource the module's role assignment
ultimately targets. A grantor condition scoped only to the CAE resource never
covers that RG-level deployment record, so `Microsoft.Resources/deployments/write`
(unconditioned in this role, see above) never applies there either — failing
`AuthorizationFailed` before the ABAC condition is even evaluated. This is
wider than the app's own UAMI grant (which correctly stays CAE-resource-scoped
only) — the grantor's blast radius is now "could assign Container Apps
Contributor to any principal, on any resource, anywhere in `rg-fieldservices-{tier}`"
if its own credential were compromised. Accepted for the same reason §3's
registry-RG scope is: this RG holds only shared, already-trusted platform
infrastructure for one tier, not arbitrary workload resources.

```bash
RG="rg-fieldservices-dev"   # repeat for -qa, -uat
CONTAINER_APPS_CONTRIBUTOR_ROLE_GUID="358470bc-b998-42bd-ab17-a7e34c199c0f"

az role assignment create --assignee-object-id "$GRANTOR_PRINCIPAL_ID" --assignee-principal-type ServicePrincipal \
  --role "$GRANTOR_ROLE_GUID" --scope "/subscriptions/$SUB_ID/resourceGroups/$RG" \
  --condition-version "2.0" \
  --condition "(
    (!(ActionMatches{'Microsoft.Authorization/roleAssignments/write'}))
    OR
    (@Request[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {$CONTAINER_APPS_CONTRIBUTOR_ROLE_GUID})
  )"
```

### 5. Verify

```bash
az role assignment list --assignee "$GRANTOR_PRINCIPAL_ID" --all \
  --query "[].{role:roleDefinitionName, scope:scope, condition:condition}" -o table
```

**Expected:** one `Pike IaC Deploy RBAC Grantor` row per scope you
granted it in (each app RG, `rg-fieldservices-shared`, and each tier's
Log Analytics workspace) — a `condition` string on the app-RG and
registry rows (confirming the roleAssignments write stays conditioned
there), and no condition on the workspace rows (nothing to condition —
see step 4). Then re-run `deploy-units` — the Key Vault's own role
assignments, its diagnostic settings, and the cross-RG `deploy-acrpull-*`
nested deployment should all succeed.

### Rollback

```bash
# Per app RG:
az role assignment delete --assignee "$GRANTOR_PRINCIPAL_ID" \
  --role "$GRANTOR_ROLE_GUID" --scope "/subscriptions/$SUB_ID/resourceGroups/$APP_RG"

# Per tier's Log Analytics workspace:
az role assignment delete --assignee "$GRANTOR_PRINCIPAL_ID" \
  --role "$GRANTOR_ROLE_GUID" --scope "$LAW_RESOURCE_ID"

# Shared registry's RG:
az role assignment delete --assignee "$GRANTOR_PRINCIPAL_ID" \
  --role "$GRANTOR_ROLE_GUID" --scope "/subscriptions/$SUB_ID/resourceGroups/$RG"
```

## Let a band's deploy identity log to its central workspace (ADR-0014)

App units send their Key Vault and Postgres diagnostics, and their
Application Insights, to their band's central workspace in Shared
Services (`rg-platform-logs`): `law-platform-nonprod` for dev, qa and uat,
`law-platform-prod` for prod. Azure checks the deploying identity has the
workspace's shared-keys action when a diagnostic setting or a
workspace-based Application Insights names it, and the deploy identities
have no access in Shared Services. This gives each band's deploy identity
Pike IaC Deploy Log Destination (workspace read and shared keys, nothing
else) on its one workspace.

**When:** after the workspaces exist (the first `prod/` tag that includes
`platform-prod-rg-platform-logs`), and before any app unit that logs to
them deploys.

**Who:** a cloud team lead, under their own access: role-assignment write
on `rg-platform-logs` (Shared Services), and on mg-pikeroot for step 1.
Never a pipeline identity.

1. **Create the Log Destination role (once per tenant).** Its GUID is
   fixed: `guid(mg-pikeroot, roleName)`, the value the instances pass.

   ```bash
   az deployment mg create --management-group-id mg-pikeroot --location eastus2 \
     --name iac-deploy-log-destination-role \
     --template-file modules/iac-deploy-log-destination-role/main.bicep
   ```

   **Expected:** one Create, `Pike IaC Deploy Log Destination`, GUID
   `3305a24d-dc79-527b-8507-5043e8b661fa`.

2. **Assign it, once per band.** Preview, then deploy, each instance:

   ```bash
   SUB_ID="dd3b0df5-64b5-4957-91d9-460799751de0"   # Shared Services
   for band in law-platform-nonprod law-platform-prod; do
     az deployment group what-if --subscription "$SUB_ID" --resource-group rg-platform-logs \
       --name "log-destination-$band" --template-file modules/iac-deploy-log-destination-grant/main.bicep \
       --parameters "modules/iac-deploy-log-destination-grant/instances/$band.bicepparam"
   done
   ```

   **Expected:** one Create per band: Pike IaC Deploy Log Destination for
   `id-iac-deploy-workloads-nonprod` on `law-platform-nonprod`, and for
   `id-iac-deploy-workloads-prod` on `law-platform-prod`. Then run the
   same loop with `az deployment group create`.

3. **Verify:**

   ```bash
   az role assignment list --subscription "$SUB_ID" --scope \
     "/subscriptions/$SUB_ID/resourceGroups/rg-platform-logs/providers/Microsoft.OperationalInsights/workspaces/law-platform-prod" \
     --query "[].{role:roleDefinitionName,principal:principalId}" -o table
   ```

**Rollback:** delete the assignment on the workspace. App units in that
band then fail to deploy diagnostics until it's restored; nothing else
changes.

## Bootstrap and break-glass (ADR-0008 §4 and decision E)

To be written with the first `landing-zone/pipeline-identities/` unit.
