// workloads/mdm/nonprod/rg-mdm-dev/main.bicep
// Dev-tier resource group for the Master Data Platform domain
// (MDM-Platform-Design.md §3/§11 PR3). One unit per resource group
// (ADR-0007 decision 3, enforced by ci/units/validate-units.sh) — so
// the Container Apps environment AND every dev-tier component's
// Key Vault+deploy identity (app-platform-stack) are composed in this
// one template, all targeting this one resource group. This is the
// real mechanism behind §3's "single-app shape": not each component
// getting its own dedicated resource group (Field Services' multi-app
// convention), but every component's app-platform-stack invocation
// landing in this shared RG instead.
//
// Add a new component by appending to the `components` array — each
// entry gets its own Key Vault/UAMI/role assignments, independent of
// the others, same as if it had its own resource group, just composed
// into this one unit instead of split across several.
//
// The stacks deploy in batches of `componentBatchSize`
// (modules/app-platform-stack-batch): ARM counts a module called in a loop
// once per item against its deployment size limit, and one loop over every
// component's stack failed DeploymentSizeExceeded at 22 components (#462,
// 2026-11-16). Read component i's stack outputs as
// componentBatches[i / componentBatchSize].outputs.stacks[i % componentBatchSize].
//
// Alerts live here too (build-deploy v2 dropped the workflows' `alerts`
// job, which could never check out private pike-platform: GAPS.md
// #115/#125). Each component's `kind` picks its alert set: an `app`
// (api-service/worker) gets crash-loop, scale-ceiling and image-pull
// alerts; a `job` gets a failed-execution alert. Metric alerts need
// their target to exist, so a brand-new component's first deploy
// (pike-master-data's workflow) must run before this unit is deployed
// with it; until then set `alerts: false` on that entry.
//
// Data and messaging (dev only for now; Joel, 2026-10-29), matching
// MDM's backlog item A4:
// - Log Analytics: this tier's own workspace, replacing the borrowed
//   Field Services one. The environment's logs, Key Vault diagnostics and
//   the alerts all use it.
// - Service Bus (Standard, modules/service-bus since plan A5): topic
//   employee-changes with subscription concur-connector. Entra-only (local/SAS auth disabled). Each
//   component's `serviceBus` grants its deploy identity Data Sender or
//   Data Receiver on the topic, or nothing. Queues are declared in
//   `serviceBusQueues` and granted per queue with a component's own
//   `serviceBusQueues` (the B2 canary's b2-canary queue). Standard has no private
//   endpoint, so the namespace is public, protected by Entra auth; revisit
//   for prod.
// - PostgreSQL Flexible Server, Entra sign-in only (passwords off),
//   VNet-integrated in rg-mdm-shared's snet-postgres-dev, resolving through
//   the hub's privatelink.postgres.database.azure.com zone (rg-mdm-shared
//   links MDM's VNet to it; this unit dependsOn that one). Its Entra admin
//   is the db-migrate component's managed identity (Joel, 2026-10-29):
//   fully in code, no group-create rights needed, no individual with
//   standing DB admin. db-migrate is the job that creates the services'
//   database roles and runs the migrations from inside the VNet, so the
//   identity that needs admin is the one that has it. A human admin group
//   can be added later.
targetScope = 'resourceGroup'

@description('Domain slug, used in resource names.')
param workloadName string

@allowed(['dev', 'qa', 'uat', 'prod'])
param environment string

@description('Resource ID of the snet-cae-<tier> subnet in rg-mdm-shared\'s VNet.')
param subnetId string

@description('Resource ID of rg-mdm-shared\'s snet-pe-<tier> subnet, for the storage account\'s private endpoint.')
param privateEndpointSubnetId string

@description('Resource ID of rg-mdm-shared\'s snet-postgres-dev (delegated to Postgres Flexible Server).')
param postgresSubnetId string

@description('Resource ID of the hub\'s privatelink.postgres.database.azure.com zone. It must already be linked to MDM\'s VNet.')
param postgresPrivateDnsZoneId string

@description('Resource ID of the privatelink.blob.core.windows.net zone the storage account\'s private endpoint registers in. It must already be linked to MDM\'s VNet (rg-mdm-shared).')
param blobPrivateDnsZoneId string

