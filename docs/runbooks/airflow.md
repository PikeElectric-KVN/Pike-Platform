# Runbook: the non-prod Airflow (ADR-0013 Phase 3)

One Airflow for dev, qa and uat (ADR-0013 D3), in Shared Services:
`workloads/platform/prod/rg-platform-airflow-nonprod`. It starts registered
Container Apps Jobs in the order their requests' `after` sets, and never
runs job code. Prod Airflow is Phase 4.

- **DAGs** are generated. Every chain of `after` in a band's `jobs` sections
  is one DAG in `airflow/dags/dags.json` (`ci/units/generate-from-request.sh`);
  `airflow/dags/pike_dags.py` turns each entry into tasks that start a job
  (POST `.../jobs/<name>/start`, no body) and wait for its execution. Nobody
  writes or edits a DAG.
- **Who starts a job**: a DAG runs on its first jobs' crons, but a scheduled
  run starts a job only when the job's live trigger is **Manual**. Until its
  request sets `orchestrator: "airflow"`, Azure's cron starts it and Airflow's
  run skips it. A run someone triggers by hand starts every job in order.
- **Access** (D6), from Entra at sign-in: `GRP_SEC_Platform Airflow Admins`
  is Admin; `GRP_SEC_<domain> Job Owners` trigger, clear and re-run their
  domain's DAGs (`<domain>-op`); `GRP_SEC_<domain> Job Viewers` read them
  (`<domain>-viewer`). Nobody else can sign in. There are no Airflow passwords.
