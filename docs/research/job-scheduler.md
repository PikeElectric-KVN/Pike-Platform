# Central job scheduler for Pike: research and recommendation

**Status:** Research, not a decision (2026-11-15). Nothing here is built.
**Asked by:** Joel Schrock
**Scope:** Field Services and MDM jobs. No other domain's units or apps.
**Related:** `golden-paths/build-deploy/container-apps-job/README.md`,
`ci/b2-canary/README.md`, ADR-0002 (compute target), ADR-0007 (deployment
units), ADR-0012 (workload request files), the service registry decision
(D-REG, 2026-11-05), pike-master-data `docs/job-schedule.md`.

## Summary

- **Keep Container Apps Jobs as the job, and add a schedule-owning layer on
  top.** Don't move job definitions into a scheduler. Pike's jobs are
  already built to be started from outside: each runs its image's `CMD`,
  takes its mode from `RUN_MODE` and holds its own leases.
- **First, with no new runtime:** register every job's trigger in the
  workload request file (a new `jobs` capability section), let the unit own
  the trigger instead of each app's deploy workflow, and add one central
  Jobs view plus an audited "run job" dispatch. That alone means every job
  is registered and managed from one place, and no app owns a schedule.
- **Then, only if real ordering is wanted (D1):** run **Apache Airflow 3**
  on Container Apps as a thin orchestrator. It uses DAGs generated from the
  request file and starts existing jobs through the ARM `start` action. Of
  the candidates, it's the only one with Entra SSO, RBAC and an audit log
  in the free edition that also runs without Kubernetes.
- **Rejected:** Dagster, Prefect and Kestra OSS (SSO, RBAC and audit are
  paid), Argo (needs AKS), Temporal (a code-first execution engine, not an
  ops scheduler), Rundeck OSS (SSO is paid), in-app libraries (the pattern
  the goal rules out), and Azure's managed Airflow (retired).

---

## Part 1: The app team's view, and the candidates

### 1.1 What a good experience looks like for an app team

