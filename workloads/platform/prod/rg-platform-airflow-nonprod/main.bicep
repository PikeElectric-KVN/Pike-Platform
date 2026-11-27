// workloads/platform/prod/rg-platform-airflow-nonprod/main.bicep
// The non-prod Airflow (ADR-0013 Phase 3): one instance for dev, qa and uat,
// never one per domain (D3), in Shared Services beside the central logs
// (Joel, 2026-11-19). A thin orchestrator: it starts existing Container
// Apps Jobs through the ARM start action and waits for them. It never runs
// job code; every task is "start this job and wait" (airflow/plugins/pike_aca.py).
//
//   id-airflow-nonprod-eastus2-001   the identity Airflow calls ARM as. Its
//                                    only job rights are Job Starter on each
//                                    job in a DAG, granted by that job's own
//                                    unit (decision 7). Here: read its own
//                                    secrets, and be the database's Entra admin.
//   cae-airflow-nonprod-eastus2-001  Consumption environment, no VNet: Airflow
//                                    only calls ARM and its own database.
//   api-server, scheduler,           the stock apache/airflow image, mirrored
//   dag-processor                    into crpikebaseimages. Pike's files
//                                    (airflow/) are written into AIRFLOW_HOME at
//                                    start from PIKE_AIRFLOW_FILES, so a DAG
//                                    change is a reviewed PR here.
//   psql-airflow-nonprod-eastus2-001 Airflow's metadata (runs, audit log).
//                                    Password auth (D4: non-prod), the password
//                                    in Key Vault, made anew on every deploy.
//   kv-airflow-np-eus2-001           the database and API secrets, and the
//                                    Entra sign-in secret (seeded by hand).
//   stairflownpeus2001               task logs (container airflow-logs),
//                                    Entra-only, 30 days (2026-11-24).
//
// The UI is public with Entra sign-in as the gate (Joel, 2026-11-19), as MDM
// dev's admin-ui: modules/entra-app-registration/instances/platform-airflow-nonprod.bicepparam.
// Everything logs to law-platform-nonprod (ADR-0014).
//
// A prod-stage unit in a prod subscription, like rg-platform-logs: deployed
// only from a prod/ tag by deploy-prod.yml, after its grant instance is
// applied by hand (docs/runbooks/airflow.md).

targetScope = 'resourceGroup'

@description('Region. East US 2, where the jobs run.')
param location string = 'eastus2'

@description('The Airflow image: apache/airflow, imported into the shared mirror registry (anonymous pull, docs/runbooks/airflow.md). Pinned; a bump is a reviewed PR.')
param airflowImage string = 'crpikebaseimages.azurecr.io/apache/airflow:3.4.0-python3.12'

@description('Domains with jobs here. Each gets <domain>-op and <domain>-viewer roles (ADR-0013 D6), mapped from the Entra app roles of the same names.')
param domains string[]

@description('The band\'s central workspace (ADR-0014).')
param logAnalyticsWorkspaceName string = 'law-platform-nonprod'

@description('Resource group of the central workspaces.')
param logAnalyticsResourceGroupName string = 'rg-platform-logs'

@description('Client ID of the Entra sign-in registration (platform-airflow-nonprod.bicepparam). Empty: nobody can sign in.')
param ssoClientId string = ''

@description('Object ID of GRP_SEC_Platform Airflow Admins (the registration\'s accessGroups): Key Vault Secrets Officer on the vault, to seed the sign-in secret. Empty: none.')
param adminGroupObjectId string = ''

@description('Database admin password. A new one on every deploy (newGuid), written to Key Vault in the same deploy; the apps get new revisions with it. Never pass it.')
@secure()
param databasePassword string = newGuid()

@description('Signs the tokens the scheduler\'s tasks use against the api-server\'s execution API. New on every deploy, like the password.')
@secure()
param jwtSecret string = '${newGuid()}${newGuid()}'

@description('Flask session key of the sign-in pages. New on every deploy (everyone signs in again).')
@secure()
param apiSecretKey string = newGuid()

@description('Days a task log is kept in the log container before the lifecycle policy deletes it.')
@minValue(1)
param taskLogRetentionDays int = 30

@description('Metadata database compute. General Purpose: East US 2 refuses new Burstable servers (GAPS.md #196).')
param postgresSkuName string = 'Standard_D2ds_v5'

param costCenter string
param owner string
param applicationName string

