// Redeployed 2026-11-10 (comment only): deploy-units skipped this unit's
// deploys from O5 (#361) until #398 fixed the deploy condition.
// Redeployed again 2026-11-10 (comment only) after #400 brought its
// deployment back under ARM's size limit (DeploymentSizeExceeded).
// 2026-11-16: concur-list-bulk-probe removed again (Joel: the probe runs as
// concur-project-task-sync's identity). #467 deployed with deleteResources:
// the stack deleted its identity and vault, but can't delete role assignments
// (the deploy identity has no roleAssignments/delete, ADR-0008), so the
// unit is back to detachAll (ADR-0006) and an admin removed the orphans.
using './main.bicep'
import { landingZone } from '../../../../landing-zone/exports.bicep' // shared IDs (GAPS #130)

param workloadName = 'mdm'
param environment = 'dev'

// Deterministic from rg-mdm-shared's own naming (modules/network's
// vnetName = vnet-${workloadName}-${environment}-${regionCode}-${instance}
// with networkEnvironment='dev') — this subscription and resource
// group are real (GAPS.md #104), not a placeholder GUID.
param subnetId = '/subscriptions/ad482d17-e1b7-496f-9d97-f56b905c6530/resourceGroups/rg-mdm-shared/providers/Microsoft.Network/virtualNetworks/vnet-mdm-dev-eastus2-001/subnets/snet-cae-dev'

// snet-pe-dev is rg-mdm-shared's, for the storage account's private
// endpoint. The Container Apps environment has none since 2026-11-19
// (public access, Entra sign-in as the gate; see main.bicep).
param privateEndpointSubnetId = '/subscriptions/ad482d17-e1b7-496f-9d97-f56b905c6530/resourceGroups/rg-mdm-shared/providers/Microsoft.Network/virtualNetworks/vnet-mdm-dev-eastus2-001/subnets/snet-pe-dev'

// Postgres (dev). Subnet approved by Joel, 2026-10-29. The hub zone is
// what Field Services uses; rg-mdm-shared links MDM's VNet to it.
param postgresSubnetId = '/subscriptions/ad482d17-e1b7-496f-9d97-f56b905c6530/resourceGroups/rg-mdm-shared/providers/Microsoft.Network/virtualNetworks/vnet-mdm-dev-eastus2-001/subnets/snet-postgres-dev'
// -002 replaces psql-mdm-dev-eastus2-001 (Joel, 2026-11-02). Azure
// platform fault since 2026-10-31 21:22Z: restarts fail with
// InternalServerError and the delete has been stuck in Dropping since
// 2026-11-01 17:38Z. -001 is left to Azure (support ticket) and isn't
// in this template, so nothing here deletes or depends on it.
param postgresInstance = '002'
param postgresPrivateDnsZoneId = landingZone.nonprod.privateDnsZoneIds['privatelink.postgres.database.azure.com']

// The blob zone the hub uses lives in Pike-Network-Group, not the hub's
// rg-dns-privatelink; rg-mdm-shared links it to MDM's VNet (2026-11-03).
param blobPrivateDnsZoneId = landingZone.nonprod.privateDnsZoneIds['privatelink.blob.core.windows.net']

// Deterministic from rg-mdm-shared's registry naming (modules/
// container-registry: cr${domainName}${environment}${regionCode}${instance}).
param sharedAcrName = 'crmdmnonprodeastus2001'
param sharedAcrResourceGroupName = 'rg-mdm-shared'

// pike-master-data is the real monorepo hcm-extractor (and every other
// MDM component) lives in — confirmed directly with the team building
// it, 2026-10-19, not a dedicated per-component repo.
param githubOrg = 'PikeElectric'
param githubOrgId = '2332488'
param githubRepo = 'pike-master-data'
param githubRepoId = '1419683632'