| Need | Best experience | Why |
|---|---|---|
| **Define** | A short declarative entry next to the app's other platform requests: job name, trigger, timeout, `after:` dependencies, owner. No scheduler code. | App teams already describe their app in one request file (ADR-0012). A second authoring language, such as Python DAGs or a vendor YAML, is what makes schedulers sprawl. |
| **Register** | Merging that entry *is* registration. It shows up in the registry and the central view with its owner and schedule. | Matches D-REG: registered by the golden path, never self-registered at runtime. |
| **Trigger** | Schedule, manual or event, chosen per job. A button or one command for an ad-hoc run, with parameters only from an allowed list. | Ad-hoc runs are the common support action. Free-form overrides are a security hole (see 1.4). |
| **Monitor** | One screen across every job the team owns. It shows the last run, duration, state and a link to that run's logs, plus the history beyond 100 runs. | Container Apps keeps only the last 100 executions per job ([Microsoft Learn][aca-jobs]). The portal shows one job at a time. |
| **Re-run** | Re-run a failed run (or a failed step in a chain and everything after it) from that screen, and have it audited. | This is where orchestrators beat cron. "Clear and re-run from here" is a one-click action in Airflow, Dagster, Prefect and Kestra. |
| **Dependencies** | "B runs after A succeeds", declared, not timed. A failure upstream stops downstream instead of letting it read half-finished data. | MDM's nightly chain today is ordered only by clock offsets (2.1). |
| **Alerting** | Failed run, missed run (didn't start or ran too long), and repeated failure, routed to the owning team. It keeps working when the scheduler itself is down. | Pike already has failed-execution alerts and app heartbeats. Keep them as the backstop. |
| **Audit** | Definition changes come from git PRs. Who triggered, re-ran or paused something comes from the scheduler's audit log. What actually ran comes from the platform's execution history. All of it is behind Entra SSO. | SOC 1 now, SOC 2 in progress. |

### 1.2 Comparison

Release, star and licence data came from GitHub and the vendors' docs,
pulled on 2026-11-15. "Free SSO / RBAC / audit" means present in the
self-hosted free edition.

| Candidate | Licence and model | Governance and activity | How jobs are defined | Free Entra SSO | Free RBAC | Free audit log | Needs Kubernetes | Starts an existing ACA Job | Azure fit |
|---|---|---|---|---|---|---|---|---|---|
| **Apache Airflow 3** | Apache-2.0, fully OSS | Apache Software Foundation. About 47.5k stars. 3.4.0 on 2026-11-06 ([notes][af-rel]) | Python DAGs in git | Yes, FAB auth manager with Azure OAuth and group-to-role mapping ([docs][af-sso]) | Yes | Yes | No. Runs on ACA ([Microsoft Tech Community][af-aca]) or AKS ([Microsoft Learn][af-aks]) | No official operator. The Azure provider has ACI, Batch and ADF operators only ([registry][af-azprov]). A deferrable custom operator using a managed identity is published ([Microsoft Tech Community][af-aca]) | Good. Postgres Flexible Server and a managed identity. Azure's managed Airflow (ADF) was retired on 2025-12-31 ([Microsoft Learn][adf-af]), and Fabric Airflow jobs have no VNet support ([Microsoft Learn][fabric-af]) |
| **Dagster OSS** | Apache-2.0, open-core (Dagster+) | Single vendor. About 16.4k stars. 1.13.30 on 2026-11-12. Prefect announced it is acquiring Dagster Labs on 2026-07-13 ([Dagster][dg-acq]) | Python assets and jobs in git | No. OSS has no auth at all | No. Dagster+ only ([pricing][dg-price]) | No. Dagster+ only ([docs][dg-audit]) | No | No. The Azure Pipes client covers Azure ML only ([docs][dg-pipes]); you'd write a custom op | Fine to host. Exposure has to be locked down with network controls |
| **Prefect OSS** | Apache-2.0, open-core (Prefect Cloud) | Single vendor. About 24.2k stars. 3.9.3 on 2026-11-13 | Python flows. Deployments in `prefect.yaml` | No | No. Cloud only ([cloud vs OSS][pf-cmp]) | No. Cloud only | No | ACI work pool exists ([docs][pf-aci]). No Container Apps work pool found (not verified that none exists) | Fine to host (Postgres 14.9+). Network lockdown is the only access control ([server docs][pf-srv]) |
| **Temporal** | MIT, open-core (Temporal Cloud) | Single vendor. About 24.4k stars. v1.32.2 on 2026-11-02 | Workflow and activity code via SDKs, plus Schedules ([docs][tp-sched]) | Possible. UI OIDC plus authorizer plugins you build ([docs][tp-sec]). Azure AD UI SSO issues reported ([forum][tp-aad]) | Only via your own authorizer plugin | Limited | No | Only through activities you write | A heavy cluster to run. Temporal Cloud on Azure is invite-only pre-release ([changelog][tp-azure]) |
| **Argo Workflows** | Apache-2.0, fully OSS | CNCF graduated ([Akuity][argo-grad]). About 17.1k stars. v4.1.6 on 2026-10-22 | YAML CRDs (`CronWorkflow`, DAG), GitOps-friendly | Yes, OIDC SSO ([docs][argo-sso]) | Yes, groups mapped to Kubernetes service accounts | Via the Kubernetes audit log | **Yes (AKS)** | Via a step that calls the Start API | Means running AKS, which ADR-0002 treats as an escalation |
| **Kestra OSS** | Apache-2.0, open-core (Enterprise) | Single vendor. About 30.2k stars. v2.0.10 on 2026-11-10 | YAML flows | No. OSS has single-account basic auth ([OSS vs paid][ks-cmp]) | No. Enterprise only | No. Enterprise only | No | No Container Apps task in the Azure plugin ([plugin][ks-az]). Use an HTTP task | Fine to host. The Key Vault secrets backend is Enterprise-only |
| **Rundeck OSS** (PagerDuty Runbook Automation) | Apache-2.0, open-core | PagerDuty. About 6.4k stars. v6.3.0 on 2026-10-22 | Job definitions in YAML or XML, or the UI | No. Native SSO is commercial ([docs][rd-sso]). OSS uses LDAP or a pre-authenticated proxy | Basic ACLs. Enhanced ACLs are paid ([community][rd-cmp]) | Basic | No | Through a script step | Weak dependency model. HA is paid |
| **JobRunr / Quartz / Hangfire** | JobRunr LGPL-3.0 plus Pro. Quartz Apache-2.0 | JobRunr v9.0.4 on 2026-11-12. Quartz v2.5.2 on 2025-12-01 | Code inside the app | JobRunr dashboard SSO is Pro ([pricing][jr-price]) | — | — | No | n/a: runs inside the app | **Contradicts the goal.** Each app runs its own scheduler, and there's no cross-app view |
| **ACA Jobs + KEDA, with a registry on top** | Azure service. KEDA is Apache-2.0 | Microsoft. Event trigger proven at Pike (`ci/b2-canary`) | Request file → unit → `Microsoft.App/jobs` | Entra-native (Azure RBAC) | Azure RBAC per job | ARM Activity Log, execution history, Log Analytics | No | It *is* the job | Native. But no dependency chaining (none documented ([Microsoft Learn][aca-jobs])), only 100 runs of history, and a cron that is UTC only |

### 1.3 Where each one fits and fails

- **Airflow** fits as a general orchestrator that has to pass an audit
  without a licence purchase. It has the largest ecosystem and the most
  people who already know it. It fails when used as a compute platform
  with heavy tasks running inside Airflow: then the executor, scaling and
  DAG-parsing overhead dominate. It also fails when app teams write
  arbitrary DAG Python that runs with the scheduler's identity. Both
  failures are avoided by triggering jobs only and generating the DAGs.
- **Dagster** has the best authoring and lineage experience for data
  assets, which suits MDM's data shape. But OSS has no authentication at
  all, and its long-term roadmap is uncertain now that Prefect is
  acquiring it. It's a candidate only if Pike buys Dagster+.
- **Prefect** has the most Pythonic API and good hybrid workers, and ACI
  is supported. It fails Pike's audit and SSO needs in OSS, by Prefect's
  own design ([discourse][pf-auth]).
- **Temporal** is excellent for long-running, stateful business processes
  that must survive crashes, and its Schedules are solid. It fails as an
  ops scheduler: there's no job catalogue, and every job becomes code an
  app team writes and runs as a worker, which is a scheduler inside the app
  by another name.
- **Argo Workflows** is the best fully-free option *if* Pike were on
  Kubernetes, with CNCF governance and GitOps-native YAML. It fails because
  Pike's compute is Container Apps. Standing up AKS to call Container Apps
  APIs adds a cluster to run and patch.
- **Kestra** has the most approachable experience for app teams: YAML
  flows, a great UI and live topology views. It fails because SSO, RBAC,
  audit and Key Vault secrets are Enterprise features. It's worth a
  commercial quote if the authoring experience matters more than cost.
- **Rundeck** is good for ops runbooks such as "restart X" or "run this
  script on host Y", which isn't Pike's need. SSO and HA are paid, and it
  has a weak model for data dependencies.
- **In-app libraries** are good inside one long-running service. They fail
  the core requirement by definition.
- **ACA Jobs plus a registry** gives the least to run, is Entra-native and
  is already proven at Pike. It fails on ordering, run history beyond 100
  executions and a cross-job UI. Those are exactly what a thin layer on top
  has to add.

### 1.4 A security point that shapes every option

Microsoft's own warning: an identity that can call `jobs/start/action` can
pass an execution template that overrides the job's image, command and
environment. It can then read any job secret whose name it knows, and use
the job's managed identities. The built-in **Container Apps Jobs Operator**
and **Jobs Contributor** roles also include `Microsoft.App/jobs/*/action`,
which matches `listSecrets`. Microsoft recommends a custom role with
explicit actions ([Microsoft Learn][aca-jobs]). So:

- Whatever starts jobs, whether scheduler, dispatch workflow or person,
  effectively holds each job's identity. Its own identity is a high-value
  credential, and the people who can administer it need the same care.
- The scheduler must never let a user pass template overrides. Parameters
  may only map to a fixed allow-list of `RUN_MODE` values. That's another
  reason to generate DAGs instead of letting anyone write them.
- Pike needs a custom start-only role (D5), not the built-in Operator role.

### 1.5 Recommendation from the app team's view

App teams should **declare** jobs, not program a scheduler. A job is a few
fields in their workload request. The platform renders the trigger. One
screen shows every job they own, with history, re-run and an audit trail
behind Entra SSO. When they need ordering, they write `after: [hcm-extractor]`
and the platform turns it into an orchestrated chain. Airflow is the engine
for that because it's the one OSS option whose SSO, RBAC and audit are
free and which runs on Container Apps. App teams never see Airflow's
Python. If the platform team later prefers Kestra's or Dagster's UI, the
request-file contract stays the same and only the generator changes. That
swap is the point of keeping definitions in the request file.

[aca-jobs]: https://learn.microsoft.com/en-us/azure/container-apps/jobs
[af-rel]: https://airflow.apache.org/docs/apache-airflow/stable/release_notes.html
[af-sso]: https://airflow.apache.org/docs/apache-airflow-providers-fab/stable/auth-manager/sso.html
[af-aca]: https://techcommunity.microsoft.com/blog/appsonazureblog/orchestrate-azure-container-apps-jobs-with-apache-airflow/4534607
[af-aks]: https://learn.microsoft.com/azure/aks/airflow-deploy
[af-azprov]: https://airflow.apache.org/registry/providers/microsoft-azure/15.2.0/
[adf-af]: https://learn.microsoft.com/azure/data-factory/concept-managed-airflow
[fabric-af]: https://learn.microsoft.com/en-my/fabric/data-factory/apache-airflow-jobs-concepts
[dg-acq]: https://dagster.io/blog/prefect-is-acquiring-dagster
[dg-price]: https://dagster.io/pricing
[dg-audit]: https://docs.dagster.io/dagster-plus/features/authentication-and-access-control/rbac/audit-logs
[dg-pipes]: https://docs.dagster.io/integrations/external-pipelines/azureml-pipeline
[pf-cmp]: https://www.prefect.io/cloud-vs-oss
[pf-srv]: https://www.prefect.io/docs/v3/concepts/server
[pf-aci]: https://docs.prefect.io/integrations/prefect-azure/aci_worker
[pf-auth]: https://discourse.prefect.io/t/why-does-prefect-2-0-doesnt-include-auth-and-rbac-features-as-part-of-the-open-source-package/741
[tp-sched]: https://docs.temporal.io/schedule
[tp-sec]: https://docs.temporal.io/self-hosted-guide/security
[tp-aad]: https://community.temporal.io/t/web-ui-sso-with-azure-ad-not-working/7213
[tp-azure]: https://temporal.io/changelog/temporal-cloud-azure-pre-release
[argo-grad]: https://akuity.io/blog/argo-graduation-day
[argo-sso]: https://argo-workflows.readthedocs.io/en/latest/argo-server-sso/
[ks-cmp]: https://kestra.io/docs/oss-vs-paid
[ks-az]: https://kestra.io/plugins/plugin-azure/job
[rd-sso]: https://docs.rundeck.com/docs/administration/security/sso/
[rd-cmp]: https://www.rundeck.com/community
[jr-price]: https://www.jobrunr.io/en/pricing/

**Not verified:** whether the Prefect–Dagster deal has closed. That Prefect
has no Container Apps work pool. Kestra OSS git-sync and Terraform support.
The exact Dagster+ tier for SSO and audit. Stars and release dates are as
of 2026-11-15. The Airflow-on-ACA hosting and the custom ACA Jobs operator
are a Microsoft-employee blog pattern, not a supported product.

---

## Part 2: Pike Platform specifically

### 2.1 What exists today

Container Apps Jobs are deployed by
`.github/workflows/build-deploy-container-apps-job.yml` (build-deploy v2.4.0):

- **`trigger-type: Schedule`** runs on `cron-expression`. **`Manual`** runs
  only when something starts it (`az containerapp job start`, the ARM
  `start` action, or `run-after-deploy`). **`Event`** (v2.4.0, plan B2) runs
  once per message on a Service Bus queue or subscription. KEDA reads that
  queue as the job's own identity, with no connection string. Event was
  proven live on 2026-11-14 by `ci/b2-canary`, which runs every Monday and
  on each release PR.
- The trigger and cron are re-applied on every deploy. The cron comes from
  the **calling app's workflow**. For MDM that is pike-master-data's
  `.github/workflows/deploy-dev.yml`, and `promote.yml` copies the same
  values to qa, uat and prod.
- The pike-platform unit (`workloads/mdm/nonprod/rg-mdm-dev/main.bicepparam`)
  owns each job's identity, Key Vault, grants and failure alert
  (`modules/alerts-container-apps-job`, the `Executions` metric with
  `state=Failed`). The workflow, not the unit, creates the job itself.
- The service registry (D-REG, 2026-11-05) is filled only by the golden
  path. Entries come from what a workload request says when it merges and
  what a deploy records. There is no runtime SDK and no agent in the base
  image. It is a projection, `platform-mcp/pike_request_engine/registry.py`,
  computed from the repo.

**MDM's jobs in dev (pike-master-data `docs/job-schedule.md`, approved
2026-11-02, CTE26-241):**

