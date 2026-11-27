# ADR-0013: Central Job Scheduling Through Registered Container Apps Jobs

**Status:** Accepted (2026-11-16). Phases 1 and 2 built (registered triggers; the Jobs view, run-job and the start-only role), pending the by-hand steps in docs/runbooks/jobs.md. Phase 3 (the non-prod Airflow, in Shared Services: Joel, 2026-11-19) built, not deployed: docs/runbooks/airflow.md.
**Date:** 2026-11-16
**Deciders:** Joel Schrock
**Related:** [docs/research/job-scheduler.md](../research/job-scheduler.md)
(the research behind this), ADR-0002 (compute target), ADR-0007 (deployment
units), ADR-0011 (app-team-authored changes), ADR-0012 (workload request
files)

## Context

Every app sets its own job schedules today: each Container Apps Job's cron
lives in the app's deploy workflow (`build-deploy-container-apps-job.yml`
with `trigger-type: Schedule`), and some apps also keep a copy in code
(MDM's `SCHEDULED_JOBS`). Nothing shows every job in one place, nothing
manages them centrally, and chains such as MDM's nightly export (after
both full re-reads) rely on clock offsets plus the jobs' own leases.

The research ([docs/research/job-scheduler.md](../research/job-scheduler.md),
2026-11-15) compared Airflow, Dagster, Prefect, Kestra, Temporal, Argo,
Rundeck and in-app libraries from the app team's side and the platform's.

## Decision

1. **Container Apps Jobs stay the job.** A scheduler never owns a job's
   code or image. Jobs keep being built and deployed by build-deploy.
2. **Every job is registered in its workload request file (D2).** A new
   `jobs` capability section holds each job's trigger (schedule, manual or
   event), timeout and, later, `after` dependencies. The generated unit
   owns the trigger, not the app's deploy workflow. A schedule change is a
   reviewed pike-platform PR (ADR-0011, ADR-0012). Portal or ad hoc
   schedules are drift.
3. **One central Jobs view and an audited "run job" dispatch** come before
   any new runtime (Phases 1 and 2).
4. **Real ordering is needed (D1)**, starting with MDM's nightly chain, so
   Layer 2 is built: **Apache Airflow 3** on Container Apps as a thin
   orchestrator, with DAGs generated from the request files. It starts the
   existing jobs through the ARM `start` action and never runs job code
   itself. The 15-minute chain is revisited after the nightly one runs.
5. **One Airflow instance per band (D3)**, non-prod and prod, each in a
   platform-owned resource group. Not one per domain. **Which subscription
   holds them is decided before Phase 3 (Airflow)**; Phases 1 and 2 don't
   need it.
6. **Airflow's metadata database credential (D4)** is a Postgres password
   in Key Vault for non-prod. Entra token auth is revisited before prod.
7. **A custom start-only role (D5)** with `Microsoft.App/jobs/start/action`,
   `jobs/read` and `jobs/executions/read` is approved. It is granted per
   job, by that job's unit, to the scheduler's identity (and the run-job
   dispatch). The built-in Container Apps Jobs Operator role isn't used
   because it also grants `listSecrets`.
8. **In prod, each domain's job-owner group may trigger and re-run its own
   jobs (D6)**: Airflow's Op role on that domain's DAGs only, from Entra
   groups. Everyone in the domain can view. Only the cloud team is Admin.
   Every run is recorded in Airflow's audit log and the ARM Activity Log.

## Options considered

The research's section 2.6 has the full list. In short: Dagster, Prefect,
Kestra and Rundeck OSS were rejected because SSO, RBAC or audit is a paid
feature. Argo needs AKS (ADR-0002 makes AKS an escalation). Temporal is a
code-first execution engine, not an operations scheduler. In-app libraries
are the per-app pattern this replaces. Azure's managed Airflow is retired.

## Consequences

- Phases, as the research's section 2.5 sets them out:
  1. `jobs` request section, engine rendering, unit-owned triggers, and a
     build-deploy minor version for jobs whose trigger the unit owns.
  2. The Jobs workbook and the run-job dispatch, with the custom role.
  3. Airflow in non-prod and MDM's nightly chain cut over in dev, run side
     by side with the heartbeat for a week. Needs the D3 subscription.
  4. The 15-minute chain, qa and uat, and prod Airflow from a `prod/*` tag.
  5. Field Services by default, and app-side schedule copies removed.
- Two standing secrets are added with Airflow: the Entra sign-in app's
  client secret and (non-prod) the Postgres password, both in Key Vault
  with expiry reminders.
- The scheduler's identity can start any registered job, which is
  equivalent to that job's own rights. It is the most sensitive piece and
  stays scoped to registered jobs only.
- Failed-execution alerts stay in `modules/alerts-container-apps-job`, so
  alerting doesn't depend on the scheduler being up.