var tags = {
  CostCenter: costCenter
  Environment: 'non-prod'
  Owner: owner
  Application: applicationName
  ManagedBy: 'pike-platform'
}
var suffix = 'nonprod-eastus2-001'
var identityName = 'id-airflow-${suffix}'
var environmentName = 'cae-airflow-${suffix}'
var serverName = 'psql-airflow-${suffix}'
var vaultName = 'kv-airflow-np-eus2-001'
var databaseName = 'airflow'
var databaseLogin = 'airflowadmin'
var apps = {
  api: 'ca-airflow-api-nonprod'
  scheduler: 'ca-airflow-scheduler-nonprod'
  dagProcessor: 'ca-airflow-dagproc-nonprod'
}
var secretsUserRoleId = '4633458b-17de-408a-b874-0445c86b69e6'
var secretsOfficerRoleId = 'b86a8fe4-44ce-4948-aee5-eccb2c155cd7'
var blobDataContributorRoleId = 'ba92f5b4-2d11-453d-a403-e96b0029c9fe'
var logAccountName = 'stairflownpeus2001'
var logContainerName = 'airflow-logs'

resource workspace 'Microsoft.OperationalInsights/workspaces@2025-07-01' existing = {
  name: logAnalyticsWorkspaceName
  scope: resourceGroup(logAnalyticsResourceGroupName)
}

resource identity 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: identityName
  location: location
  tags: tags
}

// ------------------------------------------------------------ Key Vault

// RBAC only, purge protection on. Public with no firewall: the apps reach
// it from a Consumption environment with no VNet, and only Airflow's
// identity and the admins group hold a role on it (non-prod; the prod
// instance takes a private endpoint, as prod vaults do).
resource vault 'Microsoft.KeyVault/vaults@2023-07-01' = {
  name: vaultName
  location: location
  tags: tags
  properties: {
    tenantId: tenant().tenantId
    sku: {
      family: 'A'
      name: 'standard'
    }
    enableRbacAuthorization: true
    enableSoftDelete: true
    softDeleteRetentionInDays: 90
    enablePurgeProtection: true
    publicNetworkAccess: 'Enabled'
    networkAcls: {
      defaultAction: 'Allow'
      bypass: 'AzureServices'
    }
  }
}

resource vaultReader 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(vault.id, identity.id, secretsUserRoleId)
  scope: vault
  properties: {
    principalId: identity.properties.principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', secretsUserRoleId)
    description: 'Airflow reads its database, API and sign-in secrets (ADR-0013 Phase 3).'
  }
}

resource vaultOfficers 'Microsoft.Authorization/roleAssignments@2022-04-01' = if (!empty(adminGroupObjectId)) {
  name: guid(vault.id, adminGroupObjectId, secretsOfficerRoleId)
  scope: vault
  properties: {
    principalId: adminGroupObjectId
    principalType: 'Group'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', secretsOfficerRoleId)
    description: 'GRP_SEC_Platform Airflow Admins seed the Entra sign-in secret (docs/runbooks/airflow.md).'
  }
}

resource vaultDiagnostics 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: 'to-${logAnalyticsWorkspaceName}'
  scope: vault
  properties: {
    workspaceId: workspace.id
    logs: [
      { categoryGroup: 'audit', enabled: true }
    ]
    metrics: [
      { category: 'AllMetrics', enabled: true }
    ]
  }
}

// ------------------------------------------------------------ task logs

// Remote task logging (Joel, 2026-11-24). The api-server can't fetch a log
// from the scheduler's log server (port 8793): Container Apps replica
// hostnames don't resolve from another app, and the environment has no
// VNet for an extra TCP port. So the scheduler uploads each task's log to
// this container when the task ends, and the api-server reads it from
// here. Entra-only (no shared key), public endpoint as the vault (no VNet);
// only Airflow's identity holds a data role, on the container. People read
// logs through the Airflow UI, under their domain role.
resource logAccount 'Microsoft.Storage/storageAccounts@2024-01-01' = {
  name: logAccountName
  location: location
  tags: tags
  kind: 'StorageV2'
  // Geo-redundant (PSRule Azure.Storage.UseReplication): small, so cheap.
  sku: {
    name: 'Standard_GRS'
  }
  properties: {
    accessTier: 'Hot'
    allowSharedKeyAccess: false
    defaultToOAuthAuthentication: true
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    minimumTlsVersion: 'TLS1_2'
    supportsHttpsTrafficOnly: true
    // No firewall (PSRule Azure.Storage.Firewall, waived for this account
    // only): the Consumption environment has no VNet and no fixed outbound
    // IP, as for the vault. Entra-only access and one container-scoped
    // data role are the gate.
    publicNetworkAccess: 'Enabled'
    networkAcls: {
      defaultAction: 'Allow'
      bypass: 'AzureServices'
    }
  }
}