| Job | Cron (UTC) | Notes |
|---|---|---|
| `hcm-extractor` | `*/15 * * * *` | HCM incremental. Lease `hcm_employee_sync`. |
| `change-publisher` | `5,20,35,50 * * * *` | Publishes what HCM just wrote. Runs 5 min after HCM **by timing only**. |
| `ppm-extractor` | `10,25,40,55 * * * *` | PPM incremental. Another 5 min later. |
| `concur-synthetic-monitor` | `13,28,43,58 * * * *` | Read-only check placed after each tick. |
| `concur-project-task-sync` | `20 * * * *` | Staggered for Concur rate limits. |
| `transaction-log-archive` | `30 0 * * *` | Nightly. |
| `db-migrate` | `30 1 * * *` | Nightly. |
| `ppm-extractor-reconcile-tasks` | `0 2 * * *` | Start of the nightly chain. |
| `hcm-extractor-full-reread` | `7 2 * * *` | Shares HCM's lease. Offset so it doesn't lose the race to a tick. |
| `ppm-extractor-full-reread` | `2 3 * * *` | Shares PPM's lease. |
| `full-export-job` | `0 4 * * *` | "After both" re-reads, by timing. |
| `concur-leaver-deactivation` | `0 5 * * *` | Midnight Eastern. |
| `concur-starter-activation` | `30 5 * * *` | 30 min later, for rate limits. |
| `concur-reconcile` | `0 6 * * *` | Last, "so the passes' sends aren't reported as drift". |
| `concur-dead-letter-resubmit` | none | Started by a steward on purpose (CTE26-189). |
| `b2-canary` | Event | pike-platform's own canary. |

