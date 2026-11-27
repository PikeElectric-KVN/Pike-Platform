# Runbook: Entra App Registration for app SSO (modules/entra-app-registration)

Provisions a real Entra ID App Registration (`Microsoft.Graph/applications`)
for an app that needs user sign-in (OIDC Authorization Code + PKCE,
confidential web client) — e.g. `aep-oncor-pdf-extractor`'s SSO, added
2026-10-03. See `modules/entra-app-registration/main.bicep`'s own header
comment for the full "why this isn't an API client registration like
pike-trac-webservice's" and "why a client secret can't be set declaratively"
reasoning.

**Never run this through `deploy-units.yml`.** It is deliberately not
referenced by any `workloads/` unit — the automated
`id-iac-deploy-workloads-nonprod` identity cannot process Graph resources at
all (confirmed live, 2026-10-03: `InvalidTemplateDeployment`). Deploy by hand,
with a privileged/human session, same as `modules/iac-deploy-rbac-grantor-role`.

## 1. Deploy the registration (once per tier)

```bash
az deployment group create \
  --resource-group rg-pdf-extractor-dev \
  --template-file modules/entra-app-registration/main.bicep \
  --parameters appName=pdf-extractor tier=dev \
    displayName="AEP Oncor PDF Extractor (dev)" \
    redirectUri="https://ca-pdf-extractor-dev.jollybush-2fc371a4.eastus2.azurecontainerapps.io/auth/callback"
```

Repeat for `qa`/`uat`, swapping `tier`, `displayName`, `redirectUri`, and
`--resource-group` to match. Real redirect URIs (already deployed and
confirmed healthy as of 2026-10-03):

```
dev: https://ca-pdf-extractor-dev.jollybush-2fc371a4.eastus2.azurecontainerapps.io/auth/callback
qa:  https://ca-pdf-extractor-qa.whitedune-36ebde72.eastus2.azurecontainerapps.io/auth/callback
uat: https://ca-pdf-extractor-uat.wonderfulbeach-ad5648fe.eastus2.azurecontainerapps.io/auth/callback
```

Capture the outputs — `clientId` (the appId, goes to the app repo's
`OIDC_CLIENT_ID`) and `objectId` (needed for step 2, not the same value):

```bash
az deployment group show -g rg-pdf-extractor-dev -n main \
  --query "properties.outputs.{clientId:clientId.value, objectId:objectId.value}" -o json
```

Re-running this command for the same tier updates the existing registration
in place (`uniqueName` is a deterministic hash of `appName`+`tier`, not a
random `guid()` each time) rather than creating a duplicate.

## 2. Generate the client secret (out-of-band — never in Bicep)

Microsoft Graph makes `passwordCredentials.secretText` read-only on the
application resource itself; a usable value only ever exists as the one-time
response of the `addPassword` action. Generate it directly:

```bash
az ad app credential reset --id <objectId-from-step-1> --display-name "pike-platform-seeded" --years 2 \
  --query password -o tsv
```