// pike-master-data's pilot batch (A8/CTE26-148): one more job-shaped
// service (ppm-extractor, same build-deploy-container-apps-job.yml
// pattern as hcm-extractor), one worker (concur-connector, long-running
// Service Bus consumer, no ingress), one HTTP service (query-api,
// external ingress via build-deploy-api-service.yml, API-key auth —
// not one of the SSO apps the Entra registration covers). Pilot batch
// proven live 2026-10-20 (GAPS.md #121) before the remaining 5 below
// were added.
//
// Remaining A8 batch, added 2026-10-20: two more job-shaped services
// (change-publisher, full-export-job — same archetype as ppm-extractor)
// and three HTTP services (mdm-admin, integration-monitor, admin-ui —
// api-service archetype; mdm-admin/integration-monitor Entra-SSO-gated
// per CLAUDE.md, admin-ui a Next.js standalone server, not yet
// confirmed to need anything different from the other two at the
// identity/Key-Vault provisioning level this unit handles). Known,
// accepted gap carried forward from pike-master-data (same "pipeline
// proven, not data flow" pattern as hcm-extractor/query-api): admin-ui
// will likely need NEXTAUTH_SECRET/an Entra client secret wired into
// its own Key Vault before it runs without crash-looping — not
// provisioned here, tracked under A9/CTE26-149 scope.
// "Azure - MDM Non-Prod Secrets Officers" (Entra group): Key Vault Secrets
// Officer on each vault that holds a value a person seeds, so the team can
// put credentials in without anyone granting themselves a role by hand.
// Concur and Oracle credentials, admin-ui's sign-in secret, and the
// placeholder #304's shared token needs. The concur-* jobs hold no secret
// of their own (CTE26-276), so they stay off. Joel approved 2026-11-04.
// The group is created by modules/entra-security-group
// (instances/mdm-nonprod-secrets-officers.bicepparam).
var mdmNonProdSecretsOfficers = 'e7189404-1087-49ce-8cc2-c263a2880848'

// platformBindings (plan B0d spike): concur-connector only, the worker
// that receives on employee-changes and sends telemetry, so its deploy can
// take the namespace, subscription and App Insights connection string from
// the platform-bindings secret instead of its config-file.