resource logBlobService 'Microsoft.Storage/storageAccounts/blobServices@2024-01-01' = {
  parent: logAccount
  name: 'default'
  properties: {
    deleteRetentionPolicy: {
      enabled: true
      days: 7
    }
    containerDeleteRetentionPolicy: {
      enabled: true
      days: 7
    }
  }
}

resource logContainer 'Microsoft.Storage/storageAccounts/blobServices/containers@2024-01-01' = {
  parent: logBlobService
  name: logContainerName
  properties: {
    publicAccess: 'None'
  }
}

// Task logs are kept taskLogRetentionDays, then deleted.
resource logLifecycle 'Microsoft.Storage/storageAccounts/managementPolicies@2024-01-01' = {
  parent: logAccount
  name: 'default'
  properties: {
    policy: {
      rules: [
        {
          name: 'delete-old-task-logs'
          enabled: true
          type: 'Lifecycle'
          definition: {
            filters: {
              blobTypes: [
                'blockBlob'
                'appendBlob'
              ]
              prefixMatch: [
                '${logContainerName}/'
              ]
            }
            actions: {
              baseBlob: {
                delete: {
                  daysAfterModificationGreaterThan: taskLogRetentionDays
                }
              }
            }
          }
        }
      ]
    }
  }
}

resource logWriter 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(logContainer.id, identity.id, blobDataContributorRoleId)
  scope: logContainer
  properties: {
    principalId: identity.properties.principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', blobDataContributorRoleId)
    description: 'Airflow writes task logs (scheduler) and reads them back (api-server).'
  }
}

resource logDiagnostics 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: 'to-${logAnalyticsWorkspaceName}'
  scope: logBlobService
  properties: {
    workspaceId: workspace.id
    logs: [
      { categoryGroup: 'audit', enabled: true }
    ]
    metrics: [
      { category: 'Transaction', enabled: true }
    ]
  }
}

// ------------------------------------------------------ metadata database

module postgres 'br/public:avm/res/db-for-postgre-sql/flexible-server:0.16.1' = {
  name: take('deploy-${serverName}', 64)
  params: {
    name: serverName
    location: location
    tags: tags
    skuName: postgresSkuName
    tier: 'GeneralPurpose'
    storageSizeGB: 32
    storageType: 'Premium_LRS'
    storageTier: 'P4'
    storageIops: 120
    autoGrow: 'Disabled'
    version: '17'
    availabilityZone: -1
    highAvailability: 'Disabled'
    // Creation-only. On: a regional outage shouldn't lose run history and
    // the audit log, and it costs only backup storage.
    geoRedundantBackup: 'Enabled'
    backupRetentionDays: 7
    administratorLogin: databaseLogin
    administratorLoginPassword: databasePassword
    // Airflow signs in with the password (D4: non-prod); Entra stays on with
    // Airflow's own identity as admin, for D4's revisit before prod.
    administrators: [
      {
        principalName: identity.name
        objectId: identity.properties.principalId
        principalType: 'ServicePrincipal'
        tenantId: tenant().tenantId
      }
    ]
    authConfig: {
      activeDirectoryAuth: 'Enabled'
      passwordAuth: 'Enabled'
      tenantId: tenant().tenantId
    }
    // No VNet: the apps reach it over its public endpoint, TLS required
    // (the server default). Only Azure-hosted clients get through the
    // firewall, and only with the password. GAPS.md: private access needs
    // an address range for a platform VNet, a network decision.
    publicNetworkAccess: 'Enabled'
    firewallRules: [
      {
        name: 'AllowAllAzureServicesAndResourcesWithinAzureIps'
        startIpAddress: '0.0.0.0'
        endIpAddress: '0.0.0.0'
      }
    ]
    enableAdvancedThreatProtection: true
    diagnosticSettings: [
      { workspaceResourceId: workspace.id }
    ]
    databases: [
      { name: databaseName, charset: 'UTF8', collation: 'en_US.utf8' }
    ]
  }
}

var serverFqdn = '${serverName}.postgres.database.azure.com'

resource databasePasswordSecret 'Microsoft.KeyVault/vaults/secrets@2023-07-01' = {
  parent: vault
  name: 'airflow-db-password'
  properties: {
    value: databasePassword
    contentType: 'Password of ${databaseLogin} on ${serverName}. Replaced on every deploy.'
  }
}