What this shows:

1. **The dependencies are real but implicit.** Two chains are expressed only
   as clock offsets. One runs every 15 minutes: HCM, then publisher, then
   PPM, then the monitor. The other runs nightly: reconcile-tasks, the
   re-reads, the export, the Concur passes, then reconcile. If a re-read
   runs long, the export still starts at 04:00 and reads a half-finished
   re-read. Nothing records that ordering was the intent, except prose in
   the app repo's docs.
2. **The app team has already built half a scheduler's control plane in
   the app.** That includes leases (`extract_run`), run history
   (`extract_run_history` with skipped, suspended and failed),
   `JOB_SUSPENDED`, heartbeat SLA rows read by integration-monitor, and a
   Jobs page in admin-ui fed by `pike_core.job_schedule.SCHEDULED_JOBS`. A
   test keeps that list, the doc and the crons in `deploy-dev.yml` in step.
   That is three copies of the schedule, kept equal by a test, inside one
   app.
3. **The jobs are already shaped to be started from outside.** Each one runs
   its image's `CMD`, takes its mode from `RUN_MODE` and makes no cron-only
   assumptions. The doc says so outright: "a central scheduler can later
   start the same jobs (`az containerapp job start`) without code changes."
4. **Nobody runs their own scheduler process today.** The cron is Azure's.
   What's missing is one place to see, own and change the schedules, a way
   to express ordering, and an audited re-run path.