@description('Instance suffix of the Postgres server name (psql-mdm-dev-eastus2-<instance>). Bump it to replace a server Azure can\'t recover or delete.')
param postgresInstance string = '001'


@description('Name of the shared container registry (rg-mdm-shared).')
param sharedAcrName string

@description('Resource group name of the shared container registry.')
param sharedAcrResourceGroupName string

@description('GitHub org/repo identifiers, shared by every component (all currently live in the pike-master-data monorepo).')
param githubOrg string
param githubOrgId string
param githubRepo string
param githubRepoId string

@description('One entry per component needing its own Key Vault + CI deploy identity. appName must be unique within this array.')
param components componentType[]

param costCenter string
param owner string
param applicationName string

@description('Email addresses that receive this tier\'s alerts (one action group for the whole domain tier).')
param alertEmails string[]

@description('Whether the job failed-execution alerts fire. Turning a component\'s `alerts` off would only detach its rule (the stack detaches, never deletes), so it would keep firing; this switch disables the rules instead.')
param jobFailureAlertsEnabled bool = true

@description('Jobs that run every 15 minutes: their failure alert waits for two failed runs within an hour, so one transient Oracle blip doesn\'t page anyone. Every other job alerts on its first failure.')
param frequentJobs string[] = []

type componentType = {
  appName: string
  @description('app: a Container App (api-service or worker workflow). job: a Container Apps Job.')
  kind: 'app' | 'job'
  @description('Whether to create this component\'s alerts. Needs the component deployed once first (metric alerts can\'t target a missing resource).')
  alerts: bool
  @description('Apps: the max-replicas the app is deployed with (the scale-ceiling alert threshold). Jobs: ignored; pass 0.')
  maxReplicas: int
  @description('Service Bus access on the employee-changes topic for this component\'s deploy identity: send, receive or none.')
  serviceBus: 'send' | 'receive' | 'none'
  // Required, not optional: Bicep's nullable-array access on a
  // components[] object compiles to an ARM coalesce() expression that
  // fails outright (not a graceful null) when the key is entirely
  // absent from a caller's object literal — confirmed live via a real
  // PSRule/what-if run, not assumed. Every caller must pass [] explicitly
  // rather than omitting the key.
  secretsOfficerPrincipalIds: string[]
  @description('Optional 3-letter token for this component\'s Key Vault name (kv-<token>-dev-<suffix>). Needed when its name starts with the same letters as another component\'s, or both get the same vault. Omitted, the vault uses the start of appName (every component before 2026-11-02).')
  keyVaultToken: string?
  @description('Optional. true gives this component\'s identity Key Vault Secrets Officer on its own vault, for a component that writes its own secrets at runtime. Omitted, it only reads.')
  writesOwnSecrets: bool?
  @description('Blob containers this component\'s deploy identity gets, each read or readwrite, in the tier\'s shared account (modules/app-storage). Omitted: no storage access.')
  storage: storageRequestType[]?
  @description('Optional. true writes this component\'s platform-bindings secret into its vault (plan B0d, modules/platform-bindings), for build-deploy\'s `platform-bindings: true`. Omitted, nothing is written.')
  platformBindings: bool?
  @description('Optional. Service Bus queues (declared in serviceBusQueues) this component\'s identity gets send or receive on, one entry per access. They go in its platform bindings too. Separate from serviceBus, which is the employee-changes topic.')
  serviceBusQueues: queueAccessType[]?
  @description('Optional. Deploys from another repo or GitHub environment than the unit\'s githubRepo and the tier: a platform canary in pike-platform (ci/b2-canary). Omitted, the unit\'s repo and the tier.')
  github: githubOverrideType?
}

type queueAccessType = {
  queue: string
  access: 'send' | 'receive'
}

type githubOverrideType = {
  repo: string
  repoId: string
  environment: string
}

type storageRequestType = {
  container: string
  access: 'read' | 'readwrite'
}

type sharedSecretType = {
  @description('Component whose vault holds the secret.')
  fromComponent: string
  @description('The secret. It must exist in that vault before this deploys.')
  secretName: string
  @description('Components whose identities get Key Vault Secrets User on this one secret, nothing else in the vault.')
  readers: string[]
}

