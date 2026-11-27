# Workload requests

Ask for your app's platform stack here instead of writing deployment units.
For each environment you get a resource group with:
- your app's Key Vault;
- a GitHub OIDC deploy identity for your repo;
- access to your domain's shared Container Apps environment, registry and
  workspace.

The generator turns your request into units, and they deploy the usual way
([ADR-0012](../docs/adr/0012-workload-request-files.md)).

## Ask for one

1. Create `workload-requests/<domain>/<workload>.json`:

   ```json
   {
     "$schema": "../request.schema.json",
     "workload": "crewboard",
     "applicationName": "Crew Board",
     "owner": "field-services-team",
     "costCenter": "CC-FIELDSERVICES",
     "environments": ["dev", "qa"],
     "githubRepo": "crewboard",
     "secretsOfficers": [{ "name": "Azure - Crewboard Secrets Officers" }]
   }
   ```

   Name your repo and an Entra group. Don't look up IDs.

   For an app with several deployable parts, list them as `components`, each
   with a `name` and an `archetype` (`api-service`, `worker`,
   `container-apps-job` or `static-frontend`). Each gets its own identity and
   Key Vault. Set `"secrets": "readwrite"` on one that writes its own secrets.
   Leave `components` out for a single app. Today one component generates
   units; several are accepted but can't generate yet
   ([D-COMPONENTS](../docs/adr/0012-workload-request-files.md#workload-components-d-components-2026-11-06)).
2. Fill in the IDs (needs `gh` and `az` signed in):

   ```bash
   bash ci/units/generate-from-request.sh --resolve workload-requests/field-services/crewboard.json
   ```
3. Generate the units:

   ```bash
   bash ci/units/generate-from-request.sh --all
   ```
   For each non-prod environment this also writes the pipeline's grant for
   the new resource group
   (`modules/iac-deploy-workloads-nonprod-rg-grant/instances/<unit>.bicepparam`)
   and its line in the generated block of
   `ci/units/granted-nonprod-units.txt`. Both come from the domain file, not
   from your request.
4. Open a PR with the request and everything step 3 wrote. CI checks that
   they match, and the what-if gate shows what will be created.

ops-request-assistant will do steps 2 to 4 for you once the requests
GitHub App is registered: [requests-app.md](requests-app.md) (G8).

To change something, edit the request and regenerate. Never edit a
generated unit: CI fails if you do. To remove an environment, take it out of
the request and delete its unit folder in the same PR.

## Messaging (Service Bus)

Add a `messaging` section for queues and topics in your domain's Service
Bus namespace, and say which components send or listen on each:

```json
"messaging": {
  "queues": [{ "name": "work-items", "send": ["crewboard"], "listen": ["crewboard"] }],
  "topics": [{
    "name": "crew-changes",
    "send": ["crewboard"],
    "subscriptions": [{ "name": "board", "listen": ["crewboard"] }]
  }]
}
```

- `send` gives Azure Service Bus Data Sender and `listen` gives Data
  Receiver, on that queue, topic or subscription only, to the
  component's own identity. No connection strings or SAS keys.
- Names are unique in your domain: every request in a tier shares one
  namespace.
- The namespace is the platform's. A tier without one in
  `domains/<domain>.json` (`serviceBus`) can't take messaging yet; that's
  cloud-team setup.
- **Removing a queue, topic, subscription or a component's access only
  stops managing it.** It stays in Azure, with its messages and its
  access, until the cloud team removes it. `check_request` names what a
  change drops; ask the cloud team to remove it
  ([GAPS #187](../GAPS.md)).

Settings (sessions, partitioning, forwarding, message size) and other
domains' topics aren't options here: see
[capability intake](../docs/capability-intake.md).

## Storage (blob containers)

Add a `storage` section for blob containers in your domain's storage
account, and say which components read or write each (plan S-3):

```json
"storage": {
  "containers": [
    { "name": "crew-exports", "readwrite": ["crewboard"] },
    { "name": "crew-photos", "read": ["crewboard"] }
  ]
}
```

- `read` gives Storage Blob Data Reader and `readwrite` gives Storage
  Blob Data Contributor, on that container only, to the component's own
  identity. Entra ID only: no keys, SAS or public containers.
- Names are 3-63 lowercase letters, numbers and single dashes, and unique
  in your domain: every request in a tier shares one account.
- The account is the platform's, one per domain and tier. A tier without
  one in `domains/<domain>.json` (`storage`) can't take storage yet;
  that's cloud-team setup. **No domain has one yet** (GAPS #193).
- **Removing a container or a component's access only stops managing
  it.** It stays in Azure, with its blobs and its access, until the cloud
  team removes it. `check_request` names what a change drops
  ([GAPS #187](../GAPS.md)).

File shares, queues, tables, SFTP and other domains' containers aren't
options here: see [capability intake](../docs/capability-intake.md).

## Payload archive

Add an `archive` section to keep the workload's message payloads, tiered
down and deleted by age (plan C2):

```json
"archive": { "retention": "standard" }
```

- You get one container, named after the workload, in your domain's
  archive account for each environment. Every component reads and writes
  it (Storage Blob Data Contributor on that container only). Store
  payloads at `yyyy/mm/dd/<correlationId>/<step>.json` and log the blob
  URI, not the payload.
- `retention` (from `capabilities/storage` `retention.profiles`):
  `short` is cool after 7 days, deleted after 30; `standard` (the
  default) is cool after 7, cold after 90, deleted after 365. Previous
  versions and snapshots go with the blob. **Dev and qa are always
  `short`.**
- The archive account is the platform's, one per domain and tier, kept
  apart from the storage account because its lifecycle policy is
  account-wide: the cloud team sets it once, and no request changes it.
  So in uat and prod, `retention` must be what that tier's account keeps
  (`check_request` says which); asking for another is refused, not
  applied.
- A tier without an archive account in `domains/<domain>.json`
  (`archive`) can't take one yet; that's cloud-team setup. **No domain
  has one yet.**
- No immutable (WORM) retention: it blocks deleting personal data, so it
  waits for Security and the audit owner (D-RET).
- Removing the section only stops managing the container. It stays in
  Azure, and its blobs until the lifecycle deletes them.

## Jobs (when each Container Apps Job runs)

Add a `jobs` section to register each Container Apps Job's trigger and
timeout (ADR-0013). The job's unit owns them from then on, not your deploy
workflow:

```json
"jobs": [
  { "name": "nightly-export", "component": "crewboard", "trigger": "schedule", "cron": "0 4 * * *", "timeoutSeconds": 3600 },
  { "name": "crewboard", "trigger": "manual", "timeoutSeconds": 600, "after": ["nightly-export"] }
]
```

- `name` is the job as your deploy creates it. `component` is the
  component whose identity it runs as, when that isn't the job's own name.
- `trigger` is `schedule` (with a five-field `cron`, **UTC**), `manual`
  (runs only when started), or `event` (one execution per Service Bus
  message; its rules stay in the job's `config-file` `scale` section).
- `timeoutSeconds` is the longest one execution may run.
- `after` names jobs here that should finish first. Each chain of `after`
  becomes one DAG in the band's Airflow (ADR-0013 Phase 3,
  `docs/runbooks/airflow.md`). Until the chain is handed over, Azure's cron
  still starts each job by clock, and the DAG only lets someone run the
  chain in order by hand.
- `"orchestrator": "airflow"` hands a chain to Airflow: set it on every job
  in the chain at once. The first jobs keep `schedule` and their cron; the
  rest are `manual` with no cron, since they run when what they're `after`
  succeeds. In Azure every one of them becomes Manual, so only Airflow
  starts them. Event jobs can't be ordered. Non-prod only for now (prod
  Airflow is Phase 4).

The engine renders `jobs.json` into each unit. The what-if job previews
it on your PR (`ci/units/job-triggers.sh --plan`) and deploy-units patches
the trigger and timeout after the unit deploys. Deploy the job with
build-deploy's `trigger-type: Registry` and no `cron-expression`, so a
deploy never overwrites them. A new job is created `Manual` and starts on
its schedule after the unit's next deploy.

A domain whose units are hand-written (MDM) registers its jobs in
`workload-requests/<domain>/jobs.json` instead: just `units` (the unit
folder for each environment) and `jobs`
(`workload-requests/jobs-request.schema.json`). It renders only
`jobs.json` into those units; the rest of each unit stays hand-written.
`jobs` is reserved as a workload name for that file.

### Job alerts

Mark the job's component `"alerts": true` and say where alerts go:

```json
"components": [{ "name": "nightly-export", "archetype": "container-apps-job", "alerts": true }],
"monitoring": { "alertEmails": ["your-team@pike.com"] },
"jobs": [{ "name": "nightly-export", "trigger": "schedule", "cron": "0 2 * * *",
           "timeoutSeconds": 3600, "missedRunAlertHours": 26 }]
```

Each environment then gets an action group emailing those addresses and two
log alerts on the domain's Container Apps environment, filtered to the job
named like the component (`modules/alerts-job-runs`):

- **Failed run:** an execution used up its retries on a non-zero exit, or
  ran past `timeoutSeconds`.
- **Missed run** (only with `missedRunAlertHours`, and only on a job that
  runs on its own: `schedule`, or `orchestrator: airflow`): no execution
  completed successfully in that many hours. Set it longer than the gap
  between runs plus the longest run.

They deploy before the job does, so you can turn them on at any time. The
unit's grant gives its deploy identity Reader on the environment, which
Azure requires to create a log alert there.

## Database (Postgres)

Add a `database` section for a Postgres Flexible Server in each
environment's unit (plan P3):

```json
"database": { "engine": "postgresql-flexible-server" }
```

- You get `psql-<workload>-<env>-eastus2-001` with one database,
  `<workload>-db`. Entra ID only, no public access, in your domain tier's
  Postgres subnet.
- Its admin is a migrate identity, `id-migrate-<workload>-<env>`, which
  trusts only your repo's `migrate` GitHub environment. Schema changes and
  database roles run from there. Your app's own identities never hold
  server admin, and no person does.
- The size is the catalog's non-prod default, `dev-small`. Set
  `"profile": "dev-general-purpose"` only where Azure won't place Burstable
  servers. There are no admin, network, SKU or password fields: the
  platform supplies them.
- A tier without a `postgres` block in `domains/<domain>.json` can't take
  a database yet; that's cloud-team setup.
- **Removing the database only stops managing the server.** It stays in
  Azure, with its data, until the cloud team removes it.

Azure SQL Database still goes through
[database-request](../golden-paths/database-request/).

## Developer read (non-prod)

Add `developers` so your team can look at its own app in dev, qa and uat
(logs, failed job runs, resource settings) without asking for a grant:

```json
"developers": { "name": "Azure - Crewboard Developers" }
```

- **One Entra group, never a person.** `--resolve` looks it up as a group;
  `"type": "User"` is refused. Team membership is managed in the group.
- **Read only.** The group gets Reader on each of your non-prod resource
  groups (`rg-<workload>-dev`, `-qa`, `-uat`) and Log Analytics Reader on
  your domain tier's workspace (the workspace itself, not its resource
  group). No write, data-plane, Key Vault or secret access: secrets stay
  with `secretsOfficers`.
- **Nothing in prod.** Prod units get no standing access for app teams. A
  request whose environments are all prod is refused if it sets
  `developers`.
- It's part of each non-prod unit's rendered grant
  (`modules/iac-deploy-workloads-nonprod-rg-grant/instances/<unit>.bicepparam`),
  applied by the onboard job. Your domain must have `onboarding.developerRead`
  in `domains/<domain>.json` (Field Services does); otherwise it's
  cloud-team setup.
- **Removing it only stops granting.** The assignments stay until the cloud
  team removes them (the onboarding identity can't delete).

## Prod resilience

Non-prod is fixed low-cost and states nothing. A request with `prod` may
say what it needs if its region is lost; leave it out and it gets
`zonal`, the prod default:

```json
"prod": {
  "resilience": { "profile": "zonal", "rtoMinutes": 720, "rpoMinutes": 60 }
}
```

- Your domain's business owner states the figures. Anything above
  `zonal` needs a `justification`, which the cloud team approves in the
  PR (D-RTO). Profiles above `zonal` stay off until the secondary region
  exists (D-REGION, plan A0b).
- **A request that needs more than a shared resource it uses delivers is
  refused, never raised** (G4). Your messaging uses your domain's prod
  Service Bus namespace: if its profile (`capabilities/messaging`) can't
  meet your resilience, RTO or RPO, the engine and `check_request` say
  which and why. Raising a shared resource changes it for every workload
  on it, so ask the cloud team
  ([capability intake](../docs/capability-intake.md)).
- **Settings Azure fixes at creation aren't changed on what exists.** A
  change that would move an existing resource across one (a catalog's
  `creationOnly`, such as Postgres geo-redundant backup) is refused by
  CI's creation-only guard and by `check_request`. Re-creating is a
  cloud-team runbook.

## What you can't ask for here

- **An environment your domain isn't set up for.** Topology lives in
  `domains/<domain>.json` and is cloud-team owned. Today that means
  Field Services dev, qa and uat.
- **Sizes, SKUs, IDs or extra settings.** Unknown fields are rejected.
- **Databases.** Use the database-request golden path for now.

For anything else, see [capability intake](../docs/capability-intake.md).