### 2.2 Recommendation

**Orchestrate the existing Container Apps Jobs. Don't move job definitions
into a scheduler.** The job stays a `Microsoft.App/jobs` resource, built and
deployed by build-deploy exactly as today. That covers its image, identity,
secrets, resources, timeout, alerts and registry entry. The central layer
owns only **when** a job starts and **after what**. It starts the job
through the ARM `start` action and waits on the execution's status.

The work is in two layers, built in order:

**Layer 1: the registry owns the schedule (no new runtime).**
- Add a `jobs` section to the workload request file, as a new capability
  folder (`capabilities/jobs/`) like `messaging` and `storage`. Each entry
  gives the component, the trigger (`schedule` with a cron and time zone,
  `manual`, or `event`), the timeout, an optional `after:` list naming
  other jobs, and an `owner` group for who may re-run it.
- The engine renders it the way it renders other sections. The unit owns
  the trigger. The registry projection lists every job in Field Services
  and MDM with its schedule, owner and dependencies. A schedule change is a
  PR to the request, reviewed by CODEOWNERS and gated by what-if, which is
  ADR-0011's app-team-authored change.
- build-deploy stops being the place the cron comes from. App workflows pass
  `trigger-type: Manual`, which the workflow already supports, or a new
  `trigger-type: Registry` that reads the trigger from the unit. Either way
  a redeploy can't overwrite the schedule.