@description('Secrets one component owns and others read, each granted per secret rather than per vault.')
param sharedSecrets sharedSecretType[] = []

import { queueType } from '../../../../modules/service-bus/types.bicep'

@description('The registered jobs (jobs.json, rendered from workload-requests/mdm/jobs.json; ADR-0013): the Jobs workbook lists them and each schedule or manual one gets its start grants.')
param registeredJobs array = []

@description('GUID of Pike Container Apps Job Starter (modules/job-starter-role, D5). Empty until the role exists and this unit\'s grant instance allows it: no start grants.')
param jobStarterRoleGuid string = ''

@description('Principals that may start each registered schedule or manual job: the run-job dispatch identity (modules/run-job-identity). Empty: none.')
param runJobPrincipalIds string[] = []

@description('Principal of the non-prod Airflow\'s identity (id-airflow-nonprod-eastus2-001 in rg-platform-airflow-nonprod, ADR-0013 Phase 3). It gets Job Starter on each registered job that\'s in an Airflow DAG (jobs.json dag), and on no other. Empty: none.')
param airflowPrincipalId string = ''

@description('Queues in this tier\'s namespace. Components get access with serviceBusQueues.')
param serviceBusQueues queueType[] = []

var regionCode = 'eastus2'
// The tier's workspace and Container Apps environment (modules/domain-platform
// tier.bicep, new-domain plan A-3). MDM keeps its own workspace (ADR-0014:
// existing workspaces stay as they run), so no central workspace is passed.
module platform '../../../../modules/domain-platform/tier.bicep' = {
  name: 'domain-platform'
  params: {
    workloadName: workloadName
    environment: environment
    subnetId: subnetId
    // Public access on (Joel Schrock, 2026-11-18, CTE26-227): Pike people
    // reach MDM's admin console, admin-ui, directly at its Azure address,
    // with Entra sign-in as the gate (every page needs a signed-in session;
    // its registration has "assignment required", so only the GRP_SEC_MDM
    // groups get in). No Front Door, App Gateway or WAF in dev (#423 is
    // withdrawn). Only apps with external ingress are reachable:
    // pike-master-data makes mdm-admin, query-api and integration-monitor
    // internal, so admin-ui is MDM's only external app.
    // No private endpoint (Joel, 2026-11-19): Azure refuses public access on
    // an environment that has one (ManagedEnvironmentInvalidPublicNetwork-
    // AccessWithPrivateEndpoint, #496's deploy), and its only purpose was the
    // hub App Gateway path, which dev no longer takes. pe-cae-mdm-dev is
    // deleted by hand: the stack detaches, never deletes (#469).
    publicNetworkAccess: 'Enabled'
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}

var logAnalyticsWorkspaceId = platform.outputs.logAnalyticsWorkspaceId

// Ten stacks a batch: each batch deployment expands to about 1.5 MB, well
// under the limit, and the unit holds one batch template per 10 components.
var componentBatchSize = 10
var componentBatchCount = (length(components) + componentBatchSize - 1) / componentBatchSize

module componentBatches '../../../../modules/app-platform-stack-batch/main.bicep' = [for b in range(0, componentBatchCount): {
  name: 'app-stacks-${b}'
  params: {
    components: map(take(skip(components, b * componentBatchSize), componentBatchSize), c => {
      appName: c.appName
      secretsOfficerPrincipalIds: c.secretsOfficerPrincipalIds
      keyVaultToken: c.?keyVaultToken ?? ''
      writesOwnSecrets: c.?writesOwnSecrets ?? false
      github: c.?github ?? {}
    })
    tier: environment
    logAnalyticsWorkspaceId: logAnalyticsWorkspaceId
    sharedAcrName: sharedAcrName
    sharedAcrResourceGroupName: sharedAcrResourceGroupName
    containerAppsEnvironmentName: platform.outputs.environmentName
    containerAppsEnvironmentResourceGroupName: resourceGroup().name
    githubOrg: githubOrg
    githubOrgId: githubOrgId
    githubRepo: githubRepo
    githubRepoId: githubRepoId
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}]

module alertActionGroup '../../../../modules/action-group/main.bicep' = {
  name: 'alert-action-group'
  params: {
    workloadName: workloadName
    environment: environment
    emailAddresses: alertEmails
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}

module appAlerts '../../../../modules/alerts-container-apps/main.bicep' = [for component in filter(components, c => c.kind == 'app' && c.alerts): {
  name: 'alerts-${component.appName}'
  params: {
    workloadName: component.appName
    environment: environment
    containerAppResourceId: resourceId('Microsoft.App/containerApps', component.appName)
    containerAppLocation: resourceGroup().location
    maxReplicas: component.maxReplicas
    logAnalyticsWorkspaceId: logAnalyticsWorkspaceId
    actionGroupId: alertActionGroup.outputs.actionGroupId
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}]

module jobAlerts '../../../../modules/alerts-container-apps-job/main.bicep' = [for component in filter(components, c => c.kind == 'job' && c.alerts): {
  name: 'alerts-${component.appName}'
  params: {
    workloadName: component.appName
    environment: environment
    jobResourceId: resourceId('Microsoft.App/jobs', component.appName)
    jobLocation: resourceGroup().location
    actionGroupId: alertActionGroup.outputs.actionGroupId
    enabled: jobFailureAlertsEnabled
    failuresToAlert: contains(frequentJobs, component.appName) ? 2 : 1
    failureWindow: contains(frequentJobs, component.appName) ? 'PT1H' : 'PT15M'
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}]

// Each component's Service Bus access, as data: its `serviceBus` on the
// employee-changes topic, then each of its `serviceBusQueues`. One list, so
// the grants below are one loop (a module output can't be read inside a
// lambda). Grant names don't depend on order: guid(entity, principal, role).
var serviceBusGrantRequests = concat(
  map(filter(components, c => c.serviceBus != 'none'), c => {
    appName: c.appName
    scope: 'topic'
    entity: 'employee-changes'
    access: c.serviceBus == 'send' ? 'send' : 'receive'
  }),
  flatten(map(components, c => map(c.?serviceBusQueues ?? [], q => {
    appName: c.appName
    scope: 'queue'
    entity: q.queue
    access: q.access
  })))
)

// The tier's shared services (modules/domain-platform tier-services.bicep,
// new-domain plan A-3): App Insights, the Service Bus namespace and the blob
// storage account, each granting the components' identities. The same
// namespace, topic, subscription and grants modules/service-bus declared here
// before (plan A5); grants keep AVM's names, guid(entity ID, principal ID,
// role definition ID), so none is recreated.
//
// Every component's runtime identity (id-deploy-<app>-<tier>, the UAMI each
// Container App and job runs as) gets Monitoring Metrics Publisher on this
// App Insights only (Joel, 2026-11-07), so the Distro can send with Entra
// auth. Apps get the connection string from the appInsightsConnectionString
// output; it isn't a secret with local auth off.
//
// Blob storage (storage self-service, modules/app-storage): one account for
// the tier, private endpoint only and Entra ID only. A component asks for
// containers with its `storage` field; its deploy identity gets Blob Data
// Reader (read) or Contributor (readwrite) on each, scoped to the container.
// full-export-job's employee-exports (CTE26-274) was the first.
module services '../../../../modules/domain-platform/tier-services.bicep' = {
  name: 'domain-platform-services'
  params: {
    workloadName: workloadName
    environment: environment
    logAnalyticsWorkspaceId: logAnalyticsWorkspaceId
    metricsPublisherPrincipalIds: [for i in range(0, length(components)): componentBatches[(i) / componentBatchSize].outputs.stacks[(i) % componentBatchSize].deployIdentityPrincipalId]
    serviceBusEnabled: true
    serviceBusQueues: serviceBusQueues
    serviceBusTopics: [
      {
        name: 'employee-changes'
        subscriptions: [
          {
            name: 'concur-connector'
            maxDeliveryCount: 10
            deadLetteringOnMessageExpiration: true
          }
        ]
      }
    ]
    serviceBusGrants: [for g in serviceBusGrantRequests: g.scope == 'queue' ? {
      scope: 'queue'
      queue: g.entity
      principalId: componentBatches[(indexOf(map(components, c => c.appName), g.appName)) / componentBatchSize].outputs.stacks[(indexOf(map(components, c => c.appName), g.appName)) % componentBatchSize].deployIdentityPrincipalId
      access: g.access
    } : {
      scope: 'topic'
      topic: g.entity
      principalId: componentBatches[(indexOf(map(components, c => c.appName), g.appName)) / componentBatchSize].outputs.stacks[(indexOf(map(components, c => c.appName), g.appName)) % componentBatchSize].deployIdentityPrincipalId
      access: g.access
    }]
    storageEnabled: true
    privateEndpointSubnetId: privateEndpointSubnetId
    blobPrivateDnsZoneId: blobPrivateDnsZoneId
    storageGrants: [for component in storageComponents: {
      principalId: componentBatches[(indexOf(map(components, c => c.appName), component.appName)) / componentBatchSize].outputs.stacks[(indexOf(map(components, c => c.appName), component.appName)) % componentBatchSize].deployIdentityPrincipalId
      containers: map(component.?storage ?? [], s => {
        name: s.container
        access: s.access
      })
    }]
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}

var postgresAdminComponent = 'db-migrate'
var postgresAdminIndex = indexOf(map(components, c => c.appName), postgresAdminComponent)

module postgres '../../../../modules/postgresql-flexible-server/main.bicep' = {
  name: 'postgres'
  params: {
    workloadName: workloadName
    environment: environment
    instance: postgresInstance
    logAnalyticsWorkspaceId: logAnalyticsWorkspaceId
    // The database catalog's dev-general-purpose size
    // (golden-paths/database-request/catalog.json), not dev-small:
    // Azure won't place Burstable servers in this subscription in East
    // US 2. Found 2026-10-31 with throwaway servers: a bare Standard_B2s
    // fails with SkuNotAvailable, a bare Standard_D2ds_v5 comes up Ready.
    // No zone pin: the earlier pin (#269) assumed zone capacity, which
    // wasn't the cause. Joel chose General Purpose; move back to dev-small
    // if Microsoft enables Burstable here.
    skuName: 'Standard_D2ds_v5'
    tier: 'GeneralPurpose'
    highAvailability: 'Disabled'
    delegatedSubnetId: postgresSubnetId
    privateDnsZoneId: postgresPrivateDnsZoneId
    entraAdminGroupId: componentBatches[(postgresAdminIndex) / componentBatchSize].outputs.stacks[(postgresAdminIndex) % componentBatchSize].deployIdentityPrincipalId
    entraAdminGroupName: 'id-deploy-${postgresAdminComponent}-${environment}'
    entraAdminPrincipalType: 'ServicePrincipal'
    passwordAuthEnabled: false
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}

// Blob storage (storage self-service, modules/app-storage): one account
// for the tier, private endpoint only and Entra ID only. A component asks
// for containers with its `storage` field; its deploy identity gets Blob
// Data Reader (read) or Contributor (readwrite) on each, scoped to the
// container. full-export-job's employee-exports (CTE26-274) was the first.
var storageComponents = filter(components, c => !empty(c.?storage ?? []))

// Per-secret reads across components (CTE26-276): the reader gets that one
// secret, not the owner's vault.
var componentNames = map(components, c => c.appName)

module sharedSecretReaders '../../../../modules/key-vault-secret-reader/main.bicep' = [for (shared, i) in sharedSecrets: {
  name: 'kv-secret-reader-${i}'
  params: {
    keyVaultName: componentBatches[(indexOf(componentNames, shared.fromComponent)) / componentBatchSize].outputs.stacks[(indexOf(componentNames, shared.fromComponent)) % componentBatchSize].keyVaultName
    secretName: shared.secretName
    principalIds: [for reader in shared.readers: componentBatches[(indexOf(componentNames, reader)) / componentBatchSize].outputs.stacks[(indexOf(componentNames, reader)) % componentBatchSize].deployIdentityPrincipalId]
  }
}]

// Observability (plan A7, Joel's CIO demo 2026-11): the tier's App
// Insights on this workspace, the integration-operations workbook and the
// integration alerts (dead-letter, backlog, failed requests) to the same
// action group as the per-app alerts. Additions only. The namespace is
// referenced by its fixed name, not a module output, so this doesn't depend
// on how the Service Bus block above is declared.
//
// Every component's runtime identity (id-deploy-<app>-<tier>, the UAMI each
// Container App and job runs as) gets Monitoring Metrics Publisher on this
// App Insights only (Joel, 2026-11-07), so the Distro can send with Entra
// auth. Apps get the connection string from the appInsightsConnectionString
// output; it isn't a secret with local auth off.
var serviceBusNamespaceId = resourceId('Microsoft.ServiceBus/namespaces', 'sb-${workloadName}-${environment}-${regionCode}-001')

module integrationWorkbook '../../../../modules/integration-workbook/main.bicep' = {
  name: 'integration-workbook'
  params: {
    workloadName: workloadName
    environment: environment
    appInsightsResourceId: services.outputs.appInsightsResourceId
    logAnalyticsWorkspaceId: logAnalyticsWorkspaceId
    serviceBusNamespaceId: serviceBusNamespaceId
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}

module integrationAlerts '../../../../modules/alerts-integration/main.bicep' = {
  name: 'alerts-integration'
  params: {
    workloadName: workloadName
    environment: environment
    serviceBusNamespaceId: serviceBusNamespaceId
    appInsightsResourceId: services.outputs.appInsightsResourceId
    actionGroupId: alertActionGroup.outputs.actionGroupId
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}

// Platform bindings (plan B0d spike, decision D-BIND): a component with
// platformBindings gets a platform-bindings secret in its own vault, so
// its build-deploy run sets the namespace, its entity, the App Insights
// connection string and its client ID instead of the team copying them
// into its config-file. Its entity is what its serviceBus grant above
// covers: the employee-changes topic, and for a receiver the subscription
// named after the component (concur-connector's is the only one today),
// plus any queues in its serviceBusQueues.
module platformBindings '../../../../modules/platform-bindings/main.bicep' = [for component in filter(components, c => c.?platformBindings ?? false): {
  name: 'platform-bindings-${component.appName}'
  params: {
    keyVaultName: componentBatches[(indexOf(componentNames, component.appName)) / componentBatchSize].outputs.stacks[(indexOf(componentNames, component.appName)) % componentBatchSize].keyVaultName
    component: component.appName
    tier: environment
    identityClientId: componentBatches[(indexOf(componentNames, component.appName)) / componentBatchSize].outputs.stacks[(indexOf(componentNames, component.appName)) % componentBatchSize].deployIdentityClientId
    serviceBusNamespace: component.serviceBus == 'none' && empty(component.?serviceBusQueues ?? []) ? '' : services.outputs.serviceBusNamespace
    serviceBusEntities: concat(component.serviceBus == 'send' ? [
      { topic: 'employee-changes', access: 'send' }
    ] : component.serviceBus == 'receive' ? [
      { topic: 'employee-changes', subscription: component.appName, access: 'receive' }
    ] : [], map(component.?serviceBusQueues ?? [], q => { queue: q.queue, access: q.access }))
    appInsightsConnectionString: services.outputs.appInsightsConnectionString
  }
}]

// Alert fire test (AGENTS.md §4; Joel, 2026-11-08):
// .github/workflows/alert-fire-test.yml signs in as this identity to raise a
// real fault in this tier and prove its alert fires and reaches the action
// group (ci/alert-fire-test/scenarios.json). It reads alerts in this RG.
// Its data-plane grants are entity-scoped, never the namespace: send on
// employee-changes for the one malformed message, and receive on
// concur-connector's subscription to purge it from the dead-letter queue.
module alertFireTestIdentity '../../../../modules/alert-fire-test-identity/main.bicep' = {
  name: 'alert-fire-test-identity'
  params: {
    workloadName: workloadName
    regionCode: regionCode
    githubOrgId: '2332488'
    githubRepoId: '1383830109'
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}

module alertFireTestServiceBusGrants '../../../../modules/service-bus/entities.bicep' = {
  name: 'alert-fire-test-service-bus-grants'
  params: {
    namespaceName: services.outputs.serviceBusNamespaceName
    grants: [
      {
        scope: 'topic'
        topic: 'employee-changes'
        principalId: alertFireTestIdentity.outputs.principalId
        access: 'send'
      }
      {
        scope: 'subscription'
        topic: 'employee-changes'
        subscription: 'concur-connector'
        principalId: alertFireTestIdentity.outputs.principalId
        access: 'receive'
      }
    ]
  }
}

// Jobs (ADR-0013 Phase 2): one Jobs view over the registered jobs and every
// execution in this tier's workspace, the run-job dispatch's start grant on
// each registered schedule or manual job (D5's start-only role, never the
// built-in Jobs Operator), and the alert drill: a job that only fails, its
// failure alert, and Job Starter on it for the alert-fire-test identity
// (docs/runbooks/jobs.md). Grants wait for jobStarterRoleGuid.
module jobsWorkbook '../../../../modules/jobs-workbook/main.bicep' = {
  name: 'jobs-workbook'
  params: {
    workloadName: workloadName
    environment: environment
    logAnalyticsWorkspaceId: logAnalyticsWorkspaceId
    registeredJobs: registeredJobs
    unit: 'workloads/mdm/nonprod/rg-mdm-dev'
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}

module jobStartGrants '../../../../modules/job-start-grants/main.bicep' = if (!empty(jobStarterRoleGuid) && !empty(runJobPrincipalIds)) {
  name: 'job-start-grants'
  params: {
    jobNames: map(filter(registeredJobs, j => j.triggerType != 'Event'), j => j.name)
    principalIds: runJobPrincipalIds
    roleDefinitionGuid: jobStarterRoleGuid
  }
}

// The non-prod Airflow (ADR-0013 Phase 3, decision 7): Job Starter on each
// job in a DAG, granted here by the job's own unit, so a job leaving its
// chain loses the grant with it. Airflow starts a job only when its live
// trigger is Manual (orchestrator airflow) or someone triggers its DAG.
module airflowStartGrants '../../../../modules/job-start-grants/main.bicep' = if (!empty(jobStarterRoleGuid) && !empty(airflowPrincipalId)) {
  name: 'job-start-grants-airflow'
  params: {
    jobNames: map(filter(registeredJobs, j => j.?dag != null && j.triggerType != 'Event'), j => j.name)
    principalIds: [airflowPrincipalId]
    roleDefinitionGuid: jobStarterRoleGuid
    purpose: 'the non-prod Airflow (ADR-0013 Phase 3)'
  }
}

module jobFailDrill '../../../../modules/job-fail-drill/main.bicep' = {
  name: 'job-fail-drill'
  params: {
    workloadName: workloadName
    regionCode: regionCode
    containerAppsEnvironmentId: platform.outputs.environmentId
    registryName: sharedAcrName
    registryResourceGroupName: sharedAcrResourceGroupName
    starterPrincipalIds: [alertFireTestIdentity.outputs.principalId]
    starterRoleGuid: jobStarterRoleGuid
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}

module jobFailDrillAlert '../../../../modules/alerts-container-apps-job/main.bicep' = {
  name: 'alerts-job-fail-drill'
  params: {
    workloadName: jobFailDrill.outputs.jobName
    environment: environment
    jobResourceId: jobFailDrill.outputs.jobResourceId
    jobLocation: resourceGroup().location
    actionGroupId: alertActionGroup.outputs.actionGroupId
    enabled: jobFailureAlertsEnabled
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}

output environmentId string = platform.outputs.environmentId
output environmentName string = platform.outputs.environmentName
output logAnalyticsWorkspaceId string = logAnalyticsWorkspaceId
output serviceBusNamespace string = services.outputs.serviceBusNamespace
output postgresServer string = postgres.outputs.serverName
output exportBlobAccountUrl string = services.outputs.storageBlobEndpoint
output componentClientIds array = [for i in range(0, length(components)): {
  appName: components[i].appName
  deployIdentityClientId: componentBatches[(i) / componentBatchSize].outputs.stacks[(i) % componentBatchSize].deployIdentityClientId
  keyVaultUri: componentBatches[(i) / componentBatchSize].outputs.stacks[(i) % componentBatchSize].keyVaultUri
}]
output appInsightsConnectionString string = services.outputs.appInsightsConnectionString
output integrationWorkbookId string = integrationWorkbook.outputs.workbookId
output alertFireTestClientId string = alertFireTestIdentity.outputs.clientId
output jobsWorkbookId string = jobsWorkbook.outputs.workbookId