param components = [
  { appName: 'hcm-extractor', kind: 'job', alerts: true, maxReplicas: 0, serviceBus: 'none', secretsOfficerPrincipalIds: [mdmNonProdSecretsOfficers] }
  { appName: 'ppm-extractor', kind: 'job', alerts: true, maxReplicas: 0, serviceBus: 'none', secretsOfficerPrincipalIds: [mdmNonProdSecretsOfficers] }
  { appName: 'concur-connector', kind: 'app', alerts: true, maxReplicas: 3, serviceBus: 'receive', secretsOfficerPrincipalIds: [mdmNonProdSecretsOfficers], writesOwnSecrets: true, platformBindings: true }
  { appName: 'query-api', kind: 'app', alerts: true, maxReplicas: 3, serviceBus: 'none', secretsOfficerPrincipalIds: [] }
  { appName: 'change-publisher', kind: 'job', alerts: true, maxReplicas: 0, serviceBus: 'send', secretsOfficerPrincipalIds: [] }
  { appName: 'full-export-job', kind: 'job', alerts: true, maxReplicas: 0, serviceBus: 'none', secretsOfficerPrincipalIds: [], storage: [{ container: 'employee-exports', access: 'readwrite' }] }
  { appName: 'mdm-admin', kind: 'app', alerts: true, maxReplicas: 3, serviceBus: 'none', secretsOfficerPrincipalIds: [] }
  { appName: 'integration-monitor', kind: 'app', alerts: true, maxReplicas: 3, serviceBus: 'none', secretsOfficerPrincipalIds: [] }
  { appName: 'admin-ui', kind: 'app', alerts: true, maxReplicas: 3, serviceBus: 'none', secretsOfficerPrincipalIds: [mdmNonProdSecretsOfficers] }
  // M10 (CTE26-238): schedules pike_core.archive_transaction_log (180-day
  // retention). Postgres access as its own identity, granted by db-migrate
  // (DB_SERVICE_ROLES); no Service Bus, no Key Vault secrets. Joel
  // approved 2026-11-02. Alerts on since 2026-11-03, after its first
  // deploy created the job and a manual run succeeded: a job alert is a
  // metric alert scoped to the job, which Azure refuses for a job that
  // doesn't exist yet (same as db-migrate).
  { appName: 'transaction-log-archive', kind: 'job', alerts: true, maxReplicas: 0, serviceBus: 'none', secretsOfficerPrincipalIds: [] }
  // One job per mode (Joel, 2026-11-02). Each holds its source system's
  // credentials in its own vault, seeded with seed-secrets.sh under the same
  // secret names as hcm-extractor's, ppm-extractor's and concur-connector's
  // once the values arrive (CTE26-151, CTE26-169). Alerts off until each
  // job's first deploy. keyVaultToken keeps each vault distinct: without it
  // they'd resolve to kv-hcm, kv-ppm and kv-con, the existing components'
  // vaults.
  { appName: 'hcm-extractor-full-reread', kind: 'job', alerts: false, maxReplicas: 0, serviceBus: 'none', secretsOfficerPrincipalIds: [mdmNonProdSecretsOfficers], keyVaultToken: 'hfr' }
  { appName: 'ppm-extractor-reconcile-tasks', kind: 'job', alerts: false, maxReplicas: 0, serviceBus: 'none', secretsOfficerPrincipalIds: [mdmNonProdSecretsOfficers], keyVaultToken: 'prt' }
  { appName: 'ppm-extractor-full-reread', kind: 'job', alerts: false, maxReplicas: 0, serviceBus: 'none', secretsOfficerPrincipalIds: [mdmNonProdSecretsOfficers], keyVaultToken: 'pfr' }
  { appName: 'concur-project-task-sync', kind: 'job', alerts: false, maxReplicas: 0, serviceBus: 'none', secretsOfficerPrincipalIds: [], keyVaultToken: 'cps' }
  { appName: 'concur-leaver-deactivation', kind: 'job', alerts: false, maxReplicas: 0, serviceBus: 'none', secretsOfficerPrincipalIds: [], keyVaultToken: 'cld' }
  { appName: 'concur-starter-activation', kind: 'job', alerts: false, maxReplicas: 0, serviceBus: 'none', secretsOfficerPrincipalIds: [], keyVaultToken: 'csa' }
  { appName: 'concur-reconcile', kind: 'job', alerts: false, maxReplicas: 0, serviceBus: 'none', secretsOfficerPrincipalIds: [], keyVaultToken: 'crc' }
  // CTE26-256 (#420): pike-master-data's synthetic monitor, every 15
  // minutes. Read only: it checks MDM's canary records against Oracle's
  // expected hourly value and against Concur, with no Oracle calls and no
  // Concur writes. Postgres access as its own identity, granted by
  // db-migrate (DB_SERVICE_ROLES). Alerts off until its first deploy
  // creates the job.
  { appName: 'concur-synthetic-monitor', kind: 'job', alerts: false, maxReplicas: 0, serviceBus: 'none', secretsOfficerPrincipalIds: [], keyVaultToken: 'csm' }
  // Resubmits concur-connector's dead letters once their cause is fixed
  // (CTE26-189), started by hand, never on a schedule (Joel, 2026-11-14):
  // nobody can run it from concur-connector's console without exec rights
  // on the app. Data Receiver on employee-changes, which covers the
  // concur-connector subscription's dead-letter queue. It sends each
  // message through the connector in-process, so it reads the shared
  // Concur access token like the other Concur jobs and writes to Concur
  // only within its config's dev allow-list. Postgres access as its own
  // identity, granted by db-migrate. Alerts off: a run that leaves
  // messages behind exits 1, and the dead-letter alert stays fired.
  { appName: 'concur-dead-letter-resubmit', kind: 'job', alerts: false, maxReplicas: 0, serviceBus: 'receive', secretsOfficerPrincipalIds: [], keyVaultToken: 'cdr' }
  // Runs the migrations and creates the services' database roles; its
  // identity is Postgres' Entra admin. Alerts off until its first deploy
  // creates the job.
  { appName: 'db-migrate', kind: 'job', alerts: false, maxReplicas: 0, serviceBus: 'none', secretsOfficerPrincipalIds: [] }
  // B2 canary (Joel, 2026-11-13): pike-platform's own event-triggered job,
  // not an MDM service. ci/b2-canary deploys it with build-deploy's
  // trigger-type Event and proves one execution per message on its own
  // b2-canary queue, then none once the queue is empty. Its identity trusts
  // pike-platform's b2-canary GitHub environment (main only), not
  // pike-master-data. Send and receive on that one queue only: the check
  // sends as the same identity. No MDM data, no Postgres role, no secrets.
  // Alerts off: the check is the alert.
  { appName: 'b2-canary', kind: 'job', alerts: false, maxReplicas: 0, serviceBus: 'none', secretsOfficerPrincipalIds: [], keyVaultToken: 'b2c', platformBindings: true, serviceBusQueues: [{ queue: 'b2-canary', access: 'receive' }, { queue: 'b2-canary', access: 'send' }], github: { repo: 'pike-platform', repoId: '1383830109', environment: 'b2-canary' } }
  // Telemetry canaries (plan A8, GAPS #199): pike-platform's own hello
  // worlds, one per template (containerize-service python, dotnet and node;
  // new-service api-service and worker), not MDM services.
  // ci/telemetry-canary deploys each from main with platform bindings and
  // finds its telemetry in this tier's App Insights by KQL. Their identities
  // trust pike-platform's telemetry-canary GitHub environment (main only),
  // not pike-master-data. Nothing beyond app-platform-stack's usual grants
  // and the App Insights Monitoring Metrics Publisher every component gets:
  // no Service Bus, no Postgres role, no secrets. One replica each. Alerts
  // off: the check is the alert.
  { appName: 'otel-canary-python', kind: 'app', alerts: false, maxReplicas: 1, serviceBus: 'none', secretsOfficerPrincipalIds: [], keyVaultToken: 'ocp', platformBindings: true, github: { repo: 'pike-platform', repoId: '1383830109', environment: 'telemetry-canary' } }
  { appName: 'otel-canary-dotnet', kind: 'app', alerts: false, maxReplicas: 1, serviceBus: 'none', secretsOfficerPrincipalIds: [], keyVaultToken: 'ocd', platformBindings: true, github: { repo: 'pike-platform', repoId: '1383830109', environment: 'telemetry-canary' } }
  { appName: 'otel-canary-node', kind: 'app', alerts: false, maxReplicas: 1, serviceBus: 'none', secretsOfficerPrincipalIds: [], keyVaultToken: 'ocn', platformBindings: true, github: { repo: 'pike-platform', repoId: '1383830109', environment: 'telemetry-canary' } }
  { appName: 'otel-canary-api-service', kind: 'app', alerts: false, maxReplicas: 1, serviceBus: 'none', secretsOfficerPrincipalIds: [], keyVaultToken: 'oca', platformBindings: true, github: { repo: 'pike-platform', repoId: '1383830109', environment: 'telemetry-canary' } }
  { appName: 'otel-canary-worker', kind: 'app', alerts: false, maxReplicas: 1, serviceBus: 'none', secretsOfficerPrincipalIds: [], keyVaultToken: 'ocw', platformBindings: true, github: { repo: 'pike-platform', repoId: '1383830109', environment: 'telemetry-canary' } }
]