resource databaseConnSecret 'Microsoft.KeyVault/vaults/secrets@2023-07-01' = {
  parent: vault
  name: 'airflow-db-conn'
  properties: {
    // newGuid() is hex and hyphens: nothing to URL-encode.
    value: 'postgresql+psycopg2://${databaseLogin}:${databasePassword}@${serverFqdn}:5432/${databaseName}?sslmode=require'
    contentType: 'SQLAlchemy URI for Airflow\'s metadata database. Replaced on every deploy.'
  }
}

resource jwtSecretSecret 'Microsoft.KeyVault/vaults/secrets@2023-07-01' = {
  parent: vault
  name: 'airflow-jwt-secret'
  properties: {
    value: jwtSecret
    contentType: 'Airflow [api_auth] jwt_secret. Replaced on every deploy.'
  }
}

resource apiSecretKeySecret 'Microsoft.KeyVault/vaults/secrets@2023-07-01' = {
  parent: vault
  name: 'airflow-api-secret-key'
  properties: {
    value: apiSecretKey
    contentType: 'Airflow [api] secret_key. Replaced on every deploy.'
  }
}

// ------------------------------------------------------------ environment

module environment 'br/public:avm/res/app/managed-environment:0.16.0' = {
  name: 'deploy-${environmentName}'
  params: {
    name: environmentName
    location: location
    tags: tags
    internal: false
    zoneRedundant: false
    workloadProfiles: [
      {
        name: 'Consumption'
        workloadProfileType: 'Consumption'
      }
    ]
    peerAuthentication: {
      mtls: {
        enabled: false
      }
    }
    appLogsConfiguration: {
      destination: 'log-analytics'
      logAnalyticsWorkspaceResourceId: workspace.id
    }
    diagnosticSettings: [
      { workspaceResourceId: workspace.id }
    ]
    publicNetworkAccess: 'Enabled'
  }
}

var apiHost = '${apps.api}.${environment.outputs.defaultDomain}'

// Pike's files, written into AIRFLOW_HOME by each container before it starts.
var files = {
  'dags/pike_dags.py': loadTextContent('airflow/dags/pike_dags.py')
  'dags/dags.json': loadTextContent('airflow/dags/dags.json')
  'plugins/pike_aca.py': loadTextContent('airflow/plugins/pike_aca.py')
  'webserver_config.py': loadTextContent('airflow/webserver_config.py')
  'pike_roles.py': loadTextContent('airflow/pike_roles.py')
  'pike_bootstrap.py': loadTextContent('airflow/pike_bootstrap.py')
}
var writeFiles = 'python -c "import json,os,pathlib; h=pathlib.Path(os.environ[\'AIRFLOW_HOME\']); [((h/p).parent.mkdir(parents=True,exist_ok=True),(h/p).write_text(t)) for p,t in json.loads(os.environ[\'PIKE_AIRFLOW_FILES\']).items()]"'

var secrets = [
  { name: 'db-conn', keyVaultUrl: databaseConnSecret.properties.secretUri, identity: identity.id }
  { name: 'jwt-secret', keyVaultUrl: jwtSecretSecret.properties.secretUri, identity: identity.id }
  { name: 'api-secret-key', keyVaultUrl: apiSecretKeySecret.properties.secretUri, identity: identity.id }
]