**Copy the output immediately — there is no way to retrieve it again.** If
lost, re-run this command (it creates a new secret; the old one still works
until it's separately revoked or expires).

## 3. Seed the secret into the app's Key Vault

```bash
KV=kv-pdf-extractor-dev-lvc OIDC_CLIENT_SECRET=<value from step 2> ./modules/app-platform-stack/seed-secrets.sh
```

Repeat for `qa`/`uat` with that tier's own vault name and its own generated
secret — never reuse one tier's secret value in another.

## 4. Session secret (not Entra-specific)

The app also needs a random session-signing secret, unrelated to Entra:

```bash
SESSION_SECRET=$(openssl rand -base64 32)
KV=kv-pdf-extractor-dev-lvc SESSION_SECRET="$SESSION_SECRET" ./modules/app-platform-stack/seed-secrets.sh
```

Repeat per tier with a freshly generated value each time — never reuse across
tiers.

## 5. Wire the app

Once all three tiers have a `clientId` (step 1) and seeded secrets (steps 3-4),
hand these to the app repo:

- `OIDC_CLIENT_ID` = that tier's `clientId` output
- `OIDC_ISSUER_URL` = `https://login.microsoftonline.com/<tenant-id>/v2.0` (same
  value for all three tiers — the tenant's v2.0 endpoint)
- Key Vault secret names: `Oidc--ClientSecret`, `Session--Secret` (already
  matches this repo's `Anthropic--ApiKey` naming convention)

## App roles, assignment required and access groups (added 2026-11-02)

The module can also declare app roles, require assignment, and create the
security groups that grant access. MDM admin-ui (CTE26-227) is the first
user: `modules/entra-app-registration/instances/mdm-admin-ui-dev.bicepparam`.

- **App roles** (`appRoles`): each role's `value` is the exact,
  case-sensitive string the app checks in the `roles` claim. Entra emits
  assigned roles in both the ID token and the access token. Role ids are
  derived from the value, so a redeploy keeps every assignment.
- **Assignment required** (`appRoleAssignmentRequired`): only users and
  groups assigned to the app can sign in.
- **Access groups** (`accessGroups`): security groups following Pike's
  `GRP_SEC_` naming, each assigned an app role. An empty `role` means
  default access (sign-in with no role), but **Entra only accepts that on an
  app that declares no app roles**. On an app with roles it fails with
  "Permission being assigned was not found on application" (first MDM
  deploy, 2026-11-02). There, give the group a role the app grants nothing
  for, as MDM's `DocsReader` does.
  - **The module never manages membership.** The group owners add and
    remove people in Entra, so access changes need no deploy.
  - Owners (`groupOwnerIds`) are appended, so owners added later in Entra
    are kept.
  - Single-tenant plus assignment required keeps out anyone not assigned,
    but group membership is what keeps guests out. Owners must add Pike
    staff only.

### Deploying

Creating applications and groups needs an Entra role on the deploying
session. Activate **Application Administrator** and **Groups
Administrator** (or Global Administrator) in PIM first. Without them,
`validate` and `create` fail with `UnknownFailure` on every Graph resource
(seen 2026-11-02 on an adm session with no active directory roles).

```bash
az deployment group create --resource-group rg-mdm-dev \
  --subscription ad482d17-e1b7-496f-9d97-f56b905c6530 \
  --template-file modules/entra-app-registration/main.bicep \
  --parameters modules/entra-app-registration/instances/mdm-admin-ui-dev.bicepparam
```

An app whose hostname isn't settled can be registered with an empty
`redirectUri`. Nobody can sign in until it's set, so redeploy with the real
callback once the hostname exists. Then create the client secret (section 2)
and seed it into the app's Key Vault.

## Exposing an API to another registration (added 2026-11-02)

When a web app calls an API as the signed-in user (MDM: admin-ui → mdm-admin,
integration-monitor and query-api), the API gets its own registration
(`instances/mdm-api-dev.bicepparam`):

- **`identifierUri`:** `api://<tenant id>/<name>`. A registration can't
  reference its own client id while being created, and Entra's default App
  ID URI policy accepts the tenant-id form.
- **`exposedScopes`:** admin-consent delegated scopes (here
  `user_impersonation`). The ids are derived from the value, so they
  survive redeploys.
- **`preAuthorizedClientAppIds`:** the web app's client id. It gets the
  scope with no consent prompt.
- **`appRoles`:** the same values as the web app's, in exact case. The
  roles in the API's access token come from the API registration.
- **`existingGroupAssignments`:** the web app's groups, by object id, so one
  set of groups grants both. No new groups are created.

Deploy the API first, then add `apiPermissions` (the API's client id and
scope id, read live) to the web app's instance and redeploy it.

## Groups for Azure access (modules/entra-security-group, added 2026-11-04)

A group that holds an Azure role, such as Key Vault Secrets Officer on an app's vault, is created by `modules/entra-security-group`, not by hand in Entra. Groups tied to an app's sign-in roles stay in this module's `accessGroups`.

1. Add or edit an instance under `modules/entra-security-group/instances/` and merge it.
2. Deploy it by hand from `main` under a privileged session, with the command in the instance's header. The pipeline can't process Graph resources.
3. The deployment's `groupIds` output gives each group's object ID. Name that ID in the unit that grants the role, for example `secretsOfficerPrincipalIds` in `workloads/mdm/nonprod/rg-mdm-dev/main.bicepparam`, in a separate PR.
4. The owners add members in Entra. A deploy never adds or removes anyone, and owners aren't members.

## A mobile app calling its own API: Pole Audit (added 2026-11-04)

The Pole Audit iPad app signs users in with MSAL for iOS and calls its
own API (the .NET 8 `FieldDataCollector.Api`) with the access token. Who
may use the app is decided by an Entra group; which projects they see stays
in the app's database. Design for the app and API developers:
`PikeElectric/iPadFieldDataCollectorSwift` `docs/sso/PoleAudit-SSO-Design.md`.

Two registrations per tier (dev, qa, uat, prod), both deployed to the
tier's Field Services resource group:

| Instance | What it is |
|---|---|
| `instances/pole-audit-ipad-<tier>.bicepparam` | Public client (no secret). `publicClientRedirectUris`: `msauth.<bundle id>://auth`, plus Postman's callback outside prod. Requests `access_as_user` on the API. |
| `instances/pole-audit-api-<tier>.bicepparam` | Exposes `access_as_user`, declares the `PoleAudit.User` role, requires assignment, pre-authorizes the iPad app, and sets `acceptMappedClaims`. |

- **Groups:** one group per purpose, all with direct members (app roles
  ignore nested groups). Membership is managed in Entra by the owners.
  - `GRP_SEC_Pole Audit Users` (created by prod): everyone who may use Pole
    Audit. It is also the Intune "all users" assignment for the production
    build, so one group decides who gets the app and who can sign in.
  - The Intune ring groups (V3 App Test Group, App Test Group, PikePole
    Audit-Test) are assigned to the API of the build they receive, so
    testers and pilots can sign in without joining the all-users group.
  - `GRP_SEC_Pole Audit Users (Non-Prod)` (created by dev, reused by qa and
    uat): developers.
- **Bundle ids** (Intune, confirmed 2026-11-04): prod
  `com.pike.PikeEngPoleAudit`; uat `com.pike.PikeEngPoleAuditProd`, which is
  the **test** build despite its name; dev `com.pike.PikeEngPoleAuditDev` and
  qa `com.pike.PikeEngPoleAuditQA` for developer builds, not in Intune.
- **Promoting a build:** Intune moves the production build from its ring
  groups to `GRP_SEC_Pole Audit Users`. No Entra change is needed: every
  group that receives the build can already sign in.
- **Employee id in the token:** Bicep's Graph extension can't declare a
  claims-mapping policy, so `set-claims-mapping.ps1` adds `employeeid`,
  `givenname` and `surname` to the API's access tokens. The API uses
  `employeeid` once per user to link the token's `oid` to their existing
  `Personnel` row.

### Before you start

1. **Check the employee ids.** The design depends on Entra's `employeeId`
   matching the user number auditors log in with today
   (`Personnel.UserName`):
   ```bash
   # employeeId isn't in Graph's default user properties, so ask for it.
   az rest --url "https://graph.microsoft.com/v1.0/users/<an auditor>@pike.com?\$select=displayName,employeeId"
   ```
   If it's blank, or formatted differently (leading zeros), tell the API
   developers before going further.
2. **Activate roles in PIM:** Application Administrator and Groups
   Administrator (or Global Administrator). Then `az login` as your `-adm`
   account.
3. **For the claims step:** `Install-Module Microsoft.Graph.Authentication -Scope CurrentUser`.
   The Azure CLI's Graph token doesn't carry
   `Policy.ReadWrite.ApplicationConfiguration` (checked 2026-11-04), so the
   script signs in with Graph PowerShell instead.

### Deploy one tier

The two registrations reference each other's ids, so they go in this
order. Each command is in the header of its instance file. Shown for `dev`,
whose resource group is `rg-fieldservices-dev`.

1. **iPad registration.** Deploy `pole-audit-ipad-dev`, then read its
   client id:
   ```bash
   az deployment group show -g rg-fieldservices-dev -n pole-audit-ipad-dev \
     --query properties.outputs.clientId.value -o tsv
   ```
2. **Fill in the API instance.** Put that client id in
   `pole-audit-api-dev.bicepparam`'s `preAuthorizedClientAppIds`. For qa and
   uat, also put the non-prod group's object id in
   `existingGroupAssignments` (from dev's `accessGroupIds` output).
3. **API registration.** Deploy `pole-audit-api-dev`, then read its client
   id, its `access_as_user` scope id and (dev and prod only) the new group's
   id:
   ```bash
   az deployment group show -g rg-fieldservices-dev -n pole-audit-api-dev \
     --query "properties.outputs.{clientId:clientId.value, groups:accessGroupIds.value}" -o json
   az ad app show --id <API client id> \
     --query "api.oauth2PermissionScopes[?value=='access_as_user'].id" -o tsv
   ```
4. **Fill in the iPad instance and redeploy it.** Put the API's client id
   and scope id in `pole-audit-ipad-dev.bicepparam`'s `apiPermissions`, then
   deploy `pole-audit-ipad-dev` again.
5. **Consent to the iPad app's Microsoft Graph sign-in scopes**
   (openid, profile, email, offline_access), so auditors are never prompted:
   ```bash
   az ad app permission admin-consent --id <iPad client id>
   ```
6. **Employee id and name in the API's tokens:**
   ```bash
   pwsh modules/entra-app-registration/set-claims-mapping.ps1 -ApiAppId <API client id> -WhatIf
   pwsh modules/entra-app-registration/set-claims-mapping.ps1 -ApiAppId <API client id>
   ```
   One policy, `Pike: employee id and name in access tokens`, is created
   once and attached to each API. The script stops if the API doesn't have
   `acceptMappedClaims`, or already has a different policy.
7. **Add the test users** (dev, qa, uat) or auditors (prod) to the group in
   Entra.
8. **Check a token** (not prod). In Postman, OAuth 2.0, Authorization Code
   (With PKCE): callback `https://oauth.pstmn.io/v1/callback` with
   "Authorize using browser"; auth URL
   `https://login.microsoftonline.com/<tenant id>/oauth2/v2.0/authorize`;
   token URL `.../oauth2/v2.0/token`; client id the iPad app's; scope
   `api://<tenant id>/pole-audit-api-dev/access_as_user offline_access`.
   In https://jwt.ms the access token must have `aud` = the API's client
   id, `scp` = `access_as_user`, `roles` = `["PoleAudit.User"]`, and
   `employeeid`, `givenname`, `surname` and `oid`. A user outside the
   group must get `AADSTS501051` and no token.
9. **Commit the filled-in ids** in a PR, so the instance files match the
   tenant.
10. **Hand the developers** the tenant id, the iPad and API client ids, the
    scope (`api://<tenant id>/<App ID URI name>/access_as_user`) and the
    test accounts. None of these are secrets.

Prod: the same steps, after the API passes its UAT tests. It has no
Postman redirect (a test enforces that), so check a prod token from a real
device instead.

Removing someone's access is a group change in Entra. A token already
issued keeps working until it expires (60 to 90 minutes).

## A mobile app calling its own API: Pike Unit Track (added 2026-11-12)

The Pike Unit Track (PUT) iPad app signs users in with MSAL for iOS the
same way as Pole Audit, and calls its existing WCF services
(`putservice.svc` and `oAuth.svc` on `oraclewebservices.pike.com`) with
the access token. Design, API contract and Entra guide:
`PikeElectric/PUTNew` `docs/sso/`.

Differences from Pole Audit:

| | Pole Audit | PUT |
|---|---|---|
| Tiers | dev, qa, uat, prod | `uat` (the app's STAGING backend, `oraclewebservicesSTG.pike.com`) and `prod` (PRODUCTION) |
| Bundle ids | one per tier | one for both: `com.pike.PikeUnitTrack`, so both iPad registrations list `msauth.com.pike.PikeUnitTrack://auth`; the build's `PUT_BACKEND` picks the client id |
| Role | `PoleAudit.User` | `PUT.User` |
| Groups | non-prod created by dev | `GRP_SEC_PUT Users (Non-Prod)` created by `put-api-uat`, `GRP_SEC_PUT Users` by `put-api-prod` |
| Intune groups | assigned per build | not yet known; add each to `existingGroupAssignments` of the tier its build uses |

Deploy each tier with the Pole Audit steps above, using the `put-ipad-<tier>`
and `put-api-<tier>` instances (commands in each file's header): iPad,
then API with the iPad client id in `preAuthorizedClientAppIds`, then the
iPad again with the API's client id and `access_as_user` scope id in
`apiPermissions`, admin consent, `set-claims-mapping.ps1`, group members,
a test token (uat only: scope
`api://<tenant id>/put-api-uat/access_as_user offline_access`, roles
`["PUT.User"]`), and a PR with the filled-in ids.

**Before you start**, check that Entra's `employeeId` equals the user id
people type at the PUT login today (the PUT services find the user with
it). The `uat` tier is deployed to `rg-fieldservices-uat` and `prod` to
`rg-fieldservices-prod`, which hold only the deployment record (the
registrations are tenant-wide).

**Test accounts (uat):** after `put-api-uat` is deployed, add these as
direct members of `GRP_SEC_PUT Users (Non-Prod)` (its object id is in the
deployment's `accessGroupIds` output):

| Account | Role |
|---|---|
| `jschrock@pike.com` | Joel Schrock, platform owner |
| `mdutta-ltimindtree@pike.com` | PUT iOS developer (LTIMindtree) |

```bash
GROUP=$(az deployment group show -g rg-fieldservices-uat -n put-api-uat \
  --subscription 03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 \
  --query "properties.outputs.accessGroupIds.value[0]" -o tsv)
[ -n "$GROUP" ] || { echo "put-api-uat isn't deployed yet"; exit 1; }
for upn in jschrock@pike.com mdutta-ltimindtree@pike.com; do
  az ad group member add --group "$GROUP" \
    --member-id "$(az ad user show --id "$upn" --query id -o tsv)"
done
```

Each also needs a PUT user on the STAGING services whose id matches their
Entra `employeeId`. Check it first (contractors' employee ids are often
usernames, not numbers):
`az rest --url "https://graph.microsoft.com/v1.0/users/mdutta-ltimindtree@pike.com?\$select=displayName,employeeId"`.

Hand the iOS developers the iPad client ids; they go in `PUTNew`
`PikeUnitTrack/Configuration/PikeUnitTrack.xcconfig`
(`PUT_MSAL_CLIENT_ID_STAGING`, `PUT_MSAL_CLIENT_ID_PRODUCTION`).