// The B2 canary's queue. A message nobody takes expires after an hour and
// is dropped, not dead-lettered, so a broken canary leaves nothing behind.
param serviceBusQueues = [
  { name: 'b2-canary', maxDeliveryCount: 3, defaultMessageTimeToLive: 'PT1H', deadLetteringOnMessageExpiration: false }
]

// Concur company-level tokens (CTE26-276, Joel approved 2026-11-03).
// concur-connector writes concur-mdm-refresh-token and
// concur-mdm-access-token in its own vault (writesOwnSecrets above) and
// reads the two Joel seeds there (concur-mdm-company-uuid,
// concur-mdm-company-request-token). The Concur jobs read the access
// token only, granted on that one secret. It must exist in concur-connector's
// vault before this deploys (a placeholder until concur-connector's first
// refresh). The later concur-oracle-* credential goes in its own vault:
// concur-connector can read everything in kv-con.
param sharedSecrets = [
  {
    fromComponent: 'concur-connector'
    secretName: 'concur-mdm-access-token'
    readers: [
      'concur-project-task-sync'
      'concur-leaver-deactivation'
      'concur-starter-activation'
      'concur-reconcile'
      'concur-synthetic-monitor'
      'concur-dead-letter-resubmit'
    ]
  }
]

// serviceBus: change-publisher publishes to employee-changes and
// concur-connector consumes its concur-connector subscription (from the
// pike-master-data code, 2026-10-29); nothing else touches Service Bus yet.
//
// Apps' maxReplicas matches what pike-master-data's deploy workflows use
// (the archetype default, 3), so the scale-ceiling alert fires at the real
// ceiling. Jobs ignore it.
//
// Alerts go to Joel until the MDM team has a distribution list
// (decided 2026-10-29).
param alertEmails = ['jschrock@pike.com']
// Was off from 2026-10-31 while every job run failed (no dev Postgres
// yet), mailing a Sev2 every 15 minutes. On again 2026-11-03 (Joel): the
// last six runs of hcm-extractor, ppm-extractor and change-publisher
// succeeded, full-export-job's first run with its storage account
// succeeded, and transaction-log-archive's only run succeeded.
param jobFailureAlertsEnabled = true