- **Its identity**, `id-airflow-nonprod-eastus2-001`, holds Pike Container
  Apps Job Starter on each job in a DAG, granted by that job's own unit
  (`airflowPrincipalId`), and nothing else on any job. A unit generated from
  a workload request renders that grant itself (`airflowStartJobs`, and Job
  Starter in its rendered grant's allowlist, re-applied on merge). Treat it
  like the jobs themselves (docs/runbooks/jobs.md, "Who may start a job").
- **One tier only**: a job's `environments` entry changes its trigger, cron,
  timeout, orchestrator or missed-run window in that tier alone. ofs-spl is
  orchestrated in uat every 15 minutes and stays manual in dev and qa, which
  share uat's test site (2026-11-21).
- **Logs**: the apps, the database and the vault log to `law-platform-nonprod`.
  A job's own output is in its tier's Jobs workbook, as before.
- **Task logs** (2026-11-24) are in blob: `stairflownpeus2001`, container
  `airflow-logs`, kept 30 days (`taskLogRetentionDays`). The scheduler uploads
  a task's log when the task ends, and the UI reads it from there. Before
  this, the UI fetched it from the scheduler's log server on port 8793, which
  fails in Container Apps ("Could not read served logs ... NameResolutionError"):
  a replica's hostname doesn't resolve from another app. A task that is
  **still running** still shows that error until it ends. Access is
  Entra-only: Airflow's identity holds Storage Blob Data Contributor on the
  container, and people read logs only through the UI, under their domain's
  role. Logs from before the change were on the scheduler's disk and are gone.
  **Shipping it** needs the grant instance re-applied by hand first (step 3:
  its allowlist gained Storage Blob Data Contributor), then a prod/ tag.

## Setting it up (cloud team lead, by hand, ADR-0008)

Order matters. Preview every deployment first (`what-if`) and expect what's
listed. Steps 1 to 5 can happen before the prod/ tag hold lifts; step 6 is
that tag.

1. **The central workspaces exist** (ADR-0014): rg-platform-logs has deployed
   from a prod/ tag. The Airflow unit depends on it.

2. **Mirror the image** into the shared registry (anonymous pull, GAPS.md
   #116), with your own temporary AcrPush on `crpikebaseimages`, as for
   `import-base-images.sh`:

   ```bash
   az acr import --name crpikebaseimages --source docker.io/apache/airflow:3.4.0-python3.12 --image apache/airflow:3.4.0-python3.12
   ```

   **Expected:** `crpikebaseimages.azurecr.io/apache/airflow:3.4.0-python3.12`
   exists. Keep it in step with `airflowImage` in `main.bicep`.

3. **Grant the prod deploy identity the RG and the non-prod workspace.**
   - `modules/iac-deploy-workloads-prod-rg-grant/instances/platform-prod-rg-platform-airflow-nonprod.bicepparam`
     at subscription scope in Shared Services
     (pipeline-identities.md, "Grant a prod workload RG"). **Expected:**
     `rg-platform-airflow-nonprod` created with the unit's tags; Contributor
     and the RBAC Grantor (conditioned to Key Vault Secrets User and Officer)
     for the deploy identity; Reader and What-If Operator for the plan identity.
   - `modules/iac-deploy-log-destination-grant/instances/law-platform-nonprod-prod-deploy.bicepparam`
     in `rg-platform-logs` (pipeline-identities.md, "Let a band's deploy
     identity log to its central workspace"). **Expected:** one role
     assignment on `law-platform-nonprod` for the prod deploy identity.

4. **Register Microsoft.App on Shared Services.** Checked read-only
   2026-11-19 (`ci/units/provider-preflight.sh` and `az provider show`):
   Microsoft.App is `NotRegistered` on dd3b0df5; every other namespace the
   unit uses (DBforPostgreSQL, KeyVault, ManagedIdentity,
   OperationalInsights, Insights) is Registered. No pipeline identity can
   register providers (GAPS.md #184), and no template can, so a person
   runs it. Until then the PR's what-if pre-flight and deploy-prod's stop
   on it.

   ```bash
   az provider register --namespace Microsoft.App --subscription dd3b0df5-64b5-4957-91d9-460799751de0 --wait
   ```

   **Expected:** `az provider show -n Microsoft.App --subscription dd3b0df5-64b5-4957-91d9-460799751de0 --query registrationState -o tsv`
   prints `Registered` (a few minutes).

5. **The Entra registration**, first pass, no redirect URI yet:

   ```bash
   az deployment group create --resource-group rg-platform-airflow-nonprod \
     --subscription dd3b0df5-64b5-4957-91d9-460799751de0 \
     --template-file modules/entra-app-registration/main.bicep \
     --parameters modules/entra-app-registration/instances/platform-airflow-nonprod.bicepparam
   ```

   **Expected:** the app `Pike Airflow (non-prod)` with roles Admin,
   mdm-op and mdm-viewer, assignment required, and the three groups. Add
   members. Then a PR sets, in the unit's `main.bicepparam`, `ssoClientId`
   (the `clientId` output) and `adminGroupObjectId` (the Admins group's
   object ID from `accessGroupIds`).

6. **Deploy it**: the next prod/ tag that includes the unit (on hold until
   UnitTrack and ops-request-assistant are prod-ready). deploy-prod.yml
   deploys it. **Expected:** the identity, the vault with four secrets, the
   server, the environment and three apps; outputs `airflowUrl`,
   `airflowPrincipalId`, `keyVaultName`.

7. **Finish sign-in.** A PR sets `redirectUri` in the registration's
   instance to `<airflowUrl>/auth/oauth-authorized/azure`; redeploy it as in
   step 5. Grant admin consent to its Microsoft Graph sign-in scopes (openid,
   profile, email, offline_access): users can't consent themselves here, and
   without it sign-in stops at Entra's "Need admin approval" (found
   2026-11-20). Needs Application Administrator:

   ```bash
   az ad app permission admin-consent --id <clientId>
   ```

   **Expected:** the service principal has one `AllPrincipals` grant with
   `openid profile email offline_access`
   (`az rest --method get --url https://graph.microsoft.com/v1.0/servicePrincipals/<servicePrincipalId>/oauth2PermissionGrants`).

   Create the client secret and put it in the vault as
   `airflow-sso-client-secret`, with an expiry reminder
   (`app-identity-request`). Creating it needs Application Administrator;
   writing it needs Key Vault Secrets Officer, which only the Admins group
   has. If those are two accounts, keep each in its own az profile and pass
   the value through a shell variable, never a file or the screen
   (2026-11-20, an adm session for the secret, the normal account for the
   vault):

   ```bash
   S="$(AZURE_CONFIG_DIR=$HOME/.azure-adm az ad app credential reset --id <clientId> --append --display-name airflow-sso --years 1 --query password -o tsv)" \
     && az keyvault secret set --vault-name kv-airflow-np-eus2-001 --name airflow-sso-client-secret \
          --expires "$(date -u -v+1y +%Y-%m-%dT%H:%M:%SZ)" --value "$S" -o none; unset S
   ```

   If the vault write fails after the reset, the reset still created a
   credential nobody has: delete it (`az ad app credential delete --id
   <clientId> --key-id <keyId>`) before trying again.

   Then restart the api-server so it reads it. Restarting needs write on the
   app (the cloud team's adm session, not a Job Owner):

   ```bash
   az containerapp revision restart -g rg-platform-airflow-nonprod --subscription dd3b0df5-64b5-4957-91d9-460799751de0 \
     -n ca-airflow-api-nonprod --revision "$(az containerapp revision list -g rg-platform-airflow-nonprod --subscription dd3b0df5-64b5-4957-91d9-460799751de0 -n ca-airflow-api-nonprod --query '[0].name' -o tsv)"
   ```

   **Expected:** signing in at `airflowUrl` goes to Entra; an Admins member
   sees every DAG; a Job Viewers member sees MDM's only.

8. **Let Airflow start MDM dev's DAG jobs.** Needs docs/runbooks/jobs.md
   steps 1 and 3 (the role exists; rg-mdm-dev's grant instance allows it).
   A PR sets `airflowPrincipalId` (step 6's output) and, if not already,
   `jobStarterRoleGuid` in `workloads/mdm/nonprod/rg-mdm-dev/main.bicepparam`.
   **Expected** what-if: one Job Starter assignment per job in a DAG (5 for
   MDM dev: the nightly chain's three, hcm-extractor and change-publisher),
   scoped to each job. deploy-units applies it on merge.

9. **Try it**: trigger `mdm-dev-full-export-job` by hand in Airflow. The
   two full re-reads start at once, the export after both succeed. Scheduled
   runs keep skipping every job until step 10.

10. **Cut the nightly chain over**: a PR to `workload-requests/mdm/jobs.json`
   sets `"orchestrator": "airflow"` on `hcm-extractor-full-reread`,
   `ppm-extractor-full-reread` (both keep their schedule and cron) and
   `full-export-job` (trigger `manual`, its cron removed: it runs after both).
   Regenerate. Only `rg-mdm-dev/jobs.json` changes in Azure terms: the three
   jobs go Manual (the PR's trigger plan shows it), and Airflow's next 02:07
   run starts them. `dags.json` only gains `"orchestrated": true`, which
   reaches Airflow with the next prod/ tag; nothing waits on it.
   Run it side by side with the heartbeat for a week (ADR-0013's gate): no
   missed and no doubled run.

11. **A new domain** (Field Services, 2026-11-21): its first orchestrated
   job's PR adds the domain to `param domains` here, and its
   `<domain>-op`/`<domain>-viewer` app roles and `GRP_SEC_<domain> Job
   Owners`/`Viewers` groups to the Entra registration instance. After merge,
   redeploy the registration by hand as in step 7 (adm, Application and
   Groups Administrator) and add members, then push a prod/ tag so Airflow
   gets the domain's roles and its DAG. The job's own unit deploys on merge:
   its grant is re-applied first (Job Starter allowed), then Airflow's start
   grant and the Manual trigger. Until the tag, nothing starts the job on its
   own; run it with `run-job` if it can't wait.

## When something's wrong

- **A task failed**: the job's execution failed, or it outlived its
  timeout. The task's error names the execution; its logs are in the tier's
  Jobs workbook. The job's own failure alert fires as well
  (`modules/alerts-container-apps-job`), whether or not Airflow is up.
  Re-run with **Clear** on the task (Op role), which starts the job again,
  or `run-job` for one job on its own.
- **Airflow is down**: orchestrated jobs don't start (they're Manual).
  Start a chain by hand, in order, with `run-job`
  (docs/runbooks/jobs.md), or put its jobs back on Azure's cron: revert the
  cutover PR (`orchestrator` removed, crons back). The heartbeat SLA rows
  alert on a missed run either way.
- **A deploy restarted Airflow mid-run**: every deploy replaces the database
  password and the API secrets, so each app gets a new revision. A task cut
  off by that retries once, and the retry picks up the execution already
  running instead of starting the job again.
- **The first deploy failed on a Key Vault reference**: the identity's
  Secrets User role was granted in the same deploy and hadn't propagated
  when the apps were created. Re-run the deploy-prod job; nothing else
  changes.
- **Nobody can sign in**: `airflow-sso-client-secret` is missing or expired
  (the api-server's log says which), or the person isn't in a group.