- Add one **central Jobs view**: a workbook in `modules/platform-workbook`
  over Container Apps job execution logs in Log Analytics for all
  registered jobs, joined to the registry. Add a **re-run** path: a
  `workflow_dispatch` in pike-platform, "run job", that takes a registered
  job name. It uses an identity that can only `start` registered jobs, and
  it records who ran what in the Actions log.
- Layer 1 doesn't give real dependencies. `after:` would be checked
  (cycles, timing gaps that are too small) but still carried out as clock
  offsets. Event chaining over Service Bus (job A publishes, job B is
  Event-triggered, as B2 proved) works for a single hand-off. It turns a
  DAG into choreography that no screen shows as a whole, so this report
  doesn't recommend it as the general answer.

**Layer 2: an orchestrator starts the chains (only once Layer 1 is in, and
only if Joel wants real ordering).** Run **Apache Airflow 3**, self-hosted
and platform-owned, as the one orchestrator. It is used only as a trigger
and watch layer over Container Apps Jobs:

- **DAGs are generated, not hand-written.** The request engine renders each
  domain's `jobs` section into Airflow DAG files, one per chain or per
  standalone schedule, from a single template. The template contains one
  operator, "start Container Apps Job X and wait until it ends". App teams
  never write Airflow Python. That matters for two reasons. IaC tracking
  stays in the request file, so there's no UI-created DAG and no drift. And
  Airflow runs DAG files as code inside its own processes with its own
  identity, so arbitrary app-team Python there would run with the
  scheduler's rights.
- **Jobs under Airflow switch to `Manual`** in the same PR that turns their
  DAG on. One owner per schedule, never Azure cron plus Airflow at once.
  The app's existing leases still guard against overlap during the
  switch.
- **Event jobs stay Event.** KEDA already does that well, and Airflow
  doesn't take it over.
- If Joel decides chaining isn't needed (decision D1), Layer 2 doesn't get
  built. Layer 1 on its own meets "every job registered and managed from one
  place, no app runs its own scheduler".

Why Airflow over the others for Pike (the full comparison is in Part 1):
- It's the only candidate with **Entra SSO, role-based access and an audit
  log in the free, Apache-licensed product** that also doesn't need
  Kubernetes. Dagster, Prefect and Kestra keep SSO and RBAC in their paid
  editions. Argo has them free but needs AKS, which ADR-0002 treats as an
  escalation. For a SOC 1 and SOC 2 environment, "who started or re-ran
  this, and were they allowed to" can't be a paid add-on.
- It's governed by the Apache Software Foundation, with the largest
  contributor base, so it won't disappear with one company's priorities.
- Pike's job code is Python, so the people who'd read a DAG already know
  the language. They still won't author one, because DAGs are generated.
- Its weak spots matter less here. Airflow's scheduler load, executor
  choice and DAG-parsing cost bite when tasks run *inside* Airflow. Here
  every task is "start a job and wait", a deferrable call doing almost no
  work, so LocalExecutor on a small footprint is enough.

### 2.3 Where it runs, identity, private reach