var env = [
  { name: 'AIRFLOW__CORE__EXECUTOR', value: 'LocalExecutor' }
  { name: 'AIRFLOW__CORE__AUTH_MANAGER', value: 'airflow.providers.fab.auth_manager.fab_auth_manager.FabAuthManager' }
  { name: 'AIRFLOW__CORE__LOAD_EXAMPLES', value: 'False' }
  { name: 'AIRFLOW__CORE__EXECUTION_API_SERVER_URL', value: 'https://${apiHost}/execution/' }
  { name: 'AIRFLOW__API__BASE_URL', value: 'https://${apiHost}' }
  { name: 'AIRFLOW__API__EXPOSE_CONFIG', value: 'False' }
  { name: 'AIRFLOW__FAB__ENABLE_PROXY_FIX', value: 'True' }
  { name: 'AIRFLOW__FAB__COOKIE_SECURE', value: 'True' }
  // Container Apps' ingress ends TLS; uvicorn trusts its X-Forwarded-*
  // headers (api-server --proxy-headers) only from these. The ingress is
  // the only way in.
  { name: 'FORWARDED_ALLOW_IPS', value: '*' }
  { name: 'AIRFLOW__DATABASE__SQL_ALCHEMY_CONN', secretRef: 'db-conn' }
  { name: 'AIRFLOW__API_AUTH__JWT_SECRET', secretRef: 'jwt-secret' }
  { name: 'AIRFLOW__API__SECRET_KEY', secretRef: 'api-secret-key' }
  { name: 'AZURE_CLIENT_ID', value: identity.properties.clientId }
  // Task logs to blob (see "task logs" above). The connection has no key:
  // the provider's WasbHook then uses DefaultAzureCredential, which takes
  // Airflow's identity from AZURE_CLIENT_ID.
  { name: 'AIRFLOW__LOGGING__REMOTE_LOGGING', value: 'True' }
  { name: 'AIRFLOW__LOGGING__REMOTE_BASE_LOG_FOLDER', value: 'wasb://task-logs' }
  { name: 'AIRFLOW__LOGGING__REMOTE_LOG_CONN_ID', value: 'wasb_default' }
  { name: 'AIRFLOW__AZURE_REMOTE_LOGGING__REMOTE_WASB_LOG_CONTAINER', value: logContainerName }
  { name: 'AIRFLOW_CONN_WASB_DEFAULT', value: string({ conn_type: 'wasb', host: logAccount.properties.primaryEndpoints.blob }) }
  { name: 'PIKE_KEY_VAULT_URI', value: vault.properties.vaultUri }
  { name: 'PIKE_SSO_TENANT_ID', value: tenant().tenantId }
  { name: 'PIKE_SSO_CLIENT_ID', value: ssoClientId }
  { name: 'PIKE_AIRFLOW_DOMAINS', value: string(domains) }
  { name: 'PIKE_AIRFLOW_FILES', value: string(files) }
  // A new revision on every deploy, so each app picks up the secrets this
  // deploy replaced (the password above).
  { name: 'PIKE_SECRETS_VERSION', value: uniqueString(databasePassword, jwtSecret, apiSecretKey) }
]

var components = [
  { key: 'api', name: apps.api, component: 'api-server', cpu: '1.0', memory: '2Gi', ingress: true }
  { key: 'scheduler', name: apps.scheduler, component: 'scheduler', cpu: '1.0', memory: '2Gi', ingress: false }
  { key: 'dagProcessor', name: apps.dagProcessor, component: 'dag-processor', cpu: '0.5', memory: '1Gi', ingress: false }
]

resource containerApps 'Microsoft.App/containerApps@2026-01-01' = [for c in components: {
  name: c.name
  location: location
  tags: tags
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${identity.id}': {}
    }
  }
  dependsOn: [
    vaultReader
    postgres
  ]
  properties: {
    environmentId: environment.outputs.resourceId
    workloadProfileName: 'Consumption'
    configuration: {
      activeRevisionsMode: 'Single'
      // Azure's defaults, declared so what-if doesn't read them as removals.
      maxInactiveRevisions: 100
      secrets: secrets
      ingress: c.ingress ? {
        external: true
        targetPort: 8080
        exposedPort: 0
        transport: 'auto'
        allowInsecure: false
        traffic: [
          {
            latestRevision: true
            weight: 100
          }
        ]
      } : null
    }
    template: {
      containers: [
        {
          name: c.component
          image: airflowImage
          command: [
            'bash'
            '-c'
            '${writeFiles} && exec python "$AIRFLOW_HOME/pike_bootstrap.py" ${c.component}'
          ]
          env: env
          resources: {
            cpu: json(c.cpu)
            memory: c.memory
          }
          probes: c.ingress ? [
            {
              type: 'Liveness'
              httpGet: {
                path: '/api/v2/monitor/health'
                port: 8080
              }
              initialDelaySeconds: 60
              periodSeconds: 30
              failureThreshold: 5
            }
          ] : []
        }
      ]
      // One of each: LocalExecutor runs tasks inside the one scheduler.
      scale: {
        minReplicas: 1
        maxReplicas: 1
        cooldownPeriod: 300
        pollingInterval: 30
      }
    }
  }
}]

@description('The Airflow UI. Its Entra redirect URI is this plus /auth/oauth-authorized/azure.')
output airflowUrl string = 'https://${apiHost}'

@description('Principal ID of Airflow\'s identity: each job unit\'s airflowPrincipalId (Job Starter on its DAG jobs).')
output airflowPrincipalId string = identity.properties.principalId

@description('Client ID of Airflow\'s identity.')
output airflowClientId string = identity.properties.clientId

@description('The vault the Entra sign-in secret (airflow-sso-client-secret) is seeded in.')
output keyVaultName string = vault.name
