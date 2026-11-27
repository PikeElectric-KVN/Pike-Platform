# Runbook: jobs (ADR-0013)

How registered Container Apps Jobs are scheduled, watched and re-run, and
the one-time by-hand steps behind them.

- **Schedules** live in the workload request's `jobs` section (MDM:
  `workload-requests/mdm/jobs.json`). The unit owns each trigger: the PR's
  what-if report shows the trigger plan, and deploy-units patches it
  (`ci/units/job-triggers.sh`). See `workload-requests/README.md`, "Jobs".
- **The Jobs view** is the workbook "`<DOMAIN> <tier>: jobs`"
  (`modules/jobs-workbook`), on the tier's Log Analytics workspace
  (Workbooks blade). Registered jobs with their schedule and last run;
  every execution with start, end, duration and result; an execution's
  console logs.
- **Re-running a job** is the `run-job` workflow, never the portal:

  ```bash
  gh workflow run run-job.yml -R PikeElectric/pike-platform -f job=transaction-log-archive -f environment=dev
  ```

  It runs from `main` in the `run-job-nonprod` environment (a reviewer
  approves each run), signs in as `id-run-job-nonprod-eastus2-001`, starts
  the job with no template override and waits for it. Only jobs registered
  for that environment can be started; event jobs can't (send a message).
  A `concur-*` job writes to Concur: get Joel's OK first.

- **Ordering** (`after`) is the non-prod Airflow's: each chain is one DAG,
  and a chain whose jobs say `"orchestrator": "airflow"` is started by it,
  not by Azure's cron. See docs/runbooks/airflow.md.

## Who may start a job (D5)

`id-run-job-nonprod-eastus2-001` holds **Pike Container Apps Job Starter**
(`Microsoft.App/jobs/start/action`, `jobs/read`, `jobs/executions/read`) on
each registered schedule or manual job, granted by that job's unit
(`modules/job-start-grants`), and nothing else. Never the built-in Container
Apps Jobs Operator or Contributor: both include `listSecrets`. Start rights
amount to the job's own identity (the start API accepts a template
override), so treat the identity, and who can approve the environment, like
the jobs themselves.

The non-prod Airflow's `id-airflow-nonprod-eastus2-001` holds the same role
on each job in a DAG (`airflowPrincipalId` in the job's unit), and nothing
else on any job (docs/runbooks/airflow.md).

## One-time setup (cloud team lead, by hand, ADR-0008)

Order matters: each step needs the one before it. Preview every deployment
first (`what-if`), and expect exactly what's listed.

1. **The role (once per tenant).** At `mg-pikeroot`:

   ```bash
   az deployment mg what-if --management-group-id mg-pikeroot --location eastus2 \
     --template-file modules/job-starter-role/main.bicep
   ```

   ```bash
   az deployment mg create --management-group-id mg-pikeroot --location eastus2 \
     --name job-starter-role --template-file modules/job-starter-role/main.bicep
   ```

   **Expected:** one Create, `Pike Container Apps Job Starter`, GUID
   `620058a8-7ec4-5a17-a934-4c18c3713864`, three actions.

2. **The identity.** In `rg-pike-dev-sandbox` (Field Services - Non-Prod,
   `03614ca2-2e7d-4eb7-b2ec-293e243f9dc3`), beside the pipeline identities:

   ```bash
   az deployment group what-if -g rg-pike-dev-sandbox --subscription 03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 \
     --template-file modules/run-job-identity/main.bicep --parameters modules/run-job-identity/instances/nonprod.bicepparam
   ```

   ```bash
   az deployment group create -g rg-pike-dev-sandbox --subscription 03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 \
     --name run-job-identity-nonprod \
     --template-file modules/run-job-identity/main.bicep --parameters modules/run-job-identity/instances/nonprod.bicepparam
   ```

   **Expected:** one identity with one federated credential
   (`environment:run-job-nonprod`), and no role assignment. Note the
   `principalId` and `clientId` outputs.

3. **Let the deploy identity assign the role on rg-mdm-dev.** The role's
   GUID is in `appGrantableRoleIds` of
   `modules/iac-deploy-workloads-nonprod-rg-grant/instances/mdm-nonprod-rg-mdm-dev.bicepparam`.
   Redeploy that instance (pipeline-identities.md, "Grant a workload RG from
   code"). **Expected:** one Modify, the RBAC Grantor condition on
   `rg-mdm-dev` gaining `620058a8-7ec4-5a17-a934-4c18c3713864`; everything
   else NoChange.

4. **Turn the grants on.** In `workloads/mdm/nonprod/rg-mdm-dev/main.bicepparam`
   set `jobStarterRoleGuid = '620058a8-7ec4-5a17-a934-4c18c3713864'` and
   `runJobPrincipalIds = ['<principalId from step 2>']`, in a PR. Its what-if
   shows one role assignment per registered schedule or manual job (16 for
   MDM dev) and one for the drill job; deploy-units applies them.

5. **The GitHub environment.** Create `run-job-nonprod` on
   PikeElectric/pike-platform: deployment branches `main` only, a required
   reviewer. Set `RUN_JOB_CLIENT_ID` (step 2's `clientId`) and
   `AZURE_TENANT_ID` on it. Environments aren't managed from this repo.

## The alert drill (Phase 2 gate)

Proves a job's failed-execution alert fires and reaches its action group,
against a real failed execution. The scenario is `mdm-dev-job-failure` in
`ci/alert-fire-test/scenarios.json` (kind `job-failed-execution`):

1. `job-fail-drill` in `rg-mdm-dev` (`modules/job-fail-drill`) is a Manual
   job whose container prints a line and exits 1, with no retry. Its
   failure alert is `alert-jobfail-job-fail-drill-dev-eastus2-001`, any one
   failed execution in 15 minutes, to `ag-mdm-dev-eastus2-001`.
2. The alert fire test signs in as `id-alert-fire-test-mdm-dev-eastus2-001`,
   which holds Job Starter on that one job (after setup step 4), and
   starts it with no template override, the same call run-job makes.
3. It waits for the execution to end `Failed`, then for a **new** alert
   from the rule and that alert's `ActionsTriggered` event naming the action
   group, and writes the evidence to the job summary.

Run it (reviewer approval in the `alert-fire-test` environment):

```bash
gh workflow run alert-fire-test.yml -R PikeElectric/pike-platform -f scenario=mdm-dev-job-failure
```

It refuses to start while the rule is already firing. The alert resolves
on its own once 15 minutes pass with no failed execution; wait for that
before running it again. It leaves one failed execution in the drill job's
history, and sends one Sev2 email.