| Question | Recommendation | Why |
|---|---|---|
| Hosting | Azure Container Apps, in a **platform-owned** resource group, one instance per band (non-prod and prod), each in its own VNet-integrated Container Apps environment with an internal load balancer. Airflow's components (api-server, scheduler, dag-processor, triggerer) run as container apps from the official image, mirrored into the platform ACR. | ACA is the default compute (ADR-0002). One instance per band, not per domain, gives one place to see everything, which is what was asked. Prod stays separate so prod changes only go through tagged pipeline releases. |
| Metadata DB | Postgres Flexible Server through the existing `database-request` path, private (delegated subnet), in the same platform RG. | Supported by Airflow. Pike already runs it. |
| DAG delivery | DAG files rendered by the engine and shipped as a versioned image layer, or as an Azure Files share written by the deploy pipeline. Never edited in place. | Definitions stay in git. Prod DAGs move only with a `prod/*` tag. |
| Runtime identity | One user-assigned managed identity per Airflow instance. Its only Azure right is `Microsoft.App/jobs/start/action`, `jobs/read` and `jobs/executions/read` **on each registered job**, granted by that job's unit. That needs a small custom role, because the built-in Container Apps Jobs Operator role also grants `listSecrets` (1.4). Start rights still amount to the job's own identity, so this identity is the most sensitive piece of the design. | No secrets to start jobs. Least privilege per job. The grant lives next to the job, so removing the job removes the grant (ADR-0009). |
| Human sign-in | Airflow's FAB auth manager with Azure (Entra) OAuth. Airflow roles are mapped from Entra groups: Viewer for everyone in the domain, an "Op" role for each domain's job owners, Admin only for the cloud team. | SSO and RBAC are in OSS Airflow. Each domain sees and re-runs its own DAGs only, through per-DAG `access_control` that the generator writes from the request's owner group. DAG run parameters (`conf`) are ignored, so no one can pass a template override (1.4). |
| Private reach | Internal ingress only. Non-prod is reached over the corporate network (VPN or ExpressRoute) to the environment's internal load balancer. Later it's published through the hub App Gateway with WAF, once those open questions close. No public endpoint. | Matches the brownfield, private-first posture. Avoids building the gateway side early. |
| Secrets | Two left. One is the Entra OAuth client secret for the sign-in app, held in Key Vault, referenced by the container app and on an expiry reminder per `app-identity-request`. The other is the Postgres password, unless Airflow is set up to use Entra tokens for Postgres (decision D4). | Both stay in Key Vault, never in the repo. They're the only standing secrets this design adds. |
| Audit | Three records. Who changed a schedule or chain is the git PR. Who triggered, cleared or paused something is Airflow's audit log. That log lives in the metadata DB, so getting it into Log Analytics is a small export we'd build; it doesn't do that natively. What actually started in Azure is the ARM Activity Log for `jobs/start` by the scheduler identity, plus the execution history. | Satisfies SOC change and run evidence without trusting any single tool. |
| Alerting | Keep `modules/alerts-container-apps-job` as the source of truth for failed executions. Add one log alert on failed or SLA-missed DAG runs, through the same action groups. Keep the app's heartbeat SLA rows. | Alerts don't depend on the scheduler being up. If Airflow is down, the heartbeat still fires. |

### 2.4 Migration path for the existing cron jobs

1. **Declare, don't move.** Write MDM's `jobs` section in pike-platform with
   exactly the crons in `docs/job-schedule.md`. The engine renders the
   triggers into the unit. With what-if, that should show no change against
   live. That's the adoption rule: codify live first.
2. **Move the source of truth.** pike-master-data switches its job blocks to
   `trigger-type: Manual` (or `Registry`), and its `job_schedule` test reads
   the registry projection instead of `deploy-dev.yml`. After that the
   schedule lives in one place, and the app's Jobs page can read it from
   there.
3. **Central view and re-run.** Ship the workbook and the "run job"
   dispatch. Stewards stop needing the portal or `az` to re-run a job.
4. **Turn on chains one at a time (Layer 2).** Start with the nightly chain
   in dev, because it gains most (the export really waits for both
   re-reads) and runs least often. In one PR, its jobs go `Manual` and its
   DAG turns on. Run it side by side with the heartbeat for a week, then do
   the 15-minute HCM → publisher → PPM → monitor chain. Then qa, uat and
   prod, through the normal promotion.
5. **Field Services** has no jobs on the platform today. A code search for
   `build-deploy-container-apps-job` across PikeElectric on 2026-11-15
   found only pike-master-data and pike-platform. Its first job comes in
   through the request file from the start.
6. **Out of scope:** jobs in other domains (for example EDW's
   `aa-service-automations` runbooks) aren't touched. They can be adopted
   later, the same way, once Joel opens that scope.

### 2.5 Phased plan

| Phase | What | Outcome | Gate |
|---|---|---|---|
| 0 | Joel answers D1 to D6 below. | Decisions recorded as an ADR. | — |
| 1 | `capabilities/jobs` request section and engine rendering. Trigger owned by the unit. `trigger-type: Registry` (or Manual) in build-deploy, as a minor version. Registry projection lists jobs. Tests: schema fixtures, a generator check, a what-if no-op on MDM dev. | Every FS and MDM job is registered in one file per workload, and changes are PRs. | MDM dev what-if is clean. |
| 2 | Central Jobs workbook and the "run job" dispatch, with a custom start-only role granted per job. | One screen shows every job. Audited re-runs happen without portal access. | Launch-readiness checklist for the jobs path, including an alert proven to fire on a synthetic failed execution. |
| 3 | **Only if D1 = yes.** Airflow 3 in the non-prod platform RG (ACA, Postgres, MI, Entra SSO, internal ingress). DAG generator from `jobs.after`. Nightly MDM chain cut over in dev. | Real ordering for the nightly chain, visible as one DAG. | One week side by side with the heartbeat, with no missed or doubled run. |
| 4 | 15-minute chain in dev. qa and uat promotion. Prod Airflow instance from a `prod/*` tag. | All MDM chains orchestrated in every tier. | Runbook for "scheduler down" and "DAG stuck". DR test: rebuild from git and a DB restore. |
| 5 | Field Services onboarding by default. Remove the app-side schedule copies (`SCHEDULED_JOBS`). | No app holds a schedule. | — |