// The 15-minute jobs alert on two failed runs within an hour, not one: on
// 2026-11-14 a short Oracle TEST outage made hcm-extractor and ppm-extractor
// each fail once, ten minutes apart, and each failure mailed a Fired and a
// Resolved alert. A real outage fails every run, so it still alerts within
// about half an hour. Daily and hourly jobs keep alerting on their first.
param frequentJobs = ['hcm-extractor', 'ppm-extractor', 'change-publisher']
// Jobs (ADR-0013). registeredJobs is the engine's rendering of
// workload-requests/mdm/jobs.json; never edit it here. The start grants stay
// off until a cloud team lead has created Pike Container Apps Job Starter,
// the run-job identity, and redeployed this RG's grant instance to allow the
// role (docs/runbooks/jobs.md, steps 1-3); then set both below.
param registeredJobs = loadJsonContent('jobs.json').jobs
// Pike Container Apps Job Starter (modules/job-starter-role, docs/runbooks/jobs.md
// step 1); allowed on this RG by its grant instance (step 3).
param jobStarterRoleGuid = '620058a8-7ec4-5a17-a934-4c18c3713864'
param runJobPrincipalIds = []
// The non-prod Airflow's identity (ADR-0013 Phase 3): Job Starter on each
// job in a DAG (jobs.json dag). Empty until rg-platform-airflow-nonprod has
// deployed; then its airflowPrincipalId output (docs/runbooks/airflow.md).
// id-airflow-nonprod-eastus2-001's principal ID (airflow runbook step 8).
param airflowPrincipalId = 'e4423719-0a7a-4db4-b55a-1fe397979f3c'

param costCenter = 'CC-MDM'
param owner = 'pike-master-data-team'
param applicationName = 'Master Data Platform'