### 2.6 Rejected options, and why

- **Keep the cron in each app's deploy workflow (status quo).** There's no
  central view, three copies of the schedule inside one app, ordering by
  clock offset, and re-runs through the portal or `az`.
- **Scheduler owns job definitions** (for example Kestra or Airflow
  running containers itself). That duplicates build-deploy, identities,
  Key Vault wiring, alerts and the registry. Jobs would run under the
  scheduler's identity or need secrets passed to it. It throws away what
  the golden path already does well.
- **In-app libraries (JobRunr, Quartz, Hangfire, APScheduler).** These are
  the "app runs its own scheduler" pattern the goal rules out, and they
  need a long-running process to host the scheduler.
- **Argo Workflows.** Good engine with free SSO and RBAC, but it needs AKS.
  ADR-0002 makes AKS an escalation, and running a cluster just to schedule
  ACA jobs costs more than it saves.
- **Temporal.** A durable-execution engine for code, not an ops scheduler.
  Teams would write workers and workflows in code, and the UI is for
  developers, not job owners. It's the right tool if Pike later needs
  long-running business processes, not for this.
- **Dagster OSS, Prefect OSS, Kestra OSS.** Better authoring experience
  than Airflow in places, but SSO, RBAC or audit sit in their paid editions
  (Part 1). They're fine if Pike later buys one of those editions; that's a
  purchasing decision, not a platform default.
- **Rundeck OSS.** Ops-runbook oriented, and SSO and fine-grained access
  are Enterprise-only. Its open-source edition's momentum has slowed under
  PagerDuty (Part 1).
- **Event chaining over Service Bus as the general dependency model.** It
  works for one hand-off and B2 proves the mechanism. But the chain exists
  only as a series of publish and subscribe edges that no tool shows as a
  whole, and failure handling is per message, not per chain.

### 2.7 Decisions for Joel

**Decided 2026-11-16** ([ADR-0013](../adr/0013-central-job-scheduling.md)):
D1 yes, starting with the nightly chain. D2 the request file. D3 one
instance per band, with the subscription picked before Phase 3. D4 a Key
Vault password for non-prod. D5 the custom start-only role is approved.
D6 domain job owners. The options as they were put:

- **D1: Do we need real ordering between jobs now?** Or are clock offsets
  plus the app's leases good enough? If they are, Layer 2 (Airflow) isn't
  built and Phases 1 and 2 are the whole project. *Recommendation:* yes for
  MDM's nightly chain (export after both re-reads). Revisit the 15-minute
  chain after the nightly one runs.
- **D2: Where does the schedule live?** The options are the workload
  request file in pike-platform, or the app's own deploy workflow.
  *Recommendation:* the request file. The schedule is then one registered
  fact, and a change is a reviewed pike-platform PR (ADR-0011).
- **D3: Where is the orchestrator hosted?** The options are one instance
  per band in a platform-owned RG (which subscription?), or one per domain.
  *Recommendation:* one per band. The subscription choice is landing-zone
  territory, so it's yours.
- **D4: Airflow metadata DB credential.** The options are a Postgres
  password in Key Vault (simple, one standing secret) or Entra token auth
  (no secret, but custom connection plumbing in Airflow that we'd own).
  *Recommendation:* the password in Key Vault for non-prod. Revisit before
  prod.
- **D5: The start-only custom Azure role.** A custom role definition with
  `jobs/start/action`, `jobs/read` and `jobs/executions/read`, granted per
  job. Is a new custom RBAC role definition OK, given RBAC is an "ask
  first" area?
- **D6: Who may trigger or re-run in prod?** The options are the domain's
  job-owner group (the Airflow Op role), or only the cloud team, with app
  teams getting view-only access in prod.

