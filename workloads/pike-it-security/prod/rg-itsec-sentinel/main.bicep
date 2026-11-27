// workloads/pike-it-security/prod/rg-itsec-sentinel/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-itsec-sentinel' (d6d77122-e24c-4324-872c-ef9856238764), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (32); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   28  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//   2  microsoft.insights/actionGroups properties.logicAppReceivers
//   2  microsoft.insights/actionGroups properties.webhookReceivers
//
// Curated out of the export (1275 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   33  app-artifact: functions are deployed by the app's own pipeline. Covers deployment slots too -- a slot has its own functions child, and the export writes read-only fields on it
//   3  app-deployment-history: a record of a past deploy (Kudu), not configuration
//   130  app-insights-default: default smart-detection rules
//   861  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   200  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand
//   28  secret: secrets never belong in code; values are managed outside Git
//   20  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits
//
// MANUALLY excluded after this draft was scaffolded (docs/runbooks/credential-in-code-remediation.md,
// GAPS.md 2026-10-05 entry): a grep for embedded credentials (sig=, api-key,
// callbackUrl, password, connectionString, bearer tokens) over the raw export
// found live, non-expiring API keys embedded inside each resource's own
// `properties` (the Logic App workflow `definition`, readable the same way as
// a VM extension's `settings` -- a plain ARM GET, not `protectedSettings`).
// The curation script only strips a credential it recognizes as a named
// property (ci/units/lib/export-curation.jq's secret_properties); it has no
// rule for a credential embedded inside a Logic App's own workflow JSON, so
// these never passed through curation and were removed here by hand instead.
// Each one is excluded as a whole resource, not edited in place: the unit is
// mode: adoption, so partially declaring a resource without its embedded
// value would show up as adoption-drift and block the gate.
//   1  Microsoft.Logic/workflows 'Enrich-Incident-Alienvault-OTX': live AlienVault OTX threat-intel API key in an HTTP action's request headers (X-OTX-API-KEY)
//   2  Microsoft.Logic/workflows 'RedCanary_MarkAcknowledged', 'RedCanary_Remediated': the live RedCanary security-agent API key (X-Api-Key), shared by both playbooks
//   1  Microsoft.Web/customApis 'ProofpointTAP': short-lived (~24h) SAS-signed URLs (sig=) to Microsoft-managed blob storage holding the connector's swagger JSON, in properties.apiDefinitions.{modifiedSwaggerUrl,originalSwaggerUrl}
// The two surviving connections to the excluded 'ProofpointTAP' custom API
// (azuresentinel_ProofpointTAP_AddForensicsInfoToIncident references the
// built-in Sentinel connector, not ProofpointTAP, and is unaffected;
// proofpointtap_connection_ProofpointTAP_AddForensicsInfoToIncident's `api.id`
// was rewritten from the decompiled `ProofpointTAP.id` symbol to the
// equivalent literal `resourceId('Microsoft.Web/customApis', 'ProofpointTAP')`
// so it still resolves to the same, still-live resource) are kept: neither
// carries the secret itself.
// None of these four are rotated yet -- this only stops them from reaching
// Git. See the new GAPS.md entry for the rotation follow-up, same shape as
// the existing credential-in-code runbook entry.

resource azuv_itsec_syslog 'Microsoft.Compute/sshPublicKeys@2026-03-01' = {
  location: 'eastus'
  name: 'azuv-itsec-syslog'
  properties: {
    publicKey: 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIN6xw4U5g8t+V2jsoOcxMBmC9bewWNnQ2ThzNI3zL6zR generated-by-azure'
  }
}

resource Application_Insights_Smart_Detection 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'Application Insights Smart Detection'
  properties: {
    armRoleReceivers: [
      {
        name: 'Monitoring Contributor'
        roleId: '749f88d5-cbae-40b8-bcfc-e573ddc772fa'
        useCommonAlertSchema: true
      }
      {
        name: 'Monitoring Reader'
        roleId: '43d0d8ad-25c7-4714-9337-8ba259a9fe05'
        useCommonAlertSchema: true
      }
    ]
    automationRunbookReceivers: []
    azureAppPushReceivers: []
    azureFunctionReceivers: []
    emailReceivers: []
    enabled: true
    eventHubReceivers: []
    groupShortName: 'SmartDetect'
    itsmReceivers: []
    smsReceivers: []
    voiceReceivers: []
  }
}

resource IT_Security 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'IT Security'
  properties: {
    armRoleReceivers: []
    automationRunbookReceivers: []
    azureAppPushReceivers: []
    azureFunctionReceivers: []
    emailReceivers: [
      {
        emailAddress: 'mgallian@pike.com'
        name: 'Email0_-EmailAction-'
        useCommonAlertSchema: true
      }
    ]
    enabled: true
    eventHubReceivers: []
    groupShortName: 'IT Security'
    itsmReceivers: []
    smsReceivers: []
    voiceReceivers: []
  }
}

resource pikeofsusercreation 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'pikeofsusercreation'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'LogAnalytics'
    RetentionInDays: 90
    WorkspaceResourceId: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/DefaultResourceGroup-EUS/providers/Microsoft.OperationalInsights/workspaces/DefaultWorkspace-d6d77122-e24c-4324-872c-ef9856238764-EUS'
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource ASI_e61a64c6_7b79_402e_8674_d1d4180878bf 'Microsoft.Insights/dataCollectionEndpoints@2024-03-11' = {
  location: 'eastus'
  name: 'ASI-e61a64c6-7b79-402e-8674-d1d4180878bf'
  properties: {
    configurationAccess: {}
    immutableId: 'dce-479c871446714410bd839047295f41da'
    logsIngestion: {}
    networkAcls: {
      publicNetworkAccess: 'Enabled'
    }
  }
}

resource dce_boomi_sentinel 'Microsoft.Insights/dataCollectionEndpoints@2024-03-11' = {
  location: 'eastus'
  name: 'dce-boomi-sentinel'
  properties: {
    configurationAccess: {}
    immutableId: 'dce-810c8a7e4c884274afd1f036dfa3c1d7'
    logsIngestion: {}
    metricsIngestion: {}
    networkAcls: {
      publicNetworkAccess: 'Enabled'
    }
  }
}

resource DCE_CISA_KEV 'Microsoft.Insights/dataCollectionEndpoints@2024-03-11' = {
  location: 'eastus'
  name: 'DCE-CISA-KEV'
  properties: {
    configurationAccess: {}
    immutableId: 'dce-267ea88a6a6d4b11b98324710127c592'
    logsIngestion: {}
    metricsIngestion: {}
    networkAcls: {
      publicNetworkAccess: 'Enabled'
    }
  }
}

resource dce_func_itsec_tenable_dataconnector 'Microsoft.Insights/dataCollectionEndpoints@2024-03-11' = {
  kind: 'Linux'
  location: 'eastus'
  name: 'dce-func-itsec-tenable-dataconnector'
  properties: {
    configurationAccess: {}
    description: 'Data collection endpoint for ingestion api'
    immutableId: 'dce-4978f9012b9944a6872dd2bb6e3787b0'
    logsIngestion: {}
    metricsIngestion: {}
    networkAcls: {
      publicNetworkAccess: 'Enabled'
    }
  }
}

resource dce_pp_threatprotection_custom 'Microsoft.Insights/dataCollectionEndpoints@2024-03-11' = {
  location: 'eastus'
  name: 'dce-pp-threatprotection-custom'
  properties: {
    configurationAccess: {}
    immutableId: 'dce-e5aa6fde619a4ca885d1b4015abaa561'
    logsIngestion: {}
    metricsIngestion: {}
    networkAcls: {
      publicNetworkAccess: 'Enabled'
    }
  }
}

resource dce_redcanary_sentinel 'Microsoft.Insights/dataCollectionEndpoints@2024-03-11' = {
  location: 'eastus'
  name: 'dce-redcanary-sentinel'
  properties: {
    configurationAccess: {}
    immutableId: 'dce-16d0616b8f734b2ca4eb56e7cfbdf91f'
    logsIngestion: {}
    metricsIngestion: {}
    networkAcls: {
      publicNetworkAccess: 'Enabled'
    }
  }
}

resource dce_sentinelone_storyline_events 'Microsoft.Insights/dataCollectionEndpoints@2024-03-11' = {
  location: 'eastus'
  name: 'dce-sentinelone-storyline-events'
  properties: {
    configurationAccess: {}
    immutableId: 'dce-35d07fbd638943e68cf2fdb814ac3fe7'
    logsIngestion: {}
    metricsIngestion: {}
    networkAcls: {
      publicNetworkAccess: 'Enabled'
    }
  }
}

resource Microsoft_Sentinel_fcbeffbffafeffeedbeacf 'Microsoft.Insights/dataCollectionEndpoints@2024-03-11' = {
  location: 'eastus'
  name: 'Microsoft-Sentinel-fcbeffbffafeffeedbeacf'
  properties: {
    configurationAccess: {}
    immutableId: 'dce-c68cc101c056408ebb0a08d6fce753d5'
    logsIngestion: {}
    networkAcls: {
      publicNetworkAccess: 'Enabled'
    }
  }
  tags: {
    createdBy: 'Sentinel'
  }
}

resource kv_itsec_emailanalyzer 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'kv-itsec-emailanalyzer'
  properties: {
    accessPolicies: []
    enableRbacAuthorization: true
    enableSoftDelete: true
    enabledForDeployment: false
    enabledForDiskEncryption: false
    enabledForTemplateDeployment: false
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Allow'
      ipRules: [
        {
          value: '163.116.252.66/32'
        }
        {
          value: '20.62.210.48/32'
        }
        {
          value: '20.88.153.176/28'
        }
        {
          value: '20.88.153.192/27'
        }
        {
          value: '40.71.11.80/28'
        }
        {
          value: '40.71.15.160/27'
        }
        {
          value: '40.71.193.203/32'
        }
        {
          value: '40.71.249.139/32'
        }
        {
          value: '40.71.249.205/32'
        }
        {
          value: '40.114.40.132/32'
        }
        {
          value: '52.151.217.66/32'
        }
        {
          value: '52.151.217.109/32'
        }
        {
          value: '52.151.220.217/32'
        }
        {
          value: '52.151.221.119/32'
        }
        {
          value: '52.151.221.184/32'
        }
        {
          value: '104.41.132.180/32'
        }
        {
          value: '163.116.144.107/32'
        }
        {
          value: '163.116.252.40/32'
        }
        {
          value: '173.95.5.178/32'
        }
        {
          value: '70.61.212.242/32'
        }
        {
          value: '52.234.131.225/32'
        }
      ]
      virtualNetworkRules: []
    }
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    sku: {
      family: 'A'
      name: 'standard'
    }
    softDeleteRetentionInDays: 90
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://kv-itsec-emailanalyzer.vault.azure.net/'
  }
}

resource kv_itsec_ofsusercreation 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'kv-itsec-ofsusercreation'
  properties: {
    accessPolicies: [
      {
        objectId: '2d0946cf-a586-4f32-9f90-e06275d4eb86'
        permissions: {
          certificates: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'ManageContacts'
            'ManageIssuers'
            'GetIssuers'
            'ListIssuers'
            'SetIssuers'
            'DeleteIssuers'
          ]
          keys: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'GetRotationPolicy'
            'SetRotationPolicy'
            'Rotate'
          ]
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: 'b3863e97-d311-4a35-bd56-b34bb904ed05'
        permissions: {
          certificates: []
          keys: [
            'Get'
            'List'
            'Decrypt'
            'Verify'
            'Sign'
            'Encrypt'
            'Decrypt'
            'UnwrapKey'
            'WrapKey'
            'Verify'
            'Sign'
          ]
          secrets: [
            'Get'
            'List'
          ]
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: '4be1b57b-1af5-4d23-ba6a-c1e55f51c203'
        permissions: {
          certificates: []
          keys: []
          secrets: [
            'get'
          ]
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
    ]
    enableRbacAuthorization: false
    enableSoftDelete: true
    enabledForDeployment: false
    enabledForDiskEncryption: false
    enabledForTemplateDeployment: false
    networkAcls: {
      bypass: 'None'
      defaultAction: 'Allow'
      ipRules: []
      virtualNetworkRules: []
    }
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    sku: {
      family: 'A'
      name: 'standard'
    }
    softDeleteRetentionInDays: 90
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://kv-itsec-ofsusercreation.vault.azure.net/'
  }
}

resource kv_itsec_proofpointtrap 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'kv-itsec-proofpointtrap'
  properties: {
    accessPolicies: []
    enableRbacAuthorization: true
    enableSoftDelete: true
    enabledForDeployment: false
    enabledForDiskEncryption: false
    enabledForTemplateDeployment: false
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Allow'
      ipRules: [
        {
          value: '163.116.252.66/32'
        }
        {
          value: '20.62.210.48/32'
        }
        {
          value: '20.88.153.176/28'
        }
        {
          value: '20.88.153.192/27'
        }
        {
          value: '40.71.11.80/28'
        }
        {
          value: '40.71.15.160/27'
        }
        {
          value: '40.71.193.203/32'
        }
        {
          value: '40.71.249.139/32'
        }
        {
          value: '40.71.249.205/32'
        }
        {
          value: '40.114.40.132/32'
        }
        {
          value: '52.151.217.66/32'
        }
        {
          value: '52.151.217.109/32'
        }
        {
          value: '52.151.220.217/32'
        }
        {
          value: '52.151.221.119/32'
        }
        {
          value: '52.151.221.184/32'
        }
        {
          value: '104.41.132.180/32'
        }
        {
          value: '163.116.157.39/32'
        }
      ]
      virtualNetworkRules: []
    }
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    sku: {
      family: 'A'
      name: 'standard'
    }
    softDeleteRetentionInDays: 90
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://kv-itsec-proofpointtrap.vault.azure.net/'
  }
}

resource kv_itsec_redcanary 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'kv-itsec-redcanary'
  properties: {
    accessPolicies: []
    enableRbacAuthorization: true
    enableSoftDelete: true
    enabledForDeployment: false
    enabledForDiskEncryption: false
    enabledForTemplateDeployment: false
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Deny'
      ipRules: [
        {
          value: '163.116.137.198/32'
        }
      ]
      virtualNetworkRules: []
    }
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    sku: {
      family: 'A'
      name: 'standard'
    }
    softDeleteRetentionInDays: 90
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://kv-itsec-redcanary.vault.azure.net/'
  }
}

resource SentinelOneFunctionApps 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'SentinelOneFunctionApps'
  properties: {
    accessPolicies: []
    enableRbacAuthorization: true
    enableSoftDelete: true
    enabledForDeployment: false
    enabledForDiskEncryption: false
    enabledForTemplateDeployment: false
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Deny'
      ipRules: [
        {
          value: '20.62.210.48/32'
        }
        {
          value: '20.88.153.176/28'
        }
        {
          value: '20.88.153.192/27'
        }
        {
          value: '40.71.11.80/28'
        }
        {
          value: '40.71.15.160/27'
        }
        {
          value: '40.71.193.203/32'
        }
        {
          value: '40.71.249.139/32'
        }
        {
          value: '40.71.249.205/32'
        }
        {
          value: '40.114.40.132/32'
        }
        {
          value: '52.151.217.66/32'
        }
        {
          value: '52.151.217.109/32'
        }
        {
          value: '52.151.220.217/32'
        }
        {
          value: '52.151.221.119/32'
        }
        {
          value: '52.151.221.184/32'
        }
        {
          value: '104.41.132.180/32'
        }
        {
          value: '163.116.135.115/32'
        }
      ]
      virtualNetworkRules: []
    }
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    sku: {
      family: 'A'
      name: 'standard'
    }
    softDeleteRetentionInDays: 90
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://sentinelonefunctionapps.vault.azure.net/'
  }
}

resource itsec_testlogicapp 'Microsoft.Logic/workflows@2017-07-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'northcentralus'
  name: 'itsec-testlogicapp'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {}
      contentVersion: '1.0.0.0'
      outputs: {}
      parameters: {}
      triggers: {}
    }
    parameters: {}
    state: 'Enabled'
  }
}

resource azuv_itsec_syslog755_z1 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'azuv-itsec-syslog755_z1'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: true
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'azuv-itsec-syslog755_z1', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.240.10.4'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-itsec/subnets/syslog'
            resourceGroup: 'rg-itsec-infrastructure'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource impervawafkym5oiptlc5ki 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'impervawafkym5oiptlc5ki'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    encryption: {
      keySource: 'Microsoft.Storage'
      services: {
        blob: {
          enabled: true
          keyType: 'Account'
        }
        file: {
          enabled: true
          keyType: 'Account'
        }
      }
    }
    minimumTlsVersion: 'TLS1_0'
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource pikeofsstorage19615 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'pikeofsstorage19615'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    encryption: {
      keySource: 'Microsoft.Storage'
      services: {
        blob: {
          enabled: true
          keyType: 'Account'
        }
        file: {
          enabled: true
          keyType: 'Account'
        }
      }
    }
    minimumTlsVersion: 'TLS1_0'
    networkAcls: {
      bypass: 'None'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource ppointconn1kym5oiptlc5ki 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus2'
  name: 'ppointconn1kym5oiptlc5ki'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    encryption: {
      keySource: 'Microsoft.Storage'
      services: {
        blob: {
          enabled: true
          keyType: 'Account'
        }
        file: {
          enabled: true
          keyType: 'Account'
        }
      }
    }
    minimumTlsVersion: 'TLS1_0'
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource ppointconnkym5oiptlc5ki 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'ppointconnkym5oiptlc5ki'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    encryption: {
      keySource: 'Microsoft.Storage'
      services: {
        blob: {
          enabled: true
          keyType: 'Account'
        }
        file: {
          enabled: true
          keyType: 'Account'
        }
      }
    }
    minimumTlsVersion: 'TLS1_0'
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource proofpointkym5oiptlc5ki 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus2'
  name: 'proofpointkym5oiptlc5ki'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    encryption: {
      keySource: 'Microsoft.Storage'
      services: {
        blob: {
          enabled: true
          keyType: 'Account'
        }
        file: {
          enabled: true
          keyType: 'Account'
        }
      }
    }
    minimumTlsVersion: 'TLS1_0'
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource rgitsecsentinelb255 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'rgitsecsentinelb255'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    allowSharedKeyAccess: true
    defaultToOAuthAuthentication: true
    encryption: {
      keySource: 'Microsoft.Storage'
      services: {
        blob: {
          enabled: true
          keyType: 'Account'
        }
        file: {
          enabled: true
          keyType: 'Account'
        }
      }
    }
    minimumTlsVersion: 'TLS1_2'
    networkAcls: {
      bypass: 'None'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    publicNetworkAccess: 'Enabled'
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource safunctenablekym5oiptlc 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'safunctenablekym5oiptlc'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    encryption: {
      keySource: 'Microsoft.Storage'
      services: {
        blob: {
          enabled: true
          keyType: 'Account'
        }
        file: {
          enabled: true
          keyType: 'Account'
        }
      }
    }
    minimumTlsVersion: 'TLS1_2'
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource sonekym5oiptlc5ki 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'sonekym5oiptlc5ki'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    encryption: {
      keySource: 'Microsoft.Storage'
      services: {
        blob: {
          enabled: true
          keyType: 'Account'
        }
        file: {
          enabled: true
          keyType: 'Account'
        }
      }
    }
    minimumTlsVersion: 'TLS1_0'
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource storesocmailassets 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'storesocmailassets'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: true
    allowCrossTenantReplication: false
    allowSharedKeyAccess: true
    azureFilesIdentityBasedAuthentication: {
      directoryServiceOptions: 'None'
      smbOAuthSettings: {
        isSmbOAuthEnabled: false
      }
    }
    defaultToOAuthAuthentication: true
    dnsEndpointType: 'Standard'
    dualStackEndpointPreference: {
      publishIpv6Endpoint: false
    }
    encryption: {
      keySource: 'Microsoft.Storage'
      requireInfrastructureEncryption: false
      services: {
        blob: {
          enabled: true
          keyType: 'Account'
        }
        file: {
          enabled: true
          keyType: 'Account'
        }
      }
    }
    minimumTlsVersion: 'TLS1_2'
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    publicNetworkAccess: 'Enabled'
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource stphishinganalyzer 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'stphishinganalyzer'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    allowSharedKeyAccess: true
    defaultToOAuthAuthentication: false
    dnsEndpointType: 'Standard'
    dualStackEndpointPreference: {
      publishIpv6Endpoint: false
    }
    encryption: {
      keySource: 'Microsoft.Storage'
      requireInfrastructureEncryption: false
      services: {
        blob: {
          enabled: true
          keyType: 'Account'
        }
        file: {
          enabled: true
          keyType: 'Account'
        }
      }
    }
    minimumTlsVersion: 'TLS1_2'
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    publicNetworkAccess: 'Enabled'
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource azureloganalyticsdatacollector 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azureloganalyticsdatacollector'
  properties: {
    api: {
      brandColor: '#0072C6'
      description: 'Azure Log Analytics Data Collector will send data to any Azure Log Analytics workspace.'
      displayName: 'Azure Log Analytics Data Collector'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azureloganalyticsdatacollector/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azureloganalyticsdatacollector'
      name: 'azureloganalyticsdatacollector'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-03-24T18:19:13.3565145Z'
    createdTime: '2026-03-24T18:19:13.3565145Z'
    customParameterValues: {}
    displayName: 's1_storyline_events'
    nonSecretParameterValues: {
      username: 'e61a64c6-7b79-402e-8674-d1d4180878bf'
    }
    statuses: [
      {
        status: 'Connected'
      }
    ]
    testLinks: []
  }
}

resource azureloganalyticsdatacollector_2 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azureloganalyticsdatacollector-2'
  properties: {
    api: {
      brandColor: '#0072C6'
      description: 'Azure Log Analytics Data Collector will send data to any Azure Log Analytics workspace.'
      displayName: 'Azure Log Analytics Data Collector'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azureloganalyticsdatacollector/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azureloganalyticsdatacollector'
      name: 'azureloganalyticsdatacollector'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-08-18T13:33:19.9748514Z'
    createdTime: '2026-08-18T13:33:19.9748514Z'
    customParameterValues: {}
    displayName: 'Get-ProofpointTAPEvents'
    nonSecretParameterValues: {
      username: 'e61a64c6-7b79-402e-8674-d1d4180878bf'
    }
    statuses: [
      {
        status: 'Connected'
      }
    ]
    testLinks: []
  }
}

resource azureloganalyticsdatacollector_Get_ProofpointTAPEvents 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azureloganalyticsdatacollector-Get-ProofpointTAPEvents'
  properties: {
    api: {
      brandColor: '#0072C6'
      description: 'Azure Log Analytics Data Collector will send data to any Azure Log Analytics workspace.'
      displayName: 'Azure Log Analytics Data Collector'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azureloganalyticsdatacollector/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azureloganalyticsdatacollector'
      name: 'azureloganalyticsdatacollector'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-08-18T13:27:22.2335955Z'
    createdTime: '2026-08-18T13:27:22.2335955Z'
    customParameterValues: {}
    displayName: 'Proofpoint Tap Events'
    nonSecretParameterValues: {}
    statuses: [
      {
        error: {}
        status: 'Error'
        target: 'username'
      }
      {
        error: {}
        status: 'Error'
        target: 'password'
      }
    ]
    testLinks: []
  }
}

resource azuremonitorlogs 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azuremonitorlogs'
  properties: {
    api: {
      brandColor: '#0072C6'
      description: 'Use this connector to query your Azure Monitor Logs across Log Analytics workspace and Application Insights component, to list or visualize results.'
      displayName: 'Azure Monitor Logs'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1823/1.0.1823.4837/azuremonitorlogs/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuremonitorlogs'
      name: 'azuremonitorlogs'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-10-03T11:07:30.6087371Z'
    createdTime: '2026-08-10T19:11:38.4632131Z'
    customParameterValues: {}
    displayName: 'new_conn_7e050'
    statuses: [
      {
        status: 'Connected'
      }
    ]
    testLinks: []
  }
}

resource azuremonitorlogs_1 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azuremonitorlogs-1'
  properties: {
    api: {
      brandColor: '#0072C6'
      description: 'Use this connector to query your Azure Monitor Logs across Log Analytics workspace and Application Insights component, to list or visualize results.'
      displayName: 'Azure Monitor Logs'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1823/1.0.1823.4837/azuremonitorlogs/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuremonitorlogs'
      name: 'azuremonitorlogs'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-09-21T13:19:31.0955063Z'
    createdTime: '2026-09-21T13:19:31.0955063Z'
    customParameterValues: {}
    displayName: 'new_conn_d9cf0'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: []
  }
}

resource azuresentinel 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azuresentinel'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-01-04T13:17:23.6052205Z'
    createdTime: '2025-08-28T16:17:38.2245613Z'
    customParameterValues: {}
    displayName: 'mgallian@pike.com'
    nonSecretParameterValues: {
      'token:grantType': 'code'
      'token:tenantId': '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    }
    statuses: [
      {
        error: {}
        status: 'Error'
        target: 'token'
      }
    ]
    testLinks: []
  }
}

resource azuresentinel_1 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azuresentinel-1'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2025-06-23T19:04:12.0037007Z'
    createdTime: '2025-04-30T18:26:57.4239617Z'
    customParameterValues: {}
    displayName: 'mgallian@pike.com'
    nonSecretParameterValues: {
      'token:grantType': 'code'
      'token:tenantId': '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    }
    statuses: [
      {
        error: {}
        status: 'Error'
        target: 'token'
      }
    ]
    testLinks: []
  }
}

resource azuresentinel_2 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azuresentinel-2'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2025-07-15T06:41:25.3749339Z'
    createdTime: '2025-06-23T19:22:10.8726842Z'
    customParameterValues: {}
    displayName: 'mgallian@pike.com'
    nonSecretParameterValues: {
      'token:grantType': 'code'
      'token:tenantId': '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    }
    statuses: [
      {
        error: {}
        status: 'Error'
        target: 'token'
      }
    ]
    testLinks: []
  }
}

resource azuresentinel_3 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azuresentinel-3'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2025-08-10T07:23:08.857891Z'
    createdTime: '2025-07-15T16:36:50.265244Z'
    customParameterValues: {}
    displayName: 'mgallian@pike.com'
    nonSecretParameterValues: {
      'token:grantType': 'code'
      'token:tenantId': '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    }
    statuses: [
      {
        error: {}
        status: 'Error'
        target: 'token'
      }
    ]
    testLinks: []
  }
}

resource azuresentinel_4 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azuresentinel-4'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2025-10-06T20:42:14.7648782Z'
    createdTime: '2025-10-01T14:06:49.0209614Z'
    customParameterValues: {}
    displayName: 'Sentinel-Emails'
    nonSecretParameterValues: {
      'token:TenantId': '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      'token:clientId': '410a44eb-aeaa-40c0-bd46-6bafd467d6f7'
      'token:grantType': 'client_credentials'
    }
    statuses: [
      {
        error: {}
        status: 'Error'
        target: 'token'
      }
    ]
    testLinks: []
  }
}

resource azuresentinel_5 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azuresentinel-5'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-09-30T14:11:20.9737393Z'
    createdTime: '2025-10-01T14:23:11.2088044Z'
    customParameterValues: {}
    displayName: 'sentinel-alerts@pike.com'
    nonSecretParameterValues: {
      'token:grantType': 'code'
      'token:tenantId': '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    }
    statuses: [
      {
        status: 'Connected'
      }
    ]
    testLinks: []
  }
}

resource azuresentinel_6 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azuresentinel-6'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-09-30T19:26:45.8044261Z'
    createdTime: '2026-03-17T13:10:55.8525757Z'
    customParameterValues: {}
    displayName: 'mgallian@pike.com'
    nonSecretParameterValues: {
      'token:grantType': 'code'
      'token:tenantId': '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    }
    statuses: [
      {
        status: 'Connected'
      }
    ]
    testLinks: []
  }
}

resource azuresentinel_7 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'northcentralus'
  name: 'azuresentinel-7'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/northcentralus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-06-02T07:32:47.3920003Z'
    createdTime: '2026-06-02T07:32:47.3920003Z'
    customParameterValues: {}
    displayName: 'new_conn_ff464'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: []
  }
}

resource azuresentinel_8 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azuresentinel-8'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-07-08T20:06:46.3301494Z'
    createdTime: '2026-07-08T20:06:46.3301494Z'
    customParameterValues: {}
    displayName: 'new_conn_0c115'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: []
  }
}

resource azuresentinel_Enrich_Incident_Alienvault_OTX 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azuresentinel-Enrich-Incident-Alienvault-OTX'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-05-14T13:43:54.5927796Z'
    createdTime: '2026-05-11T13:30:22.4444219Z'
    customParameterValues: {}
    displayName: 'azuresentinel-Enrich-Incident-Alienvault-OTX'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: []
  }
}

resource azuresentinel_Get_S1_Storyline_Events 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azuresentinel-Get_S1_Storyline_Events'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-03-17T13:02:56.1009508Z'
    createdTime: '2026-03-17T13:02:56.1009508Z'
    customParameterValues: {}
    displayName: 'azuresentinel-Get_S1_Storyline_Events'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: []
  }
}

resource azuresentinel_proofpoint_email_analyzer 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azuresentinel-proofpoint_email_analyzer'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-05-22T13:09:39.79116Z'
    createdTime: '2026-05-22T13:09:39.79116Z'
    customParameterValues: {}
    displayName: 'azuresentinel-proofpoint_email_analyzer'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: []
  }
}

resource azuresentinel_Proofpoint_reported_email_enrichment 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azuresentinel-Proofpoint_reported_email_enrichment'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-04-15T17:56:11.917061Z'
    createdTime: '2026-04-15T17:56:11.917061Z'
    customParameterValues: {}
    displayName: 'azuresentinel-Proofpoint_reported_email_enrichment'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: []
  }
}

resource azuresentinel_proofpoint_trap_analysis 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azuresentinel-proofpoint_trap_analysis'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-05-19T19:08:36.5301339Z'
    createdTime: '2026-05-19T19:08:36.5301339Z'
    customParameterValues: {}
    displayName: 'azuresentinel-proofpoint_trap_analysis'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: []
  }
}

resource azuresentinel_proofpoint_trap_enrichment 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azuresentinel-proofpoint_trap_enrichment'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-04-16T12:26:32.4889052Z'
    createdTime: '2026-04-16T12:26:32.4889052Z'
    customParameterValues: {}
    displayName: 'azuresentinel-proofpoint_trap_enrichment'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: []
  }
}

resource azuresentinel_ProofpointTAP_AddForensicsInfoToIncident 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azuresentinel-ProofpointTAP-AddForensicsInfoToIncident'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-08-18T13:39:24.8110507Z'
    createdTime: '2026-08-18T13:39:24.8110507Z'
    customParameterValues: {}
    displayName: 'azuresentinel-ProofpointTAP-AddForensicsInfoToIncident'
    nonSecretParameterValues: {}
    statuses: [
      {
        error: {}
        status: 'Error'
        target: 'token'
      }
    ]
    testLinks: []
  }
}

resource azuresentinel_RedCanary_MarkAcknowledged 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azuresentinel-RedCanary_MarkAcknowledged'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-06-18T13:51:42.6839194Z'
    createdTime: '2026-06-18T13:51:42.6839194Z'
    customParameterValues: {}
    displayName: 'azuresentinel-RedCanary_MarkAcknowledged'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: []
  }
}

resource azuresentinel_RedCanary_Remediated 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azuresentinel-RedCanary_Remediated'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-06-18T13:58:51.1789976Z'
    createdTime: '2026-06-18T13:57:15.4064569Z'
    customParameterValues: {}
    displayName: 'azuresentinel-RedCanary_Remediated'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: []
  }
}

resource azuresentinel_S1_Connect_Device 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azuresentinel-S1_Connect_Device'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-01-08T20:53:20.9467534Z'
    createdTime: '2026-01-08T20:53:20.9467534Z'
    customParameterValues: {}
    displayName: 'azuresentinel-S1_Connect_Device'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: []
  }
}

resource azuresentinel_S1_Diconnect_Device 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azuresentinel-S1_Diconnect_Device'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-03-26T14:29:18.8383387Z'
    createdTime: '2026-03-26T14:29:18.8383387Z'
    customParameterValues: {}
    displayName: 'azuresentinel-S1_Diconnect_Device'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: []
  }
}

resource azuresentinel_S1_Query_Storyline 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azuresentinel-S1_Query_Storyline'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-03-04T20:50:03.8025941Z'
    createdTime: '2026-03-04T20:50:03.8025941Z'
    customParameterValues: {}
    displayName: 'azuresentinel-S1_Query_Storyline'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: []
  }
}

resource azuresentinel_Send_email_with_formatted_incident_report 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azuresentinel-Send-email-with-formatted-incident-report'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2025-04-01T15:24:22.6082013Z'
    createdTime: '2025-04-01T15:24:22.6082013Z'
    customParameterValues: {}
    displayName: 'Send-email-with-formatted-incident-report'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: []
  }
}

resource azuresentinel_SentinelOne_ReconnectDevice 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azuresentinel-SentinelOne_ReconnectDevice'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-01-06T21:26:29.0614362Z'
    createdTime: '2026-01-06T21:26:29.0614362Z'
    customParameterValues: {}
    displayName: 'azuresentinel-SentinelOne_ReconnectDevice'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: []
  }
}

resource azuresentinel_VirtualIPCreationAlert 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azuresentinel-VirtualIPCreationAlert'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2025-07-10T19:56:15.5596486Z'
    createdTime: '2025-07-10T19:56:15.5596486Z'
    customParameterValues: {}
    displayName: 'azuresentinel-VirtualIPCreationAlert'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: []
  }
}

resource keyvault 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'keyvault'
  properties: {
    api: {
      description: 'Azure Key Vault is a service to securely store and access secrets.'
      displayName: 'Azure Key Vault'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/keyvault/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/keyvault'
      name: 'keyvault'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-03-25T19:24:20.980084Z'
    createdTime: '2026-03-25T19:24:20.980084Z'
    customParameterValues: {}
    displayName: 'S1_Storyline_Events'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: []
  }
}

resource keyvault_1 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'keyvault-1'
  properties: {
    api: {
      description: 'Azure Key Vault is a service to securely store and access secrets.'
      displayName: 'Azure Key Vault'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/keyvault/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/keyvault'
      name: 'keyvault'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-03-25T19:39:52.2194217Z'
    createdTime: '2026-03-25T19:39:52.2194217Z'
    customParameterValues: {}
    displayName: 'S1_Connect_Device'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: []
  }
}

resource keyvault_2 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'keyvault-2'
  properties: {
    api: {
      description: 'Azure Key Vault is a service to securely store and access secrets.'
      displayName: 'Azure Key Vault'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/keyvault/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/keyvault'
      name: 'keyvault'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-04-13T11:41:54.2747521Z'
    createdTime: '2026-04-13T11:41:54.2747521Z'
    customParameterValues: {}
    displayName: 'proofpoint_trap_msg'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: []
  }
}

resource keyvault_3 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'keyvault-3'
  properties: {
    api: {
      description: 'Azure Key Vault is a service to securely store and access secrets.'
      displayName: 'Azure Key Vault'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/keyvault/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/keyvault'
      name: 'keyvault'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-05-26T19:56:25.4135129Z'
    createdTime: '2026-05-26T19:56:25.4135129Z'
    customParameterValues: {}
    displayName: 'kv-itsec-emailanalyzer'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: []
  }
}

resource keyvault_4 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'keyvault-4'
  properties: {
    api: {
      description: 'Azure Key Vault is a service to securely store and access secrets.'
      displayName: 'Azure Key Vault'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/keyvault/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/keyvault'
      name: 'keyvault'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-07-21T13:53:40.2435957Z'
    createdTime: '2026-07-21T13:53:40.2435957Z'
    customParameterValues: {}
    displayName: 'kv-itsec-ofsusercreation'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: []
  }
}

resource microsoftsentinel_Get_VirusTotalIPReport_EntityTrigger 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'microsoftsentinel-Get-VirusTotalIPReport-EntityTrigger'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-05-14T15:59:12.2309295Z'
    createdTime: '2026-05-14T15:59:12.2309295Z'
    customParameterValues: {}
    displayName: 'microsoftsentinel-Get-VirusTotalIPReport-EntityTrigger'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: []
  }
}

resource microsoftsentinel_Reset_EntraIDUserPassword_EntityTrigger 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'microsoftsentinel-Reset-EntraIDUserPassword-EntityTrigger'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2025-04-04T15:41:28.1107623Z'
    createdTime: '2025-04-04T15:41:28.1107623Z'
    customParameterValues: {}
    displayName: 'microsoftsentinel-Reset-EntraIDUserPassword-EntityTrigger'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: []
  }
}

resource MicrosoftSentinel_Revoke_EntraIDSignIn_Session_entityTrigger 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'MicrosoftSentinel-Revoke-EntraIDSignIn-Session-entityTrigger'
  properties: {
    api: {
      description: 'Cloud-native SIEM with a built-in AI so you can focus on what matters most'
      displayName: 'Microsoft Sentinel'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azuresentinel/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
      name: 'azuresentinel'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2025-03-28T16:09:34.1049216Z'
    createdTime: '2025-03-28T16:09:34.1049216Z'
    customParameterValues: {}
    displayName: 'MicrosoftSentinel-Revoke-EntraIDSignIn-Session-entityTrigger'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: []
  }
}

resource o365_Send_email_with_formatted_incident_report 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'o365-Send-email-with-formatted-incident-report'
  properties: {
    api: {
      brandColor: '#0078D4'
      description: 'Microsoft Office 365 is a cloud-based service that is designed to help meet your organization\'s needs for robust security, reliability, and user productivity.'
      displayName: 'Office 365 Outlook'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/office365/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/office365'
      name: 'office365'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2025-04-01T15:24:22.6253276Z'
    createdTime: '2025-04-01T15:24:22.6253276Z'
    customParameterValues: {}
    displayName: 'Send-email-with-formatted-incident-report'
    nonSecretParameterValues: {}
    statuses: [
      {
        error: {}
        status: 'Error'
        target: 'token'
      }
    ]
    testLinks: [
      {
        method: 'get'
        requestUri: 'https://management.azure.com:443/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/Microsoft.Web/connections/o365-Send-email-with-formatted-incident-report/extensions/proxy/testconnection?api-version=2016-06-01'
      }
    ]
  }
}

resource office365 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'office365'
  properties: {
    api: {
      brandColor: '#0078D4'
      description: 'Microsoft Office 365 is a cloud-based service that is designed to help meet your organization\'s needs for robust security, reliability, and user productivity.'
      displayName: 'Office 365 Outlook'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/office365/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/office365'
      name: 'office365'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2025-08-05T18:02:49.2187323Z'
    createdTime: '2025-07-15T16:37:11.5782481Z'
    customParameterValues: {}
    displayName: 'mgallian@pike.com'
    nonSecretParameterValues: {}
    statuses: [
      {
        error: {}
        status: 'Error'
        target: 'token'
      }
    ]
    testLinks: [
      {
        method: 'get'
        requestUri: 'https://management.azure.com:443/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/Microsoft.Web/connections/office365/extensions/proxy/testconnection?api-version=2016-06-01'
      }
    ]
  }
}

resource office365_1 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'office365-1'
  properties: {
    api: {
      brandColor: '#0078D4'
      description: 'Microsoft Office 365 is a cloud-based service that is designed to help meet your organization\'s needs for robust security, reliability, and user productivity.'
      displayName: 'Office 365 Outlook'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/office365/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/office365'
      name: 'office365'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-10-05T13:37:05.6210194Z'
    createdTime: '2025-04-01T15:25:13.6627233Z'
    customParameterValues: {}
    displayName: 'SKatta@pike.com'
    nonSecretParameterValues: {}
    statuses: [
      {
        status: 'Connected'
      }
    ]
    testLinks: [
      {
        method: 'get'
        requestUri: 'https://management.azure.com:443/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/Microsoft.Web/connections/office365-1/extensions/proxy/testconnection?api-version=2016-06-01'
      }
    ]
  }
}

resource office365_2 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'office365-2'
  properties: {
    api: {
      brandColor: '#0078D4'
      description: 'Microsoft Office 365 is a cloud-based service that is designed to help meet your organization\'s needs for robust security, reliability, and user productivity.'
      displayName: 'Office 365 Outlook'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/office365/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/office365'
      name: 'office365'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2025-05-16T15:17:38.1306343Z'
    createdTime: '2025-04-30T17:59:29.6585434Z'
    customParameterValues: {}
    displayName: 'mgallian@pike.com'
    nonSecretParameterValues: {}
    statuses: [
      {
        error: {}
        status: 'Error'
        target: 'token'
      }
    ]
    testLinks: [
      {
        method: 'get'
        requestUri: 'https://management.azure.com:443/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/Microsoft.Web/connections/office365-2/extensions/proxy/testconnection?api-version=2016-06-01'
      }
    ]
  }
}

resource office365_3 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'office365-3'
  properties: {
    api: {
      brandColor: '#0078D4'
      description: 'Microsoft Office 365 is a cloud-based service that is designed to help meet your organization\'s needs for robust security, reliability, and user productivity.'
      displayName: 'Office 365 Outlook'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/office365/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/office365'
      name: 'office365'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2025-07-15T16:14:41.1326691Z'
    createdTime: '2025-06-24T12:31:35.4626884Z'
    customParameterValues: {}
    displayName: 'mgallian@pike.com'
    nonSecretParameterValues: {}
    statuses: [
      {
        error: {}
        status: 'Error'
        target: 'token'
      }
    ]
    testLinks: [
      {
        method: 'get'
        requestUri: 'https://management.azure.com:443/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/Microsoft.Web/connections/office365-3/extensions/proxy/testconnection?api-version=2016-06-01'
      }
    ]
  }
}

resource office365_4 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'office365-4'
  properties: {
    api: {
      brandColor: '#0078D4'
      description: 'Microsoft Office 365 is a cloud-based service that is designed to help meet your organization\'s needs for robust security, reliability, and user productivity.'
      displayName: 'Office 365 Outlook'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/office365/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/office365'
      name: 'office365'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2025-09-03T08:26:49.0872825Z'
    createdTime: '2025-08-05T20:15:36.7840443Z'
    customParameterValues: {}
    displayName: 'mgallian@pike.com'
    nonSecretParameterValues: {}
    statuses: [
      {
        error: {}
        status: 'Error'
        target: 'token'
      }
    ]
    testLinks: [
      {
        method: 'get'
        requestUri: 'https://management.azure.com:443/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/Microsoft.Web/connections/office365-4/extensions/proxy/testconnection?api-version=2016-06-01'
      }
    ]
  }
}

resource office365_5 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'office365-5'
  properties: {
    api: {
      brandColor: '#0078D4'
      description: 'Microsoft Office 365 is a cloud-based service that is designed to help meet your organization\'s needs for robust security, reliability, and user productivity.'
      displayName: 'Office 365 Outlook'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/office365/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/office365'
      name: 'office365'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-01-02T10:44:54.4607554Z'
    createdTime: '2025-09-03T12:28:34.06001Z'
    customParameterValues: {}
    displayName: 'mgallian@pike.com'
    nonSecretParameterValues: {}
    statuses: [
      {
        error: {}
        status: 'Error'
        target: 'token'
      }
    ]
    testLinks: [
      {
        method: 'get'
        requestUri: 'https://management.azure.com:443/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/Microsoft.Web/connections/office365-5/extensions/proxy/testconnection?api-version=2016-06-01'
      }
    ]
  }
}

resource office365_6 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'office365-6'
  properties: {
    api: {
      brandColor: '#0078D4'
      description: 'Microsoft Office 365 is a cloud-based service that is designed to help meet your organization\'s needs for robust security, reliability, and user productivity.'
      displayName: 'Office 365 Outlook'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/office365/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/office365'
      name: 'office365'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-10-05T13:27:28.7299314Z'
    createdTime: '2025-10-01T14:25:43.4523901Z'
    customParameterValues: {}
    displayName: 'sentinel-alerts@pike.com'
    nonSecretParameterValues: {}
    statuses: [
      {
        status: 'Connected'
      }
    ]
    testLinks: [
      {
        method: 'get'
        requestUri: 'https://management.azure.com:443/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/Microsoft.Web/connections/office365-6/extensions/proxy/testconnection?api-version=2016-06-01'
      }
    ]
  }
}

resource office365_Reset_EntraIDUserPassword_EntityTrigger 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'office365-Reset-EntraIDUserPassword-EntityTrigger'
  properties: {
    api: {
      brandColor: '#0078D4'
      description: 'Microsoft Office 365 is a cloud-based service that is designed to help meet your organization\'s needs for robust security, reliability, and user productivity.'
      displayName: 'Office 365 Outlook'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/office365/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/office365'
      name: 'office365'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2025-04-04T15:41:28.1042354Z'
    createdTime: '2025-04-04T15:41:28.1042354Z'
    customParameterValues: {}
    displayName: 'office365-Reset-EntraIDUserPassword-EntityTrigger'
    nonSecretParameterValues: {}
    statuses: [
      {
        error: {}
        status: 'Error'
        target: 'token'
      }
    ]
    testLinks: [
      {
        method: 'get'
        requestUri: 'https://management.azure.com:443/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/Microsoft.Web/connections/office365-Reset-EntraIDUserPassword-EntityTrigger/extensions/proxy/testconnection?api-version=2016-06-01'
      }
    ]
  }
}

resource securitycopilot 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'northcentralus'
  name: 'securitycopilot'
  properties: {
    api: {
      brandColor: '#0072C6'
      description: 'A generative AI-powered assistant for daily operations in security and IT. AI-generated content may be incorrect. Check it for accuracy.'
      displayName: 'Microsoft Security Copilot'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1818/1.0.1818.4788/securitycopilot/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/northcentralus/managedApis/securitycopilot'
      name: 'securitycopilot'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-09-30T10:03:28.2080607Z'
    createdTime: '2026-09-24T09:56:54.1405077Z'
    customParameterValues: {}
    displayName: 'new_conn_08697'
    statuses: [
      {
        status: 'Connected'
      }
    ]
    testLinks: []
  }
}

resource securitycopilot_1 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'securitycopilot-1'
  properties: {
    api: {
      brandColor: '#0072C6'
      description: 'A generative AI-powered assistant for daily operations in security and IT. AI-generated content may be incorrect. Check it for accuracy.'
      displayName: 'Microsoft Security Copilot'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1818/1.0.1818.4788/securitycopilot/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/securitycopilot'
      name: 'securitycopilot'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-10-03T14:44:53.3327594Z'
    createdTime: '2026-09-23T14:26:32.1436742Z'
    customParameterValues: {}
    displayName: 'new_conn_c06ed'
    statuses: [
      {
        status: 'Connected'
      }
    ]
    testLinks: []
  }
}

resource virustotal_Get_VirusTotalIPReport_EntityTrigger 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'virustotal-Get-VirusTotalIPReport-EntityTrigger'
  properties: {
    api: {
      brandColor: '#c5d0da'
      description: 'Virus Total is an online service that analyzes suspicious files and URLs to detect types of malware and malicious content using antivirus engines and website scanners. It provides an API that allows users to access the information generated by VirusTotal.'
      displayName: 'Virus Total'
      iconUri: 'https://conn-afd-prod-endpoint-bmc9bqahasf3grgk.b01.azurefd.net/releases/v1.0.1732/1.0.1732.4070/virustotal/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/virustotal'
      name: 'virustotal'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-05-14T15:59:12.1141531Z'
    createdTime: '2026-05-14T15:59:12.1141531Z'
    customParameterValues: {}
    displayName: 'Virus Total'
    nonSecretParameterValues: {}
    statuses: [
      {
        error: {}
        status: 'Error'
        target: 'api_key'
      }
    ]
    testLinks: []
  }
}

resource ASP_rgitsecsentinel_9874 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'ASP-rgitsecsentinel-9874'
  properties: {
    asyncScalingEnabled: false
    elasticScaleEnabled: false
    hyperV: false
    isSpot: false
    isXenon: false
    maximumElasticWorkerCount: 1
    perSiteScaling: false
    reserved: true
    targetWorkerCount: 0
    targetWorkerSizeId: 0
    zoneRedundant: false
  }
  sku: {
    capacity: 0
    family: 'FC'
    name: 'FC1'
    size: 'FC1'
    tier: 'FlexConsumption'
  }
}

resource EastUSLinuxDynamicPlan 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'EastUSLinuxDynamicPlan'
  properties: {
    asyncScalingEnabled: false
    elasticScaleEnabled: false
    hyperV: false
    isSpot: false
    isXenon: false
    maximumElasticWorkerCount: 1
    perSiteScaling: false
    reserved: true
    targetWorkerCount: 0
    targetWorkerSizeId: 0
    zoneRedundant: false
  }
  sku: {
    capacity: 0
    family: 'Y'
    name: 'Y1'
    size: 'Y1'
    tier: 'Dynamic'
  }
}

resource fn_phishing_analyzer_flex_plan 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'fn-phishing-analyzer-flex-plan'
  properties: {
    asyncScalingEnabled: false
    elasticScaleEnabled: false
    hyperV: false
    isSpot: false
    isXenon: false
    maximumElasticWorkerCount: 1
    perSiteScaling: false
    reserved: true
    targetWorkerCount: 0
    targetWorkerSizeId: 0
    zoneRedundant: false
  }
  sku: {
    capacity: 0
    family: 'FC'
    name: 'FC1'
    size: 'FC1'
    tier: 'FlexConsumption'
  }
}

resource Microsoft_Compute_virtualMachines_azuv_itsec_syslog 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'azuv-itsec-syslog'
  properties: {
    additionalCapabilities: {
      hibernationEnabled: false
    }
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: azuv_itsec_syslog755_z1.id
          properties: {
            deleteOption: 'Delete'
          }
        }
      ]
    }
    osProfile: {
      adminUsername: 'azureuser'
      allowExtensionOperations: true
      computerName: 'azuv-itsec-syslog'
      linuxConfiguration: {
        disablePasswordAuthentication: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          patchMode: 'ImageDefault'
        }
        provisionVMAgent: true
        ssh: {
          publicKeys: [
            {
              keyData: 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIN6xw4U5g8t+V2jsoOcxMBmC9bewWNnQ2ThzNI3zL6zR generated-by-azure'
              path: '/home/azureuser/.ssh/authorized_keys'
            }
          ]
        }
      }
      requireGuestProvisionSignal: true
      secrets: []
    }
    securityProfile: {
      securityType: 'TrustedLaunch'
      uefiSettings: {
        secureBootEnabled: true
        vTpmEnabled: true
      }
    }
    storageProfile: {
      dataDisks: []
      diskControllerType: 'SCSI'
      imageReference: {
        offer: '0001-com-ubuntu-server-jammy'
        publisher: 'canonical'
        sku: '22_04-lts-gen2'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Delete'
        diskSizeGB: 30
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'azuv-itsec-syslog_OsDisk_1_e0202a4dc1304c509a26ff3db2bc27f9')
          storageAccountType: 'Premium_LRS'
        }
        name: 'azuv-itsec-syslog_OsDisk_1_e0202a4dc1304c509a26ff3db2bc27f9'
        osType: 'Linux'
      }
    }
  }
  zones: [
    '1'
  ]
}

resource fn_phishing_analyzer 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'fn-phishing-analyzer'
  properties: {
    Application_Type: 'web'
    Flow_Type: 'Redfield'
    IngestionMode: 'LogAnalytics'
    Request_Source: 'IbizaAIExtensionEnablementBlade'
    RetentionInDays: 90
    WorkspaceResourceId: law_itsec_sentinel.id
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource fn_phishing_analyzer_insights 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'fn-phishing-analyzer-insights'
  properties: {
    Application_Type: 'web'
    Flow_Type: 'Redfield'
    IngestionMode: 'LogAnalytics'
    Request_Source: 'IbizaAIExtensionEnablementBlade'
    RetentionInDays: 90
    WorkspaceResourceId: law_itsec_sentinel.id
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource func_cisa_kev 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'func-cisa-kev'
  properties: {
    Application_Type: 'web'
    DisableLocalAuth: false
    Flow_Type: 'Redfield'
    IngestionMode: 'LogAnalytics'
    Request_Source: 'IbizaWebAppExtensionCreate'
    RetentionInDays: 90
    WorkspaceResourceId: law_itsec_sentinel.id
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource func_itsec_tenable_dataconnectorkym5oiptlc5ki 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'func-itsec-tenable-dataconnectorkym5oiptlc5ki'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'LogAnalytics'
    RetentionInDays: 90
    WorkspaceResourceId: law_itsec_sentinel.id
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource microsoft_insights_components_impervawafkym5oiptlc5ki 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'impervawafkym5oiptlc5ki'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'LogAnalytics'
    RetentionInDays: 90
    WorkspaceResourceId: law_itsec_sentinel.id
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource microsoft_insights_components_ppointconn1kym5oiptlc5ki 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus2'
  name: 'ppointconn1kym5oiptlc5ki'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'LogAnalytics'
    RetentionInDays: 90
    WorkspaceResourceId: law_itsec_sentinel.id
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource microsoft_insights_components_ppointconnkym5oiptlc5ki 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'ppointconnkym5oiptlc5ki'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'LogAnalytics'
    RetentionInDays: 90
    WorkspaceResourceId: law_itsec_sentinel.id
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource microsoft_insights_components_proofpointkym5oiptlc5ki 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus2'
  name: 'proofpointkym5oiptlc5ki'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'LogAnalytics'
    RetentionInDays: 90
    WorkspaceResourceId: law_itsec_sentinel.id
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource microsoft_insights_components_sonekym5oiptlc5ki 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'sonekym5oiptlc5ki'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'LogAnalytics'
    RetentionInDays: 90
    WorkspaceResourceId: law_itsec_sentinel.id
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource dcr_sentinel_allsvrs 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  kind: 'Windows'
  location: 'eastus'
  name: 'dcr-sentinel-allsvrs'
  properties: {
    dataFlows: [
      {
        destinations: [
          'DataCollectionEvent'
        ]
        streams: [
          'Microsoft-SecurityEvent'
        ]
      }
    ]
    dataSources: {
      windowsEventLogs: [
        {
          name: 'eventLogsDataSource'
          streams: [
            'Microsoft-SecurityEvent'
          ]
          xPathQueries: [
            'Security!*[System[(EventID=4733 or EventID=4734 or EventID=4720 or EventID=4722 or EventID=4723 or EventID=4724 or EventID=4725 or EventID=4726 or EventID=4692 or EventID=4688 or EventID=4689 or EventID=4704 or EventID=4705 or EventID=4706)]]'
            'Security!*[System[(EventID=4740 or EventID=4634 or EventID=4624 or EventID=4625 or EventID=6272 or EventID=6273 or EventID=6274 or EventID=6275 or EventID=4647 or EventID=4649 or EventID=4778 or EventID=4779 or EventID=4672 or EventID=5140 or EventID=4719 or EventID=4739 or EventID=4907 or EventID=5152)]]'
            'Security!*[System[(EventID=5153 or EventID=5154 or EventID=5155 or EventID=4673 or EventID=4674 or EventID=4960 or EventID=4961 or EventID=4962 or EventID=5024 or EventID=5025 or EventID=5027 or EventID=5028 or EventID=4608 or EventID=4609 or EventID=4610 or EventID=5038 or EventID=5056 or EventID=5057 or EventID=5061)]]'
            'Security!*[System[(EventID=4648 or EventID=4780 or EventID=4781 or EventID=4782 or EventID=4727 or EventID=4728 or EventID=4729 or EventID=4730 or EventID=4731 or EventID=4732 or EventID=4663)]]'
            'Security!*[System[(EventID=4735 or EventID=4736 or EventID=4737 or EventID=4738 or EventID=5139 or EventID=5141 or EventID=4770 or EventID=4670)]]'
            'Security!*[System[(EventID=4768 or EventID=4769 or EventID=4741 or EventID=4742 or EventID=4743 or EventID=4754 or EventID=4755 or EventID=4756 or EventID=4757 or EventID=4758 or EventID=4764 or EventID=4794 or EventID=5376 or EventID=5377 or EventID=4662 or EventID=5136 or EventID=5137 or EventID=5138 or EventID=4771)]]'
            'Security!*[System[(EventID=4776 or EventID=4964 or EventID=4611 or EventID=4717 or EventID=4902 or EventID=4906 or EventID=4956 or EventID=4713 or EventID=5154 or EventID=4656 or EventID=4697 or EventID=4698 or EventID=4699 or EventID=4700 or EventID=7045 or EventID=1102 or EventID=4614 or EventID=7627 or EventID=5156 or EventID=5158)]]'
            'Security!*[System[(EventID=4693 or EventID=4694 or EventID=4695)]]'
          ]
        }
      ]
    }
    destinations: {
      logAnalytics: [
        {
          name: 'DataCollectionEvent'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
  }
  tags: {
    createdBy: 'Sentinel'
  }
  dependsOn: []
}

resource dcr_sentinel_AzureADPasswordProtection 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'dcr-sentinel-AzureADPasswordProtection'
  properties: {
    dataFlows: [
      {
        destinations: [
          'la--1775872822'
        ]
        outputStream: 'Microsoft-Event'
        streams: [
          'Microsoft-Event'
        ]
        transformKql: 'source'
      }
    ]
    dataSources: {
      windowsEventLogs: [
        {
          name: 'eventLogsDataSource'
          streams: [
            'Microsoft-Event'
          ]
          xPathQueries: [
            'Microsoft-AzureADPasswordProtection-DCAgent/Admin!*'
          ]
        }
      ]
    }
    destinations: {
      logAnalytics: [
        {
          name: 'la--1775872822'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
  }
  dependsOn: []
}

resource dcr_sentinel_fileshare 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  kind: 'Windows'
  location: 'eastus'
  name: 'dcr-sentinel-fileshare'
  properties: {
    dataFlows: [
      {
        destinations: [
          'DataCollectionEvent'
        ]
        streams: [
          'Microsoft-SecurityEvent'
        ]
      }
    ]
    dataSources: {
      windowsEventLogs: [
        {
          name: 'eventLogsDataSource'
          streams: [
            'Microsoft-SecurityEvent'
          ]
          xPathQueries: [
            'Security!*[System[(EventID=5145)]]'
          ]
        }
      ]
    }
    destinations: {
      logAnalytics: [
        {
          name: 'DataCollectionEvent'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
  }
  tags: {
    createdBy: 'Sentinel'
  }
  dependsOn: []
}

resource dcr_sentinel_fileshareaccess 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'dcr-sentinel-fileshareaccess'
  properties: {
    dataFlows: [
      {
        destinations: [
          'la--1775872822'
        ]
        outputStream: 'Microsoft-Event'
        streams: [
          'Microsoft-Event'
        ]
        transformKql: 'source'
      }
    ]
    dataSources: {
      windowsEventLogs: [
        {
          name: 'eventLogsDataSource'
          streams: [
            'Microsoft-Event'
          ]
          xPathQueries: [
            'Security!*[System[(EventID=5145)]]'
          ]
        }
      ]
    }
    destinations: {
      logAnalytics: [
        {
          name: 'la--1775872822'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
  }
  dependsOn: []
}

resource dcr_sentinel_forticef 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  kind: 'Linux'
  location: 'eastus'
  name: 'dcr-sentinel-forticef'
  properties: {
    dataFlows: [
      {
        destinations: [
          'DataCollectionEvent'
        ]
        streams: [
          'Microsoft-CommonSecurityLog'
        ]
      }
    ]
    dataSources: {
      syslog: [
        {
          facilityNames: [
            'local4'
            'local7'
            'syslog'
            'user'
          ]
          logLevels: [
            'Info'
            'Notice'
            'Warning'
            'Error'
            'Critical'
            'Alert'
            'Emergency'
          ]
          name: 'sysLogsDataSource-1039681476'
          streams: [
            'Microsoft-CommonSecurityLog'
          ]
        }
        {
          facilityNames: [
            'nopri'
          ]
          logLevels: [
            'Emergency'
          ]
          name: 'sysLogsDataSource-1697966155'
          streams: [
            'Microsoft-CommonSecurityLog'
          ]
        }
      ]
    }
    destinations: {
      logAnalytics: [
        {
          name: 'DataCollectionEvent'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
  }
  tags: {
    createdBy: 'Sentinel'
  }
  dependsOn: []
}

resource dcr_sentinel_powershelllogs 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  kind: 'Windows'
  location: 'eastus'
  name: 'dcr-sentinel-powershelllogs'
  properties: {
    dataFlows: [
      {
        destinations: [
          'la--1775872822'
        ]
        outputStream: 'Microsoft-Event'
        streams: [
          'Microsoft-Event'
        ]
        transformKql: 'source'
      }
    ]
    dataSources: {
      windowsEventLogs: [
        {
          name: 'eventLogsDataSource'
          streams: [
            'Microsoft-Event'
          ]
          xPathQueries: [
            'Windows PowerShell!*[System[(EventID=400)]]  '
            'Microsoft-Windows-PowerShell/Operational!*[System[(EventID=4103 or EventID=4104)]]'
          ]
        }
      ]
    }
    destinations: {
      logAnalytics: [
        {
          name: 'la--1775872822'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
    streamDeclarations: {}
  }
  dependsOn: []
}

resource dcr_sentinel_securityevents 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  kind: 'Windows'
  location: 'eastus'
  name: 'dcr-sentinel-securityevents'
  properties: {
    dataFlows: [
      {
        destinations: [
          'DataCollectionEvent'
        ]
        streams: [
          'Microsoft-SecurityEvent'
        ]
      }
    ]
    dataSources: {
      windowsEventLogs: [
        {
          name: 'eventLogsDataSource'
          streams: [
            'Microsoft-SecurityEvent'
          ]
          xPathQueries: [
            'Security!*[System[(EventID=X)]]'
          ]
        }
      ]
    }
    destinations: {
      logAnalytics: [
        {
          name: 'DataCollectionEvent'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
  }
  tags: {
    createdBy: 'Sentinel'
  }
  dependsOn: []
}

resource dcr_sentinel_smb 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'dcr-sentinel-smb'
  properties: {
    dataFlows: [
      {
        destinations: [
          'la--1775872822'
        ]
        outputStream: 'Microsoft-Event'
        streams: [
          'Microsoft-Event'
        ]
        transformKql: 'source'
      }
    ]
    dataSources: {
      windowsEventLogs: [
        {
          name: 'eventLogsDataSource'
          streams: [
            'Microsoft-Event'
          ]
          xPathQueries: [
            'Microsoft-Windows-SMBServer/Audit!*'
          ]
        }
      ]
    }
    destinations: {
      logAnalytics: [
        {
          name: 'la--1775872822'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
  }
  dependsOn: []
}

resource dcr_sentinel_sysmon 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  kind: 'Windows'
  location: 'eastus'
  name: 'dcr-sentinel-sysmon'
  properties: {
    dataFlows: [
      {
        destinations: [
          'la--1775872822'
        ]
        outputStream: 'Microsoft-Event'
        streams: [
          'Microsoft-Event'
        ]
        transformKql: 'source'
      }
    ]
    dataSources: {
      windowsEventLogs: [
        {
          name: 'eventLogsDataSource'
          streams: [
            'Microsoft-Event'
          ]
          xPathQueries: [
            'Microsoft-Windows-Sysmon/Operational!*'
          ]
        }
      ]
    }
    destinations: {
      logAnalytics: [
        {
          name: 'la--1775872822'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
    streamDeclarations: {}
  }
  dependsOn: []
}

resource dcr_sql_windows_logs_sentinel 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  kind: 'Windows'
  location: 'eastus'
  name: 'dcr-sql-windows-logs-sentinel'
  properties: {
    dataFlows: [
      {
        destinations: [
          'la--1775872822'
        ]
        outputStream: 'Microsoft-Event'
        streams: [
          'Microsoft-Event'
        ]
        transformKql: 'source'
      }
    ]
    dataSources: {
      windowsEventLogs: [
        {
          name: 'eventLogsDataSource'
          streams: [
            'Microsoft-Event'
          ]
          xPathQueries: [
            'Application!*[System[(EventID=33205 or EventID=18456 or EventID=18454 or EventID=18487)]]'
          ]
        }
      ]
    }
    destinations: {
      logAnalytics: [
        {
          name: 'la--1775872822'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
  }
  dependsOn: []
}

resource dcr_winevent_ldap 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  kind: 'Windows'
  location: 'eastus'
  name: 'dcr-winevent-ldap'
  properties: {
    dataFlows: [
      {
        destinations: [
          'la--1775872822'
        ]
        outputStream: 'Microsoft-Event'
        streams: [
          'Microsoft-Event'
        ]
        transformKql: 'source'
      }
    ]
    dataSources: {
      windowsEventLogs: [
        {
          name: 'eventLogsDataSource'
          streams: [
            'Microsoft-Event'
          ]
          xPathQueries: [
            'Microsoft-Windows-ActiveDirectory_DomainService!*[(EventID=2886 or EventID=2887 or EventID=2888 or EventID=2889)]'
            'ActiveDirectory_DomainService!*[(EventID=2886 or EventID=2887 or EventID=2888 or EventID=2889)]'
            'Directory Service!*[System[(EventID=2886 or EventID=2887 or EventID=2888 or EventID=2889)]]'
          ]
        }
      ]
    }
    destinations: {
      logAnalytics: [
        {
          name: 'la--1775872822'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
    streamDeclarations: {}
  }
  dependsOn: []
}

resource DefaultWorkSpaceRule 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  kind: 'WorkspaceTransforms'
  location: 'eastus'
  name: 'DefaultWorkSpaceRule'
  properties: {
    dataFlows: [
      {
        destinations: [
          'e61a64c67b79402e8674d1d4180878bf'
        ]
        streams: [
          'Microsoft-Table-AADNonInteractiveUserSignInLogs'
        ]
        transformKql: 'source\n| project-away ConditionalAccessPolicies\n'
      }
    ]
    dataSources: {}
    destinations: {
      logAnalytics: [
        {
          name: 'e61a64c67b79402e8674d1d4180878bf'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
  }
  dependsOn: []
}

resource _0a1919bb_fd8a_4298_b3f7_ce5f50c3d016 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: '0a1919bb-fd8a-4298-b3f7-ce5f50c3d016'
  properties: {
    category: 'sentinel'
    displayName: 'User Entity Investigation Dashboard'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'User Entity Investigation Dashboard'
    'used by': 'security team'
  }
}

resource _0e7f9149_3161_4920_9f5e_ed4942e26cd9 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: '0e7f9149-3161-4920-9f5e-ed4942e26cd9'
  properties: {
    category: 'sentinel'
    displayName: 'FortiGate - law-itsec-sentinel'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    tags: [
      'FortigateWorkbook'
    ]
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'FortiGate - law-itsec-sentinel'
  }
}

resource _0e82a606_2524_446e_8671_caf68c48300d 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: '0e82a606-2524-446e-8671-caf68c48300d'
  properties: {
    category: 'sentinel'
    displayName: 'Admin Sign-Ins'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'Admin Sign-Ins'
  }
}

resource _10a2e81b_3998_4fbd_90bc_50bda8d648c8 'microsoft.insights/workbooks@2023-06-01' = {
  kind: 'shared'
  location: 'eastus'
  name: '10a2e81b-3998-4fbd-90bc-50bda8d648c8'
  properties: {
    category: 'sentinel'
    displayName: 'Proofpoint TAP - law-itsec-sentinel'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    tags: [
      'ProofPointTAPWorkbook'
    ]
    version: '1.0'
  }
  tags: {
    'hidden-title': 'Proofpoint TAP - law-itsec-sentinel'
  }
}

resource _15ea48e3_bd2f_4bde_a021_678acd4dbff8 'microsoft.insights/workbooks@2023-06-01' = {
  kind: 'shared'
  location: 'eastus'
  name: '15ea48e3-bd2f-4bde-a021-678acd4dbff8'
  properties: {
    category: 'sentinel'
    displayName: 'Data Collection Rule Toolkit - law-itsec-sentinel'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    tags: [
      'DataCollectionRuleToolkit'
    ]
    version: '1.0'
  }
  tags: {
    'hidden-title': 'Data Collection Rule Toolkit - law-itsec-sentinel'
  }
}

resource _19033a17_09e2_4769_ac60_285d2c1cbcd4 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: '19033a17-09e2-4769-ac60-285d2c1cbcd4'
  properties: {
    category: 'sentinel'
    displayName: 'Security Operations Efficiency - law-itsec-sentinel'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    tags: [
      'SecurityOperationsEfficiency'
    ]
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'Security Operations Efficiency - law-itsec-sentinel'
  }
}

resource _22df5dbd_0669_4fa6_9031_67bc743050e1 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: '22df5dbd-0669-4fa6-9031-67bc743050e1'
  properties: {
    category: 'sentinel'
    displayName: 'Incident Details'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'Incident Details'
  }
}

resource _35e6f690_1f92_4a83_8faa_4bd1858e9041 'microsoft.insights/workbooks@2023-06-01' = {
  kind: 'shared'
  location: 'eastus'
  name: '35e6f690-1f92-4a83-8faa-4bd1858e9041'
  properties: {
    category: 'sentinel'
    displayName: 'Proofpoint On-Demand Email Security - law-itsec-sentinel'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    tags: [
      'ProofpointPODWorkbook'
    ]
    version: '1.0'
  }
  tags: {
    'hidden-title': 'Proofpoint On-Demand Email Security - law-itsec-sentinel'
  }
}

resource _3e90a922_2ea3_4747_8909_1e1dc58e76d9 'microsoft.insights/workbooks@2023-06-01' = {
  kind: 'shared'
  location: 'eastus'
  name: '3e90a922-2ea3-4747-8909-1e1dc58e76d9'
  properties: {
    category: 'sentinel'
    displayName: 'SharePoint & OneDrive - law-itsec-sentinel'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    tags: [
      'SharePointAndOneDriveWorkbook'
    ]
    version: '1.0'
  }
  tags: {
    'hidden-title': 'SharePoint & OneDrive - law-itsec-sentinel'
  }
}

resource _44445e5c_2f21_4f7e_b92f_12ebdda04315 'microsoft.insights/workbooks@2023-06-01' = {
  kind: 'shared'
  location: 'eastus'
  name: '44445e5c-2f21-4f7e-b92f-12ebdda04315'
  properties: {
    category: 'sentinel'
    displayName: 'Visualizations Demo - law-itsec-sentinel'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    tags: [
      'VisualizationDemo'
    ]
    version: '1.0'
  }
  tags: {
    'hidden-title': 'Visualizations Demo - law-itsec-sentinel'
  }
}

resource _4cc584d5_2fa0_4c66_b51f_ccf21dc398f9 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: '4cc584d5-2fa0-4c66-b51f-ccf21dc398f9'
  properties: {
    category: 'sentinel'
    displayName: 'Exchange Online - law-itsec-sentinel'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    tags: [
      'ExchangeOnlineWorkbook'
    ]
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'Exchange Online - law-itsec-sentinel'
  }
}

resource _5fa2dade_fedc_47d7_a5ee_8bdc56dd005a 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: '5fa2dade-fedc-47d7-a5ee-8bdc56dd005a'
  properties: {
    category: 'sentinel'
    displayName: 'Netskope Workbook'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'Netskope Workbook'
  }
}

resource _6054880d_f90e_4119_a9e4_c3da50df1cb1 'microsoft.insights/workbooks@2023-06-01' = {
  kind: 'shared'
  location: 'eastus'
  name: '6054880d-f90e-4119-a9e4-c3da50df1cb1'
  properties: {
    category: 'sentinel'
    displayName: 'Microsoft Entra ID Audit logs - law-itsec-sentinel'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    tags: [
      'AzureActiveDirectoryAuditLogsWorkbook'
    ]
    version: '1.0'
  }
  tags: {
    'hidden-title': 'Microsoft Entra ID Audit logs - law-itsec-sentinel'
  }
}

resource _6083ff1d_fd6f_4697_8129_f0f3f4878064 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: '6083ff1d-fd6f-4697-8129-f0f3f4878064'
  properties: {
    category: 'sentinel'
    displayName: 'Data Connector Health Monitoring_Draft'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'Data Connector Health Monitoring_Draft'
  }
}

resource _6a72d4b3_7321_4cb4_8be9_d813c1f68048 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: '6a72d4b3-7321-4cb4-8be9-d813c1f68048'
  properties: {
    category: 'sentinel'
    displayName: 'Intro to KQL'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'Intro to KQL'
  }
}

resource _6b5952e7_8572_432c_8674_90d8511f602c 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: '6b5952e7-8572-432c-8674-90d8511f602c'
  properties: {
    category: 'sentinel'
    displayName: 'RedCanary Health Check'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'RedCanary Health Check'
  }
}

resource _6b5952e7_8572_432c_8674_90d8511f6169 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: '6b5952e7-8572-432c-8674-90d8511f6169'
  properties: {
    category: 'sentinel'
    displayName: 'Conditional Access Policies'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'Conditional Access Policies'
  }
}

resource _6b5952e7_8572_432c_8674_90d8511f61fa 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: '6b5952e7-8572-432c-8674-90d8511f61fa'
  properties: {
    category: 'sentinel'
    displayName: 'AnalyticsEfficiency'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'AnalyticsEfficiency'
  }
}

resource _6d1dd0dc_6b68_4b2e_bd38_210f8591dd17 'microsoft.insights/workbooks@2023-06-01' = {
  kind: 'shared'
  location: 'eastus'
  name: '6d1dd0dc-6b68-4b2e-bd38-210f8591dd17'
  properties: {
    category: 'sentinel'
    displayName: 'Workspace Usage Report - law-itsec-sentinel'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    tags: [
      'WorkspaceUsage'
    ]
    version: '1.0'
  }
  tags: {
    'hidden-title': 'Workspace Usage Report - law-itsec-sentinel'
  }
}

resource _6f837d4c_7b2f_4581_9681_8f5809d7aa8d 'microsoft.insights/workbooks@2023-06-01' = {
  kind: 'shared'
  location: 'eastus'
  name: '6f837d4c-7b2f-4581-9681-8f5809d7aa8d'
  properties: {
    category: 'sentinel'
    displayName: 'User And Entity Behavior Analytics - law-itsec-sentinel'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    tags: [
      'UserEntityBehaviorAnalyticsWorkbook'
    ]
    version: '1.0'
  }
  tags: {
    'hidden-title': 'User And Entity Behavior Analytics - law-itsec-sentinel'
  }
}

resource _71323770_a146_45c2_b635_d6a4f984cd43 'microsoft.insights/workbooks@2023-06-01' = {
  kind: 'shared'
  location: 'eastus'
  name: '71323770-a146-45c2-b635-d6a4f984cd43'
  properties: {
    category: 'sentinel'
    displayName: 'Sentinel Costs - law-itsec-sentinel'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    tags: [
      'SentinelCosts'
    ]
    version: '1.0'
  }
  tags: {
    'hidden-title': 'Sentinel Costs - law-itsec-sentinel'
  }
}

resource _75a6c142_29d4_466c_8469_c727e0b21a03 'microsoft.insights/workbooks@2023-06-01' = {
  kind: 'shared'
  location: 'eastus'
  name: '75a6c142-29d4-466c-8469-c727e0b21a03'
  properties: {
    category: 'sentinel'
    displayName: 'Identity & Access - law-itsec-sentinel'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    tags: [
      'IdentityAndAccessWorkbook'
    ]
    version: '1.0'
  }
  tags: {
    'hidden-title': 'Identity & Access - law-itsec-sentinel'
  }
}

resource _8477cfa8_c8a4_4844_9232_7f58e882d5e3 'microsoft.insights/workbooks@2023-06-01' = {
  kind: 'shared'
  location: 'eastus'
  name: '8477cfa8-c8a4-4844-9232-7f58e882d5e3'
  properties: {
    category: 'sentinel'
    displayName: 'Microsoft Entra ID Sign-in logs - law-itsec-sentinel'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    tags: [
      'AzureActiveDirectorySigninLogsWorkbook'
    ]
    version: '1.0'
  }
  tags: {
    'hidden-title': 'Microsoft Entra ID Sign-in logs - law-itsec-sentinel'
  }
}

resource _8696a4bf_2c35_40dc_ad71_6794d316e014 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: '8696a4bf-2c35-40dc-ad71-6794d316e014'
  properties: {
    category: 'sentinel'
    displayName: 'Fortinet Configuration Change Monitoring'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'Fortinet Configuration Change Monitoring'
  }
}

resource _8c3f801d_77e6_4a4d_9870_7618f0a0b10f 'microsoft.insights/workbooks@2023-06-01' = {
  kind: 'shared'
  location: 'eastus'
  name: '8c3f801d-77e6-4a4d-9870-7618f0a0b10f'
  properties: {
    category: 'sentinel'
    displayName: 'Azure Activity - law-itsec-sentinel'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    tags: [
      'AzureActivityWorkbook'
    ]
    version: '1.0'
  }
  tags: {
    'hidden-title': 'Azure Activity - law-itsec-sentinel'
  }
}

resource _940c5351_2544_4599_9fd6_85bd191c3cfe 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: '940c5351-2544-4599-9fd6-85bd191c3cfe'
  properties: {
    category: 'sentinel'
    displayName: 'Microsoft Sentinel Cost - law-itsec-sentinel'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    tags: [
      'AzureSentinelCost'
    ]
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'Microsoft Sentinel Cost - law-itsec-sentinel'
  }
}

resource _95e65d81_9041_4b0a_ac20_32d5ca8ef055 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: '95e65d81-9041-4b0a-ac20-32d5ca8ef055'
  properties: {
    category: 'sentinel'
    displayName: 'Advanced KQL'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'Advanced KQL'
  }
}

resource _9c973370_72fc_4417_bcef_fef480b3413d 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: '9c973370-72fc-4417-bcef-fef480b3413d'
  properties: {
    category: 'sentinel'
    displayName: 'Tenable Vulnerability Management'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'Tenable Vulnerability Management'
  }
}

resource a006a48f_4b02_405c_9af6_ddfd86731bd7 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: 'a006a48f-4b02-405c-9af6-ddfd86731bd7'
  properties: {
    category: 'sentinel'
    displayName: 'Office 365 - law-itsec-sentinel'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    tags: [
      'Office365Workbook'
    ]
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'Office 365 - law-itsec-sentinel'
  }
}

resource b2236162_8517_408e_ab88_329f186f601c 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: 'b2236162-8517-408e-ab88-329f186f601c'
  properties: {
    category: 'sentinel'
    displayName: 'Sentinel One'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'Sentinel One'
  }
}

resource b9a2f61f_6033_4709_a5d9_d3336179e016 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: 'b9a2f61f-6033-4709-a5d9-d3336179e016'
  properties: {
    category: 'sentinel'
    displayName: 'Imperva DDoS Monitoring Dashboard'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'Imperva DDoS Monitoring Dashboard'
  }
}

resource ba6b5f6c_8c11_40ad_8a16_8c9113e8b048 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: 'ba6b5f6c-8c11-40ad-8a16-8c9113e8b048'
  properties: {
    category: 'sentinel'
    displayName: 'SOC Metrics'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'SOC Metrics'
  }
}

resource bd1c796a_2269_4d4f_9ccd_a0564588a052 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: 'bd1c796a-2269-4d4f-9ccd-a0564588a052'
  properties: {
    category: 'sentinel'
    displayName: 'Fortinet'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'Fortinet'
  }
}

resource c6ea0aa4_bae7_46cf_a0e6_7fbd0c440080 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: 'c6ea0aa4-bae7-46cf-a0e6-7fbd0c440080'
  properties: {
    category: 'sentinel'
    displayName: 'UEBA Workbook (Risky User Highlights)'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'UEBA Workbook (Risky User Highlights)'
  }
}

resource ea4a23cb_0f06_4436_8cd8_202ae1c0f023 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: 'ea4a23cb-0f06-4436-8cd8-202ae1c0f023'
  properties: {
    category: 'sentinel'
    displayName: 'EDW Monitoring'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'EDW Monitoring'
  }
}

resource ed17cd7c_85d3_4731_b3db_27efd9340227 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: 'ed17cd7c-85d3-4731-b3db-27efd9340227'
  properties: {
    category: 'sentinel'
    displayName: 'Microsoft Sentinel Optimization Workbook - law-itsec-sentinel'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    tags: [
      'OptimizationWorkbook'
    ]
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'Microsoft Sentinel Optimization Workbook - law-itsec-sentinel'
  }
}

resource f8b16e07_4870_444a_bdbc_1156f38cc0eb 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: 'f8b16e07-4870-444a-bdbc-1156f38cc0eb'
  properties: {
    category: 'sentinel'
    displayName: 'Boomi'
    serializedData: null
    sourceId: law_itsec_sentinel.id
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'Boomi'
  }
}

resource Get_ProofpointTAPEvents 'Microsoft.Logic/workflows@2017-07-01' = {
  location: 'eastus'
  name: 'Get-ProofpointTAPEvents'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        HTTP: {
          inputs: {
            authentication: {
              password: '@parameters(\'ProofPointPasswordPB\')'
              type: 'Basic'
              username: '2d2dce40-ab05-6288-3c7c-8e82de3d1296'
            }
            method: 'GET'
            uri: 'https://tap-api-v2.proofpoint.com/v2/siem/clicks/blocked?format=json&sinceSeconds=3600'
          }
          runAfter: {}
          type: 'Http'
        }
        Parse_JSON: {
          inputs: {
            content: '@body(\'HTTP\')'
            schema: {
              properties: {
                clicksBlocked: {
                  items: {
                    properties: {
                      campaignId: {
                        type: 'string'
                      }
                      classification: {
                        type: 'string'
                      }
                      clickIP: {
                        type: 'string'
                      }
                      clickTime: {
                        type: 'string'
                      }
                      messageID: {
                        type: 'string'
                      }
                      recipient: {
                        type: 'string'
                      }
                      sender: {
                        type: 'string'
                      }
                      senderIP: {
                        type: 'string'
                      }
                      threatID: {
                        type: 'string'
                      }
                      threatTime: {
                        type: 'string'
                      }
                      threatURL: {
                        type: 'string'
                      }
                      url: {
                        type: 'string'
                      }
                      userAgent: {
                        type: 'string'
                      }
                    }
                    required: [
                      'campaignId'
                      'classification'
                      'clickIP'
                      'clickTime'
                      'messageID'
                      'recipient'
                      'sender'
                      'senderIP'
                      'threatID'
                      'threatTime'
                      'threatURL'
                      'url'
                      'userAgent'
                    ]
                    type: 'object'
                  }
                  type: 'array'
                }
                queryEndTime: {
                  type: 'string'
                }
              }
              type: 'object'
            }
          }
          runAfter: {
            HTTP: [
              'Succeeded'
            ]
          }
          type: 'ParseJson'
        }
        clicksBlocked: {
          actions: {
            Send_Data: {
              inputs: {
                body: '@{items(\'clicksBlocked\')}'
                headers: {
                  'Log-Type': 'ProofPointData'
                }
                host: {
                  connection: {
                    name: '@parameters(\'$connections\')[\'azureloganalyticsdatacollector-2\'][\'connectionId\']'
                  }
                }
                method: 'post'
                path: '/api/logs'
              }
              type: 'ApiConnection'
            }
          }
          foreach: '@body(\'Parse_JSON\')?[\'clicksBlocked\']'
          runAfter: {
            Parse_JSON: [
              'Succeeded'
            ]
          }
          type: 'Foreach'
        }
      }
      contentVersion: '1.0.0.0'
      metadata: {
        notes: {}
      }
      parameters: {
        '$connections': {
          defaultValue: {}
          type: 'Object'
        }
        ProofPointPasswordPB: {
          type: 'SecureString'
        }
      }
      triggers: {
        Recurrence: {
          evaluatedRecurrence: {
            frequency: 'Hour'
            interval: 1
          }
          recurrence: {
            frequency: 'Hour'
            interval: 1
          }
          type: 'Recurrence'
        }
      }
    }
    parameters: {
      '$connections': {
        value: {
          'azureloganalyticsdatacollector-2': {
            connectionId: azureloganalyticsdatacollector_2.id
            connectionName: 'azureloganalyticsdatacollector-2'
            connectionProperties: {}
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azureloganalyticsdatacollector'
          }
        }
      }
      ProofPointPasswordPB: {}
    }
    state: 'Enabled'
  }
  tags: {
    LogicAppsCategory: 'security'
    'hidden-SentinelWorkspaceId': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/microsoft.OperationalInsights/Workspaces/law-itsec-sentinel'
  }
}

resource invoke_promptbook_update_comments 'Microsoft.Logic/workflows@2017-07-01' = {
  location: 'eastus'
  name: 'invoke_promptbook_update_comments'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        Run_a_Security_Copilot_promptbook: {
          inputs: {
            body: {
              PromptbookId: 'Microsoft Sentinel incident investigation'
              PromptbookInputs: {
                SENTINEL_INCIDENT_ID: '14137'
              }
            }
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'securitycopilot\'][\'connectionId\']'
              }
            }
            method: 'post'
            path: '/run-promptbook'
          }
          runAfter: {}
          type: 'ApiConnection'
        }
      }
      contentVersion: '1.0.0.0'
      outputs: {}
      parameters: {
        '$connections': {
          defaultValue: {}
          type: 'Object'
        }
      }
      triggers: {
        When_an_HTTP_request_is_received: {
          kind: 'Http'
          type: 'Request'
        }
      }
    }
    parameters: {
      '$connections': {
        value: {
          securitycopilot: {
            connectionId: securitycopilot_1.id
            connectionName: 'securitycopilot-1'
            connectionProperties: {}
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/securitycopilot'
          }
        }
      }
    }
    state: 'Enabled'
  }
}

resource pikeofsuserdev 'Microsoft.Logic/workflows@2017-07-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'pikeofsuserdev'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        Catch_B2B: {
          actions: {
            B2B_Error_Jira_API: {
              inputs: {
                body: {
                  detail: '@first(body(\'Filter_B2B_Failed\'))?[\'outputs\']?[\'body\']?[\'detail\']'
                  failedProcess: '@first(body(\'Filter_B2B_Failed\'))?[\'name\']'
                  issue: '@triggerBody()?[\'issueKey\']'
                  statusCode: '@first(body(\'Filter_B2B_Failed\'))?[\'outputs\']?[\'statusCode\']'
                }
                headers: {
                  'Content-Type': 'application/json'
                  'X-Automation-Webhook-Token': '@{body(\'Get_Jira-Webhook-Token\')?[\'value\']}'
                }
                method: 'POST'
                uri: '@variables(\'Jira Webhook URL\')'
              }
              runAfter: {
                Filter_B2B_Failed: [
                  'Succeeded'
                ]
              }
              runtimeConfiguration: {
                contentTransfer: {
                  transferMode: 'Chunked'
                }
              }
              type: 'Http'
            }
            B2B_Error_Jira_API_Body: {
              inputs: '@body(\'B2B_Error_Jira_API\')'
              runAfter: {
                B2B_Error_Jira_API: [
                  'Succeeded'
                ]
              }
              type: 'Compose'
            }
            Compose_B2B_Errors: {
              inputs: '@result(\'Try_B2B\')'
              type: 'Compose'
            }
            Filter_B2B_Failed: {
              inputs: {
                from: '@outputs(\'Compose_B2B_Errors\')'
                where: '@or(\n  equals(item()?[\'status\'], \'Failed\'),\n  equals(item()?[\'status\'], \'Skipped\')\n)'
              }
              runAfter: {
                Compose_B2B_Errors: [
                  'Succeeded'
                ]
              }
              type: 'Query'
            }
          }
          runAfter: {
            Try_B2B: [
              'TimedOut'
              'Failed'
            ]
          }
          type: 'Scope'
        }
        Catch_OFS: {
          actions: {
            OFS_Error_Jira_API: {
              inputs: {
                body: {
                  detail: 'test'
                  failedProcess: 'test'
                  issue: '@triggerBody()?[\'issueKey\']'
                  statusCode: 'test'
                }
                headers: {
                  'Content-Type': 'application/json'
                  'X-Automation-Webhook-Token': '@{body(\'Get_Jira-Webhook-Token\')?[\'value\']}'
                }
                method: 'POST'
                uri: '@variables(\'Jira Webhook URL\')'
              }
              runtimeConfiguration: {
                contentTransfer: {
                  transferMode: 'Chunked'
                }
              }
              type: 'Http'
            }
            OFS_Error_Jira_API_Body: {
              inputs: '@body(\'OFS_Error_Jira_API\')'
              runAfter: {
                OFS_Error_Jira_API: [
                  'Succeeded'
                ]
              }
              type: 'Compose'
            }
          }
          runAfter: {
            Try_OFS: [
              'Failed'
              'TimedOut'
            ]
          }
          type: 'Scope'
        }
        Catch_OFS_GET: {
          actions: {
            Set_OFS_Method_PUT: {
              inputs: {
                name: 'OFS Method'
                value: 'PUT'
              }
              type: 'SetVariable'
            }
          }
          runAfter: {
            Try_OFS_GET: [
              'TimedOut'
              'Failed'
            ]
          }
          type: 'Scope'
        }
        'Get_Jira-Webhook-Token': {
          inputs: {
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'keyvault-1\'][\'connectionId\']'
              }
            }
            method: 'get'
            path: '/secrets/@{encodeURIComponent(\'Jira-Webhook-Token\')}/value'
          }
          runAfter: {
            Initialize_API_Variables: [
              'Succeeded'
            ]
          }
          runtimeConfiguration: {
            secureData: {
              properties: [
                'inputs'
                'outputs'
              ]
            }
          }
          type: 'ApiConnection'
        }
        'Get_OFS-API-Prod': {
          inputs: {
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'keyvault-1\'][\'connectionId\']'
              }
            }
            method: 'get'
            path: '/secrets/@{encodeURIComponent(\'OFS-API-Prod\')}/value'
          }
          runAfter: {
            'Get_OFS-API-UAT': [
              'Succeeded'
            ]
          }
          runtimeConfiguration: {
            secureData: {
              properties: [
                'inputs'
                'outputs'
              ]
            }
          }
          type: 'ApiConnection'
        }
        'Get_OFS-API-UAT': {
          inputs: {
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'keyvault-1\'][\'connectionId\']'
              }
            }
            method: 'get'
            path: '/secrets/@{encodeURIComponent(\'OFS-API-UAT\')}/value'
          }
          runAfter: {
            Validate_Request: [
              'Succeeded'
            ]
          }
          runtimeConfiguration: {
            secureData: {
              properties: [
                'inputs'
                'outputs'
              ]
            }
          }
          type: 'ApiConnection'
        }
        Initialize_API_Variables: {
          inputs: {
            variables: [
              {
                name: 'B2B Prod URL'
                type: 'string'
                value: 'https://edyo.fa.us2.oraclecloud.com/crmRestApi/resources/latest/EmployeeMaster_c?q=EmployeeNumber_c='
              }
              {
                name: 'OFS UAT Resources URL'
                type: 'string'
                value: 'https://edyo3.test.fs.ocs.oraclecloud.com/rest/ofscCore/v1/resources/'
              }
              {
                name: 'OFS UAT User URL'
                type: 'string'
                value: 'https://edyo3.test.fs.ocs.oraclecloud.com/rest/ofscCore/v1/users/'
              }
              {
                name: 'OFS Prod Resources URL'
                type: 'string'
                value: 'https://edyo.fs.ocs.oraclecloud.com/rest/ofscCore/v1/resources/'
              }
              {
                name: 'OFS Prod User URL'
                type: 'string'
                value: 'https://edyo.fs.ocs.oraclecloud.com/rest/ofscCore/v1/users/'
              }
              {
                name: 'B2B Data'
                type: 'object'
              }
              {
                name: 'B2B Prod Username'
                type: 'string'
                value: 'OFS_API_Prod1@pike.com'
              }
              {
                name: 'OFS UAT Username'
                type: 'string'
                value: 'it_support@edyo3.test'
              }
              {
                name: 'OFS Prod Username'
                type: 'string'
                value: 'it_support@edyo'
              }
              {
                name: 'OFS Method'
                type: 'string'
              }
              {
                name: 'Jira Webhook URL'
                type: 'string'
                value: 'https://api-private.atlassian.com/automation/webhooks/jira/a/2756d0d9-d578-449c-a761-9eb481a0b86c/019f676e-8fae-775f-b3fc-8d1347e545ca'
              }
              {
                name: 'OFS Base URL'
                type: 'string'
              }
            ]
          }
          runAfter: {
            Response: [
              'Succeeded'
            ]
          }
          type: 'InitializeVariable'
        }
        Initialize_B2B_Variables: {
          inputs: {
            variables: [
              {
                name: 'EmployeeNumber'
                type: 'string'
              }
              {
                name: 'EmployeeName'
                type: 'string'
              }
              {
                name: 'Email'
                type: 'string'
              }
              {
                name: 'PhoneNumber'
                type: 'string'
              }
              {
                name: 'BusinessUnit'
                type: 'string'
              }
              {
                name: 'Department'
                type: 'string'
              }
              {
                name: 'Division'
                type: 'string'
              }
              {
                name: 'LegalEmployer'
                type: 'string'
              }
              {
                name: 'ManagerEmployeeNumber'
                type: 'string'
              }
              {
                name: 'ManagerName'
                type: 'string'
              }
              {
                name: 'ManagerEmail'
                type: 'string'
              }
              {
                name: 'PersonID'
                type: 'string'
              }
            ]
          }
          runAfter: {
            'Get_OFS-API-Prod': [
              'Succeeded'
            ]
          }
          type: 'InitializeVariable'
        }
        Initialize_OFS_Resource_Variables: {
          inputs: {
            variables: [
              {
                name: 'resourceId'
                type: 'string'
              }
              {
                name: 'parentResourceId'
                type: 'string'
              }
              {
                name: 'resourceType'
                type: 'string'
              }
              {
                name: 'resourceName'
                type: 'string'
              }
              {
                name: 'resourceEmail'
                type: 'string'
              }
              {
                name: 'resourcePhone'
                type: 'string'
              }
              {
                name: 'resourceBusinessUnit'
                type: 'string'
              }
              {
                name: 'resourceDepartment'
                type: 'string'
              }
              {
                name: 'resourceDivision'
                type: 'string'
              }
              {
                name: 'resourceLegalEmployer'
                type: 'string'
              }
              {
                name: 'resourceManagerEmployeeNumber'
                type: 'string'
              }
              {
                name: 'resourceManagerName'
                type: 'string'
              }
              {
                name: 'resourceManagerEmail'
                type: 'string'
              }
              {
                name: 'HCM_Person_Id'
                type: 'string'
              }
              {
                name: 'language'
                type: 'string'
                value: 'en'
              }
              {
                name: 'languageISO'
                type: 'string'
                value: 'en-US'
              }
              {
                name: 'timeZone'
                type: 'string'
              }
              {
                name: 'timeZoneIANA'
                type: 'string'
              }
              {
                name: 'dateFormat'
                type: 'string'
                value: 'mm/dd/yy'
              }
              {
                name: 'timeFormat'
                type: 'string'
                value: '12-hour'
              }
            ]
          }
          runAfter: {
            Try_B2B: [
              'Succeeded'
            ]
          }
          type: 'InitializeVariable'
        }
        OFS_Environment: {
          cases: {
            Production: {
              actions: {}
              case: 'Production'
            }
            UAT: {
              actions: {}
              case: 'UAT'
            }
          }
          default: {
            actions: {}
          }
          expression: '@triggerBody()?[\'ofsEnvironment\']'
          runAfter: {
            Initialize_OFS_Resource_Variables: [
              'Succeeded'
            ]
          }
          type: 'Switch'
        }
        Response: {
          inputs: {
            body: {
              message: '@{triggerBody()?[\'issueKey\']} - Recieved'
            }
            statusCode: 200
          }
          kind: 'Http'
          runAfter: {}
          type: 'Response'
        }
        Try_B2B: {
          actions: {
            B2B_Prod_API: {
              inputs: {
                authentication: {
                  password: '@{body(\'Get_B2B-API-Prod\')?[\'value\']}'
                  type: 'Basic'
                  username: 'OFS_API_Prod1@pike.com'
                }
                headers: {
                  'Content-Type': 'application/json'
                }
                method: 'GET'
                uri: '@{variables(\'B2B Prod URL\')}@{triggerBody()?[\'employeeId\']}'
              }
              runAfter: {
                'Get_B2B-API-Prod': [
                  'Succeeded'
                ]
              }
              runtimeConfiguration: {
                contentTransfer: {
                  transferMode: 'Chunked'
                }
              }
              type: 'Http'
            }
            'Get_B2B-API-Prod': {
              inputs: {
                host: {
                  connection: {
                    name: '@parameters(\'$connections\')[\'keyvault-1\'][\'connectionId\']'
                  }
                }
                method: 'get'
                path: '/secrets/@{encodeURIComponent(\'B2B-API-Prod\')}/value'
              }
              runtimeConfiguration: {
                secureData: {
                  properties: [
                    'inputs'
                    'outputs'
                  ]
                }
              }
              type: 'ApiConnection'
            }
            Parse_B2B_Prod_Response: {
              inputs: {
                content: '@body(\'B2B_Prod_API\')'
                schema: {
                  properties: {
                    items: {
                      items: {
                        properties: {
                          BusinessUnit_c: {
                            type: 'string'
                          }
                          Department_c: {
                            type: 'string'
                          }
                          Division_c: {
                            type: 'string'
                          }
                          Email_c: {
                            type: 'string'
                          }
                          EmployeeName_c: {
                            type: 'string'
                          }
                          EmployeeNumber_c: {
                            type: 'string'
                          }
                          LegalEmployer_c: {
                            type: 'string'
                          }
                          ManagerEmail_c: {
                            type: 'string'
                          }
                          ManagerEmployeeNumber_c: {
                            type: 'string'
                          }
                          ManagerName_c: {
                            type: 'string'
                          }
                          PersonID_c: {
                            type: 'string'
                          }
                          PhoneNumber_c: {
                            type: 'string'
                          }
                        }
                        required: [
                          'BusinessUnit_c'
                          'Department_c'
                          'Division_c'
                          'Email_c'
                          'EmployeeName_c'
                          'EmployeeNumber_c'
                          'LegalEmployer_c'
                          'ManagerEmail_c'
                          'ManagerEmployeeNumber_c'
                          'ManagerName_c'
                          'PersonID_c'
                          'PhoneNumber_c'
                        ]
                        type: 'object'
                      }
                      type: 'array'
                    }
                  }
                  type: 'object'
                }
              }
              runAfter: {
                B2B_Prod_API: [
                  'Succeeded'
                ]
              }
              type: 'ParseJson'
            }
            Set_B2B_Prod_Data: {
              inputs: {
                name: 'B2B Data'
                value: '@body(\'Parse_B2B_Prod_Response\')?[\'items\']?[0]'
              }
              runAfter: {
                Set_B2B_Variables: [
                  'Succeeded'
                ]
              }
              type: 'SetVariable'
            }
            Set_B2B_Variables: {
              actions: {
                Set_BusinessUnit: {
                  inputs: {
                    name: 'BusinessUnit'
                    value: '@body(\'Parse_B2B_Prod_Response\')?[\'items\']?[0]?[\'BusinessUnit_c\']'
                  }
                  runAfter: {
                    Set_PhoneNumber: [
                      'Succeeded'
                    ]
                  }
                  type: 'SetVariable'
                }
                Set_Department: {
                  inputs: {
                    name: 'Department'
                    value: '@body(\'Parse_B2B_Prod_Response\')?[\'items\']?[0]?[\'Department_c\']'
                  }
                  runAfter: {
                    Set_BusinessUnit: [
                      'Succeeded'
                    ]
                  }
                  type: 'SetVariable'
                }
                Set_Division: {
                  inputs: {
                    name: 'Division'
                    value: '@body(\'Parse_B2B_Prod_Response\')?[\'items\']?[0]?[\'Division_c\']'
                  }
                  runAfter: {
                    Set_Department: [
                      'Succeeded'
                    ]
                  }
                  type: 'SetVariable'
                }
                Set_Email: {
                  inputs: {
                    name: 'Email'
                    value: '@toLower(body(\'Parse_B2B_Prod_Response\')?[\'items\']?[0]?[\'Email_c\'])'
                  }
                  runAfter: {
                    Set_EmployeeName: [
                      'Succeeded'
                    ]
                  }
                  type: 'SetVariable'
                }
                Set_EmployeeName: {
                  inputs: {
                    name: 'EmployeeName'
                    value: '@concat(trim(split(body(\'Parse_B2B_Prod_Response\')?[\'items\']?[0]?[\'EmployeeName_c\'], \',\')[1]), \' \', trim(split(body(\'Parse_B2B_Prod_Response\')?[\'items\']?[0]?[\'EmployeeName_c\'], \',\')[0]))'
                  }
                  runAfter: {
                    Set_EmployeeNumber: [
                      'Succeeded'
                    ]
                  }
                  type: 'SetVariable'
                }
                Set_EmployeeNumber: {
                  inputs: {
                    name: 'EmployeeNumber'
                    value: '@body(\'Parse_B2B_Prod_Response\')?[\'items\']?[0]?[\'EmployeeNumber_c\']'
                  }
                  type: 'SetVariable'
                }
                Set_LegalEmployer: {
                  inputs: {
                    name: 'LegalEmployer'
                    value: '@body(\'Parse_B2B_Prod_Response\')?[\'items\']?[0]?[\'LegalEmployer_c\']'
                  }
                  runAfter: {
                    Set_Division: [
                      'Succeeded'
                    ]
                  }
                  type: 'SetVariable'
                }
                Set_ManagerEmail: {
                  inputs: {
                    name: 'ManagerEmail'
                    value: '@toLower(body(\'Parse_B2B_Prod_Response\')?[\'items\']?[0]?[\'ManagerEmail_c\'])'
                  }
                  runAfter: {
                    Set_ManagerName: [
                      'Succeeded'
                    ]
                  }
                  type: 'SetVariable'
                }
                Set_ManagerEmployeeNumber: {
                  inputs: {
                    name: 'ManagerEmployeeNumber'
                    value: '@body(\'Parse_B2B_Prod_Response\')?[\'items\']?[0]?[\'ManagerEmployeeNumber_c\']'
                  }
                  runAfter: {
                    Set_LegalEmployer: [
                      'Succeeded'
                    ]
                  }
                  type: 'SetVariable'
                }
                Set_ManagerName: {
                  inputs: {
                    name: 'ManagerName'
                    value: '@body(\'Parse_B2B_Prod_Response\')?[\'items\']?[0]?[\'ManagerName_c\']'
                  }
                  runAfter: {
                    Set_ManagerEmployeeNumber: [
                      'Succeeded'
                    ]
                  }
                  type: 'SetVariable'
                }
                Set_PersonID: {
                  inputs: {
                    name: 'PersonID'
                    value: '@body(\'Parse_B2B_Prod_Response\')?[\'items\']?[0]?[\'PersonID_c\']'
                  }
                  runAfter: {
                    Set_ManagerEmail: [
                      'Succeeded'
                    ]
                  }
                  type: 'SetVariable'
                }
                Set_PhoneNumber: {
                  inputs: {
                    name: 'PhoneNumber'
                    value: '@body(\'Parse_B2B_Prod_Response\')?[\'items\']?[0]?[\'PhoneNumber_c\']'
                  }
                  runAfter: {
                    Set_Email: [
                      'Succeeded'
                    ]
                  }
                  type: 'SetVariable'
                }
              }
              runAfter: {
                Parse_B2B_Prod_Response: [
                  'Succeeded'
                ]
              }
              type: 'Scope'
            }
          }
          runAfter: {
            Initialize_B2B_Variables: [
              'Succeeded'
            ]
          }
          type: 'Scope'
        }
        Try_OFS: {
          actions: {
            OFS_Jira_API: {
              inputs: {
                body: {
                  issue: '@triggerBody()?[\'issueKey\']'
                  issueSummary: '@triggerBody()?[\'issueSummary\']'
                  statusCode: '200'
                }
                headers: {
                  'Content-Type': 'application/json'
                  'X-Automation-Webhook-Token': '@{body(\'Get_Jira-Webhook-Token\')?[\'value\']}'
                }
                method: 'POST'
                uri: '@variables(\'Jira Webhook URL\')'
              }
              runAfter: {
                Set_TimeZone_Variables: [
                  'Succeeded'
                ]
              }
              runtimeConfiguration: {
                contentTransfer: {
                  transferMode: 'Chunked'
                }
              }
              type: 'Http'
            }
            OFS_Jira_API_Body: {
              inputs: '@body(\'OFS_Jira_API\')'
              runAfter: {
                OFS_Jira_API: [
                  'Succeeded'
                ]
              }
              type: 'Compose'
            }
            Set_TimeZone_Variables: {
              cases: {
                Central: {
                  actions: {
                    Set_timeZoneIANA_Central: {
                      inputs: {
                        name: 'timeZoneIANA'
                        value: 'America/Chicago'
                      }
                      runAfter: {
                        Set_timeZone_Central: [
                          'Succeeded'
                        ]
                      }
                      type: 'SetVariable'
                    }
                    Set_timeZone_Central: {
                      inputs: {
                        name: 'timeZone'
                        value: '(UTC-06:00) Chicago - Central Time (CT)'
                      }
                      type: 'SetVariable'
                    }
                  }
                  case: 'Central'
                }
                Eastern: {
                  actions: {
                    Set_timeZoneIANA_Eastern: {
                      inputs: {
                        name: 'timeZoneIANA'
                        value: 'America/New_York'
                      }
                      runAfter: {
                        Set_timeZone_Eastern: [
                          'Succeeded'
                        ]
                      }
                      type: 'SetVariable'
                    }
                    Set_timeZone_Eastern: {
                      inputs: {
                        name: 'timeZone'
                        value: '(UTC-05:00) New York - Eastern Time (ET)'
                      }
                      type: 'SetVariable'
                    }
                  }
                  case: 'Eastern'
                }
                Mountain: {
                  actions: {
                    Set_timeZoneIANA_Mountain: {
                      inputs: {
                        name: 'timeZoneIANA'
                        value: 'America/Denver'
                      }
                      runAfter: {
                        Set_timeZone_Mountain: [
                          'Succeeded'
                        ]
                      }
                      type: 'SetVariable'
                    }
                    Set_timeZone_Mountain: {
                      inputs: {
                        name: 'timeZone'
                        value: '(UTC-07:00) Denver - Mountain Time (MT)'
                      }
                      type: 'SetVariable'
                    }
                  }
                  case: 'Mountain'
                }
                Pacific: {
                  actions: {
                    Set_timeZoneIANA_Pacific: {
                      inputs: {
                        name: 'timeZoneIANA'
                        value: 'America/Los_Angeles'
                      }
                      runAfter: {
                        Set_timeZone_Pacific: [
                          'Succeeded'
                        ]
                      }
                      type: 'SetVariable'
                    }
                    Set_timeZone_Pacific: {
                      inputs: {
                        name: 'timeZone'
                        value: '(UTC-08:00) Los Angeles - Pacific Time (PT)'
                      }
                      type: 'SetVariable'
                    }
                  }
                  case: 'Pacific'
                }
              }
              default: {
                actions: {
                  Set_timeZoneIANA_Default: {
                    inputs: {
                      name: 'timeZoneIANA'
                      value: 'America/New_York'
                    }
                    runAfter: {
                      Set_timeZone_Default: [
                        'Succeeded'
                      ]
                    }
                    type: 'SetVariable'
                  }
                  Set_timeZone_Default: {
                    inputs: {
                      name: 'timeZone'
                      value: '(UTC-05:00) New York - Eastern Time (ET)'
                    }
                    type: 'SetVariable'
                  }
                }
              }
              expression: '@triggerBody()?[\'timeZone\']'
              type: 'Switch'
            }
          }
          runAfter: {
            Catch_OFS_GET: [
              'Succeeded'
              'Skipped'
            ]
            Try_OFS_GET: [
              'Succeeded'
              'Failed'
            ]
          }
          type: 'Scope'
        }
        Try_OFS_GET: {
          actions: {
            OFS_GET_Environment: {
              cases: {
                OFS_GET_Prod: {
                  actions: {
                    OFS_Prod_GET_Resource: {
                      inputs: {
                        authentication: {
                          password: '@{body(\'Get_OFS-API-Prod\')?[\'value\']}'
                          type: 'Basic'
                          username: '@{variables(\'OFS Prod Username\')}'
                        }
                        headers: {
                          'Content-Type': 'application/json'
                        }
                        method: 'GET'
                        uri: '@{variables(\'OFS Prod Resources URL\')}@{triggerBody()?[\'employeeId\']}'
                      }
                      runtimeConfiguration: {
                        contentTransfer: {
                          transferMode: 'Chunked'
                        }
                      }
                      type: 'Http'
                    }
                  }
                  case: 'Production'
                }
                OFS_GET_UAT: {
                  actions: {
                    OFS_UAT_GET_Resource: {
                      inputs: {
                        authentication: {
                          password: '@{body(\'Get_OFS-API-UAT\')?[\'value\']}'
                          type: 'Basic'
                          username: '@{variables(\'OFS UAT Username\')}'
                        }
                        headers: {
                          'Content-Type': 'application/json'
                        }
                        method: 'GET'
                        uri: '@{variables(\'OFS UAT Resources URL\')}@{triggerBody()?[\'employeeId\']}'
                      }
                      runtimeConfiguration: {
                        contentTransfer: {
                          transferMode: 'Chunked'
                        }
                      }
                      type: 'Http'
                    }
                  }
                  case: 'UAT'
                }
              }
              default: {
                actions: {}
              }
              expression: '@triggerBody()?[\'ofsEnvironment\']'
              type: 'Switch'
            }
            Set_OFS_Method_PATCH: {
              inputs: {
                name: 'OFS Method'
                value: 'PATCH'
              }
              runAfter: {
                OFS_GET_Environment: [
                  'Succeeded'
                ]
              }
              type: 'SetVariable'
            }
          }
          runAfter: {
            OFS_Environment: [
              'Succeeded'
            ]
          }
          type: 'Scope'
        }
        Validate_Request: {
          actions: {}
          else: {
            actions: {
              Terminate: {
                inputs: {
                  runError: {
                    message: 'Missing required properties'
                  }
                  runStatus: 'Failed'
                }
                runAfter: {
                  Validation_Error_Jira_API_Body: [
                    'Succeeded'
                  ]
                }
                type: 'Terminate'
              }
              Validation_Error_Jira_API: {
                inputs: {
                  body: {
                    detail: 'Missing required properties'
                    failedProcess: 'Jira Webhook'
                    issue: '@triggerBody()?[\'issueKey\']'
                    statusCode: '400'
                  }
                  headers: {
                    'Content-Type': 'application/json'
                    'X-Automation-Webhook-Token': '@{body(\'Get_Jira-Webhook-Token\')?[\'value\']}'
                  }
                  method: 'POST'
                  uri: '@variables(\'Jira Webhook URL\')'
                }
                runtimeConfiguration: {
                  contentTransfer: {
                    transferMode: 'Chunked'
                  }
                }
                type: 'Http'
              }
              Validation_Error_Jira_API_Body: {
                inputs: '@body(\'Validation_Error_Jira_API\')'
                runAfter: {
                  Validation_Error_Jira_API: [
                    'Succeeded'
                  ]
                }
                type: 'Compose'
              }
            }
          }
          expression: {
            and: [
              {
                not: {
                  equals: [
                    '@triggerBody()?[\'employeeId\']'
                    ''
                  ]
                }
              }
              {
                not: {
                  equals: [
                    '@triggerBody()?[\'employeeId\']'
                    '@null'
                  ]
                }
              }
              {
                not: {
                  equals: [
                    '@triggerBody()?[\'timeZone\']'
                    ''
                  ]
                }
              }
              {
                not: {
                  equals: [
                    '@triggerBody()?[\'timeZone\']'
                    '@null'
                  ]
                }
              }
              {
                not: {
                  equals: [
                    '@triggerBody()?[\'ofsEnvironment\']'
                    ''
                  ]
                }
              }
              {
                not: {
                  equals: [
                    '@triggerBody()?[\'ofsEnvironment\']'
                    '@null'
                  ]
                }
              }
              {
                not: {
                  equals: [
                    '@triggerBody()?[\'ofsAccess\']'
                    ''
                  ]
                }
              }
              {
                not: {
                  equals: [
                    '@triggerBody()?[\'ofsAccess\']'
                    '@null'
                  ]
                }
              }
            ]
          }
          runAfter: {
            'Get_Jira-Webhook-Token': [
              'Succeeded'
            ]
          }
          type: 'If'
        }
      }
      contentVersion: '1.0.0.0'
      metadata: {
        notes: {}
      }
      outputs: {}
      parameters: {
        '$connections': {
          defaultValue: {}
          type: 'Object'
        }
      }
      triggers: {
        pikeofsuserdev: {
          inputs: {
            method: 'PUT'
            schema: {
              properties: {
                company: {
                  type: 'string'
                }
                employeeId: {
                  type: 'string'
                }
                issueKey: {
                  type: 'string'
                }
                issueSummary: {
                  type: 'string'
                }
                ofsAccess: {
                  type: 'string'
                }
                ofsEnvironment: {
                  type: 'string'
                }
                timeZone: {
                  type: 'string'
                }
              }
              type: 'object'
            }
          }
          kind: 'Http'
          type: 'Request'
        }
      }
    }
    parameters: {
      '$connections': {
        value: {
          'keyvault-1': {
            connectionId: keyvault_4.id
            connectionName: 'keyvault-4'
            connectionProperties: {
              authentication: {
                type: 'ManagedServiceIdentity'
              }
            }
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/keyvault'
          }
        }
      }
    }
    state: 'Enabled'
  }
}

resource Revoke_EntraIDSignIn_Session_entityTrigger 'Microsoft.Logic/workflows@2017-07-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'Revoke-EntraIDSignIn-Session-entityTrigger'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        Condition: {
          actions: {
            'Add_comment_to_incident_(V3)_-_session_revoked': {
              inputs: {
                body: {
                  incidentArmId: '@triggerBody()?[\'IncidentArmID\']'
                  message: '<p>Sign-in session revoked for the user - @{concat(triggerBody()?[\'Entity\']?[\'properties\']?[\'Name\'], \'@\', triggerBody()?[\'Entity\']?[\'properties\']?[\'upnSuffix\'])}</p>'
                }
                host: {
                  connection: {
                    name: '@parameters(\'$connections\')[\'microsoftsentinel\'][\'connectionId\']'
                  }
                }
                method: 'post'
                path: '/Incidents/Comment'
              }
              type: 'ApiConnection'
            }
          }
          expression: {
            and: [
              {
                not: {
                  equals: [
                    '@triggerBody()?[\'IncidentArmID\']'
                    '@null'
                  ]
                }
              }
            ]
          }
          runAfter: {
            'HTTP_-_revoke_sign-in_session': [
              'Succeeded'
            ]
          }
          type: 'If'
        }
        'HTTP_-_revoke_sign-in_session': {
          inputs: {
            authentication: {
              audience: 'https://graph.microsoft.com'
              type: 'ManagedServiceIdentity'
            }
            method: 'POST'
            uri: 'https://graph.microsoft.com/v1.0/users/@{concat(triggerBody()?[\'Entity\']?[\'properties\']?[\'Name\'], \'@\', triggerBody()?[\'Entity\']?[\'properties\']?[\'upnSuffix\'])}/revokeSignInSessions'
          }
          type: 'Http'
        }
      }
      contentVersion: '1.0.0.0'
      parameters: {
        '$connections': {
          type: 'Object'
        }
      }
      triggers: {
        Microsoft_Sentinel_entity: {
          inputs: {
            body: {
              callback_url: '@{listCallbackUrl()}'
            }
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'microsoftsentinel\'][\'connectionId\']'
              }
            }
            path: '/entity/@{encodeURIComponent(\'Account\')}'
          }
          type: 'ApiConnectionWebhook'
        }
      }
    }
    parameters: {
      '$connections': {
        value: {
          microsoftsentinel: {
            connectionId: MicrosoftSentinel_Revoke_EntraIDSignIn_Session_entityTrigger.id
            connectionName: 'MicrosoftSentinel-Revoke-EntraIDSignIn-Session-entityTrigger'
            connectionProperties: {
              authentication: {
                type: 'ManagedServiceIdentity'
              }
            }
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/Azuresentinel'
          }
        }
      }
    }
    state: 'Enabled'
  }
  tags: {
    'hidden-SentinelTemplateName': 'Revoke-AADSignIn-Session-entityTrigger'
    'hidden-SentinelTemplateVersion': '1.0'
    'hidden-SentinelWorkspaceId': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/microsoft.OperationalInsights/Workspaces/law-itsec-sentinel'
  }
}

resource SentinelOneStatusSync 'Microsoft.Logic/workflows@2017-07-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'northcentralus'
  name: 'SentinelOneStatusSync'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        Condition: {
          actions: {
            Compose__Verdict: {
              inputs: '@if(\nequals(body(\'Get_incident\')?[\'properties\']?[\'classification\'],\'TruePositive\'), \n\'true_positive\',\nif(\nequals(body(\'Get_incident\')?[\'properties\']?[\'classification\'],\'BenignPositive\'),\n\'false_positive\',\nif(\nequals(body(\'Get_incident\')?[\'properties\']?[\'classification\'],\'FalsePositive\'),\n\'false_positive\',\n\'undefined\'\n)))'
              runAfter: {
                Get_incident: [
                  'Succeeded'
                ]
              }
              type: 'Compose'
            }
            For_each_1: {
              actions: {
                Compose_Notes: {
                  inputs: 'Below notes updated from Sentinel via Automation: "@{body(\'Get_incident\')?[\'properties\']?[\'incidentNumber\']}"\n\n@{body(\'Get_incident\')?[\'properties\']?[\'classificationComment\']}'
                  runAfter: {
                    Compose_ThreatId: [
                      'Succeeded'
                    ]
                  }
                  type: 'Compose'
                }
                Compose_ThreatId: {
                  inputs: '@json(items(\'For_each_1\')?[\'properties\']?[\'additionalData\']?[\'Custom Details\'])?[\'threatid\']'
                  type: 'Compose'
                }
                HTTP: {
                  inputs: {
                    body: {
                      data: {
                        analystVerdict: '@{outputs(\'Compose__Verdict\')}'
                        incidentStatus: 'resolved'
                      }
                      filter: {
                        ids: '@outputs(\'Compose_ThreatId\')'
                      }
                    }
                    headers: {
                      Authorization: 'ApiToken eyJraWQiOiJ1cy1lYXN0LTEtcHJvZC0wIiwiYWxnIjoiRVMyNTYifQ.eyJzdWIiOiJzZXJ2aWNldXNlci03N2YyMDljYi02OTZmLTQ5YWMtODdhMS1lZjVmODc3ZmJmNmVAbWdtdC01OTQ1Ni5zZW50aW5lbG9uZS5uZXQiLCJpc3MiOiJhdXRobi11cy1lYXN0LTEtcHJvZCIsImRlcGxveW1lbnRfaWQiOiI1OTQ1NiIsInR5cGUiOiJ1c2VyIiwiZXhwIjoxNzk1ODg0ODQ3LCJpYXQiOjE3Nzk5ODM3MDgsImp0aSI6IjRkZTkwODE5LTc4NDktNDQ1Yi1iMjNhLWU4ZGQ4M2U0OTZkNSJ9.3WockOW0ObhxV8hLBGSF1zKztQesTnNPC9fCZoYZCLVoGiOChKT_Nut76d3TEOqEBufNddH98IQXsI0wX1zRyg'
                      'Content-Type': 'application/json'
                    }
                    method: 'POST'
                    uri: 'https://usea1-s1sy.sentinelone.net/web/api/v2.1/threats/incident'
                  }
                  runAfter: {
                    HTTP_1: [
                      'Succeeded'
                    ]
                  }
                  runtimeConfiguration: {
                    contentTransfer: {
                      transferMode: 'Chunked'
                    }
                    secureData: {
                      properties: [
                        'inputs'
                        'outputs'
                      ]
                    }
                  }
                  type: 'Http'
                }
                HTTP_1: {
                  inputs: {
                    body: {
                      data: {
                        text: '@{outputs(\'Compose_Notes\')}'
                      }
                      filter: {
                        ids: '@outputs(\'Compose_ThreatId\')'
                      }
                    }
                    headers: {
                      Authorization: 'ApiToken eyJraWQiOiJ1cy1lYXN0LTEtcHJvZC0wIiwiYWxnIjoiRVMyNTYifQ.eyJzdWIiOiJzZXJ2aWNldXNlci03N2YyMDljYi02OTZmLTQ5YWMtODdhMS1lZjVmODc3ZmJmNmVAbWdtdC01OTQ1Ni5zZW50aW5lbG9uZS5uZXQiLCJpc3MiOiJhdXRobi11cy1lYXN0LTEtcHJvZCIsImRlcGxveW1lbnRfaWQiOiI1OTQ1NiIsInR5cGUiOiJ1c2VyIiwiZXhwIjoxNzk1ODg0ODQ3LCJpYXQiOjE3Nzk5ODM3MDgsImp0aSI6IjRkZTkwODE5LTc4NDktNDQ1Yi1iMjNhLWU4ZGQ4M2U0OTZkNSJ9.3WockOW0ObhxV8hLBGSF1zKztQesTnNPC9fCZoYZCLVoGiOChKT_Nut76d3TEOqEBufNddH98IQXsI0wX1zRyg'
                      'Content-Type': 'application/json'
                    }
                    method: 'POST'
                    uri: 'https://usea1-s1sy.sentinelone.net/web/api/v2.1/threats/notes'
                  }
                  runAfter: {
                    Compose_Notes: [
                      'Succeeded'
                    ]
                  }
                  runtimeConfiguration: {
                    contentTransfer: {
                      transferMode: 'Chunked'
                    }
                    secureData: {
                      properties: [
                        'inputs'
                        'outputs'
                      ]
                    }
                  }
                  type: 'Http'
                }
              }
              foreach: '@triggerBody()?[\'object\']?[\'properties\']?[\'Alerts\']'
              runAfter: {
                Compose__Verdict: [
                  'Succeeded'
                ]
              }
              type: 'Foreach'
            }
            Get_incident: {
              inputs: {
                body: {
                  incidentArmId: '@triggerBody()?[\'object\']?[\'id\']'
                }
                host: {
                  connection: {
                    name: '@parameters(\'$connections\')[\'azuresentinel\'][\'connectionId\']'
                  }
                }
                method: 'post'
                path: '/Incidents'
              }
              type: 'ApiConnection'
            }
          }
          else: {
            actions: {}
          }
          expression: {
            and: [
              {
                equals: [
                  '@triggerBody()?[\'object\']?[\'properties\']?[\'status\']'
                  'Closed'
                ]
              }
            ]
          }
          runAfter: {}
          type: 'If'
        }
      }
      contentVersion: '1.0.0.0'
      outputs: {}
      parameters: {
        '$connections': {
          defaultValue: {}
          type: 'Object'
        }
      }
      triggers: {
        Microsoft_Sentinel_incident: {
          inputs: {
            body: {
              callback_url: '@listCallbackUrl()'
            }
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'azuresentinel\'][\'connectionId\']'
              }
            }
            path: '/incident-creation'
          }
          type: 'ApiConnectionWebhook'
        }
      }
    }
    parameters: {
      '$connections': {
        value: {
          azuresentinel: {
            connectionId: azuresentinel_7.id
            connectionName: 'azuresentinel-7'
            connectionProperties: {
              authentication: {
                type: 'ManagedServiceIdentity'
              }
            }
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/northcentralus/managedApis/azuresentinel'
          }
        }
      }
    }
    state: 'Enabled'
  }
}

resource law_itsec_sentinel 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'law-itsec-sentinel'
  properties: {
    defaultDataCollectionRuleResourceId: DefaultWorkSpaceRule.id
    features: {
      enableLogAccessUsingOnlyResourcePermissions: false
      legacy: 0
      searchVersion: 1
      unifiedSentinelBillingOnly: true
    }
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
    retentionInDays: 365
    sku: {
      capacityReservationLevel: 100
      name: 'CapacityReservation'
    }
    workspaceCapping: {
      dailyQuotaGb: json('-1')
    }
  }
  dependsOn: []
}

resource law_itsec_sentinel_BoomiContainerLogs_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'BoomiContainerLogs_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          name: 'containerId'
          type: 'string'
        }
        {
          name: 'documentId'
          type: 'string'
        }
        {
          name: 'accountId'
          type: 'string'
        }
        {
          name: 'userId'
          type: 'string'
        }
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
        {
          name: 'message'
          type: 'string'
        }
        {
          name: 'executionType'
          type: 'string'
        }
        {
          name: 'action'
          type: 'string'
        }
        {
          name: 'modifier'
          type: 'string'
        }
        {
          name: 'level'
          type: 'string'
        }
        {
          name: 'source'
          type: 'string'
        }
        {
          name: 'name'
          type: 'string'
        }
        {
          name: 'value'
          type: 'string'
        }
      ]
      name: 'BoomiContainerLogs_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_BoomiExecutionLogs_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'BoomiExecutionLogs_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          name: 'executionId'
          type: 'string'
        }
        {
          name: 'account'
          type: 'string'
        }
        {
          name: 'executionTime'
          type: 'datetime'
        }
        {
          name: 'status'
          type: 'string'
        }
        {
          name: 'executionType'
          type: 'string'
        }
        {
          name: 'processName'
          type: 'string'
        }
        {
          name: 'processId'
          type: 'string'
        }
        {
          name: 'atomName'
          type: 'string'
        }
        {
          name: 'atomId'
          type: 'string'
        }
        {
          name: 'inboundDocumentCount'
          type: 'string'
        }
        {
          name: 'inboundErrorDocumentCount'
          type: 'string'
        }
        {
          name: 'outboundDocumentCount'
          type: 'string'
        }
        {
          name: 'executionDuration'
          type: 'string'
        }
        {
          name: 'message'
          type: 'string'
        }
        {
          name: 'inboundDocumentSize'
          type: 'string'
        }
        {
          name: 'outboundDocumentSize'
          type: 'string'
        }
        {
          name: 'nodeId'
          type: 'string'
        }
        {
          name: 'recordedDate'
          type: 'datetime'
        }
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
      ]
      name: 'BoomiExecutionLogs_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_BoomiHttpLogs_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'BoomiHttpLogs_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          name: 'clientIp'
          type: 'string'
        }
        {
          name: 'user'
          type: 'string'
        }
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
        {
          name: 'endpoint'
          type: 'string'
        }
        {
          name: 'status'
          type: 'string'
        }
        {
          name: 'responseSize'
          type: 'string'
        }
        {
          name: 'userAgent'
          type: 'string'
        }
        {
          name: 'processId'
          type: 'string'
        }
        {
          name: 'executionId'
          type: 'string'
        }
        {
          name: 'duration'
          type: 'string'
        }
        {
          name: 'method'
          type: 'string'
        }
        {
          name: 'protocol'
          type: 'datetime'
        }
      ]
      name: 'BoomiHttpLogs_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_CISA_KEV_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'CISA_KEV_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          name: 'CVE'
          type: 'string'
        }
        {
          name: 'VendorProject'
          type: 'string'
        }
        {
          name: 'Product'
          type: 'string'
        }
        {
          name: 'VulnerabilityName'
          type: 'string'
        }
        {
          name: 'DateAdded'
          type: 'datetime'
        }
        {
          name: 'DueDate'
          type: 'datetime'
        }
        {
          name: 'KnownRansomwareCampaignUse'
          type: 'string'
        }
        {
          name: 'ForensicTriage'
          type: 'string'
        }
        {
          name: 'ShortDescription'
          type: 'string'
        }
        {
          name: 'RequiredAction'
          type: 'string'
        }
        {
          name: 'Notes'
          type: 'string'
        }
        {
          name: 'CWEs'
          type: 'string'
        }
        {
          name: 'CatalogVersion'
          type: 'string'
        }
        {
          name: 'CatalogReleaseDate'
          type: 'datetime'
        }
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
      ]
      description: 'Table contains all the vulnerabilities flagged by CISA KEV database'
      name: 'CISA_KEV_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_ImpervaWAFCloud_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'ImpervaWAFCloud_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 30
    schema: {
      columns: [
        {
          displayName: 'cs17_s'
          name: 'cs17_s'
          type: 'string'
        }
        {
          displayName: 'cs17Label_s'
          name: 'cs17Label_s'
          type: 'string'
        }
        {
          displayName: 'cs12_s'
          name: 'cs12_s'
          type: 'string'
        }
        {
          displayName: 'cs12Label_s'
          name: 'cs12Label_s'
          type: 'string'
        }
        {
          displayName: 'cs15_s'
          name: 'cs15_s'
          type: 'string'
        }
        {
          displayName: 'cs15Label_s'
          name: 'cs15Label_s'
          type: 'string'
        }
        {
          displayName: 'EventGeneratedTime_s'
          name: 'EventGeneratedTime_s'
          type: 'string'
        }
        {
          displayName: 'Rulename_s'
          name: 'Rulename_s'
          type: 'string'
        }
        {
          displayName: 'fileType_s'
          name: 'fileType_s'
          type: 'string'
        }
        {
          displayName: 'filePermission_s'
          name: 'filePermission_s'
          type: 'string'
        }
        {
          displayName: 'cs9_s'
          name: 'cs9_s'
          type: 'string'
        }
        {
          displayName: 'cs9Label_s'
          name: 'cs9Label_s'
          type: 'string'
        }
        {
          displayName: 'ref_s'
          name: 'ref_s'
          type: 'string'
        }
        {
          displayName: 'qstr_s'
          name: 'qstr_s'
          type: 'string'
        }
        {
          displayName: 'cs10_s'
          name: 'cs10_s'
          type: 'string'
        }
        {
          displayName: 'cs10Label_s'
          name: 'cs10Label_s'
          type: 'string'
        }
        {
          displayName: 'EventVendor_s'
          name: 'EventVendor_s'
          type: 'string'
        }
        {
          displayName: 'EventProduct_s'
          name: 'EventProduct_s'
          type: 'string'
        }
        {
          displayName: 'EventType_s'
          name: 'EventType_s'
          type: 'string'
        }
        {
          displayName: 'Device_Version_s'
          name: 'Device_Version_s'
          type: 'string'
        }
        {
          displayName: 'Signature_s'
          name: 'Signature_s'
          type: 'string'
        }
        {
          displayName: 'Attack_Name_s'
          name: 'Attack_Name_s'
          type: 'string'
        }
        {
          displayName: 'Attack_Severity_s'
          name: 'Attack_Severity_s'
          type: 'string'
        }
        {
          displayName: 'fileId_s'
          name: 'fileId_s'
          type: 'string'
        }
        {
          displayName: 'sourceServiceName_s'
          name: 'sourceServiceName_s'
          type: 'string'
        }
        {
          displayName: 'siteid_s'
          name: 'siteid_s'
          type: 'string'
        }
        {
          displayName: 'suid_s'
          name: 'suid_s'
          type: 'string'
        }
        {
          displayName: 'requestClientApplication_s'
          name: 'requestClientApplication_s'
          type: 'string'
        }
        {
          displayName: 'deviceFacility_s'
          name: 'deviceFacility_s'
          type: 'string'
        }
        {
          displayName: 'dproc_s'
          name: 'dproc_s'
          type: 'string'
        }
        {
          displayName: 'ccode_s'
          name: 'ccode_s'
          type: 'string'
        }
        {
          displayName: 'cicode_s'
          name: 'cicode_s'
          type: 'string'
        }
        {
          displayName: 'Customer_s'
          name: 'Customer_s'
          type: 'string'
        }
        {
          displayName: 'start_s'
          name: 'start_s'
          type: 'string'
        }
        {
          displayName: 'request_s'
          name: 'request_s'
          type: 'string'
        }
        {
          displayName: 'requestMethod_s'
          name: 'requestMethod_s'
          type: 'string'
        }
        {
          displayName: 'postbody_s'
          name: 'postbody_s'
          type: 'string'
        }
        {
          displayName: 'cn1_s'
          name: 'cn1_s'
          type: 'string'
        }
        {
          displayName: 'app_s'
          name: 'app_s'
          type: 'string'
        }
        {
          displayName: 'act_s'
          name: 'act_s'
          type: 'string'
        }
        {
          displayName: 'deviceExternalId_s'
          name: 'deviceExternalId_s'
          type: 'string'
        }
        {
          displayName: 'sip_s'
          name: 'sip_s'
          type: 'string'
        }
        {
          displayName: 'spt_s'
          name: 'spt_s'
          type: 'string'
        }
        {
          displayName: 'in_s'
          name: 'in_s'
          type: 'string'
        }
        {
          displayName: 'xff_s'
          name: 'xff_s'
          type: 'string'
        }
        {
          displayName: 'cpt_s'
          name: 'cpt_s'
          type: 'string'
        }
        {
          displayName: 'src_s'
          name: 'src_s'
          type: 'string'
        }
        {
          displayName: 'ver_s'
          name: 'ver_s'
          type: 'string'
        }
        {
          displayName: 'end_s'
          name: 'end_s'
          type: 'string'
        }
        {
          displayName: 'CapSupport_s'
          name: 'CapSupport_s'
          type: 'string'
        }
        {
          displayName: 'JavascriptSupport_s'
          name: 'JavascriptSupport_s'
          type: 'string'
        }
        {
          displayName: 'COSupport_s'
          name: 'COSupport_s'
          type: 'string'
        }
        {
          displayName: 'VID_g'
          name: 'VID_g'
          type: 'guid'
        }
        {
          displayName: 'clappsig_s'
          name: 'clappsig_s'
          type: 'string'
        }
        {
          displayName: 'clapp_s'
          name: 'clapp_s'
          type: 'string'
        }
        {
          displayName: 'latitude_s'
          name: 'latitude_s'
          type: 'string'
        }
        {
          displayName: 'longitude_s'
          name: 'longitude_s'
          type: 'string'
        }
      ]
      displayName: 'ImpervaWAFCloud_CL'
      name: 'ImpervaWAFCloud_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_NetskopeAlerts_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'NetskopeAlerts_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
        {
          name: 'access_method'
          type: 'string'
        }
        {
          name: 'account_id'
          type: 'string'
        }
        {
          name: 'account_name'
          type: 'string'
        }
        {
          name: 'acked'
          type: 'string'
        }
        {
          name: 'action'
          type: 'string'
        }
        {
          name: 'activity'
          type: 'string'
        }
        {
          name: 'alert'
          type: 'string'
        }
        {
          name: 'alert_id'
          type: 'string'
        }
        {
          name: 'alert_name'
          type: 'string'
        }
        {
          name: 'alert_type'
          type: 'string'
        }
        {
          name: 'app'
          type: 'string'
        }
        {
          name: 'app_activity'
          type: 'string'
        }
        {
          name: 'app_sessionid'
          type: 'string'
        }
        {
          name: 'appcategory'
          type: 'string'
        }
        {
          name: 'appsuite'
          type: 'string'
        }
        {
          name: 'asset_id'
          type: 'string'
        }
        {
          name: 'asset_object_id'
          type: 'string'
        }
        {
          name: 'breach_date'
          type: 'int'
        }
        {
          name: 'breach_description'
          type: 'string'
        }
        {
          name: 'breach_id'
          type: 'string'
        }
        {
          name: 'breach_media_references'
          type: 'string'
        }
        {
          name: 'breach_score'
          type: 'string'
        }
        {
          name: 'breach_target_references'
          type: 'string'
        }
        {
          name: 'browser'
          type: 'string'
        }
        {
          name: 'browser_sessionid'
          type: 'string'
        }
        {
          name: 'browser_version'
          type: 'string'
        }
        {
          name: 'bypass_traffic'
          type: 'string'
        }
        {
          name: 'category'
          type: 'string'
        }
        {
          name: 'cci'
          type: 'int'
        }
        {
          name: 'ccl'
          type: 'string'
        }
        {
          name: 'client_bytes'
          type: 'int'
        }
        {
          name: 'compliance_standards'
          type: 'dynamic'
        }
        {
          name: 'conn_duration'
          type: 'int'
        }
        {
          name: 'conn_endtime'
          type: 'int'
        }
        {
          name: 'conn_starttime'
          type: 'int'
        }
        {
          name: 'connectionid'
          type: 'string'
        }
        {
          name: 'CononicalName'
          type: 'string'
        }
        {
          name: 'count_i'
          type: 'int'
        }
        {
          name: 'data_type'
          type: 'string'
        }
        {
          name: 'device'
          type: 'string'
        }
        {
          name: 'device_classification'
          type: 'string'
        }
        {
          name: 'dlp_file'
          type: 'string'
        }
        {
          name: 'dlp_incidentid'
          type: 'string'
        }
        {
          name: 'dlp_is_unique_count'
          type: 'string'
        }
        {
          name: 'dlp_mail_parent_id'
          type: 'string'
        }
        {
          name: 'dlp_parentid'
          type: 'string'
        }
        {
          name: 'dlp_profile'
          type: 'string'
        }
        {
          name: 'dlp_rule'
          type: 'string'
        }
        {
          name: 'dlp_rule_count'
          type: 'int'
        }
        {
          name: 'dlp_rule_severity'
          type: 'string'
        }
        {
          name: 'dlp_unique_count'
          type: 'int'
        }
        {
          name: 'domain'
          type: 'string'
        }
        {
          name: 'dst_country'
          type: 'string'
        }
        {
          name: 'dst_geoip_src'
          type: 'int'
        }
        {
          name: 'dst_latitude'
          type: 'int'
        }
        {
          name: 'dst_location'
          type: 'string'
        }
        {
          name: 'dst_longitude'
          type: 'int'
        }
        {
          name: 'dst_region'
          type: 'string'
        }
        {
          name: 'dst_timezone'
          type: 'string'
        }
        {
          name: 'dst_zipcode'
          type: 'string'
        }
        {
          name: 'dstip'
          type: 'string'
        }
        {
          name: 'dsthost'
          type: 'string'
        }
        {
          name: 'dstport'
          type: 'int'
        }
        {
          name: 'email_source'
          type: 'string'
        }
        {
          name: 'event_type'
          type: 'string'
        }
        {
          name: 'evt_src_chnl'
          type: 'string'
        }
        {
          name: 'exposure'
          type: 'string'
        }
        {
          name: 'external_collaborator_count'
          type: 'int'
        }
        {
          name: 'external_email'
          type: 'int'
        }
        {
          name: 'file_cls_encrypted'
          type: 'boolean'
        }
        {
          name: 'file_lang'
          type: 'string'
        }
        {
          name: 'file_path'
          type: 'string'
        }
        {
          name: 'file_size'
          type: 'int'
        }
        {
          name: 'file_type'
          type: 'string'
        }
        {
          name: 'from_user'
          type: 'string'
        }
        {
          name: 'fromlogs'
          type: 'string'
        }
        {
          name: 'hostname'
          type: 'string'
        }
        {
          name: 'http_transaction_count'
          type: 'int'
        }
        {
          name: 'iaas_asset_tags'
          type: 'dynamic'
        }
        {
          name: 'iaas_remediated'
          type: 'string'
        }
        {
          name: 'instance'
          type: 'string'
        }
        {
          name: 'instance_id'
          type: 'string'
        }
        {
          name: 'internal_collaborator_count'
          type: 'int'
        }
        {
          name: 'justification_reason'
          type: 'string'
        }
        {
          name: 'justification_type'
          type: 'string'
        }
        {
          name: 'last_app'
          type: 'string'
        }
        {
          name: 'last_country'
          type: 'string'
        }
        {
          name: 'last_device'
          type: 'string'
        }
        {
          name: 'last_location'
          type: 'string'
        }
        {
          name: 'last_region'
          type: 'string'
        }
        {
          name: 'last_timestamp'
          type: 'int'
        }
        {
          name: 'log_file_name'
          type: 'string'
        }
        {
          name: 'malicious'
          type: 'string'
        }
        {
          name: 'malsite_category'
          type: 'dynamic'
        }
        {
          name: 'malsite_country'
          type: 'string'
        }
        {
          name: 'malsite_id'
          type: 'string'
        }
        {
          name: 'malsite_ip_host'
          type: 'string'
        }
        {
          name: 'malsite_latitude'
          type: 'int'
        }
        {
          name: 'malsite_longitude'
          type: 'int'
        }
        {
          name: 'malsite_region'
          type: 'string'
        }
        {
          name: 'managed_app'
          type: 'string'
        }
        {
          name: 'managementID'
          type: 'string'
        }
        {
          name: 'matched_username'
          type: 'string'
        }
        {
          name: 'md5'
          type: 'string'
        }
        {
          name: 'mime_type'
          type: 'string'
        }
        {
          name: 'modified'
          type: 'int'
        }
        {
          name: 'netskope_activity'
          type: 'string'
        }
        {
          name: 'netskope_pop'
          type: 'string'
        }
        {
          name: 'notify_template'
          type: 'string'
        }
        {
          name: 'nsdeviceuid'
          type: 'string'
        }
        {
          name: 'numbytes'
          type: 'int'
        }
        {
          name: 'object'
          type: 'string'
        }
        {
          name: 'object_id'
          type: 'string'
        }
        {
          name: 'object_type'
          type: 'string'
        }
        {
          name: 'org'
          type: 'string'
        }
        {
          name: 'organization_unit'
          type: 'string'
        }
        {
          name: 'orig_ty'
          type: 'string'
        }
        {
          name: 'orignal_file_path'
          type: 'string'
        }
        {
          name: 'os'
          type: 'string'
        }
        {
          name: 'os_version'
          type: 'string'
        }
        {
          name: 'other_categories'
          type: 'dynamic'
        }
        {
          name: 'outer_doc_type'
          type: 'int'
        }
        {
          name: 'owner'
          type: 'string'
        }
        {
          name: 'page'
          type: 'string'
        }
        {
          name: 'page_site'
          type: 'string'
        }
        {
          name: 'parent_id'
          type: 'string'
        }
        {
          name: 'password_type'
          type: 'string'
        }
        {
          name: 'policy'
          type: 'string'
        }
        {
          name: 'policy_actions'
          type: 'dynamic'
        }
        {
          name: 'policy_id'
          type: 'string'
        }
        {
          name: 'profile_id'
          type: 'string'
        }
        {
          name: 'protocol'
          type: 'string'
        }
        {
          name: 'referer'
          type: 'string'
        }
        {
          name: 'region_id'
          type: 'string'
        }
        {
          name: 'region_name'
          type: 'string'
        }
        {
          name: 'req_cnt'
          type: 'int'
        }
        {
          name: 'requestid'
          type: 'string'
        }
        {
          name: 'resource_category'
          type: 'string'
        }
        {
          name: 'resource_group'
          type: 'string'
        }
        {
          name: 'resp_cnt'
          type: 'int'
        }
        {
          name: 'sa_profile_id'
          type: 'int'
        }
        {
          name: 'sa_profile_name'
          type: 'string'
        }
        {
          name: 'sa_rule_id'
          type: 'string'
        }
        {
          name: 'sa_rule_name'
          type: 'string'
        }
        {
          name: 'sa_rule_severity'
          type: 'string'
        }
        {
          name: 'sAMAccountName'
          type: 'string'
        }
        {
          name: 'sanctioned_instance'
          type: 'string'
        }
        {
          name: 'scan_type'
          type: 'string'
        }
        {
          name: 'serial'
          type: 'string'
        }
        {
          name: 'server_bytes'
          type: 'int'
        }
        {
          name: 'sessionid'
          type: 'string'
        }
        {
          name: 'severity'
          type: 'string'
        }
        {
          name: 'severity_level'
          type: 'string'
        }
        {
          name: 'severity_level_id'
          type: 'int'
        }
        {
          name: 'sfwder'
          type: 'string'
        }
        {
          name: 'sha256'
          type: 'string'
        }
        {
          name: 'shared_domains'
          type: 'string'
        }
        {
          name: 'shared_with'
          type: 'string'
        }
        {
          name: 'site'
          type: 'string'
        }
        {
          name: 'src_country'
          type: 'string'
        }
        {
          name: 'src_geoip_src'
          type: 'int'
        }
        {
          name: 'src_latitude'
          type: 'int'
        }
        {
          name: 'src_location'
          type: 'string'
        }
        {
          name: 'src_longitude'
          type: 'int'
        }
        {
          name: 'src_region'
          type: 'string'
        }
        {
          name: 'src_time'
          type: 'string'
        }
        {
          name: 'src_timezone'
          type: 'string'
        }
        {
          name: 'src_zipcode'
          type: 'string'
        }
        {
          name: 'srcip'
          type: 'string'
        }
        {
          name: 'suppression_end_time'
          type: 'int'
        }
        {
          name: 'suppression_key'
          type: 'string'
        }
        {
          name: 'suppression_start_time'
          type: 'int'
        }
        {
          name: 'telemetry_app'
          type: 'string'
        }
        {
          name: 'threat_match_field'
          type: 'string'
        }
        {
          name: 'threat_match_value'
          type: 'string'
        }
        {
          name: 'threat_source_id'
          type: 'int'
        }
        {
          name: 'threshold'
          type: 'int'
        }
        {
          name: 'threshold_time'
          type: 'int'
        }
        {
          name: 'timestamp'
          type: 'int'
        }
        {
          name: 'title_s'
          type: 'string'
        }
        {
          name: 'to_object'
          type: 'string'
        }
        {
          name: 'total_collaborator_count'
          type: 'int'
        }
        {
          name: 'traffic_type'
          type: 'string'
        }
        {
          name: 'transactionid'
          type: 'string'
        }
        {
          name: 'true_obj_category'
          type: 'string'
        }
        {
          name: 'true_obj_type'
          type: 'string'
        }
        {
          name: 'tss_mode'
          type: 'string'
        }
        {
          name: 'two_factor_auth'
          type: 'string'
        }
        {
          name: 'type_s'
          type: 'string'
        }
        {
          name: 'universal_connector'
          type: 'string'
        }
        {
          name: 'ur_normalized'
          type: 'string'
        }
        {
          name: 'url'
          type: 'string'
        }
        {
          name: 'user'
          type: 'string'
        }
        {
          name: 'user_generated'
          type: 'string'
        }
        {
          name: 'user_id'
          type: 'string'
        }
        {
          name: 'useragent'
          type: 'string'
        }
        {
          name: 'userip'
          type: 'string'
        }
        {
          name: 'userkey'
          type: 'string'
        }
        {
          name: 'userPrincipalName'
          type: 'string'
        }
        {
          name: 'web_universal_connector'
          type: 'string'
        }
      ]
      name: 'NetskopeAlerts_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_NetskopeEventsApplication_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'NetskopeEventsApplication_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
        {
          name: 'access_method'
          type: 'string'
        }
        {
          name: 'action'
          type: 'string'
        }
        {
          name: 'activity'
          type: 'string'
        }
        {
          name: 'alert'
          type: 'string'
        }
        {
          name: 'alert_type'
          type: 'string'
        }
        {
          name: 'app'
          type: 'string'
        }
        {
          name: 'app_activity'
          type: 'string'
        }
        {
          name: 'app_sessionid'
          type: 'string'
        }
        {
          name: 'appcategory'
          type: 'string'
        }
        {
          name: 'appsuite'
          type: 'string'
        }
        {
          name: 'audit_category'
          type: 'string'
        }
        {
          name: 'audit_type'
          type: 'string'
        }
        {
          name: 'browser'
          type: 'string'
        }
        {
          name: 'browser_sessionid'
          type: 'string'
        }
        {
          name: 'browser_version'
          type: 'string'
        }
        {
          name: 'category'
          type: 'string'
        }
        {
          name: 'cci'
          type: 'int'
        }
        {
          name: 'ccl'
          type: 'string'
        }
        {
          name: 'channel_id'
          type: 'string'
        }
        {
          name: 'client_bytes'
          type: 'int'
        }
        {
          name: 'conn_duration'
          type: 'int'
        }
        {
          name: 'connectionid'
          type: 'string'
        }
        {
          name: 'CononicalName'
          type: 'string'
        }
        {
          name: 'count_i'
          type: 'int'
        }
        {
          name: 'custom_connector'
          type: 'string'
        }
        {
          name: 'data_center'
          type: 'string'
        }
        {
          name: 'data_type'
          type: 'string'
        }
        {
          name: 'device'
          type: 'string'
        }
        {
          name: 'device_classification'
          type: 'string'
        }
        {
          name: 'dlp_file'
          type: 'string'
        }
        {
          name: 'dlp_incidentid'
          type: 'string'
        }
        {
          name: 'dlp_is_unique_count'
          type: 'string'
        }
        {
          name: 'dlp_mail_parent_id'
          type: 'string'
        }
        {
          name: 'dlp_parentid'
          type: 'string'
        }
        {
          name: 'dlp_profile'
          type: 'string'
        }
        {
          name: 'dlp_rule'
          type: 'string'
        }
        {
          name: 'dlp_rule_count'
          type: 'int'
        }
        {
          name: 'dlp_rule_severity'
          type: 'string'
        }
        {
          name: 'dlp_unique_count'
          type: 'int'
        }
        {
          name: 'dst_country'
          type: 'string'
        }
        {
          name: 'dst_geoip_src'
          type: 'int'
        }
        {
          name: 'dst_latitude'
          type: 'int'
        }
        {
          name: 'dst_location'
          type: 'string'
        }
        {
          name: 'dst_longitude'
          type: 'int'
        }
        {
          name: 'dst_region'
          type: 'string'
        }
        {
          name: 'dst_timezone'
          type: 'string'
        }
        {
          name: 'dst_zipcode'
          type: 'string'
        }
        {
          name: 'dsthost'
          type: 'string'
        }
        {
          name: 'dstip'
          type: 'string'
        }
        {
          name: 'dstport'
          type: 'int'
        }
        {
          name: 'exposure'
          type: 'string'
        }
        {
          name: 'file_lang'
          type: 'string'
        }
        {
          name: 'file_path'
          type: 'string'
        }
        {
          name: 'file_size'
          type: 'int'
        }
        {
          name: 'file_type'
          type: 'string'
        }
        {
          name: 'from_user'
          type: 'string'
        }
        {
          name: 'from_user_category'
          type: 'string'
        }
        {
          name: 'fromlogs'
          type: 'string'
        }
        {
          name: 'hostname'
          type: 'string'
        }
        {
          name: 'instance'
          type: 'string'
        }
        {
          name: 'instance_id'
          type: 'string'
        }
        {
          name: 'internal_collaborator_count'
          type: 'int'
        }
        {
          name: 'log_file_name'
          type: 'string'
        }
        {
          name: 'logintype'
          type: 'string'
        }
        {
          name: 'loginurl'
          type: 'string'
        }
        {
          name: 'managed_app'
          type: 'string'
        }
        {
          name: 'managementID'
          type: 'string'
        }
        {
          name: 'md5'
          type: 'string'
        }
        {
          name: 'mime_type'
          type: 'string'
        }
        {
          name: 'modified'
          type: 'int'
        }
        {
          name: 'netskope_activity'
          type: 'string'
        }
        {
          name: 'netskope_pop'
          type: 'string'
        }
        {
          name: 'notify_template'
          type: 'string'
        }
        {
          name: 'nsdeviceuid'
          type: 'string'
        }
        {
          name: 'numbytes'
          type: 'int'
        }
        {
          name: 'object'
          type: 'string'
        }
        {
          name: 'object_id'
          type: 'string'
        }
        {
          name: 'object_type'
          type: 'string'
        }
        {
          name: 'org'
          type: 'string'
        }
        {
          name: 'organization_unit'
          type: 'string'
        }
        {
          name: 'orignal_file_path'
          type: 'string'
        }
        {
          name: 'os'
          type: 'string'
        }
        {
          name: 'os_version'
          type: 'string'
        }
        {
          name: 'other_categories'
          type: 'dynamic'
        }
        {
          name: 'outer_doc_type'
          type: 'int'
        }
        {
          name: 'owner'
          type: 'string'
        }
        {
          name: 'page'
          type: 'string'
        }
        {
          name: 'page_site'
          type: 'string'
        }
        {
          name: 'parent_id'
          type: 'string'
        }
        {
          name: 'policy'
          type: 'string'
        }
        {
          name: 'policy_id'
          type: 'string'
        }
        {
          name: 'protocol'
          type: 'string'
        }
        {
          name: 'referer'
          type: 'string'
        }
        {
          name: 'req_cnt'
          type: 'int'
        }
        {
          name: 'requestid'
          type: 'string'
        }
        {
          name: 'resp_cnt'
          type: 'int'
        }
        {
          name: 'sAMAccountName'
          type: 'string'
        }
        {
          name: 'sanctioned_instance'
          type: 'string'
        }
        {
          name: 'scan_type'
          type: 'string'
        }
        {
          name: 'serial'
          type: 'string'
        }
        {
          name: 'server_bytes'
          type: 'int'
        }
        {
          name: 'sessionid'
          type: 'string'
        }
        {
          name: 'severity'
          type: 'string'
        }
        {
          name: 'sfwder'
          type: 'string'
        }
        {
          name: 'sha256'
          type: 'string'
        }
        {
          name: 'shared_with'
          type: 'string'
        }
        {
          name: 'site'
          type: 'string'
        }
        {
          name: 'smtp_to'
          type: 'dynamic'
        }
        {
          name: 'src_country'
          type: 'string'
        }
        {
          name: 'src_geoip_src'
          type: 'int'
        }
        {
          name: 'src_latitude'
          type: 'int'
        }
        {
          name: 'src_location'
          type: 'string'
        }
        {
          name: 'src_longitude'
          type: 'int'
        }
        {
          name: 'src_region'
          type: 'string'
        }
        {
          name: 'src_time'
          type: 'string'
        }
        {
          name: 'src_timezone'
          type: 'string'
        }
        {
          name: 'src_zipcode'
          type: 'string'
        }
        {
          name: 'srcip'
          type: 'string'
        }
        {
          name: 'suppression_end_time'
          type: 'int'
        }
        {
          name: 'suppression_key'
          type: 'string'
        }
        {
          name: 'suppression_start_time'
          type: 'int'
        }
        {
          name: 'telemetry_app'
          type: 'string'
        }
        {
          name: 'timestamp'
          type: 'int'
        }
        {
          name: 'title_s'
          type: 'string'
        }
        {
          name: 'to_user'
          type: 'string'
        }
        {
          name: 'total_collaborator_count'
          type: 'int'
        }
        {
          name: 'traffic_type'
          type: 'string'
        }
        {
          name: 'transactionid'
          type: 'string'
        }
        {
          name: 'true_obj_category'
          type: 'string'
        }
        {
          name: 'true_obj_type'
          type: 'string'
        }
        {
          name: 'tss_mode'
          type: 'string'
        }
        {
          name: 'type_s'
          type: 'string'
        }
        {
          name: 'universal_connector'
          type: 'string'
        }
        {
          name: 'ur_normalized'
          type: 'string'
        }
        {
          name: 'url'
          type: 'string'
        }
        {
          name: 'user'
          type: 'string'
        }
        {
          name: 'user_category'
          type: 'string'
        }
        {
          name: 'user_id'
          type: 'string'
        }
        {
          name: 'useragent'
          type: 'string'
        }
        {
          name: 'userip'
          type: 'string'
        }
        {
          name: 'userkey'
          type: 'string'
        }
        {
          name: 'userPrincipalName'
          type: 'string'
        }
        {
          name: 'web_universal_connector'
          type: 'string'
        }
        {
          name: 'workspace'
          type: 'string'
        }
        {
          name: 'workspace_id'
          type: 'string'
        }
      ]
      name: 'NetskopeEventsApplication_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_NetskopeEventsAudit_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'NetskopeEventsAudit_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
        {
          name: 'audit_log_event'
          type: 'string'
        }
        {
          name: 'ccl'
          type: 'string'
        }
        {
          name: 'count_i'
          type: 'int'
        }
        {
          name: 'organization_unit'
          type: 'string'
        }
        {
          name: 'sAMAccountName'
          type: 'string'
        }
        {
          name: 'severity_level'
          type: 'int'
        }
        {
          name: 'supporting_data'
          type: 'dynamic'
        }
        {
          name: 'timestamp'
          type: 'int'
        }
        {
          name: 'type_s'
          type: 'string'
        }
        {
          name: 'ur_normalized'
          type: 'string'
        }
        {
          name: 'user'
          type: 'string'
        }
        {
          name: 'userPrincipalName'
          type: 'string'
        }
      ]
      name: 'NetskopeEventsAudit_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_NetskopeEventsConnection_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'NetskopeEventsConnection_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
        {
          name: 'access_method'
          type: 'string'
        }
        {
          name: 'app'
          type: 'string'
        }
        {
          name: 'app_sessionid'
          type: 'string'
        }
        {
          name: 'appcategory'
          type: 'string'
        }
        {
          name: 'browser'
          type: 'string'
        }
        {
          name: 'browser_sessionid'
          type: 'string'
        }
        {
          name: 'browser_version'
          type: 'string'
        }
        {
          name: 'bypass_reason'
          type: 'string'
        }
        {
          name: 'bypass_traffic'
          type: 'string'
        }
        {
          name: 'category'
          type: 'string'
        }
        {
          name: 'cci'
          type: 'int'
        }
        {
          name: 'ccl'
          type: 'string'
        }
        {
          name: 'client_bytes'
          type: 'int'
        }
        {
          name: 'conn_duration'
          type: 'int'
        }
        {
          name: 'conn_endtime'
          type: 'int'
        }
        {
          name: 'conn_starttime'
          type: 'int'
        }
        {
          name: 'connectionid'
          type: 'string'
        }
        {
          name: 'CononicalName'
          type: 'string'
        }
        {
          name: 'count_i'
          type: 'int'
        }
        {
          name: 'device'
          type: 'string'
        }
        {
          name: 'domain'
          type: 'string'
        }
        {
          name: 'dst_country'
          type: 'string'
        }
        {
          name: 'dst_geoip_src'
          type: 'int'
        }
        {
          name: 'dst_latitude'
          type: 'int'
        }
        {
          name: 'dst_location'
          type: 'string'
        }
        {
          name: 'dst_longitude'
          type: 'int'
        }
        {
          name: 'dst_region'
          type: 'string'
        }
        {
          name: 'dst_timezone'
          type: 'string'
        }
        {
          name: 'dst_zipcode'
          type: 'string'
        }
        {
          name: 'dsthost'
          type: 'string'
        }
        {
          name: 'dstip'
          type: 'string'
        }
        {
          name: 'dstport'
          type: 'int'
        }
        {
          name: 'dynamic_classification'
          type: 'string'
        }
        {
          name: 'forward_to_proxy_profile'
          type: 'string'
        }
        {
          name: 'fromlogs'
          type: 'string'
        }
        {
          name: 'hostname'
          type: 'string'
        }
        {
          name: 'http_transaction_count'
          type: 'int'
        }
        {
          name: 'log_file_name'
          type: 'string'
        }
        {
          name: 'netskope_pop'
          type: 'string'
        }
        {
          name: 'network'
          type: 'string'
        }
        {
          name: 'numbytes'
          type: 'int'
        }
        {
          name: 'org'
          type: 'string'
        }
        {
          name: 'organization_unit'
          type: 'string'
        }
        {
          name: 'os'
          type: 'string'
        }
        {
          name: 'os_version'
          type: 'string'
        }
        {
          name: 'page'
          type: 'string'
        }
        {
          name: 'policy'
          type: 'string'
        }
        {
          name: 'protocol'
          type: 'string'
        }
        {
          name: 'req_cnt'
          type: 'int'
        }
        {
          name: 'requestid'
          type: 'string'
        }
        {
          name: 'resp_cnt'
          type: 'int'
        }
        {
          name: 'resp_content_len'
          type: 'int'
        }
        {
          name: 'resp_content_type'
          type: 'string'
        }
        {
          name: 'sAMAccountName'
          type: 'string'
        }
        {
          name: 'serial'
          type: 'string'
        }
        {
          name: 'server_bytes'
          type: 'int'
        }
        {
          name: 'sessionid'
          type: 'string'
        }
        {
          name: 'severity'
          type: 'string'
        }
        {
          name: 'sfwder'
          type: 'string'
        }
        {
          name: 'site'
          type: 'string'
        }
        {
          name: 'src_country'
          type: 'string'
        }
        {
          name: 'src_geoip_src'
          type: 'int'
        }
        {
          name: 'src_latitude'
          type: 'int'
        }
        {
          name: 'src_location'
          type: 'string'
        }
        {
          name: 'src_longitude'
          type: 'int'
        }
        {
          name: 'src_region'
          type: 'string'
        }
        {
          name: 'src_time'
          type: 'string'
        }
        {
          name: 'src_timezone'
          type: 'string'
        }
        {
          name: 'src_zipcode'
          type: 'string'
        }
        {
          name: 'srcip'
          type: 'string'
        }
        {
          name: 'ssl_decrypt_policy'
          type: 'string'
        }
        {
          name: 'suppression_end_time'
          type: 'int'
        }
        {
          name: 'suppression_start_time'
          type: 'int'
        }
        {
          name: 'timestamp'
          type: 'int'
        }
        {
          name: 'traffic_type'
          type: 'string'
        }
        {
          name: 'transactionid'
          type: 'string'
        }
        {
          name: 'type_s'
          type: 'string'
        }
        {
          name: 'ur_normalized'
          type: 'string'
        }
        {
          name: 'url'
          type: 'string'
        }
        {
          name: 'user'
          type: 'string'
        }
        {
          name: 'user_generated'
          type: 'string'
        }
        {
          name: 'useragent'
          type: 'string'
        }
        {
          name: 'userip'
          type: 'string'
        }
        {
          name: 'userkey'
          type: 'string'
        }
        {
          name: 'userPrincipalName'
          type: 'string'
        }
      ]
      name: 'NetskopeEventsConnection_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_NetskopeEventsDLP_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'NetskopeEventsDLP_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
        {
          name: 'title_s'
          type: 'string'
        }
        {
          name: 'object'
          type: 'string'
        }
        {
          name: 'app'
          type: 'string'
        }
        {
          name: 'site'
          type: 'string'
        }
        {
          name: 'status'
          type: 'string'
        }
        {
          name: 'assignee'
          type: 'string'
        }
        {
          name: 'severity'
          type: 'string'
        }
        {
          name: 'instance_id'
          type: 'string'
        }
        {
          name: 'timestamp'
          type: 'int'
        }
        {
          name: 'exposure'
          type: 'string'
        }
        {
          name: 'acting_user'
          type: 'string'
        }
        {
          name: 'user'
          type: 'string'
        }
        {
          name: 'file_path'
          type: 'string'
        }
        {
          name: 'file_size'
          type: 'int'
        }
        {
          name: 'file_type'
          type: 'string'
        }
        {
          name: 'dlp_match_info'
          type: 'dynamic'
        }
        {
          name: 'inline_dlp_match_info'
          type: 'dynamic'
        }
        {
          name: 'access_method'
          type: 'string'
        }
        {
          name: 'activity'
          type: 'string'
        }
        {
          name: 'instance'
          type: 'string'
        }
        {
          name: 'url'
          type: 'string'
        }
        {
          name: 'object_type'
          type: 'string'
        }
        {
          name: 'owner'
          type: 'string'
        }
        {
          name: 'owner_pdl'
          type: 'string'
        }
        {
          name: 'file_lang'
          type: 'string'
        }
        {
          name: 'true_obj_category'
          type: 'string'
        }
        {
          name: 'true_obj_type'
          type: 'string'
        }
        {
          name: 'dlp_incidentid'
          type: 'string'
        }
        {
          name: 'latest_incidentid'
          type: 'string'
        }
        {
          name: 'dlp_parentid'
          type: 'string'
        }
        {
          name: 'from_user'
          type: 'string'
        }
        {
          name: 'md5'
          type: 'string'
        }
        {
          name: 'connectionid'
          type: 'string'
        }
        {
          name: 'app_sessionid'
          type: 'string'
        }
        {
          name: 'referer'
          type: 'string'
        }
        {
          name: 'dst_location'
          type: 'string'
        }
        {
          name: 'src_location'
          type: 'string'
        }
        {
          name: 'channel'
          type: 'string'
        }
        {
          name: 'to_user'
          type: 'string'
        }
        {
          name: 'cc'
          type: 'string'
        }
        {
          name: 'bcc'
          type: 'string'
        }
        {
          name: 'classification'
          type: 'string'
        }
        {
          name: 'user_id'
          type: 'string'
        }
        {
          name: 'destination_app'
          type: 'string'
        }
        {
          name: 'destination_instance_id'
          type: 'string'
        }
        {
          name: 'zip_file_id'
          type: 'string'
        }
        {
          name: 'original_file_snapshot_id'
          type: 'string'
        }
        {
          name: 'dlp_file'
          type: 'string'
        }
      ]
      name: 'NetskopeEventsDLP_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_NetskopeEventsEndpoint_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'NetskopeEventsEndpoint_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
        {
          name: 'access_method'
          type: 'string'
        }
        {
          name: 'action'
          type: 'string'
        }
        {
          name: 'activity'
          type: 'string'
        }
        {
          name: 'activity_type'
          type: 'string'
        }
        {
          name: 'alert'
          type: 'string'
        }
        {
          name: 'alert_generated'
          type: 'boolean'
        }
        {
          name: 'alert_name'
          type: 'string'
        }
        {
          name: 'alert_type'
          type: 'string'
        }
        {
          name: 'app'
          type: 'string'
        }
        {
          name: 'computer_name'
          type: 'string'
        }
        {
          name: 'connection_type'
          type: 'string'
        }
        {
          name: 'destination_file_directory'
          type: 'string'
        }
        {
          name: 'destination_file_name'
          type: 'string'
        }
        {
          name: 'destination_file_path'
          type: 'string'
        }
        {
          name: 'device'
          type: 'string'
        }
        {
          name: 'device_id'
          type: 'string'
        }
        {
          name: 'device_name'
          type: 'string'
        }
        {
          name: 'device_sn'
          type: 'string'
        }
        {
          name: 'device_type'
          type: 'string'
        }
        {
          name: 'dlp_incidentid'
          type: 'string'
        }
        {
          name: 'dlp_profile'
          type: 'string'
        }
        {
          name: 'dlp_profile_name'
          type: 'string'
        }
        {
          name: 'dlp_rule'
          type: 'string'
        }
        {
          name: 'driver'
          type: 'string'
        }
        {
          name: 'event_recovered'
          type: 'boolean'
        }
        {
          name: 'executable_hash'
          type: 'string'
        }
        {
          name: 'executable_signed'
          type: 'boolean'
        }
        {
          name: 'file_origin'
          type: 'string'
        }
        {
          name: 'file_size'
          type: 'int'
        }
        {
          name: 'file_type'
          type: 'string'
        }
        {
          name: 'incidentid'
          type: 'string'
        }
        {
          name: 'justification'
          type: 'string'
        }
        {
          name: 'location'
          type: 'string'
        }
        {
          name: 'md5'
          type: 'string'
        }
        {
          name: 'os'
          type: 'string'
        }
        {
          name: 'os_details'
          type: 'string'
        }
        {
          name: 'os_user_name'
          type: 'string'
        }
        {
          name: 'pid'
          type: 'string'
        }
        {
          name: 'policy_action'
          type: 'string'
        }
        {
          name: 'policy_action_enforced'
          type: 'string'
        }
        {
          name: 'policy_name'
          type: 'string'
        }
        {
          name: 'policy_name_enforced'
          type: 'string'
        }
        {
          name: 'policy_version'
          type: 'string'
        }
        {
          name: 'port'
          type: 'string'
        }
        {
          name: 'printer_identifier'
          type: 'string'
        }
        {
          name: 'process_cert_subject'
          type: 'string'
        }
        {
          name: 'process_name'
          type: 'string'
        }
        {
          name: 'process_path'
          type: 'string'
        }
        {
          name: 'product_id'
          type: 'string'
        }
        {
          name: 'sha256'
          type: 'string'
        }
        {
          name: 'source_file_directory'
          type: 'string'
        }
        {
          name: 'source_file_name'
          type: 'string'
        }
        {
          name: 'sub_type'
          type: 'string'
        }
        {
          name: 'timestamp'
          type: 'int'
        }
        {
          name: 'type_s'
          type: 'string'
        }
        {
          name: 'unc_path'
          type: 'string'
        }
        {
          name: 'user'
          type: 'string'
        }
        {
          name: 'vendor_id'
          type: 'string'
        }
      ]
      name: 'NetskopeEventsEndpoint_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_NetskopeEventsInfrastructure_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'NetskopeEventsInfrastructure_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
        {
          name: 'boolean_metric_value'
          type: 'string'
        }
        {
          name: 'hostname'
          type: 'string'
        }
        {
          name: 'metric_name'
          type: 'string'
        }
        {
          name: 'metric_true_count'
          type: 'string'
        }
        {
          name: 'metric_type'
          type: 'string'
        }
        {
          name: 'metric_value'
          type: 'string'
        }
        {
          name: 'package_version'
          type: 'string'
        }
        {
          name: 'serial'
          type: 'string'
        }
        {
          name: 'timestamp'
          type: 'int'
        }
      ]
      name: 'NetskopeEventsInfrastructure_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_NetskopeEventsNetwork_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'NetskopeEventsNetwork_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
        {
          name: 'access_method'
          type: 'string'
        }
        {
          name: 'action'
          type: 'string'
        }
        {
          name: 'app'
          type: 'string'
        }
        {
          name: 'appcategory'
          type: 'string'
        }
        {
          name: 'category'
          type: 'string'
        }
        {
          name: 'cci'
          type: 'int'
        }
        {
          name: 'ccl'
          type: 'string'
        }
        {
          name: 'client_bytes'
          type: 'int'
        }
        {
          name: 'client_packets'
          type: 'int'
        }
        {
          name: 'count_i'
          type: 'int'
        }
        {
          name: 'device'
          type: 'string'
        }
        {
          name: 'domain'
          type: 'string'
        }
        {
          name: 'dst_country'
          type: 'string'
        }
        {
          name: 'dst_geoip_src'
          type: 'int'
        }
        {
          name: 'dst_latitude'
          type: 'int'
        }
        {
          name: 'dst_location'
          type: 'string'
        }
        {
          name: 'dst_longitude'
          type: 'int'
        }
        {
          name: 'dst_region'
          type: 'string'
        }
        {
          name: 'dst_zipcode'
          type: 'string'
        }
        {
          name: 'dsthost'
          type: 'string'
        }
        {
          name: 'dstip'
          type: 'string'
        }
        {
          name: 'dstport'
          type: 'int'
        }
        {
          name: 'end_time'
          type: 'string'
        }
        {
          name: 'flow_status'
          type: 'string'
        }
        {
          name: 'hostname'
          type: 'string'
        }
        {
          name: 'ip_protocol'
          type: 'string'
        }
        {
          name: 'netskope_pop'
          type: 'string'
        }
        {
          name: 'network_session_id'
          type: 'string'
        }
        {
          name: 'num_sessions'
          type: 'int'
        }
        {
          name: 'numbytes'
          type: 'int'
        }
        {
          name: 'organization_unit'
          type: 'string'
        }
        {
          name: 'os'
          type: 'string'
        }
        {
          name: 'os_version'
          type: 'string'
        }
        {
          name: 'policy'
          type: 'string'
        }
        {
          name: 'pop_id'
          type: 'string'
        }
        {
          name: 'protocol'
          type: 'string'
        }
        {
          name: 'protocol_port'
          type: 'string'
        }
        {
          name: 'publisher_cn'
          type: 'string'
        }
        {
          name: 'publisher_name'
          type: 'string'
        }
        {
          name: 'sAMAccountName'
          type: 'string'
        }
        {
          name: 'server_bytes'
          type: 'int'
        }
        {
          name: 'server_packets'
          type: 'int'
        }
        {
          name: 'session_duration'
          type: 'int'
        }
        {
          name: 'site'
          type: 'string'
        }
        {
          name: 'src_country'
          type: 'string'
        }
        {
          name: 'src_geoip_src'
          type: 'int'
        }
        {
          name: 'src_latitude'
          type: 'int'
        }
        {
          name: 'src_location'
          type: 'string'
        }
        {
          name: 'src_longitude'
          type: 'int'
        }
        {
          name: 'src_region'
          type: 'string'
        }
        {
          name: 'src_zipcode'
          type: 'string'
        }
        {
          name: 'srcip'
          type: 'string'
        }
        {
          name: 'srcport'
          type: 'int'
        }
        {
          name: 'start_time'
          type: 'string'
        }
        {
          name: 'timestamp'
          type: 'int'
        }
        {
          name: 'total_packets'
          type: 'int'
        }
        {
          name: 'traffic_type'
          type: 'string'
        }
        {
          name: 'tunnel_id'
          type: 'string'
        }
        {
          name: 'tunnel_type'
          type: 'string'
        }
        {
          name: 'tunnel_up_time'
          type: 'int'
        }
        {
          name: 'type_s'
          type: 'string'
        }
        {
          name: 'ur_normalized'
          type: 'string'
        }
        {
          name: 'user'
          type: 'string'
        }
        {
          name: 'userip'
          type: 'string'
        }
        {
          name: 'userkey'
          type: 'string'
        }
        {
          name: 'userPrincipalName'
          type: 'string'
        }
      ]
      name: 'NetskopeEventsNetwork_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_NetskopeEventsPage_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'NetskopeEventsPage_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
        {
          name: 'access_method'
          type: 'string'
        }
        {
          name: 'app'
          type: 'string'
        }
        {
          name: 'app_sessionid'
          type: 'string'
        }
        {
          name: 'appcategory'
          type: 'string'
        }
        {
          name: 'browser'
          type: 'string'
        }
        {
          name: 'browser_sessionid'
          type: 'string'
        }
        {
          name: 'browser_version'
          type: 'string'
        }
        {
          name: 'bypass_reason'
          type: 'string'
        }
        {
          name: 'bypass_traffic'
          type: 'string'
        }
        {
          name: 'category'
          type: 'string'
        }
        {
          name: 'cci'
          type: 'int'
        }
        {
          name: 'ccl'
          type: 'string'
        }
        {
          name: 'client_bytes'
          type: 'int'
        }
        {
          name: 'conn_duration'
          type: 'int'
        }
        {
          name: 'conn_endtime'
          type: 'int'
        }
        {
          name: 'conn_starttime'
          type: 'int'
        }
        {
          name: 'connectionid'
          type: 'string'
        }
        {
          name: 'CononicalName'
          type: 'string'
        }
        {
          name: 'count_i'
          type: 'int'
        }
        {
          name: 'device'
          type: 'string'
        }
        {
          name: 'domain'
          type: 'string'
        }
        {
          name: 'dst_country'
          type: 'string'
        }
        {
          name: 'dst_geoip_src'
          type: 'int'
        }
        {
          name: 'dst_latitude'
          type: 'int'
        }
        {
          name: 'dst_location'
          type: 'string'
        }
        {
          name: 'dst_longitude'
          type: 'int'
        }
        {
          name: 'dst_region'
          type: 'string'
        }
        {
          name: 'dst_timezone'
          type: 'string'
        }
        {
          name: 'dst_zipcode'
          type: 'string'
        }
        {
          name: 'dsthost'
          type: 'string'
        }
        {
          name: 'dstip'
          type: 'string'
        }
        {
          name: 'dstport'
          type: 'int'
        }
        {
          name: 'dynamic_classification'
          type: 'string'
        }
        {
          name: 'forward_to_proxy_profile'
          type: 'string'
        }
        {
          name: 'fromlogs'
          type: 'string'
        }
        {
          name: 'hostname'
          type: 'string'
        }
        {
          name: 'http_transaction_count'
          type: 'int'
        }
        {
          name: 'log_file_name'
          type: 'string'
        }
        {
          name: 'netskope_pop'
          type: 'string'
        }
        {
          name: 'network'
          type: 'string'
        }
        {
          name: 'numbytes'
          type: 'int'
        }
        {
          name: 'org'
          type: 'string'
        }
        {
          name: 'organization_unit'
          type: 'string'
        }
        {
          name: 'os'
          type: 'string'
        }
        {
          name: 'os_version'
          type: 'string'
        }
        {
          name: 'page'
          type: 'string'
        }
        {
          name: 'policy'
          type: 'string'
        }
        {
          name: 'protocol'
          type: 'string'
        }
        {
          name: 'req_cnt'
          type: 'int'
        }
        {
          name: 'requestid'
          type: 'string'
        }
        {
          name: 'resp_cnt'
          type: 'int'
        }
        {
          name: 'resp_content_len'
          type: 'int'
        }
        {
          name: 'resp_content_type'
          type: 'string'
        }
        {
          name: 'sAMAccountName'
          type: 'string'
        }
        {
          name: 'serial'
          type: 'string'
        }
        {
          name: 'server_bytes'
          type: 'int'
        }
        {
          name: 'sessionid'
          type: 'string'
        }
        {
          name: 'severity'
          type: 'string'
        }
        {
          name: 'sfwder'
          type: 'string'
        }
        {
          name: 'site'
          type: 'string'
        }
        {
          name: 'src_country'
          type: 'string'
        }
        {
          name: 'src_geoip_src'
          type: 'int'
        }
        {
          name: 'src_latitude'
          type: 'int'
        }
        {
          name: 'src_location'
          type: 'string'
        }
        {
          name: 'src_longitude'
          type: 'int'
        }
        {
          name: 'src_region'
          type: 'string'
        }
        {
          name: 'src_time'
          type: 'string'
        }
        {
          name: 'src_timezone'
          type: 'string'
        }
        {
          name: 'src_zipcode'
          type: 'string'
        }
        {
          name: 'srcip'
          type: 'string'
        }
        {
          name: 'ssl_decrypt_policy'
          type: 'string'
        }
        {
          name: 'suppression_end_time'
          type: 'int'
        }
        {
          name: 'suppression_start_time'
          type: 'int'
        }
        {
          name: 'timestamp'
          type: 'int'
        }
        {
          name: 'traffic_type'
          type: 'string'
        }
        {
          name: 'transactionid'
          type: 'string'
        }
        {
          name: 'type_s'
          type: 'string'
        }
        {
          name: 'ur_normalized'
          type: 'string'
        }
        {
          name: 'url'
          type: 'string'
        }
        {
          name: 'user'
          type: 'string'
        }
        {
          name: 'user_generated'
          type: 'string'
        }
        {
          name: 'useragent'
          type: 'string'
        }
        {
          name: 'userip'
          type: 'string'
        }
        {
          name: 'userkey'
          type: 'string'
        }
        {
          name: 'userPrincipalName'
          type: 'string'
        }
      ]
      name: 'NetskopeEventsPage_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_ProofpointPODMailLog_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'ProofpointPODMailLog_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
        {
          name: 'id'
          type: 'string'
        }
        {
          name: 'data'
          type: 'string'
        }
        {
          name: 'eventTime'
          type: 'datetime'
        }
        {
          name: 'metadata'
          type: 'dynamic'
        }
        {
          name: 'pps'
          type: 'dynamic'
        }
        {
          name: 'sm'
          type: 'dynamic'
        }
        {
          name: 'tls'
          type: 'dynamic'
        }
      ]
      name: 'ProofpointPODMailLog_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_ProofpointPODMessage_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'ProofpointPODMessage_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
        {
          name: 'guid'
          type: 'string'
        }
        {
          name: 'eventTime'
          type: 'datetime'
        }
        {
          name: 'connection'
          type: 'dynamic'
        }
        {
          name: 'envelope'
          type: 'dynamic'
        }
        {
          name: 'msg'
          type: 'dynamic'
        }
        {
          name: 'pps'
          type: 'dynamic'
        }
        {
          name: 'metadata'
          type: 'dynamic'
        }
        {
          name: 'filter'
          type: 'dynamic'
        }
        {
          name: 'msgParts'
          type: 'dynamic'
        }
      ]
      name: 'ProofpointPODMessage_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_ProofPointTAP_MessagesBlocked_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'ProofPointTAP_MessagesBlocked_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          displayName: 'spamScore_d'
          name: 'spamScore_d'
          type: 'real'
        }
        {
          displayName: 'phishScore_d'
          name: 'phishScore_d'
          type: 'real'
        }
        {
          displayName: 'threatsInfoMap_s'
          name: 'threatsInfoMap_s'
          type: 'string'
        }
        {
          displayName: 'messageTime_t'
          name: 'messageTime_t'
          type: 'datetime'
        }
        {
          displayName: 'impostorScore_d'
          name: 'impostorScore_d'
          type: 'real'
        }
        {
          displayName: 'malwareScore_d'
          name: 'malwareScore_d'
          type: 'real'
        }
        {
          displayName: 'cluster_s'
          name: 'cluster_s'
          type: 'string'
        }
        {
          displayName: 'subject_s'
          name: 'subject_s'
          type: 'string'
        }
        {
          displayName: 'quarantineFolder_s'
          name: 'quarantineFolder_s'
          type: 'string'
        }
        {
          displayName: 'quarantineRule_s'
          name: 'quarantineRule_s'
          type: 'string'
        }
        {
          displayName: 'policyRoutes_s'
          name: 'policyRoutes_s'
          type: 'string'
        }
        {
          displayName: 'modulesRun_s'
          name: 'modulesRun_s'
          type: 'string'
        }
        {
          displayName: 'messageSize_d'
          name: 'messageSize_d'
          type: 'real'
        }
        {
          displayName: 'headerFrom_s'
          name: 'headerFrom_s'
          type: 'string'
        }
        {
          displayName: 'headerReplyTo_s'
          name: 'headerReplyTo_s'
          type: 'string'
        }
        {
          displayName: 'fromAddress_s'
          name: 'fromAddress_s'
          type: 'string'
        }
        {
          displayName: 'ccAddresses_s'
          name: 'ccAddresses_s'
          type: 'string'
        }
        {
          displayName: 'replyToAddress_s'
          name: 'replyToAddress_s'
          type: 'string'
        }
        {
          displayName: 'toAddresses_s'
          name: 'toAddresses_s'
          type: 'string'
        }
        {
          displayName: 'messageParts_s'
          name: 'messageParts_s'
          type: 'string'
        }
        {
          displayName: 'completelyRewritten_b'
          name: 'completelyRewritten_b'
          type: 'boolean'
        }
        {
          displayName: 'id_g'
          name: 'id_g'
          type: 'guid'
        }
        {
          displayName: 'QID_s'
          name: 'QID_s'
          type: 'string'
        }
        {
          displayName: 'GUID_s'
          name: 'GUID_s'
          type: 'string'
        }
        {
          displayName: 'sender_s'
          name: 'sender_s'
          type: 'string'
        }
        {
          displayName: 'recipient_s'
          name: 'recipient_s'
          type: 'string'
        }
        {
          displayName: 'senderIP_s'
          name: 'senderIP_s'
          type: 'string'
        }
        {
          displayName: 'messageID_s'
          name: 'messageID_s'
          type: 'string'
        }
        {
          displayName: 'xmailer_s'
          name: 'xmailer_s'
          type: 'string'
        }
      ]
      displayName: 'ProofPointTAP_MessagesBlocked_CL'
      name: 'ProofPointTAP_MessagesBlocked_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_ProofPointTAPClicksBlockedV2_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'ProofPointTAPClicksBlockedV2_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          name: 'campaignId'
          type: 'string'
        }
        {
          name: 'classification'
          type: 'string'
        }
        {
          name: 'clickIP'
          type: 'string'
        }
        {
          name: 'clickTime'
          type: 'datetime'
        }
        {
          name: 'GUID'
          type: 'string'
        }
        {
          name: 'id'
          type: 'string'
        }
        {
          name: 'messageID'
          type: 'string'
        }
        {
          name: 'recipient'
          type: 'string'
        }
        {
          name: 'sender'
          type: 'string'
        }
        {
          name: 'senderIP'
          type: 'string'
        }
        {
          name: 'threatID'
          type: 'string'
        }
        {
          name: 'threatStatus'
          type: 'string'
        }
        {
          name: 'threatTime'
          type: 'datetime'
        }
        {
          name: 'threatURL'
          type: 'string'
        }
        {
          name: 'url'
          type: 'string'
        }
        {
          name: 'userAgent'
          type: 'string'
        }
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
      ]
      name: 'ProofPointTAPClicksBlockedV2_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_ProofPointTAPClicksPermittedV2_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'ProofPointTAPClicksPermittedV2_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          name: 'campaignId'
          type: 'string'
        }
        {
          name: 'classification'
          type: 'string'
        }
        {
          name: 'clickIP'
          type: 'string'
        }
        {
          name: 'clickTime'
          type: 'datetime'
        }
        {
          name: 'GUID'
          type: 'string'
        }
        {
          name: 'id'
          type: 'string'
        }
        {
          name: 'messageID'
          type: 'string'
        }
        {
          name: 'recipient'
          type: 'string'
        }
        {
          name: 'sender'
          type: 'string'
        }
        {
          name: 'senderIP'
          type: 'string'
        }
        {
          name: 'threatID'
          type: 'string'
        }
        {
          name: 'threatStatus'
          type: 'string'
        }
        {
          name: 'threatTime'
          type: 'datetime'
        }
        {
          name: 'threatURL'
          type: 'string'
        }
        {
          name: 'url'
          type: 'string'
        }
        {
          name: 'userAgent'
          type: 'string'
        }
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
      ]
      name: 'ProofPointTAPClicksPermittedV2_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_ProofPointTAPMessagesBlocked_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'ProofPointTAPMessagesBlocked_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          displayName: 'headerReplyTo_s'
          name: 'headerReplyTo_s'
          type: 'string'
        }
        {
          displayName: 'xmailer_s'
          name: 'xmailer_s'
          type: 'string'
        }
        {
          displayName: 'spamScore_d'
          name: 'spamScore_d'
          type: 'real'
        }
        {
          displayName: 'phishScore_d'
          name: 'phishScore_d'
          type: 'real'
        }
        {
          displayName: 'threatsInfoMap_s'
          name: 'threatsInfoMap_s'
          type: 'string'
        }
        {
          displayName: 'messageTime_t'
          name: 'messageTime_t'
          type: 'datetime'
        }
        {
          displayName: 'impostorScore_d'
          name: 'impostorScore_d'
          type: 'real'
        }
        {
          displayName: 'malwareScore_d'
          name: 'malwareScore_d'
          type: 'real'
        }
        {
          displayName: 'cluster_s'
          name: 'cluster_s'
          type: 'string'
        }
        {
          displayName: 'subject_s'
          name: 'subject_s'
          type: 'string'
        }
        {
          displayName: 'quarantineFolder_s'
          name: 'quarantineFolder_s'
          type: 'string'
        }
        {
          displayName: 'quarantineRule_s'
          name: 'quarantineRule_s'
          type: 'string'
        }
        {
          displayName: 'policyRoutes_s'
          name: 'policyRoutes_s'
          type: 'string'
        }
        {
          displayName: 'modulesRun_s'
          name: 'modulesRun_s'
          type: 'string'
        }
        {
          displayName: 'messageSize_d'
          name: 'messageSize_d'
          type: 'real'
        }
        {
          displayName: 'headerFrom_s'
          name: 'headerFrom_s'
          type: 'string'
        }
        {
          displayName: 'fromAddress_s'
          name: 'fromAddress_s'
          type: 'string'
        }
        {
          displayName: 'ccAddresses_s'
          name: 'ccAddresses_s'
          type: 'string'
        }
        {
          displayName: 'replyToAddress_s'
          name: 'replyToAddress_s'
          type: 'string'
        }
        {
          displayName: 'toAddresses_s'
          name: 'toAddresses_s'
          type: 'string'
        }
        {
          displayName: 'messageParts_s'
          name: 'messageParts_s'
          type: 'string'
        }
        {
          displayName: 'completelyRewritten_b'
          name: 'completelyRewritten_b'
          type: 'boolean'
        }
        {
          displayName: 'id_g'
          name: 'id_g'
          type: 'guid'
        }
        {
          displayName: 'QID_s'
          name: 'QID_s'
          type: 'string'
        }
        {
          displayName: 'GUID_s'
          name: 'GUID_s'
          type: 'string'
        }
        {
          displayName: 'sender_s'
          name: 'sender_s'
          type: 'string'
        }
        {
          displayName: 'recipient_s'
          name: 'recipient_s'
          type: 'string'
        }
        {
          displayName: 'senderIP_s'
          name: 'senderIP_s'
          type: 'string'
        }
        {
          displayName: 'messageID_s'
          name: 'messageID_s'
          type: 'string'
        }
      ]
      displayName: 'ProofPointTAPMessagesBlocked_CL'
      name: 'ProofPointTAPMessagesBlocked_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_ProofPointTAPMessagesBlockedV2_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'ProofPointTAPMessagesBlockedV2_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          name: 'ccAddresses'
          type: 'dynamic'
        }
        {
          name: 'cluster'
          type: 'string'
        }
        {
          name: 'completelyRewritten'
          type: 'boolean'
        }
        {
          name: 'fromAddress'
          type: 'dynamic'
        }
        {
          name: 'GUID'
          type: 'string'
        }
        {
          name: 'headerFrom'
          type: 'string'
        }
        {
          name: 'headerReplyTo'
          type: 'string'
        }
        {
          name: 'id'
          type: 'string'
        }
        {
          name: 'impostorScore'
          type: 'int'
        }
        {
          name: 'malwareScore'
          type: 'int'
        }
        {
          name: 'messageID'
          type: 'string'
        }
        {
          name: 'messageParts'
          type: 'dynamic'
        }
        {
          name: 'messageSize'
          type: 'int'
        }
        {
          name: 'messageTime'
          type: 'datetime'
        }
        {
          name: 'modulesRun'
          type: 'dynamic'
        }
        {
          name: 'phishScore'
          type: 'int'
        }
        {
          name: 'policyRoutes'
          type: 'dynamic'
        }
        {
          name: 'QID'
          type: 'string'
        }
        {
          name: 'quarantineFolder'
          type: 'string'
        }
        {
          name: 'quarantineRule'
          type: 'string'
        }
        {
          name: 'recipient'
          type: 'dynamic'
        }
        {
          name: 'replyToAddress'
          type: 'dynamic'
        }
        {
          name: 'sender'
          type: 'string'
        }
        {
          name: 'senderIP'
          type: 'string'
        }
        {
          name: 'spamScore'
          type: 'int'
        }
        {
          name: 'subject'
          type: 'string'
        }
        {
          name: 'threatsInfoMap'
          type: 'dynamic'
        }
        {
          name: 'toAddresses'
          type: 'dynamic'
        }
        {
          name: 'xmailer'
          type: 'dynamic'
        }
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
      ]
      name: 'ProofPointTAPMessagesBlockedV2_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_ProofPointTAPMessagesDelivered_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'ProofPointTAPMessagesDelivered_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          displayName: 'quarantineFolder_s'
          name: 'quarantineFolder_s'
          type: 'string'
        }
        {
          displayName: 'quarantineRule_s'
          name: 'quarantineRule_s'
          type: 'string'
        }
        {
          displayName: 'headerReplyTo_s'
          name: 'headerReplyTo_s'
          type: 'string'
        }
        {
          displayName: 'xmailer_s'
          name: 'xmailer_s'
          type: 'string'
        }
        {
          displayName: 'spamScore_d'
          name: 'spamScore_d'
          type: 'real'
        }
        {
          displayName: 'phishScore_d'
          name: 'phishScore_d'
          type: 'real'
        }
        {
          displayName: 'threatsInfoMap_s'
          name: 'threatsInfoMap_s'
          type: 'string'
        }
        {
          displayName: 'messageTime_t'
          name: 'messageTime_t'
          type: 'datetime'
        }
        {
          displayName: 'impostorScore_d'
          name: 'impostorScore_d'
          type: 'real'
        }
        {
          displayName: 'malwareScore_d'
          name: 'malwareScore_d'
          type: 'real'
        }
        {
          displayName: 'cluster_s'
          name: 'cluster_s'
          type: 'string'
        }
        {
          displayName: 'subject_s'
          name: 'subject_s'
          type: 'string'
        }
        {
          displayName: 'policyRoutes_s'
          name: 'policyRoutes_s'
          type: 'string'
        }
        {
          displayName: 'modulesRun_s'
          name: 'modulesRun_s'
          type: 'string'
        }
        {
          displayName: 'messageSize_d'
          name: 'messageSize_d'
          type: 'real'
        }
        {
          displayName: 'headerFrom_s'
          name: 'headerFrom_s'
          type: 'string'
        }
        {
          displayName: 'fromAddress_s'
          name: 'fromAddress_s'
          type: 'string'
        }
        {
          displayName: 'ccAddresses_s'
          name: 'ccAddresses_s'
          type: 'string'
        }
        {
          displayName: 'replyToAddress_s'
          name: 'replyToAddress_s'
          type: 'string'
        }
        {
          displayName: 'toAddresses_s'
          name: 'toAddresses_s'
          type: 'string'
        }
        {
          displayName: 'messageParts_s'
          name: 'messageParts_s'
          type: 'string'
        }
        {
          displayName: 'completelyRewritten_b'
          name: 'completelyRewritten_b'
          type: 'boolean'
        }
        {
          displayName: 'id_g'
          name: 'id_g'
          type: 'guid'
        }
        {
          displayName: 'QID_s'
          name: 'QID_s'
          type: 'string'
        }
        {
          displayName: 'GUID_s'
          name: 'GUID_s'
          type: 'string'
        }
        {
          displayName: 'sender_s'
          name: 'sender_s'
          type: 'string'
        }
        {
          displayName: 'recipient_s'
          name: 'recipient_s'
          type: 'string'
        }
        {
          displayName: 'senderIP_s'
          name: 'senderIP_s'
          type: 'string'
        }
        {
          displayName: 'messageID_s'
          name: 'messageID_s'
          type: 'string'
        }
      ]
      displayName: 'ProofPointTAPMessagesDelivered_CL'
      name: 'ProofPointTAPMessagesDelivered_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_ProofPointTAPMessagesDeliveredV2_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'ProofPointTAPMessagesDeliveredV2_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          name: 'ccAddresses'
          type: 'dynamic'
        }
        {
          name: 'cluster'
          type: 'string'
        }
        {
          name: 'completelyRewritten'
          type: 'boolean'
        }
        {
          name: 'fromAddress'
          type: 'dynamic'
        }
        {
          name: 'GUID'
          type: 'string'
        }
        {
          name: 'headerFrom'
          type: 'string'
        }
        {
          name: 'headerReplyTo'
          type: 'string'
        }
        {
          name: 'id'
          type: 'string'
        }
        {
          name: 'impostorScore'
          type: 'int'
        }
        {
          name: 'malwareScore'
          type: 'int'
        }
        {
          name: 'messageID'
          type: 'string'
        }
        {
          name: 'messageParts'
          type: 'dynamic'
        }
        {
          name: 'messageSize'
          type: 'int'
        }
        {
          name: 'messageTime'
          type: 'datetime'
        }
        {
          name: 'modulesRun'
          type: 'dynamic'
        }
        {
          name: 'phishScore'
          type: 'int'
        }
        {
          name: 'policyRoutes'
          type: 'dynamic'
        }
        {
          name: 'QID'
          type: 'string'
        }
        {
          name: 'quarantineFolder'
          type: 'string'
        }
        {
          name: 'quarantineRule'
          type: 'string'
        }
        {
          name: 'recipient'
          type: 'dynamic'
        }
        {
          name: 'replyToAddress'
          type: 'dynamic'
        }
        {
          name: 'sender'
          type: 'string'
        }
        {
          name: 'senderIP'
          type: 'string'
        }
        {
          name: 'spamScore'
          type: 'int'
        }
        {
          name: 'subject'
          type: 'string'
        }
        {
          name: 'threatsInfoMap'
          type: 'dynamic'
        }
        {
          name: 'toAddresses'
          type: 'dynamic'
        }
        {
          name: 'xmailer'
          type: 'dynamic'
        }
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
      ]
      name: 'ProofPointTAPMessagesDeliveredV2_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_proofpointThreatProtectionMessages_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'proofpointThreatProtectionMessages_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          displayName: 'tapThreats_s'
          name: 'tapThreats_s'
          type: 'string'
        }
        {
          displayName: 'tapCampaigns_s'
          name: 'tapCampaigns_s'
          type: 'string'
        }
        {
          displayName: 'urls_s'
          name: 'urls_s'
          type: 'string'
        }
        {
          displayName: 'attachments_s'
          name: 'attachments_s'
          type: 'string'
        }
        {
          displayName: 'id_g'
          name: 'id_g'
          type: 'guid'
        }
        {
          displayName: 'vap_b'
          name: 'vap_b'
          type: 'boolean'
        }
        {
          displayName: 'sources_s'
          name: 'sources_s'
          type: 'string'
        }
        {
          displayName: 'email_id_g'
          name: 'email_id_g'
          type: 'guid'
        }
        {
          displayName: 'pps_guid_s'
          name: 'pps_guid_s'
          type: 'string'
        }
        {
          displayName: 'incidents_s'
          name: 'incidents_s'
          type: 'string'
        }
        {
          displayName: 'sender_id_g'
          name: 'sender_id_g'
          type: 'guid'
        }
        {
          displayName: 'tenant_id_g'
          name: 'tenant_id_g'
          type: 'guid'
        }
        {
          displayName: 'created_at_t'
          name: 'created_at_t'
          type: 'datetime'
        }
        {
          displayName: 'message_id_s'
          name: 'message_id_s'
          type: 'string'
        }
        {
          displayName: 'updated_at_t'
          name: 'updated_at_t'
          type: 'datetime'
        }
        {
          displayName: 'received_at_t'
          name: 'received_at_t'
          type: 'datetime'
        }
        {
          displayName: 'tap_cleared_b'
          name: 'tap_cleared_b'
          type: 'boolean'
        }
        {
          displayName: 'body_expired_b'
          name: 'body_expired_b'
          type: 'boolean'
        }
        {
          displayName: 'body_present_b'
          name: 'body_present_b'
          type: 'boolean'
        }
        {
          displayName: 'email_subject_s'
          name: 'email_subject_s'
          type: 'string'
        }
        {
          displayName: 'message_status_is_read_b'
          name: 'message_status_is_read_b'
          type: 'boolean'
        }
        {
          displayName: 'message_status_permitted_clicks_d'
          name: 'message_status_permitted_clicks_d'
          type: 'real'
        }
        {
          displayName: 'message_status_message_delivered_b'
          name: 'message_status_message_delivered_b'
          type: 'boolean'
        }
        {
          displayName: 'sender_address_s'
          name: 'sender_address_s'
          type: 'string'
        }
        {
          displayName: 'last_known_type_s'
          name: 'last_known_type_s'
          type: 'string'
        }
        {
          displayName: 'tap_threat_types_s'
          name: 'tap_threat_types_s'
          type: 'string'
        }
        {
          displayName: 'recipient_address_s'
          name: 'recipient_address_s'
          type: 'string'
        }
        {
          displayName: 'email_message_size_d'
          name: 'email_message_size_d'
          type: 'real'
        }
        {
          displayName: 'email_recipient_id_g'
          name: 'email_recipient_id_g'
          type: 'guid'
        }
        {
          displayName: 'remediation_status_s'
          name: 'remediation_status_s'
          type: 'string'
        }
        {
          displayName: 'tap_false_positive_b'
          name: 'tap_false_positive_b'
          type: 'boolean'
        }
        {
          displayName: 'abuse_reporter_rank_s'
          name: 'abuse_reporter_rank_s'
          type: 'string'
        }
        {
          displayName: 'mime_content_expired_b'
          name: 'mime_content_expired_b'
          type: 'boolean'
        }
        {
          displayName: 'mime_content_present_b'
          name: 'mime_content_present_b'
          type: 'boolean'
        }
        {
          displayName: 'received_time_t'
          name: 'received_time_t'
          type: 'datetime'
        }
        {
          displayName: 'disposition_s'
          name: 'disposition_s'
          type: 'string'
        }
        {
          displayName: 'clear_verdict_s'
          name: 'clear_verdict_s'
          type: 'string'
        }
        {
          displayName: 'clear_confidence_s'
          name: 'clear_confidence_s'
          type: 'string'
        }
        {
          displayName: 'quarantine_strategy_s'
          name: 'quarantine_strategy_s'
          type: 'string'
        }
        {
          displayName: 'click_block_exclusive_b'
          name: 'click_block_exclusive_b'
          type: 'boolean'
        }
        {
          displayName: 'remediation_status_context_s'
          name: 'remediation_status_context_s'
          type: 'string'
        }
      ]
      displayName: 'proofpointThreatProtectionMessages_CL'
      name: 'proofpointThreatProtectionMessages_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_proofpointThreatProtectionMessagesV2_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'proofpointThreatProtectionMessagesV2_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          name: 'abuse_reporter_rank'
          type: 'string'
        }
        {
          name: 'attachments'
          type: 'dynamic'
        }
        {
          name: 'body_expired'
          type: 'boolean'
        }
        {
          name: 'body_present'
          type: 'boolean'
        }
        {
          name: 'clear_confidence'
          type: 'string'
        }
        {
          name: 'clear_verdict'
          type: 'string'
        }
        {
          name: 'click_block_exclusive'
          type: 'boolean'
        }
        {
          name: 'created_at'
          type: 'datetime'
        }
        {
          name: 'disposition'
          type: 'string'
        }
        {
          name: 'email_id'
          type: 'string'
        }
        {
          name: 'email_message_size'
          type: 'int'
        }
        {
          name: 'email_recipient_id'
          type: 'string'
        }
        {
          name: 'email_subject'
          type: 'string'
        }
        {
          name: 'id'
          type: 'string'
        }
        {
          name: 'incidents'
          type: 'dynamic'
        }
        {
          name: 'last_known_type'
          type: 'string'
        }
        {
          name: 'message_id'
          type: 'string'
        }
        {
          name: 'message_status'
          type: 'dynamic'
        }
        {
          name: 'mime_content_expired'
          type: 'boolean'
        }
        {
          name: 'mime_content_present'
          type: 'boolean'
        }
        {
          name: 'pps_guid'
          type: 'string'
        }
        {
          name: 'quarantine_strategy'
          type: 'string'
        }
        {
          name: 'received_at'
          type: 'datetime'
        }
        {
          name: 'received_time'
          type: 'datetime'
        }
        {
          name: 'recipient_address'
          type: 'string'
        }
        {
          name: 'remediation_status'
          type: 'string'
        }
        {
          name: 'remediation_status_context'
          type: 'dynamic'
        }
        {
          name: 'sender_address'
          type: 'string'
        }
        {
          name: 'sender_id'
          type: 'string'
        }
        {
          name: 'sources'
          type: 'dynamic'
        }
        {
          name: 'tap_cleared'
          type: 'boolean'
        }
        {
          name: 'tap_false_positive'
          type: 'boolean'
        }
        {
          name: 'tap_threat_types'
          type: 'dynamic'
        }
        {
          name: 'tapCampaigns'
          type: 'dynamic'
        }
        {
          name: 'tapThreats'
          type: 'dynamic'
        }
        {
          name: 'tenant_id'
          type: 'string'
        }
        {
          name: 'updated_at'
          type: 'datetime'
        }
        {
          name: 'urls'
          type: 'dynamic'
        }
        {
          name: 'vap'
          type: 'boolean'
        }
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
      ]
      description: 'ingest logs into threatprotection custom table via logic app proofpoint_trap_messages'
      name: 'proofpointThreatProtectionMessagesV2_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_RedCanaryDetections_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'RedCanaryDetections_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          description: 'Serialized child process indicators associated with the Red Canary detection.'
          name: 'child_process_iocs_s'
          type: 'string'
        }
        {
          description: 'Serialized cross-process indicators associated with the Red Canary detection.'
          name: 'cross_process_iocs_s'
          type: 'string'
        }
        {
          description: 'Operating system family for the affected host.'
          name: 'host_os_family_s'
          type: 'string'
        }
        {
          description: 'Operating system version for the affected host.'
          name: 'host_os_version_s'
          type: 'string'
        }
        {
          description: 'Host name for the affected endpoint.'
          name: 'host_name_s'
          type: 'string'
        }
        {
          description: 'Fully qualified host name for the affected endpoint.'
          name: 'host_full_name_s'
          type: 'string'
        }
        {
          description: 'Serialized identities associated with the Red Canary detection.'
          name: 'identities_s'
          type: 'string'
        }
        {
          description: 'MITRE ATT&CK tactics associated with the detection.'
          name: 'tactics_s'
          type: 'string'
        }
        {
          description: 'Serialized process indicators associated with the Red Canary detection.'
          name: 'process_iocs_s'
          type: 'string'
        }
        {
          description: 'Serialized file modification indicators associated with the Red Canary detection.'
          name: 'file_modification_iocs_s'
          type: 'string'
        }
        {
          description: 'Serialized network connection indicators associated with the Red Canary detection.'
          name: 'network_connection_iocs_s'
          type: 'string'
        }
        {
          description: 'Serialized registry modification indicators associated with the Red Canary detection.'
          name: 'registry_modification_iocs_s'
          type: 'string'
        }
        {
          description: 'Unique Red Canary detection identifier.'
          name: 'detection_id_s'
          type: 'string'
        }
        {
          description: 'URL for the detection in Red Canary.'
          name: 'detection_url_s'
          type: 'string'
        }
        {
          description: 'Headline for the Red Canary detection.'
          name: 'detection_headline_s'
          type: 'string'
        }
        {
          description: 'Detection details provided by Red Canary.'
          name: 'detection_details_s'
          type: 'string'
        }
        {
          description: 'Severity assigned to the Red Canary detection.'
          name: 'detection_severity_s'
          type: 'string'
        }
      ]
      name: 'RedCanaryDetections_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_SentinelOne_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'SentinelOne_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          displayName: 'agentDetectionInfo_cloudProviders_Azure_cloudImage_s'
          name: 'agentDetectionInfo_cloudProviders_Azure_cloudImage_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_browserType_s'
          name: 'threatInfo_browserType_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_md5_g'
          name: 'threatInfo_md5_g'
          type: 'guid'
        }
        {
          displayName: 'alertInfo_dnsRequest_s'
          name: 'alertInfo_dnsRequest_s'
          type: 'string'
        }
        {
          displayName: 'alertInfo_dnsResponse_s'
          name: 'alertInfo_dnsResponse_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_rootProcessUpn_s'
          name: 'threatInfo_rootProcessUpn_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_agentUuid_s'
          name: 'agentDetectionInfo_agentUuid_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_agentUuid_s'
          name: 'agentRealtimeInfo_agentUuid_s'
          type: 'string'
        }
        {
          displayName: 'operationalStateExpiration_t'
          name: 'operationalStateExpiration_t'
          type: 'datetime'
        }
        {
          displayName: 'cloudProviders_Azure_azureResourceGroup_g'
          name: 'cloudProviders_Azure_azureResourceGroup_g'
          type: 'guid'
        }
        {
          displayName: 'creator_s'
          name: 'creator_s'
          type: 'string'
        }
        {
          displayName: 'creatorId_s'
          name: 'creatorId_s'
          type: 'string'
        }
        {
          displayName: 'inherits_b'
          name: 'inherits_b'
          type: 'boolean'
        }
        {
          displayName: 'isDefault_b'
          name: 'isDefault_b'
          type: 'boolean'
        }
        {
          displayName: 'name_s'
          name: 'name_s'
          type: 'string'
        }
        {
          displayName: 'registrationToken_s'
          name: 'registrationToken_s'
          type: 'string'
        }
        {
          displayName: 'totalAgents_d'
          name: 'totalAgents_d'
          type: 'real'
        }
        {
          displayName: 'type_s'
          name: 'type_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_scanAbortedAt_t'
          name: 'agentRealtimeInfo_scanAbortedAt_t'
          type: 'datetime'
        }
        {
          displayName: 'targetProcessInfo_tgtProcCmdLine_s'
          name: 'targetProcessInfo_tgtProcCmdLine_s'
          type: 'string'
        }
        {
          displayName: 'targetProcessInfo_tgtProcImagePath_s'
          name: 'targetProcessInfo_tgtProcImagePath_s'
          type: 'string'
        }
        {
          displayName: 'targetProcessInfo_tgtProcName_s'
          name: 'targetProcessInfo_tgtProcName_s'
          type: 'string'
        }
        {
          displayName: 'targetProcessInfo_tgtProcPid_s'
          name: 'targetProcessInfo_tgtProcPid_s'
          type: 'string'
        }
        {
          displayName: 'targetProcessInfo_tgtProcSignedStatus_s'
          name: 'targetProcessInfo_tgtProcSignedStatus_s'
          type: 'string'
        }
        {
          displayName: 'targetProcessInfo_tgtProcStorylineId_s'
          name: 'targetProcessInfo_tgtProcStorylineId_s'
          type: 'string'
        }
        {
          displayName: 'targetProcessInfo_tgtProcUid_s'
          name: 'targetProcessInfo_tgtProcUid_s'
          type: 'string'
        }
        {
          displayName: 'targetProcessInfo_tgtFileHashSha1_s'
          name: 'targetProcessInfo_tgtFileHashSha1_s'
          type: 'string'
        }
        {
          displayName: 'targetProcessInfo_tgtFileHashSha256_s'
          name: 'targetProcessInfo_tgtFileHashSha256_s'
          type: 'string'
        }
        {
          displayName: 'targetProcessInfo_tgtFileId_s'
          name: 'targetProcessInfo_tgtFileId_s'
          type: 'string'
        }
        {
          displayName: 'targetProcessInfo_tgtFilePath_s'
          name: 'targetProcessInfo_tgtFilePath_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_machineType_s'
          name: 'agentDetectionInfo_machineType_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_name_s'
          name: 'agentDetectionInfo_name_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_osFamily_s'
          name: 'agentDetectionInfo_osFamily_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_osName_s'
          name: 'agentDetectionInfo_osName_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_osRevision_s'
          name: 'agentDetectionInfo_osRevision_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_uuid_g'
          name: 'agentDetectionInfo_uuid_g'
          type: 'guid'
        }
        {
          displayName: 'agentDetectionInfo_version_s'
          name: 'agentDetectionInfo_version_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_id_s'
          name: 'agentRealtimeInfo_id_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_infected_b'
          name: 'agentRealtimeInfo_infected_b'
          type: 'boolean'
        }
        {
          displayName: 'agentRealtimeInfo_isActive_b'
          name: 'agentRealtimeInfo_isActive_b'
          type: 'boolean'
        }
        {
          displayName: 'agentRealtimeInfo_isDecommissioned_b'
          name: 'agentRealtimeInfo_isDecommissioned_b'
          type: 'boolean'
        }
        {
          displayName: 'agentRealtimeInfo_machineType_s'
          name: 'agentRealtimeInfo_machineType_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_name_s'
          name: 'agentRealtimeInfo_name_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_os_s'
          name: 'agentRealtimeInfo_os_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_uuid_g'
          name: 'agentRealtimeInfo_uuid_g'
          type: 'guid'
        }
        {
          displayName: 'alertInfo_alertId_s'
          name: 'alertInfo_alertId_s'
          type: 'string'
        }
        {
          displayName: 'alertInfo_analystVerdict_s'
          name: 'alertInfo_analystVerdict_s'
          type: 'string'
        }
        {
          displayName: 'alertInfo_createdAt_t'
          name: 'alertInfo_createdAt_t'
          type: 'datetime'
        }
        {
          displayName: 'alertInfo_dvEventId_s'
          name: 'alertInfo_dvEventId_s'
          type: 'string'
        }
        {
          displayName: 'alertInfo_eventType_s'
          name: 'alertInfo_eventType_s'
          type: 'string'
        }
        {
          displayName: 'alertInfo_hitType_s'
          name: 'alertInfo_hitType_s'
          type: 'string'
        }
        {
          displayName: 'alertInfo_incidentStatus_s'
          name: 'alertInfo_incidentStatus_s'
          type: 'string'
        }
        {
          displayName: 'alertInfo_isEdr_b'
          name: 'alertInfo_isEdr_b'
          type: 'boolean'
        }
        {
          displayName: 'alertInfo_registryKeyPath_s'
          name: 'alertInfo_registryKeyPath_s'
          type: 'string'
        }
        {
          displayName: 'alertInfo_registryPath_s'
          name: 'alertInfo_registryPath_s'
          type: 'string'
        }
        {
          displayName: 'alertInfo_registryValue_s'
          name: 'alertInfo_registryValue_s'
          type: 'string'
        }
        {
          displayName: 'alertInfo_reportedAt_t'
          name: 'alertInfo_reportedAt_t'
          type: 'datetime'
        }
        {
          displayName: 'alertInfo_source_s'
          name: 'alertInfo_source_s'
          type: 'string'
        }
        {
          displayName: 'alertInfo_updatedAt_t'
          name: 'alertInfo_updatedAt_t'
          type: 'datetime'
        }
        {
          displayName: 'ruleInfo_description_s'
          name: 'ruleInfo_description_s'
          type: 'string'
        }
        {
          displayName: 'ruleInfo_id_s'
          name: 'ruleInfo_id_s'
          type: 'string'
        }
        {
          displayName: 'ruleInfo_name_s'
          name: 'ruleInfo_name_s'
          type: 'string'
        }
        {
          displayName: 'ruleInfo_queryLang_s'
          name: 'ruleInfo_queryLang_s'
          type: 'string'
        }
        {
          displayName: 'ruleInfo_queryType_s'
          name: 'ruleInfo_queryType_s'
          type: 'string'
        }
        {
          displayName: 'ruleInfo_s1ql_s'
          name: 'ruleInfo_s1ql_s'
          type: 'string'
        }
        {
          displayName: 'ruleInfo_scopeLevel_s'
          name: 'ruleInfo_scopeLevel_s'
          type: 'string'
        }
        {
          displayName: 'ruleInfo_severity_s'
          name: 'ruleInfo_severity_s'
          type: 'string'
        }
        {
          displayName: 'ruleInfo_treatAsThreat_s'
          name: 'ruleInfo_treatAsThreat_s'
          type: 'string'
        }
        {
          displayName: 'sourceParentProcessInfo_commandline_s'
          name: 'sourceParentProcessInfo_commandline_s'
          type: 'string'
        }
        {
          displayName: 'sourceParentProcessInfo_fileHashMd5_g'
          name: 'sourceParentProcessInfo_fileHashMd5_g'
          type: 'guid'
        }
        {
          displayName: 'sourceParentProcessInfo_fileHashSha1_s'
          name: 'sourceParentProcessInfo_fileHashSha1_s'
          type: 'string'
        }
        {
          displayName: 'sourceParentProcessInfo_fileHashSha256_s'
          name: 'sourceParentProcessInfo_fileHashSha256_s'
          type: 'string'
        }
        {
          displayName: 'sourceParentProcessInfo_filePath_s'
          name: 'sourceParentProcessInfo_filePath_s'
          type: 'string'
        }
        {
          displayName: 'sourceParentProcessInfo_fileSignerIdentity_s'
          name: 'sourceParentProcessInfo_fileSignerIdentity_s'
          type: 'string'
        }
        {
          displayName: 'sourceParentProcessInfo_integrityLevel_s'
          name: 'sourceParentProcessInfo_integrityLevel_s'
          type: 'string'
        }
        {
          displayName: 'sourceParentProcessInfo_name_s'
          name: 'sourceParentProcessInfo_name_s'
          type: 'string'
        }
        {
          displayName: 'sourceParentProcessInfo_pid_s'
          name: 'sourceParentProcessInfo_pid_s'
          type: 'string'
        }
        {
          displayName: 'sourceParentProcessInfo_pidStarttime_t'
          name: 'sourceParentProcessInfo_pidStarttime_t'
          type: 'datetime'
        }
        {
          displayName: 'sourceParentProcessInfo_storyline_s'
          name: 'sourceParentProcessInfo_storyline_s'
          type: 'string'
        }
        {
          displayName: 'sourceParentProcessInfo_subsystem_s'
          name: 'sourceParentProcessInfo_subsystem_s'
          type: 'string'
        }
        {
          displayName: 'sourceParentProcessInfo_uniqueId_s'
          name: 'sourceParentProcessInfo_uniqueId_s'
          type: 'string'
        }
        {
          displayName: 'sourceParentProcessInfo_user_s'
          name: 'sourceParentProcessInfo_user_s'
          type: 'string'
        }
        {
          displayName: 'sourceProcessInfo_commandline_s'
          name: 'sourceProcessInfo_commandline_s'
          type: 'string'
        }
        {
          displayName: 'sourceProcessInfo_fileHashMd5_g'
          name: 'sourceProcessInfo_fileHashMd5_g'
          type: 'guid'
        }
        {
          displayName: 'sourceProcessInfo_fileHashSha1_s'
          name: 'sourceProcessInfo_fileHashSha1_s'
          type: 'string'
        }
        {
          displayName: 'sourceProcessInfo_fileHashSha256_s'
          name: 'sourceProcessInfo_fileHashSha256_s'
          type: 'string'
        }
        {
          displayName: 'sourceProcessInfo_filePath_s'
          name: 'sourceProcessInfo_filePath_s'
          type: 'string'
        }
        {
          displayName: 'sourceProcessInfo_fileSignerIdentity_s'
          name: 'sourceProcessInfo_fileSignerIdentity_s'
          type: 'string'
        }
        {
          displayName: 'sourceProcessInfo_integrityLevel_s'
          name: 'sourceProcessInfo_integrityLevel_s'
          type: 'string'
        }
        {
          displayName: 'sourceProcessInfo_name_s'
          name: 'sourceProcessInfo_name_s'
          type: 'string'
        }
        {
          displayName: 'sourceProcessInfo_pid_s'
          name: 'sourceProcessInfo_pid_s'
          type: 'string'
        }
        {
          displayName: 'sourceProcessInfo_pidStarttime_t'
          name: 'sourceProcessInfo_pidStarttime_t'
          type: 'datetime'
        }
        {
          displayName: 'sourceProcessInfo_storyline_s'
          name: 'sourceProcessInfo_storyline_s'
          type: 'string'
        }
        {
          displayName: 'sourceProcessInfo_subsystem_s'
          name: 'sourceProcessInfo_subsystem_s'
          type: 'string'
        }
        {
          displayName: 'sourceProcessInfo_uniqueId_s'
          name: 'sourceProcessInfo_uniqueId_s'
          type: 'string'
        }
        {
          displayName: 'sourceProcessInfo_user_s'
          name: 'sourceProcessInfo_user_s'
          type: 'string'
        }
        {
          displayName: 'targetProcessInfo_tgtFileCreatedAt_t'
          name: 'targetProcessInfo_tgtFileCreatedAt_t'
          type: 'datetime'
        }
        {
          displayName: 'targetProcessInfo_tgtFileModifiedAt_t'
          name: 'targetProcessInfo_tgtFileModifiedAt_t'
          type: 'datetime'
        }
        {
          displayName: 'targetProcessInfo_tgtProcIntegrityLevel_s'
          name: 'targetProcessInfo_tgtProcIntegrityLevel_s'
          type: 'string'
        }
        {
          displayName: 'targetProcessInfo_tgtProcessStartTime_t'
          name: 'targetProcessInfo_tgtProcessStartTime_t'
          type: 'datetime'
        }
        {
          displayName: 'threatInfo_cloudFilesHashVerdict_s'
          name: 'threatInfo_cloudFilesHashVerdict_s'
          type: 'string'
        }
        {
          displayName: 'comments_s'
          name: 'comments_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_cloudProviders_Azure_azureResourceGroup_s'
          name: 'agentDetectionInfo_cloudProviders_Azure_azureResourceGroup_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_cloudProviders_Azure_cloudAccount_g'
          name: 'agentDetectionInfo_cloudProviders_Azure_cloudAccount_g'
          type: 'guid'
        }
        {
          displayName: 'agentDetectionInfo_cloudProviders_Azure_cloudInstanceId_g'
          name: 'agentDetectionInfo_cloudProviders_Azure_cloudInstanceId_g'
          type: 'guid'
        }
        {
          displayName: 'agentDetectionInfo_cloudProviders_Azure_cloudInstanceSize_s'
          name: 'agentDetectionInfo_cloudProviders_Azure_cloudInstanceSize_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_cloudProviders_Azure_cloudLocation_s'
          name: 'agentDetectionInfo_cloudProviders_Azure_cloudLocation_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_cloudProviders_Azure_cloudTags_s'
          name: 'agentDetectionInfo_cloudProviders_Azure_cloudTags_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_agentLastLoggedInUpn_s'
          name: 'agentDetectionInfo_agentLastLoggedInUpn_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_agentDecommissionedAt_b'
          name: 'agentRealtimeInfo_agentDecommissionedAt_b'
          type: 'boolean'
        }
        {
          displayName: 'description_s'
          name: 'description_s'
          type: 'string'
        }
        {
          displayName: 'uuid_s'
          name: 'uuid_s'
          type: 'string'
        }
        {
          displayName: 'threatId_s'
          name: 'threatId_s'
          type: 'string'
        }
        {
          displayName: 'hash_s'
          name: 'hash_s'
          type: 'string'
        }
        {
          displayName: 'osFamily_s'
          name: 'osFamily_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_accountId_s'
          name: 'agentDetectionInfo_accountId_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_accountName_s'
          name: 'agentDetectionInfo_accountName_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_agentDetectionState_s'
          name: 'agentDetectionInfo_agentDetectionState_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_agentDomain_s'
          name: 'agentDetectionInfo_agentDomain_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_agentIpV4_s'
          name: 'agentDetectionInfo_agentIpV4_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_agentIpV6_s'
          name: 'agentDetectionInfo_agentIpV6_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_agentLastLoggedInUserName_s'
          name: 'agentDetectionInfo_agentLastLoggedInUserName_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_agentMitigationMode_s'
          name: 'agentDetectionInfo_agentMitigationMode_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_agentOsName_s'
          name: 'agentDetectionInfo_agentOsName_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_agentOsRevision_s'
          name: 'agentDetectionInfo_agentOsRevision_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_agentRegisteredAt_t'
          name: 'agentDetectionInfo_agentRegisteredAt_t'
          type: 'datetime'
        }
        {
          displayName: 'agentDetectionInfo_agentUuid_g'
          name: 'agentDetectionInfo_agentUuid_g'
          type: 'guid'
        }
        {
          displayName: 'agentDetectionInfo_agentVersion_s'
          name: 'agentDetectionInfo_agentVersion_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_assetVersion_s'
          name: 'agentDetectionInfo_assetVersion_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_externalIp_s'
          name: 'agentDetectionInfo_externalIp_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_groupId_s'
          name: 'agentDetectionInfo_groupId_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_groupName_s'
          name: 'agentDetectionInfo_groupName_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_siteId_s'
          name: 'agentDetectionInfo_siteId_s'
          type: 'string'
        }
        {
          displayName: 'agentDetectionInfo_siteName_s'
          name: 'agentDetectionInfo_siteName_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_accountId_s'
          name: 'agentRealtimeInfo_accountId_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_accountName_s'
          name: 'agentRealtimeInfo_accountName_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_activeThreats_d'
          name: 'agentRealtimeInfo_activeThreats_d'
          type: 'real'
        }
        {
          displayName: 'agentRealtimeInfo_agentComputerName_s'
          name: 'agentRealtimeInfo_agentComputerName_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_agentDomain_s'
          name: 'agentRealtimeInfo_agentDomain_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_agentId_s'
          name: 'agentRealtimeInfo_agentId_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_agentInfected_b'
          name: 'agentRealtimeInfo_agentInfected_b'
          type: 'boolean'
        }
        {
          displayName: 'agentRealtimeInfo_agentIsActive_b'
          name: 'agentRealtimeInfo_agentIsActive_b'
          type: 'boolean'
        }
        {
          displayName: 'agentRealtimeInfo_agentIsDecommissioned_b'
          name: 'agentRealtimeInfo_agentIsDecommissioned_b'
          type: 'boolean'
        }
        {
          displayName: 'agentRealtimeInfo_agentMachineType_s'
          name: 'agentRealtimeInfo_agentMachineType_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_agentMitigationMode_s'
          name: 'agentRealtimeInfo_agentMitigationMode_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_agentNetworkStatus_s'
          name: 'agentRealtimeInfo_agentNetworkStatus_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_agentOsName_s'
          name: 'agentRealtimeInfo_agentOsName_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_agentOsRevision_s'
          name: 'agentRealtimeInfo_agentOsRevision_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_agentOsType_s'
          name: 'agentRealtimeInfo_agentOsType_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_agentUuid_g'
          name: 'agentRealtimeInfo_agentUuid_g'
          type: 'guid'
        }
        {
          displayName: 'agentRealtimeInfo_agentVersion_s'
          name: 'agentRealtimeInfo_agentVersion_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_groupId_s'
          name: 'agentRealtimeInfo_groupId_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_groupName_s'
          name: 'agentRealtimeInfo_groupName_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_networkInterfaces_s'
          name: 'agentRealtimeInfo_networkInterfaces_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_operationalState_s'
          name: 'agentRealtimeInfo_operationalState_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_rebootRequired_b'
          name: 'agentRealtimeInfo_rebootRequired_b'
          type: 'boolean'
        }
        {
          displayName: 'agentRealtimeInfo_scanFinishedAt_t'
          name: 'agentRealtimeInfo_scanFinishedAt_t'
          type: 'datetime'
        }
        {
          displayName: 'agentRealtimeInfo_scanStartedAt_t'
          name: 'agentRealtimeInfo_scanStartedAt_t'
          type: 'datetime'
        }
        {
          displayName: 'agentRealtimeInfo_scanStatus_s'
          name: 'agentRealtimeInfo_scanStatus_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_siteId_s'
          name: 'agentRealtimeInfo_siteId_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_siteName_s'
          name: 'agentRealtimeInfo_siteName_s'
          type: 'string'
        }
        {
          displayName: 'agentRealtimeInfo_userActionsNeeded_s'
          name: 'agentRealtimeInfo_userActionsNeeded_s'
          type: 'string'
        }
        {
          displayName: 'indicators_s'
          name: 'indicators_s'
          type: 'string'
        }
        {
          displayName: 'mitigationStatus_s'
          name: 'mitigationStatus_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_analystVerdict_s'
          name: 'threatInfo_analystVerdict_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_analystVerdictDescription_s'
          name: 'threatInfo_analystVerdictDescription_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_automaticallyResolved_b'
          name: 'threatInfo_automaticallyResolved_b'
          type: 'boolean'
        }
        {
          displayName: 'threatInfo_certificateId_s'
          name: 'threatInfo_certificateId_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_classification_s'
          name: 'threatInfo_classification_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_classificationSource_s'
          name: 'threatInfo_classificationSource_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_collectionId_s'
          name: 'threatInfo_collectionId_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_confidenceLevel_s'
          name: 'threatInfo_confidenceLevel_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_createdAt_t'
          name: 'threatInfo_createdAt_t'
          type: 'datetime'
        }
        {
          displayName: 'threatInfo_detectionEngines_s'
          name: 'threatInfo_detectionEngines_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_detectionType_s'
          name: 'threatInfo_detectionType_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_engines_s'
          name: 'threatInfo_engines_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_externalTicketExists_b'
          name: 'threatInfo_externalTicketExists_b'
          type: 'boolean'
        }
        {
          displayName: 'threatInfo_failedActions_b'
          name: 'threatInfo_failedActions_b'
          type: 'boolean'
        }
        {
          displayName: 'threatInfo_fileExtension_s'
          name: 'threatInfo_fileExtension_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_fileExtensionType_s'
          name: 'threatInfo_fileExtensionType_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_filePath_s'
          name: 'threatInfo_filePath_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_fileSize_d'
          name: 'threatInfo_fileSize_d'
          type: 'real'
        }
        {
          displayName: 'threatInfo_fileVerificationType_s'
          name: 'threatInfo_fileVerificationType_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_identifiedAt_t'
          name: 'threatInfo_identifiedAt_t'
          type: 'datetime'
        }
        {
          displayName: 'threatInfo_incidentStatus_s'
          name: 'threatInfo_incidentStatus_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_incidentStatusDescription_s'
          name: 'threatInfo_incidentStatusDescription_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_initiatedBy_s'
          name: 'threatInfo_initiatedBy_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_initiatedByDescription_s'
          name: 'threatInfo_initiatedByDescription_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_isFileless_b'
          name: 'threatInfo_isFileless_b'
          type: 'boolean'
        }
        {
          displayName: 'threatInfo_isValidCertificate_b'
          name: 'threatInfo_isValidCertificate_b'
          type: 'boolean'
        }
        {
          displayName: 'threatInfo_maliciousProcessArguments_s'
          name: 'threatInfo_maliciousProcessArguments_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_mitigatedPreemptively_b'
          name: 'threatInfo_mitigatedPreemptively_b'
          type: 'boolean'
        }
        {
          displayName: 'threatInfo_mitigationStatus_s'
          name: 'threatInfo_mitigationStatus_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_mitigationStatusDescription_s'
          name: 'threatInfo_mitigationStatusDescription_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_originatorProcess_s'
          name: 'threatInfo_originatorProcess_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_pendingActions_b'
          name: 'threatInfo_pendingActions_b'
          type: 'boolean'
        }
        {
          displayName: 'threatInfo_processUser_s'
          name: 'threatInfo_processUser_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_publisherName_s'
          name: 'threatInfo_publisherName_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_reachedEventsLimit_b'
          name: 'threatInfo_reachedEventsLimit_b'
          type: 'boolean'
        }
        {
          displayName: 'threatInfo_rebootRequired_b'
          name: 'threatInfo_rebootRequired_b'
          type: 'boolean'
        }
        {
          displayName: 'threatInfo_sha1_s'
          name: 'threatInfo_sha1_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_sha256_s'
          name: 'threatInfo_sha256_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_storyline_s'
          name: 'threatInfo_storyline_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_threatId_s'
          name: 'threatInfo_threatId_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_threatName_s'
          name: 'threatInfo_threatName_s'
          type: 'string'
        }
        {
          displayName: 'threatInfo_updatedAt_t'
          name: 'threatInfo_updatedAt_t'
          type: 'datetime'
        }
        {
          displayName: 'whiteningOptions_s'
          name: 'whiteningOptions_s'
          type: 'string'
        }
        {
          displayName: 'agentUpdatedVersion_s'
          name: 'agentUpdatedVersion_s'
          type: 'string'
        }
        {
          displayName: 'cloudProviders_Azure_azureResourceGroup_s'
          name: 'cloudProviders_Azure_azureResourceGroup_s'
          type: 'string'
        }
        {
          displayName: 'cloudProviders_Azure_cloudAccount_g'
          name: 'cloudProviders_Azure_cloudAccount_g'
          type: 'guid'
        }
        {
          displayName: 'cloudProviders_Azure_cloudInstanceId_g'
          name: 'cloudProviders_Azure_cloudInstanceId_g'
          type: 'guid'
        }
        {
          displayName: 'cloudProviders_Azure_cloudInstanceSize_s'
          name: 'cloudProviders_Azure_cloudInstanceSize_s'
          type: 'string'
        }
        {
          displayName: 'cloudProviders_Azure_cloudLocation_s'
          name: 'cloudProviders_Azure_cloudLocation_s'
          type: 'string'
        }
        {
          displayName: 'cloudProviders_Azure_cloudTags_s'
          name: 'cloudProviders_Azure_cloudTags_s'
          type: 'string'
        }
        {
          displayName: 'cloudProviders_Azure_cloudImage_s'
          name: 'cloudProviders_Azure_cloudImage_s'
          type: 'string'
        }
        {
          displayName: 'osUsername_s'
          name: 'osUsername_s'
          type: 'string'
        }
        {
          displayName: 'machineSid_g'
          name: 'machineSid_g'
          type: 'guid'
        }
        {
          displayName: 'accountId_s'
          name: 'accountId_s'
          type: 'string'
        }
        {
          displayName: 'accountName_s'
          name: 'accountName_s'
          type: 'string'
        }
        {
          displayName: 'activityType_d'
          name: 'activityType_d'
          type: 'real'
        }
        {
          displayName: 'activityUuid_g'
          name: 'activityUuid_g'
          type: 'guid'
        }
        {
          displayName: 'agentId_s'
          name: 'agentId_s'
          type: 'string'
        }
        {
          displayName: 'createdAt_t'
          name: 'createdAt_t'
          type: 'datetime'
        }
        {
          displayName: 'groupId_s'
          name: 'groupId_s'
          type: 'string'
        }
        {
          displayName: 'groupName_s'
          name: 'groupName_s'
          type: 'string'
        }
        {
          displayName: 'id_s'
          name: 'id_s'
          type: 'string'
        }
        {
          displayName: 'primaryDescription_s'
          name: 'primaryDescription_s'
          type: 'string'
        }
        {
          displayName: 'siteId_s'
          name: 'siteId_s'
          type: 'string'
        }
        {
          displayName: 'siteName_s'
          name: 'siteName_s'
          type: 'string'
        }
        {
          displayName: 'updatedAt_t'
          name: 'updatedAt_t'
          type: 'datetime'
        }
        {
          displayName: 'userId_s'
          name: 'userId_s'
          type: 'string'
        }
        {
          displayName: 'event_name_s'
          name: 'event_name_s'
          type: 'string'
        }
        {
          displayName: 'DataFields_s'
          name: 'DataFields_s'
          type: 'string'
        }
        {
          displayName: 'secondaryDescription_s'
          name: 'secondaryDescription_s'
          type: 'string'
        }
        {
          displayName: 'activeDirectory_computerDistinguishedName_s'
          name: 'activeDirectory_computerDistinguishedName_s'
          type: 'string'
        }
        {
          displayName: 'activeDirectory_computerMemberOf_s'
          name: 'activeDirectory_computerMemberOf_s'
          type: 'string'
        }
        {
          displayName: 'activeDirectory_lastUserDistinguishedName_s'
          name: 'activeDirectory_lastUserDistinguishedName_s'
          type: 'string'
        }
        {
          displayName: 'activeDirectory_lastUserMemberOf_s'
          name: 'activeDirectory_lastUserMemberOf_s'
          type: 'string'
        }
        {
          displayName: 'activeDirectory_userPrincipalName_s'
          name: 'activeDirectory_userPrincipalName_s'
          type: 'string'
        }
        {
          displayName: 'activeProtection_s'
          name: 'activeProtection_s'
          type: 'string'
        }
        {
          displayName: 'activeThreats_d'
          name: 'activeThreats_d'
          type: 'real'
        }
        {
          displayName: 'agentVersion_s'
          name: 'agentVersion_s'
          type: 'string'
        }
        {
          displayName: 'allowRemoteShell_b'
          name: 'allowRemoteShell_b'
          type: 'boolean'
        }
        {
          displayName: 'appsVulnerabilityStatus_s'
          name: 'appsVulnerabilityStatus_s'
          type: 'string'
        }
        {
          displayName: 'computerName_s'
          name: 'computerName_s'
          type: 'string'
        }
        {
          displayName: 'consoleMigrationStatus_s'
          name: 'consoleMigrationStatus_s'
          type: 'string'
        }
        {
          displayName: 'coreCount_d'
          name: 'coreCount_d'
          type: 'real'
        }
        {
          displayName: 'cpuCount_d'
          name: 'cpuCount_d'
          type: 'real'
        }
        {
          displayName: 'cpuId_s'
          name: 'cpuId_s'
          type: 'string'
        }
        {
          displayName: 'detectionState_s'
          name: 'detectionState_s'
          type: 'string'
        }
        {
          displayName: 'domain_s'
          name: 'domain_s'
          type: 'string'
        }
        {
          displayName: 'encryptedApplications_b'
          name: 'encryptedApplications_b'
          type: 'boolean'
        }
        {
          displayName: 'externalId_s'
          name: 'externalId_s'
          type: 'string'
        }
        {
          displayName: 'externalIp_s'
          name: 'externalIp_s'
          type: 'string'
        }
        {
          displayName: 'firewallEnabled_b'
          name: 'firewallEnabled_b'
          type: 'boolean'
        }
        {
          displayName: 'firstFullModeTime_t'
          name: 'firstFullModeTime_t'
          type: 'datetime'
        }
        {
          displayName: 'fullDiskScanLastUpdatedAt_t'
          name: 'fullDiskScanLastUpdatedAt_t'
          type: 'datetime'
        }
        {
          displayName: 'groupIp_s'
          name: 'groupIp_s'
          type: 'string'
        }
        {
          displayName: 'hasContainerizedWorkload_b'
          name: 'hasContainerizedWorkload_b'
          type: 'boolean'
        }
        {
          displayName: 'inRemoteShellSession_b'
          name: 'inRemoteShellSession_b'
          type: 'boolean'
        }
        {
          displayName: 'infected_b'
          name: 'infected_b'
          type: 'boolean'
        }
        {
          displayName: 'installerType_s'
          name: 'installerType_s'
          type: 'string'
        }
        {
          displayName: 'isActive_b'
          name: 'isActive_b'
          type: 'boolean'
        }
        {
          displayName: 'isAdConnector_b'
          name: 'isAdConnector_b'
          type: 'boolean'
        }
        {
          displayName: 'isDecommissioned_b'
          name: 'isDecommissioned_b'
          type: 'boolean'
        }
        {
          displayName: 'isPendingUninstall_b'
          name: 'isPendingUninstall_b'
          type: 'boolean'
        }
        {
          displayName: 'isUninstalled_b'
          name: 'isUninstalled_b'
          type: 'boolean'
        }
        {
          displayName: 'isUpToDate_b'
          name: 'isUpToDate_b'
          type: 'boolean'
        }
        {
          displayName: 'lastActiveDate_t'
          name: 'lastActiveDate_t'
          type: 'datetime'
        }
        {
          displayName: 'lastIpToMgmt_s'
          name: 'lastIpToMgmt_s'
          type: 'string'
        }
        {
          displayName: 'lastLoggedInUserName_s'
          name: 'lastLoggedInUserName_s'
          type: 'string'
        }
        {
          displayName: 'lastSuccessfulScanDate_t'
          name: 'lastSuccessfulScanDate_t'
          type: 'datetime'
        }
        {
          displayName: 'licenseKey_s'
          name: 'licenseKey_s'
          type: 'string'
        }
        {
          displayName: 'locationEnabled_b'
          name: 'locationEnabled_b'
          type: 'boolean'
        }
        {
          displayName: 'locationType_s'
          name: 'locationType_s'
          type: 'string'
        }
        {
          displayName: 'locations_s'
          name: 'locations_s'
          type: 'string'
        }
        {
          displayName: 'machineSid_s'
          name: 'machineSid_s'
          type: 'string'
        }
        {
          displayName: 'machineType_s'
          name: 'machineType_s'
          type: 'string'
        }
        {
          displayName: 'missingPermissions_s'
          name: 'missingPermissions_s'
          type: 'string'
        }
        {
          displayName: 'mitigationMode_s'
          name: 'mitigationMode_s'
          type: 'string'
        }
        {
          displayName: 'mitigationModeSuspicious_s'
          name: 'mitigationModeSuspicious_s'
          type: 'string'
        }
        {
          displayName: 'modelName_s'
          name: 'modelName_s'
          type: 'string'
        }
        {
          displayName: 'networkInterfaces_s'
          name: 'networkInterfaces_s'
          type: 'string'
        }
        {
          displayName: 'networkQuarantineEnabled_b'
          name: 'networkQuarantineEnabled_b'
          type: 'boolean'
        }
        {
          displayName: 'networkStatus_s'
          name: 'networkStatus_s'
          type: 'string'
        }
        {
          displayName: 'operationalState_s'
          name: 'operationalState_s'
          type: 'string'
        }
        {
          displayName: 'osArch_s'
          name: 'osArch_s'
          type: 'string'
        }
        {
          displayName: 'osName_s'
          name: 'osName_s'
          type: 'string'
        }
        {
          displayName: 'osRevision_s'
          name: 'osRevision_s'
          type: 'string'
        }
        {
          displayName: 'osStartTime_t'
          name: 'osStartTime_t'
          type: 'datetime'
        }
        {
          displayName: 'osType_s'
          name: 'osType_s'
          type: 'string'
        }
        {
          displayName: 'proxyStates_console_b'
          name: 'proxyStates_console_b'
          type: 'boolean'
        }
        {
          displayName: 'proxyStates_deepVisibility_b'
          name: 'proxyStates_deepVisibility_b'
          type: 'boolean'
        }
        {
          displayName: 'rangerStatus_s'
          name: 'rangerStatus_s'
          type: 'string'
        }
        {
          displayName: 'rangerVersion_s'
          name: 'rangerVersion_s'
          type: 'string'
        }
        {
          displayName: 'registeredAt_t'
          name: 'registeredAt_t'
          type: 'datetime'
        }
        {
          displayName: 'remoteProfilingState_s'
          name: 'remoteProfilingState_s'
          type: 'string'
        }
        {
          displayName: 'scanFinishedAt_t'
          name: 'scanFinishedAt_t'
          type: 'datetime'
        }
        {
          displayName: 'scanStartedAt_t'
          name: 'scanStartedAt_t'
          type: 'datetime'
        }
        {
          displayName: 'scanStatus_s'
          name: 'scanStatus_s'
          type: 'string'
        }
        {
          displayName: 'serialNumber_s'
          name: 'serialNumber_s'
          type: 'string'
        }
        {
          displayName: 'showAlertIcon_b'
          name: 'showAlertIcon_b'
          type: 'boolean'
        }
        {
          displayName: 'tags_sentinelone_s'
          name: 'tags_sentinelone_s'
          type: 'string'
        }
        {
          displayName: 'threatRebootRequired_b'
          name: 'threatRebootRequired_b'
          type: 'boolean'
        }
        {
          displayName: 'totalMemory_d'
          name: 'totalMemory_d'
          type: 'real'
        }
        {
          displayName: 'userActionsNeeded_s'
          name: 'userActionsNeeded_s'
          type: 'string'
        }
        {
          displayName: 'uuid_g'
          name: 'uuid_g'
          type: 'guid'
        }
        {
          displayName: 'scanAbortedAt_t'
          name: 'scanAbortedAt_t'
          type: 'datetime'
        }
      ]
      displayName: 'SentinelOne_CL'
      name: 'SentinelOne_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_SentinelOne_StorylineEvents_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'SentinelOne_StorylineEvents_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          name: 'ConnectionStatus'
          type: 'string'
        }
        {
          name: 'DnsRequest'
          type: 'string'
        }
        {
          name: 'DnsResponse'
          type: 'string'
        }
        {
          name: 'DstIpAddress'
          type: 'string'
        }
        {
          name: 'DstPortNumber'
          type: 'string'
        }
        {
          name: 'EndpointName'
          type: 'string'
        }
        {
          name: 'EventCategory'
          type: 'string'
        }
        {
          name: 'EventType'
          type: 'string'
        }
        {
          name: 'IncidentGUID'
          type: 'string'
        }
        {
          name: 'IncidentNumber'
          type: 'int'
        }
        {
          name: 'LoginSuccessful'
          type: 'boolean'
        }
        {
          name: 'NetworkDirection'
          type: 'string'
        }
        {
          name: 'RegistryKeyPath'
          type: 'string'
        }
        {
          name: 'RegistryNewValue'
          type: 'string'
        }
        {
          name: 'RegistryOldValue'
          type: 'string'
        }
        {
          name: 'SrcIpAddress'
          type: 'string'
        }
        {
          name: 'SrcPortNumber'
          type: 'int'
        }
        {
          name: 'SrcProcessCmdline'
          type: 'string'
        }
        {
          name: 'SrcProcessImagePath'
          type: 'string'
        }
        {
          name: 'SrcProcessImageSha256'
          type: 'string'
        }
        {
          name: 'SrcProcessUser'
          type: 'string'
        }
        {
          name: 'TargetLoginUsername'
          type: 'string'
        }
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
        {
          name: 'UrlAddress'
          type: 'string'
        }
        {
          name: 'EventTime'
          type: 'long'
        }
      ]
      description: 'Storyline events related to SentinelOne incidents'
      name: 'SentinelOne_StorylineEvents_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_SentinelOneActivities_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'SentinelOneActivities_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          description: 'The timestamp (UTC) reflecting the time in which the event was generated.'
          name: 'TimeGenerated'
          type: 'datetime'
        }
        {
          description: 'The version of the agent that was updated.'
          name: 'AgentUpdatedVersion'
          type: 'string'
        }
        {
          description: 'The unique identifier for the user.'
          name: 'UserId'
          type: 'string'
        }
        {
          description: 'The unique identifier for the threat.'
          name: 'ThreatId'
          type: 'string'
        }
        {
          description: 'The primary description of the event.'
          name: 'PrimaryDescription'
          type: 'string'
        }
        {
          description: 'The secondary description of the event.'
          name: 'SecondaryDescription'
          type: 'string'
        }
        {
          description: 'The unique identifier for the record.'
          name: 'Id'
          type: 'string'
        }
        {
          description: 'The unique identifier for the group.'
          name: 'GroupId'
          type: 'string'
        }
        {
          description: 'The timestamp (UTC) when the record was created.'
          name: 'CreatedAt'
          type: 'datetime'
        }
        {
          description: 'The name of the account associated with the event.'
          name: 'AccountName'
          type: 'string'
        }
        {
          description: 'Activity metadata.'
          name: 'Data'
          type: 'string'
        }
        {
          description: 'The unique identifier for the agent.'
          name: 'AgentId'
          type: 'string'
        }
        {
          description: 'The hash associated with the event.'
          name: 'Hash'
          type: 'string'
        }
        {
          description: 'The timestamp (UTC) when the record was last updated.'
          name: 'UpdatedAt'
          type: 'datetime'
        }
        {
          description: 'The description of the event.'
          name: 'Description'
          type: 'string'
        }
        {
          description: 'The UUID of the activity associated with the event.'
          name: 'ActivityUuid'
          type: 'string'
        }
        {
          description: 'The unique identifier for the site.'
          name: 'SiteId'
          type: 'string'
        }
        {
          description: 'The type of activity represented by an integer.'
          name: 'ActivityType'
          type: 'real'
        }
        {
          description: 'The name of the site associated with the event.'
          name: 'SiteName'
          type: 'string'
        }
        {
          description: 'The unique identifier for the account.'
          name: 'AccountId'
          type: 'string'
        }
        {
          description: 'The operating system family, such as macOS.'
          name: 'OsFamily'
          type: 'string'
        }
        {
          description: 'The name of the group associated with the event.'
          name: 'GroupName'
          type: 'string'
        }
        {
          description: 'Any comments associated with the event.'
          name: 'Comments'
          type: 'string'
        }
      ]
      name: 'SentinelOneActivities_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_SentinelOneAgents_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'SentinelOneAgents_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          description: 'The timestamp (UTC) reflecting the time in which the event was generated.'
          name: 'TimeGenerated'
          type: 'datetime'
        }
        {
          description: 'The unique identifier for the object.'
          name: 'Uuid'
          type: 'string'
        }
        {
          description: 'The mitigation mode applied.'
          name: 'MitigationMode'
          type: 'string'
        }
        {
          description: 'The network status of the object.'
          name: 'NetworkStatus'
          type: 'string'
        }
        {
          description: 'The type of installer used.'
          name: 'InstallerType'
          type: 'string'
        }
        {
          description: 'The suspicious mitigation mode applied.'
          name: 'MitigationModeSuspicious'
          type: 'string'
        }
        {
          description: 'Indicates whether the object is pending uninstallation.'
          name: 'IsPendingUninstall'
          type: 'boolean'
        }
        {
          description: 'Indicates whether the object is in a remote shell session.'
          name: 'InRemoteShellSession'
          type: 'boolean'
        }
        {
          description: 'The username of the last logged-in user.'
          name: 'LastLoggedInUserName'
          type: 'string'
        }
        {
          description: 'The OS revision.'
          name: 'OsRevision'
          type: 'string'
        }
        {
          description: 'The OS architecture.'
          name: 'OsArch'
          type: 'string'
        }
        {
          description: 'The unique identifier for the object.'
          name: 'Id'
          type: 'string'
        }
        {
          description: 'The name of the computer.'
          name: 'ComputerName'
          type: 'string'
        }
        {
          description: 'The total memory available in MB.'
          name: 'TotalMemory'
          type: 'real'
        }
        {
          description: 'The timestamp (UTC) when the object was created.'
          name: 'CreatedAt'
          type: 'datetime'
        }
        {
          description: 'The unique identifier for the group.'
          name: 'GroupId'
          type: 'string'
        }
        {
          description: 'The timestamp (UTC) when the object was last active.'
          name: 'LastActiveDate'
          type: 'datetime'
        }
        {
          description: 'The timestamp (UTC) when the full disk scan was last updated.'
          name: 'FullDiskScanLastUpdatedAt'
          type: 'datetime'
        }
        {
          description: 'Indicates whether remote shell is allowed.'
          name: 'AllowRemoteShell'
          type: 'boolean'
        }
        {
          description: 'The version of the ranger.'
          name: 'RangerVersion'
          type: 'string'
        }
        {
          description: 'The account name.'
          name: 'AccountName'
          type: 'string'
        }
        {
          description: 'The scan status of the object.'
          name: 'ScanStatus'
          type: 'string'
        }
        {
          description: 'The domain of the object.'
          name: 'Domain'
          type: 'string'
        }
        {
          description: 'Details of the missing permissions.'
          name: 'MissingPermissions'
          type: 'string'
        }
        {
          description: 'Indicates whether the object is active.'
          name: 'IsActive'
          type: 'boolean'
        }
        {
          description: 'The IP address of the group.'
          name: 'GroupIp'
          type: 'string'
        }
        {
          description: 'Indicates whether a reboot is required due to a threat.'
          name: 'ThreatRebootRequired'
          type: 'boolean'
        }
        {
          description: 'The timestamp (UTC) when the group was last updated.'
          name: 'GroupUpdatedAt'
          type: 'datetime'
        }
        {
          description: 'The external identifier associated with the object.'
          name: 'ExternalId'
          type: 'string'
        }
        {
          description: 'The type of machine.'
          name: 'MachineType'
          type: 'string'
        }
        {
          description: 'The timestamp (UTC) when the object was registered.'
          name: 'RegisteredAt'
          type: 'datetime'
        }
        {
          description: 'The vulnerability status of the applications.'
          name: 'AppsVulnerabilityStatus'
          type: 'string'
        }
        {
          description: 'The number of CPU cores.'
          name: 'CoreCount'
          type: 'real'
        }
        {
          description: 'The locations associated with the object.'
          name: 'Locations'
          type: 'string'
        }
        {
          description: 'The timestamp (UTC) when the scan was finished.'
          name: 'ScanFinishedAt'
          type: 'datetime'
        }
        {
          description: 'The timestamp (UTC) when the object was last updated.'
          name: 'UpdatedAt'
          type: 'datetime'
        }
        {
          description: 'The external IP address of the object.'
          name: 'ExternalIp'
          type: 'string'
        }
        {
          description: 'The type of location.'
          name: 'LocationType'
          type: 'string'
        }
        {
          description: 'The timestamp (UTC) when the policy was last updated.'
          name: 'PolicyUpdatedAt'
          type: 'datetime'
        }
        {
          description: 'Indicates whether the object is decommissioned.'
          name: 'IsDecommissioned'
          type: 'boolean'
        }
        {
          description: 'The identifier of the CPU.'
          name: 'CpuId'
          type: 'string'
        }
        {
          description: 'Details of the network interfaces.'
          name: 'NetworkInterfaces'
          type: 'string'
        }
        {
          description: 'Indicates whether the object is uninstalled.'
          name: 'IsUninstalled'
          type: 'boolean'
        }
        {
          description: 'Details about the active directory.'
          name: 'ActiveDirectory'
          type: 'string'
        }
        {
          description: 'The timestamp (UTC) when the scan was started.'
          name: 'ScanStartedAt'
          type: 'datetime'
        }
        {
          description: 'The status of the ranger.'
          name: 'RangerStatus'
          type: 'string'
        }
        {
          description: 'The unique identifier for the site.'
          name: 'SiteId'
          type: 'string'
        }
        {
          description: 'The version of the agent.'
          name: 'AgentVersion'
          type: 'string'
        }
        {
          description: 'The username associated with the operating system.'
          name: 'OsUsername'
          type: 'string'
        }
        {
          description: 'Indicates whether the applications are encrypted.'
          name: 'EncryptedApplications'
          type: 'boolean'
        }
        {
          description: 'The last IP address used for management.'
          name: 'LastIpToMgmt'
          type: 'string'
        }
        {
          description: 'The number of CPUs.'
          name: 'CpuCount'
          type: 'real'
        }
        {
          description: 'The timestamp (UTC) when the scan was aborted.'
          name: 'ScanAbortedAt'
          type: 'datetime'
        }
        {
          description: 'The name of the site.'
          name: 'SiteName'
          type: 'string'
        }
        {
          description: 'The number of active threats.'
          name: 'ActiveThreats'
          type: 'real'
        }
        {
          description: 'Indicates whether the object is infected.'
          name: 'Infected'
          type: 'boolean'
        }
        {
          description: 'The status of the console migration.'
          name: 'ConsoleMigrationStatus'
          type: 'string'
        }
        {
          description: 'The type of operating system.'
          name: 'OsType'
          type: 'string'
        }
        {
          description: 'The unique identifier for the account.'
          name: 'AccountId'
          type: 'string'
        }
        {
          description: 'The name of the group.'
          name: 'GroupName'
          type: 'string'
        }
        {
          description: 'The name of the operating system.'
          name: 'OsName'
          type: 'string'
        }
        {
          description: 'Indicates whether the object is up to date.'
          name: 'IsUpToDate'
          type: 'boolean'
        }
        {
          description: 'The license key associated with the object.'
          name: 'LicenseKey'
          type: 'string'
        }
        {
          description: 'Details of the user actions needed.'
          name: 'UserActionsNeeded'
          type: 'string'
        }
        {
          description: 'The model name of the object.'
          name: 'ModelName'
          type: 'string'
        }
        {
          description: 'The timestamp (UTC) when the operating system started.'
          name: 'OsStartTime'
          type: 'datetime'
        }
        {
          description: 'Is Network Quarantine Enabled on the device.'
          name: 'NetworkQuarantineEnabled'
          type: 'boolean'
        }
        {
          description: 'Agent operational state.'
          name: 'OperationalStateExpiration'
          type: 'string'
        }
        {
          description: 'Agent remote profiling state.'
          name: 'RemoteProfilingState'
          type: 'string'
        }
      ]
      name: 'SentinelOneAgents_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_SentinelOneAlerts_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'SentinelOneAlerts_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          description: 'The timestamp (UTC) reflecting the time in which the event was generated.'
          name: 'TimeGenerated'
          type: 'datetime'
        }
        {
          description: 'Information about the source process.'
          name: 'SourceProcessInfo'
          type: 'string'
        }
        {
          description: 'Details about the alert.'
          name: 'AlertInfo'
          type: 'string'
        }
        {
          description: 'Detection information related to the agent.'
          name: 'AgentDetectionInfo'
          type: 'string'
        }
        {
          description: 'Information regarding the applied rule.'
          name: 'RuleInfo'
          type: 'string'
        }
        {
          description: 'Information about the container.'
          name: 'ContainerInfo'
          type: 'string'
        }
        {
          description: 'Information about the parent process of the source.'
          name: 'SourceParentProcessInfo'
          type: 'string'
        }
        {
          description: 'Details regarding the target process.'
          name: 'TargetProcessInfo'
          type: 'string'
        }
        {
          description: 'Kubernetes-related information.'
          name: 'KubernetesInfo'
          type: 'string'
        }
      ]
      name: 'SentinelOneAlerts_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_SentinelOneGroups_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'SentinelOneGroups_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          description: 'The timestamp (UTC) reflecting the time in which the event was generated.'
          name: 'TimeGenerated'
          type: 'datetime'
        }
        {
          description: 'The name of the creator.'
          name: 'Creator'
          type: 'string'
        }
        {
          description: 'The token used for registration.'
          name: 'RegistrationToken'
          type: 'string'
        }
        {
          description: 'Indicates whether this is the default setting.'
          name: 'IsDefault'
          type: 'string'
        }
        {
          description: 'The timestamp (UTC) when the object was last updated.'
          name: 'UpdatedAt'
          type: 'datetime'
        }
        {
          description: 'The total number of agents.'
          name: 'TotalAgents'
          type: 'string'
        }
        {
          description: 'Indicates whether the object inherits properties.'
          name: 'Inherits'
          type: 'string'
        }
        {
          description: 'The name of the object.'
          name: 'Name'
          type: 'string'
        }
        {
          description: 'The rank of the object.'
          name: 'Rank'
          type: 'real'
        }
        {
          description: 'The name of the filter applied.'
          name: 'FilterName'
          type: 'string'
        }
        {
          description: 'The type of the object.'
          name: 'GroupType'
          type: 'string'
        }
        {
          description: 'The unique identifier for the object.'
          name: 'Id'
          type: 'string'
        }
        {
          description: 'The timestamp (UTC) when the object was created.'
          name: 'CreatedAt'
          type: 'datetime'
        }
        {
          description: 'The unique identifier of the creator.'
          name: 'CreatorId'
          type: 'string'
        }
        {
          description: 'The unique identifier of the site.'
          name: 'SiteId'
          type: 'string'
        }
        {
          description: 'The unique identifier of the filter.'
          name: 'FilterId'
          type: 'string'
        }
      ]
      name: 'SentinelOneGroups_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_SentinelOneThreats_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'SentinelOneThreats_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          description: 'The timestamp (UTC) reflecting the time in which the event was generated.'
          name: 'TimeGenerated'
          type: 'datetime'
        }
        {
          description: 'The path of the file.'
          name: 'FilePath'
          type: 'string'
        }
        {
          description: 'The cloud verdict for the file.'
          name: 'CloudVerdict'
          type: 'string'
        }
        {
          description: 'The mode of mitigation applied.'
          name: 'MitigationMode'
          type: 'string'
        }
        {
          description: 'The operating system type of the agent.'
          name: 'AgentOsType'
          type: 'string'
        }
        {
          description: 'Indicates whether the agent is infected.'
          name: 'AgentInfected'
          type: 'boolean'
        }
        {
          description: 'The unique identifier for the initiating user.'
          name: 'InitiatingUserId'
          type: 'string'
        }
        {
          description: 'Details of the engines used.'
          name: 'Engines'
          type: 'string'
        }
        {
          description: 'The unique identifier for the record.'
          name: 'Id'
          type: 'string'
        }
        {
          description: 'The type of file extension.'
          name: 'FileExtensionType'
          type: 'string'
        }
        {
          description: 'The status of mitigation.'
          name: 'MitigationStatus'
          type: 'string'
        }
        {
          description: 'The domain of the agent.'
          name: 'AgentDomain'
          type: 'string'
        }
        {
          description: 'The timestamp (UTC) when the record was created.'
          name: 'CreatedAt'
          type: 'datetime'
        }
        {
          description: 'Indicates whether the certificate is valid.'
          name: 'IsCertValid'
          type: 'boolean'
        }
        {
          description: 'The display name of the file.'
          name: 'FileDisplayName'
          type: 'string'
        }
        {
          description: 'The IP address of the agent.'
          name: 'AgentIp'
          type: 'string'
        }
        {
          description: 'The name of the account associated with the event.'
          name: 'AccountName'
          type: 'string'
        }
        {
          description: 'The machine type of the agent.'
          name: 'AgentMachineType'
          type: 'string'
        }
        {
          description: 'The type of file verification.'
          name: 'FileVerificationType'
          type: 'string'
        }
        {
          description: 'Details of the indicators.'
          name: 'Indicators'
          type: 'string'
        }
        {
          description: 'Description of the initiated by field.'
          name: 'InitiatedByDescription'
          type: 'string'
        }
        {
          description: 'Indicates whether the issue was automatically resolved.'
          name: 'AutomaticallyResolved'
          type: 'boolean'
        }
        {
          description: 'The unique identifier for the agent.'
          name: 'AgentId'
          type: 'string'
        }
        {
          description: 'The unique identifier for the malicious group.'
          name: 'ProcessArguments'
          type: 'string'
        }
        {
          description: 'Report of the actions taken by the Agent.'
          name: 'MitigationReport'
          type: 'string'
        }
        {
          description: 'Details about the threat name.'
          name: 'ThreatName'
          type: 'string'
        }
        {
          description: 'The source of the classification.'
          name: 'ClassificationSource'
          type: 'string'
        }
        {
          description: 'The timestamp (UTC) when the record was last updated.'
          name: 'UpdatedAt'
          type: 'datetime'
        }
        {
          description: 'Indicates by whom or what the action was initiated.'
          name: 'InitiatedBy'
          type: 'string'
        }
        {
          description: 'The network status of the agent.'
          name: 'AgentNetworkStatus'
          type: 'string'
        }
        {
          description: 'The computer name of the agent.'
          name: 'AgentComputerName'
          type: 'string'
        }
        {
          description: 'The classification of the event.'
          name: 'Classification'
          type: 'string'
        }
        {
          description: 'The certificate ID.'
          name: 'CertId'
          type: 'string'
        }
        {
          description: 'Indicates whether the agent is active.'
          name: 'AgentIsActive'
          type: 'boolean'
        }
        {
          description: 'The unique identifier for the site.'
          name: 'SiteId'
          type: 'string'
        }
        {
          description: 'The version of the agent.'
          name: 'AgentVersion'
          type: 'string'
        }
        {
          description: 'The hash of the file content.'
          name: 'FileContentHash'
          type: 'string'
        }
        {
          description: 'Details of the whitening options.'
          name: 'WhiteningOptions'
          type: 'string'
        }
        {
          description: 'The username associated with the event.'
          name: 'Username'
          type: 'string'
        }
        {
          description: 'The SHA-256 hash of the file.'
          name: 'FileSha256'
          type: 'string'
        }
        {
          description: 'Indicates whether the agent is decommissioned.'
          name: 'AgentIsDecommissioned'
          type: 'boolean'
        }
        {
          description: 'The unique identifier for the collection.'
          name: 'CollectionId'
          type: 'string'
        }
        {
          description: 'The name of the site.'
          name: 'SiteName'
          type: 'string'
        }
        {
          description: 'The unique identifier for the account.'
          name: 'AccountId'
          type: 'string'
        }
        {
          description: 'The information about the threat.'
          name: 'ThreatInfo'
          type: 'dynamic'
        }
        {
          description: 'The information of the agent in detection.'
          name: 'AgentDetectionInfo'
          type: 'dynamic'
        }
        {
          description: 'The information of the agent in realtime.'
          name: 'AgentRealtimeInfo'
          type: 'dynamic'
        }
      ]
      name: 'SentinelOneThreats_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_Tenable_VM_Asset_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'Tenable_VM_Asset_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          name: 'id'
          type: 'string'
        }
        {
          name: 'has_agent'
          type: 'boolean'
        }
        {
          name: 'has_plugin_results'
          type: 'boolean'
        }
        {
          name: 'created_at'
          type: 'datetime'
        }
        {
          name: 'terminated_at'
          type: 'datetime'
        }
        {
          name: 'terminated_by'
          type: 'string'
        }
        {
          name: 'updated_at'
          type: 'datetime'
        }
        {
          name: 'deleted_at'
          type: 'datetime'
        }
        {
          name: 'deleted_by'
          type: 'string'
        }
        {
          name: 'first_seen'
          type: 'datetime'
        }
        {
          name: 'last_seen'
          type: 'datetime'
        }
        {
          name: 'first_scan_time'
          type: 'datetime'
        }
        {
          name: 'last_scan_time'
          type: 'datetime'
        }
        {
          name: 'last_authenticated_scan_date'
          type: 'datetime'
        }
        {
          name: 'last_licensed_scan_date'
          type: 'datetime'
        }
        {
          name: 'last_scan_id'
          type: 'string'
        }
        {
          name: 'last_schedule_id'
          type: 'string'
        }
        {
          name: 'azure_vm_id'
          type: 'string'
        }
        {
          name: 'azure_resource_id'
          type: 'string'
        }
        {
          name: 'gcp_project_id'
          type: 'string'
        }
        {
          name: 'gcp_zone'
          type: 'string'
        }
        {
          name: 'gcp_instance_id'
          type: 'string'
        }
        {
          name: 'aws_ec2_instance_ami_id'
          type: 'string'
        }
        {
          name: 'aws_ec2_instance_id'
          type: 'string'
        }
        {
          name: 'agent_uuid'
          type: 'string'
        }
        {
          name: 'bios_uuid'
          type: 'string'
        }
        {
          name: 'aws_owner_id'
          type: 'string'
        }
        {
          name: 'aws_availability_zone'
          type: 'string'
        }
        {
          name: 'aws_region'
          type: 'string'
        }
        {
          name: 'aws_vpc_id'
          type: 'string'
        }
        {
          name: 'aws_ec2_instance_group_name'
          type: 'string'
        }
        {
          name: 'aws_ec2_instance_state_name'
          type: 'string'
        }
        {
          name: 'aws_ec2_instance_type'
          type: 'string'
        }
        {
          name: 'aws_subnet_id'
          type: 'string'
        }
        {
          name: 'aws_ec2_product_code'
          type: 'string'
        }
        {
          name: 'aws_ec2_name'
          type: 'string'
        }
        {
          name: 'mcafee_epo_guid'
          type: 'string'
        }
        {
          name: 'mcafee_epo_agent_guid'
          type: 'string'
        }
        {
          name: 'servicenow_sysid'
          type: 'string'
        }
        {
          name: 'bigfix_asset_id'
          type: 'string'
        }
        {
          name: 'agent_names'
          type: 'dynamic'
        }
        {
          name: 'installed_software'
          type: 'dynamic'
        }
        {
          name: 'ipv4s'
          type: 'dynamic'
        }
        {
          name: 'ipv6s'
          type: 'dynamic'
        }
        {
          name: 'fqdns'
          type: 'dynamic'
        }
        {
          name: 'mac_addresses'
          type: 'dynamic'
        }
        {
          name: 'netbios_names'
          type: 'dynamic'
        }
        {
          name: 'operating_systems'
          type: 'dynamic'
        }
        {
          name: 'system_types'
          type: 'dynamic'
        }
        {
          name: 'hostnames'
          type: 'dynamic'
        }
        {
          name: 'ssh_fingerprints'
          type: 'dynamic'
        }
        {
          name: 'qualys_asset_ids'
          type: 'dynamic'
        }
        {
          name: 'qualys_host_ids'
          type: 'dynamic'
        }
        {
          name: 'manufacturer_tpm_ids'
          type: 'dynamic'
        }
        {
          name: 'symantec_ep_hardware_keys'
          type: 'dynamic'
        }
        {
          name: 'sources'
          type: 'dynamic'
        }
        {
          name: 'tags'
          type: 'dynamic'
        }
        {
          name: 'network_interfaces'
          type: 'dynamic'
        }
        {
          name: 'open_ports'
          type: 'dynamic'
        }
        {
          name: 'serial_number'
          type: 'string'
        }
        {
          name: 'last_authentication_attempt_date'
          type: 'datetime'
        }
        {
          name: 'last_authentication_success_date'
          type: 'datetime'
        }
        {
          name: 'last_authentication_scan_status'
          type: 'string'
        }
        {
          name: 'last_scan_target'
          type: 'string'
        }
        {
          name: 'acr_score'
          type: 'string'
        }
        {
          name: 'exposure_score'
          type: 'string'
        }
        {
          name: 'ratings'
          type: 'dynamic'
        }
        {
          name: 'ratings_acr'
          type: 'dynamic'
        }
        {
          name: 'ratings_acr_score'
          type: 'real'
        }
        {
          name: 'ratings_aes'
          type: 'dynamic'
        }
        {
          name: 'ratings_aes_score'
          type: 'real'
        }
        {
          name: 'tenable_agent_days_since_active'
          type: 'real'
        }
        {
          name: 'network_id'
          type: 'string'
        }
        {
          name: 'network_name'
          type: 'string'
        }
        {
          name: 'resource_tags'
          type: 'dynamic'
        }
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
      ]
      name: 'Tenable_VM_Asset_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_Tenable_VM_Compliance_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'Tenable_VM_Compliance_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          name: 'asset_uuid'
          type: 'string'
        }
        {
          name: 'first_seen'
          type: 'datetime'
        }
        {
          name: 'last_seen'
          type: 'datetime'
        }
        {
          name: 'audit_file'
          type: 'string'
        }
        {
          name: 'audit_description'
          type: 'string'
        }
        {
          name: 'check_id'
          type: 'string'
        }
        {
          name: 'check_name'
          type: 'string'
        }
        {
          name: 'check_info'
          type: 'string'
        }
        {
          name: 'expected_value'
          type: 'string'
        }
        {
          name: 'actual_value'
          type: 'string'
        }
        {
          name: 'status'
          type: 'string'
        }
        {
          name: 'reference'
          type: 'dynamic'
        }
        {
          name: 'see_also'
          type: 'string'
        }
        {
          name: 'solution'
          type: 'string'
        }
        {
          name: 'db_type'
          type: 'string'
        }
        {
          name: 'plugin_id'
          type: 'real'
        }
        {
          name: 'state'
          type: 'string'
        }
        {
          name: 'description'
          type: 'string'
        }
        {
          name: 'compliance_benchmark_name'
          type: 'string'
        }
        {
          name: 'compliance_benchmark_version'
          type: 'string'
        }
        {
          name: 'compliance_control_id'
          type: 'string'
        }
        {
          name: 'compliance_full_id'
          type: 'string'
        }
        {
          name: 'compliance_functional_id'
          type: 'string'
        }
        {
          name: 'compliance_informational_id'
          type: 'string'
        }
        {
          name: 'synopsis'
          type: 'string'
        }
        {
          name: 'last_fixed'
          type: 'datetime'
        }
        {
          name: 'last_observed'
          type: 'datetime'
        }
        {
          name: 'metadata_id'
          type: 'string'
        }
        {
          name: 'uname_output'
          type: 'string'
        }
        {
          name: 'indexed_at'
          type: 'datetime'
        }
        {
          name: 'plugin_name'
          type: 'string'
        }
        {
          name: 'asset'
          type: 'dynamic'
        }
        {
          name: 'asset_id'
          type: 'string'
        }
        {
          name: 'asset_ipv4_addresses'
          type: 'dynamic'
        }
        {
          name: 'asset_ipv6_addresses'
          type: 'dynamic'
        }
        {
          name: 'asset_fqdns'
          type: 'dynamic'
        }
        {
          name: 'asset_name'
          type: 'string'
        }
        {
          name: 'asset_agent_name'
          type: 'string'
        }
        {
          name: 'asset_agent_uuid'
          type: 'string'
        }
        {
          name: 'asset_netbios_name'
          type: 'string'
        }
        {
          name: 'asset_mac_addresses'
          type: 'dynamic'
        }
        {
          name: 'asset_operating_systems'
          type: 'dynamic'
        }
        {
          name: 'asset_system_type'
          type: 'string'
        }
        {
          name: 'asset_network_id'
          type: 'string'
        }
        {
          name: 'asset_tags'
          type: 'dynamic'
        }
        {
          name: 'check_error'
          type: 'string'
        }
        {
          name: 'profile_name'
          type: 'string'
        }
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
      ]
      name: 'Tenable_VM_Compliance_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_Tenable_VM_Vuln_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'Tenable_VM_Vuln_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          name: 'asset'
          type: 'dynamic'
        }
        {
          name: 'asset_bios_uuid'
          type: 'string'
        }
        {
          name: 'asset_device_type'
          type: 'string'
        }
        {
          name: 'asset_fqdn'
          type: 'string'
        }
        {
          name: 'asset_hostname'
          type: 'string'
        }
        {
          name: 'asset_uuid'
          type: 'string'
        }
        {
          name: 'asset_ipv4'
          type: 'string'
        }
        {
          name: 'asset_ipv6'
          type: 'string'
        }
        {
          name: 'asset_last_authenticated_results'
          type: 'datetime'
        }
        {
          name: 'asset_mac_address'
          type: 'string'
        }
        {
          name: 'asset_netbios_name'
          type: 'string'
        }
        {
          name: 'asset_operating_system'
          type: 'dynamic'
        }
        {
          name: 'asset_serial_number'
          type: 'string'
        }
        {
          name: 'asset_network_id'
          type: 'string'
        }
        {
          name: 'asset_tracked'
          type: 'boolean'
        }
        {
          name: 'asset_agent_uuid'
          type: 'string'
        }
        {
          name: 'asset_last_scan_target'
          type: 'string'
        }
        {
          name: 'output'
          type: 'string'
        }
        {
          name: 'plugin'
          type: 'dynamic'
        }
        {
          name: 'plugin_bid'
          type: 'dynamic'
        }
        {
          name: 'plugin_checks_for_default_account'
          type: 'boolean'
        }
        {
          name: 'plugin_checks_for_malware'
          type: 'boolean'
        }
        {
          name: 'plugin_cpe'
          type: 'dynamic'
        }
        {
          name: 'plugin_cvss3_base_score'
          type: 'real'
        }
        {
          name: 'plugin_cvss3_temporal_score'
          type: 'real'
        }
        {
          name: 'plugin_cvss3_temporal_vector'
          type: 'dynamic'
        }
        {
          name: 'plugin_cvss3_temporal_vector_exploitability'
          type: 'string'
        }
        {
          name: 'plugin_cvss3_temporal_vector_remediation_level'
          type: 'string'
        }
        {
          name: 'plugin_cvss3_temporal_vector_report_confidence'
          type: 'string'
        }
        {
          name: 'plugin_cvss3_temporal_vector_raw'
          type: 'string'
        }
        {
          name: 'plugin_cvss3_vector'
          type: 'dynamic'
        }
        {
          name: 'plugin_cvss3_vector_access_complexity'
          type: 'string'
        }
        {
          name: 'plugin_cvss3_vector_access_vector'
          type: 'string'
        }
        {
          name: 'plugin_cvss3_vector_availability_impact'
          type: 'string'
        }
        {
          name: 'plugin_cvss3_vector_confidentiality_impact'
          type: 'string'
        }
        {
          name: 'plugin_cvss3_vector_integrity_impact'
          type: 'string'
        }
        {
          name: 'plugin_cvss3_vector_raw'
          type: 'string'
        }
        {
          name: 'plugin_cvss_base_score'
          type: 'real'
        }
        {
          name: 'plugin_cvss_temporal_score'
          type: 'real'
        }
        {
          name: 'plugin_cvss_temporal_vector'
          type: 'dynamic'
        }
        {
          name: 'plugin_cvss_temporal_vector_exploitability'
          type: 'string'
        }
        {
          name: 'plugin_cvss_temporal_vector_remediation_level'
          type: 'string'
        }
        {
          name: 'plugin_cvss_temporal_vector_report_confidence'
          type: 'string'
        }
        {
          name: 'plugin_cvss_temporal_vector_raw'
          type: 'string'
        }
        {
          name: 'plugin_cvss_vector'
          type: 'dynamic'
        }
        {
          name: 'plugin_cvss_vector_access_complexity'
          type: 'string'
        }
        {
          name: 'plugin_cvss_vector_access_vector'
          type: 'string'
        }
        {
          name: 'plugin_cvss_vector_authentication'
          type: 'string'
        }
        {
          name: 'plugin_cvss_vector_availability_impact'
          type: 'string'
        }
        {
          name: 'plugin_cvss_vector_confidentiality_impact'
          type: 'string'
        }
        {
          name: 'plugin_cvss_vector_integrity_impact'
          type: 'string'
        }
        {
          name: 'plugin_cvss_vector_raw'
          type: 'string'
        }
        {
          name: 'plugin_description'
          type: 'string'
        }
        {
          name: 'plugin_exploit_available'
          type: 'boolean'
        }
        {
          name: 'plugin_exploit_framework_canvas'
          type: 'boolean'
        }
        {
          name: 'plugin_exploit_framework_core'
          type: 'boolean'
        }
        {
          name: 'plugin_exploit_framework_d2_elliot'
          type: 'boolean'
        }
        {
          name: 'plugin_exploit_framework_exploithub'
          type: 'boolean'
        }
        {
          name: 'plugin_exploit_framework_metasploit'
          type: 'boolean'
        }
        {
          name: 'plugin_exploitability_ease'
          type: 'string'
        }
        {
          name: 'plugin_exploited_by_malware'
          type: 'boolean'
        }
        {
          name: 'plugin_exploited_by_nessus'
          type: 'boolean'
        }
        {
          name: 'plugin_family'
          type: 'string'
        }
        {
          name: 'plugin_family_id'
          type: 'real'
        }
        {
          name: 'plugin_has_patch'
          type: 'boolean'
        }
        {
          name: 'plugin_id'
          type: 'real'
        }
        {
          name: 'plugin_in_the_news'
          type: 'boolean'
        }
        {
          name: 'plugin_ms_bulletin'
          type: 'dynamic'
        }
        {
          name: 'plugin_name'
          type: 'string'
        }
        {
          name: 'plugin_patch_publication_date'
          type: 'datetime'
        }
        {
          name: 'plugin_modification_date'
          type: 'datetime'
        }
        {
          name: 'plugin_publication_date'
          type: 'datetime'
        }
        {
          name: 'plugin_risk_factor'
          type: 'string'
        }
        {
          name: 'plugin_see_also'
          type: 'dynamic'
        }
        {
          name: 'plugin_solution'
          type: 'string'
        }
        {
          name: 'plugin_stig_severity'
          type: 'string'
        }
        {
          name: 'plugin_synopsis'
          type: 'string'
        }
        {
          name: 'plugin_unsupported_by_vendor'
          type: 'boolean'
        }
        {
          name: 'plugin_version'
          type: 'string'
        }
        {
          name: 'plugin_vuln_publication_date'
          type: 'datetime'
        }
        {
          name: 'plugin_xrefs'
          type: 'dynamic'
        }
        {
          name: 'plugin_vpr'
          type: 'dynamic'
        }
        {
          name: 'plugin_vpr_score'
          type: 'real'
        }
        {
          name: 'plugin_vpr_drivers'
          type: 'dynamic'
        }
        {
          name: 'plugin_vpr_drivers_age_of_vuln'
          type: 'dynamic'
        }
        {
          name: 'plugin_vpr_drivers_age_of_vuln_lower_bound'
          type: 'real'
        }
        {
          name: 'plugin_vpr_drivers_exploit_code_maturity'
          type: 'string'
        }
        {
          name: 'plugin_vpr_drivers_cvss_impact_score_predicted'
          type: 'boolean'
        }
        {
          name: 'plugin_vpr_drivers_cvss3_impact_score'
          type: 'real'
        }
        {
          name: 'plugin_vpr_drivers_threat_intensity_last28'
          type: 'string'
        }
        {
          name: 'plugin_vpr_drivers_threat_sources_last28'
          type: 'dynamic'
        }
        {
          name: 'plugin_vpr_drivers_product_coverage'
          type: 'string'
        }
        {
          name: 'plugin_vpr_updated'
          type: 'datetime'
        }
        {
          name: 'plugin_workaround'
          type: 'string'
        }
        {
          name: 'plugin_workaround_type'
          type: 'string'
        }
        {
          name: 'plugin_workaround_published'
          type: 'datetime'
        }
        {
          name: 'plugin_vendor_unpatched'
          type: 'boolean'
        }
        {
          name: 'plugin_has_workaround'
          type: 'boolean'
        }
        {
          name: 'plugin_vendor_severity'
          type: 'string'
        }
        {
          name: 'plugin_cve'
          type: 'dynamic'
        }
        {
          name: 'plugin_type'
          type: 'string'
        }
        {
          name: 'port'
          type: 'dynamic'
        }
        {
          name: 'port_port'
          type: 'real'
        }
        {
          name: 'port_protocol'
          type: 'string'
        }
        {
          name: 'port_service'
          type: 'string'
        }
        {
          name: 'scan'
          type: 'dynamic'
        }
        {
          name: 'scan_schedule_uuid'
          type: 'string'
        }
        {
          name: 'scan_started_at'
          type: 'datetime'
        }
        {
          name: 'scan_last_scan_target'
          type: 'string'
        }
        {
          name: 'scan_uuid'
          type: 'string'
        }
        {
          name: 'scan_target'
          type: 'string'
        }
        {
          name: 'severity'
          type: 'string'
        }
        {
          name: 'severity_id'
          type: 'real'
        }
        {
          name: 'severity_default_id'
          type: 'real'
        }
        {
          name: 'severity_modification_type'
          type: 'string'
        }
        {
          name: 'first_found'
          type: 'datetime'
        }
        {
          name: 'last_found'
          type: 'datetime'
        }
        {
          name: 'state'
          type: 'string'
        }
        {
          name: 'indexed'
          type: 'datetime'
        }
        {
          name: 'source'
          type: 'string'
        }
        {
          name: 'finding_id'
          type: 'string'
        }
        {
          name: 'resurfaced_date'
          type: 'datetime'
        }
        {
          name: 'time_taken_to_fix'
          type: 'string'
        }
        {
          name: 'recast_rule_uuid'
          type: 'string'
        }
        {
          name: 'recast_reason'
          type: 'string'
        }
        {
          name: 'last_fixed'
          type: 'datetime'
        }
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
      ]
      name: 'Tenable_VM_Vuln_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_Tenable_WAS_Asset_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'Tenable_WAS_Asset_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          name: 'id'
          type: 'string'
        }
        {
          name: 'has_agent'
          type: 'boolean'
        }
        {
          name: 'has_plugin_results'
          type: 'boolean'
        }
        {
          name: 'agent_uuid'
          type: 'string'
        }
        {
          name: 'is_licensed'
          type: 'boolean'
        }
        {
          name: 'terminated_by'
          type: 'string'
        }
        {
          name: 'deleted_by'
          type: 'string'
        }
        {
          name: 'types'
          type: 'dynamic'
        }
        {
          name: 'agent_names'
          type: 'dynamic'
        }
        {
          name: 'operating_systems'
          type: 'dynamic'
        }
        {
          name: 'system_types'
          type: 'dynamic'
        }
        {
          name: 'manufacturer_tpm_ids'
          type: 'dynamic'
        }
        {
          name: 'installed_software'
          type: 'dynamic'
        }
        {
          name: 'is_public'
          type: 'boolean'
        }
        {
          name: 'network_device_serial_identifier'
          type: 'string'
        }
        {
          name: 'custom_attributes'
          type: 'dynamic'
        }
        {
          name: 'sources'
          type: 'dynamic'
        }
        {
          name: 'tags'
          type: 'dynamic'
        }
        {
          name: 'scan'
          type: 'dynamic'
        }
        {
          name: 'scan_first_scan_time'
          type: 'datetime'
        }
        {
          name: 'scan_last_scan_time'
          type: 'datetime'
        }
        {
          name: 'scan_last_authenticated_scan_date'
          type: 'datetime'
        }
        {
          name: 'scan_last_licensed_scan_date'
          type: 'datetime'
        }
        {
          name: 'scan_last_scan_id'
          type: 'string'
        }
        {
          name: 'scan_last_schedule_id'
          type: 'string'
        }
        {
          name: 'scan_last_authentication_attempt_date'
          type: 'datetime'
        }
        {
          name: 'scan_last_authentication_success_date'
          type: 'datetime'
        }
        {
          name: 'scan_last_authentication_scan_status'
          type: 'string'
        }
        {
          name: 'scan_last_scan_target'
          type: 'string'
        }
        {
          name: 'cloud'
          type: 'dynamic'
        }
        {
          name: 'cloud_azure'
          type: 'dynamic'
        }
        {
          name: 'cloud_azure_vm_id'
          type: 'string'
        }
        {
          name: 'cloud_azure_resource_id'
          type: 'string'
        }
        {
          name: 'cloud_gcp'
          type: 'dynamic'
        }
        {
          name: 'cloud_gcp_project_id'
          type: 'string'
        }
        {
          name: 'cloud_gcp_zone'
          type: 'string'
        }
        {
          name: 'cloud_gcp_instance_id'
          type: 'string'
        }
        {
          name: 'cloud_aws'
          type: 'dynamic'
        }
        {
          name: 'cloud_aws_ec2_instance_ami_id'
          type: 'string'
        }
        {
          name: 'cloud_aws_ec2_instance_id'
          type: 'string'
        }
        {
          name: 'cloud_aws_owner_id'
          type: 'string'
        }
        {
          name: 'cloud_aws_availability_zone'
          type: 'string'
        }
        {
          name: 'cloud_aws_region'
          type: 'string'
        }
        {
          name: 'cloud_aws_vpc_id'
          type: 'string'
        }
        {
          name: 'cloud_aws_ec2_instance_group_name'
          type: 'string'
        }
        {
          name: 'cloud_aws_ec2_instance_state_name'
          type: 'string'
        }
        {
          name: 'cloud_aws_ec2_instance_type'
          type: 'string'
        }
        {
          name: 'cloud_aws_subnet_id'
          type: 'string'
        }
        {
          name: 'cloud_aws_ec2_product_code'
          type: 'string'
        }
        {
          name: 'cloud_aws_ec2_name'
          type: 'string'
        }
        {
          name: 'third_party_ids'
          type: 'dynamic'
        }
        {
          name: 'third_party_ids_mcafee_epo_guid'
          type: 'string'
        }
        {
          name: 'third_party_ids_mcafee_epo_agent_guid'
          type: 'string'
        }
        {
          name: 'third_party_ids_servicenow_sysid'
          type: 'string'
        }
        {
          name: 'third_party_ids_bigfix_asset_id'
          type: 'string'
        }
        {
          name: 'third_party_ids_qualys_asset_ids'
          type: 'dynamic'
        }
        {
          name: 'third_party_ids_qualys_host_ids'
          type: 'dynamic'
        }
        {
          name: 'third_party_ids_symantec_ep_hardware_keys'
          type: 'dynamic'
        }
        {
          name: 'network'
          type: 'dynamic'
        }
        {
          name: 'network_network_id'
          type: 'string'
        }
        {
          name: 'network_network_name'
          type: 'string'
        }
        {
          name: 'network_bios_uuid'
          type: 'string'
        }
        {
          name: 'network_ipv4s'
          type: 'dynamic'
        }
        {
          name: 'network_ipv6s'
          type: 'dynamic'
        }
        {
          name: 'network_fqdns'
          type: 'dynamic'
        }
        {
          name: 'network_mac_addresses'
          type: 'dynamic'
        }
        {
          name: 'network_netbios_names'
          type: 'dynamic'
        }
        {
          name: 'network_hostnames'
          type: 'dynamic'
        }
        {
          name: 'network_ssh_fingerprints'
          type: 'dynamic'
        }
        {
          name: 'network_network_interfaces'
          type: 'dynamic'
        }
        {
          name: 'network_open_ports'
          type: 'dynamic'
        }
        {
          name: 'timestamps'
          type: 'dynamic'
        }
        {
          name: 'timestamps_created_at'
          type: 'datetime'
        }
        {
          name: 'timestamps_updated_at'
          type: 'datetime'
        }
        {
          name: 'timestamps_deleted_at'
          type: 'datetime'
        }
        {
          name: 'timestamps_terminated_at'
          type: 'datetime'
        }
        {
          name: 'timestamps_first_seen'
          type: 'datetime'
        }
        {
          name: 'timestamps_last_seen'
          type: 'datetime'
        }
        {
          name: 'tenable_agent_days_since_active'
          type: 'real'
        }
        {
          name: 'acr_score'
          type: 'string'
        }
        {
          name: 'exposure_score'
          type: 'string'
        }
        {
          name: 'ratings'
          type: 'dynamic'
        }
        {
          name: 'ratings_acr'
          type: 'dynamic'
        }
        {
          name: 'ratings_acr_score'
          type: 'real'
        }
        {
          name: 'ratings_aes'
          type: 'dynamic'
        }
        {
          name: 'ratings_aes_score'
          type: 'real'
        }
        {
          name: 'resource_tags'
          type: 'dynamic'
        }
        {
          name: 'serial_number'
          type: 'string'
        }
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
      ]
      name: 'Tenable_WAS_Asset_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_itsec_sentinel_Tenable_WAS_Vuln_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_itsec_sentinel
  name: 'Tenable_WAS_Vuln_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
        {
          name: 'finding_id'
          type: 'string'
        }
        {
          name: 'url'
          type: 'string'
        }
        {
          name: 'output'
          type: 'string'
        }
        {
          name: 'state'
          type: 'string'
        }
        {
          name: 'severity'
          type: 'string'
        }
        {
          name: 'severity_id'
          type: 'real'
        }
        {
          name: 'severity_default_id'
          type: 'real'
        }
        {
          name: 'severity_modification_type'
          type: 'string'
        }
        {
          name: 'first_found'
          type: 'datetime'
        }
        {
          name: 'last_found'
          type: 'datetime'
        }
        {
          name: 'indexed_at'
          type: 'datetime'
        }
        {
          name: 'plugin'
          type: 'dynamic'
        }
        {
          name: 'plugin_bid'
          type: 'dynamic'
        }
        {
          name: 'plugin_id'
          type: 'real'
        }
        {
          name: 'plugin_risk_factor'
          type: 'string'
        }
        {
          name: 'plugin_original_risk_factor_num'
          type: 'real'
        }
        {
          name: 'plugin_locale'
          type: 'string'
        }
        {
          name: 'plugin_type'
          type: 'string'
        }
        {
          name: 'plugin_intel_type'
          type: 'string'
        }
        {
          name: 'plugin_name'
          type: 'string'
        }
        {
          name: 'plugin_publication_date'
          type: 'datetime'
        }
        {
          name: 'plugin_modification_date'
          type: 'datetime'
        }
        {
          name: 'plugin_see_also'
          type: 'dynamic'
        }
        {
          name: 'plugin_solution'
          type: 'string'
        }
        {
          name: 'plugin_synopsis'
          type: 'string'
        }
        {
          name: 'plugin_description'
          type: 'string'
        }
        {
          name: 'plugin_patch_publication_date'
          type: 'datetime'
        }
        {
          name: 'plugin_exploitability_ease'
          type: 'string'
        }
        {
          name: 'plugin_public_display'
          type: 'real'
        }
        {
          name: 'plugin_policy'
          type: 'dynamic'
        }
        {
          name: 'plugin_xrefs'
          type: 'dynamic'
        }
        {
          name: 'plugin_cpe'
          type: 'dynamic'
        }
        {
          name: 'plugin_cve'
          type: 'dynamic'
        }
        {
          name: 'plugin_cwe'
          type: 'dynamic'
        }
        {
          name: 'plugin_wasc'
          type: 'dynamic'
        }
        {
          name: 'plugin_in_the_news'
          type: 'boolean'
        }
        {
          name: 'plugin_exploited_by_malware'
          type: 'boolean'
        }
        {
          name: 'plugin_exploit_frameworks'
          type: 'dynamic'
        }
        {
          name: 'plugin_vpr'
          type: 'dynamic'
        }
        {
          name: 'plugin_vpr_score'
          type: 'real'
        }
        {
          name: 'plugin_vpr_drivers'
          type: 'dynamic'
        }
        {
          name: 'plugin_vpr_drivers_age_of_vuln'
          type: 'dynamic'
        }
        {
          name: 'plugin_vpr_drivers_age_of_vuln_lower_bound'
          type: 'real'
        }
        {
          name: 'plugin_vpr_drivers_exploit_code_maturity'
          type: 'string'
        }
        {
          name: 'plugin_vpr_drivers_cvss_impact_score_predicted'
          type: 'boolean'
        }
        {
          name: 'plugin_vpr_drivers_cvss3_impact_score'
          type: 'real'
        }
        {
          name: 'plugin_vpr_drivers_threat_intensity_last28'
          type: 'string'
        }
        {
          name: 'plugin_vpr_drivers_threat_sources_last28'
          type: 'dynamic'
        }
        {
          name: 'plugin_vpr_drivers_product_coverage'
          type: 'string'
        }
        {
          name: 'plugin_vpr_updated'
          type: 'datetime'
        }
        {
          name: 'plugin_cvss2_base_score'
          type: 'real'
        }
        {
          name: 'plugin_cvss2_temporal_vector'
          type: 'dynamic'
        }
        {
          name: 'plugin_cvss2_vector'
          type: 'dynamic'
        }
        {
          name: 'plugin_cvss2_vector_access_complexity'
          type: 'string'
        }
        {
          name: 'plugin_cvss2_vector_access_vector'
          type: 'string'
        }
        {
          name: 'plugin_cvss2_vector_authentication'
          type: 'string'
        }
        {
          name: 'plugin_cvss2_vector_availability_impact'
          type: 'string'
        }
        {
          name: 'plugin_cvss2_vector_confidentiality_impact'
          type: 'string'
        }
        {
          name: 'plugin_cvss2_vector_integrity_impact'
          type: 'string'
        }
        {
          name: 'plugin_cvss2_vector_raw'
          type: 'string'
        }
        {
          name: 'plugin_cvss3_base_score'
          type: 'real'
        }
        {
          name: 'plugin_cvss3_temporal_vector'
          type: 'dynamic'
        }
        {
          name: 'plugin_cvss3_vector'
          type: 'dynamic'
        }
        {
          name: 'plugin_cvss3_vector_access_complexity'
          type: 'string'
        }
        {
          name: 'plugin_cvss3_vector_access_vector'
          type: 'string'
        }
        {
          name: 'plugin_cvss3_vector_availability_impact'
          type: 'string'
        }
        {
          name: 'plugin_cvss3_vector_confidentiality_impact'
          type: 'string'
        }
        {
          name: 'plugin_cvss3_vector_integrity_impact'
          type: 'string'
        }
        {
          name: 'plugin_cvss3_vector_raw'
          type: 'string'
        }
        {
          name: 'plugin_owasp_2010'
          type: 'dynamic'
        }
        {
          name: 'plugin_owasp_2013'
          type: 'dynamic'
        }
        {
          name: 'plugin_owasp_2017'
          type: 'dynamic'
        }
        {
          name: 'plugin_owasp_2021'
          type: 'dynamic'
        }
        {
          name: 'plugin_owasp_api_2019'
          type: 'dynamic'
        }
        {
          name: 'asset'
          type: 'dynamic'
        }
        {
          name: 'asset_uuid'
          type: 'string'
        }
        {
          name: 'asset_fqdn'
          type: 'string'
        }
        {
          name: 'asset_ipv4s'
          type: 'dynamic'
        }
        {
          name: 'asset_ipv4'
          type: 'string'
        }
        {
          name: 'scan'
          type: 'dynamic'
        }
        {
          name: 'scan_completed_at'
          type: 'datetime'
        }
        {
          name: 'scan_uuid'
          type: 'string'
        }
        {
          name: 'last_observed'
          type: 'datetime'
        }
        {
          name: 'input_type'
          type: 'string'
        }
        {
          name: 'input_name'
          type: 'string'
        }
        {
          name: 'http_method'
          type: 'string'
        }
        {
          name: 'proof'
          type: 'string'
        }
        {
          name: 'payload'
          type: 'string'
        }
        {
          name: 'recast_reason'
          type: 'string'
        }
        {
          name: 'recast_rule_uuid'
          type: 'string'
        }
        {
          name: 'last_fixed'
          type: 'datetime'
        }
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
      ]
      name: 'Tenable_WAS_Vuln_CL'
    }
    totalRetentionInDays: 365
  }
}

resource BehaviorAnalyticsInsights_law_itsec_sentinel 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'eastus'
  name: 'BehaviorAnalyticsInsights(law-itsec-sentinel)'
  plan: {
    name: 'BehaviorAnalyticsInsights(law-itsec-sentinel)'
    product: 'OMSGallery/BehaviorAnalyticsInsights'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: []
    workspaceResourceId: law_itsec_sentinel.id
  }
}

resource LogicAppsManagement_law_itsec_sentinel 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'eastus'
  name: 'LogicAppsManagement(law-itsec-sentinel)'
  plan: {
    name: 'LogicAppsManagement(law-itsec-sentinel)'
    product: 'OMSGallery/LogicAppsManagement'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId(
        'Microsoft.OperationalInsights/workspaces/views',
        'law-itsec-sentinel',
        'LogicAppsManagement(law-itsec-sentinel)'
      )
    ]
    workspaceResourceId: law_itsec_sentinel.id
  }
}

resource SecurityInsights_law_itsec_sentinel 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'eastus'
  name: 'SecurityInsights(law-itsec-sentinel)'
  plan: {
    name: 'SecurityInsights(law-itsec-sentinel)'
    product: 'OMSGallery/SecurityInsights'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: []
    workspaceResourceId: law_itsec_sentinel.id
  }
}

resource SQLAuditing_law_itsec_sentinel 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'eastus'
  name: 'SQLAuditing[law-itsec-sentinel]'
  plan: {
    name: 'SQLAuditing[law-itsec-sentinel]'
    product: 'SQLAuditing'
    promotionCode: ''
    publisher: 'Microsoft'
    version: '1.0'
  }
  properties: {
    containedResources: [
      resourceId('Microsoft.OperationalInsights/workspaces/views', 'law-itsec-sentinel', 'SQLSecurityInsights')
      resourceId('Microsoft.OperationalInsights/workspaces/views', 'law-itsec-sentinel', 'SQLAccessToSensitiveData')
    ]
    referencedResources: []
    workspaceResourceId: law_itsec_sentinel.id
  }
}

resource impervawafkym5oiptlc5ki_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: impervawafkym5oiptlc5ki
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      enabled: false
    }
    staticWebsite: {
      enabled: false
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource pikeofsstorage19615_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikeofsstorage19615
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      enabled: false
    }
    staticWebsite: {
      enabled: false
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource ppointconn1kym5oiptlc5ki_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: ppointconn1kym5oiptlc5ki
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      enabled: false
    }
    staticWebsite: {
      enabled: false
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource ppointconnkym5oiptlc5ki_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: ppointconnkym5oiptlc5ki
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      enabled: false
    }
    staticWebsite: {
      enabled: false
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource proofpointkym5oiptlc5ki_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: proofpointkym5oiptlc5ki
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      enabled: false
    }
    staticWebsite: {
      enabled: false
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource rgitsecsentinelb255_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: rgitsecsentinelb255
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      enabled: false
    }
    staticWebsite: {
      enabled: false
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource safunctenablekym5oiptlc_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: safunctenablekym5oiptlc
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      enabled: false
    }
    staticWebsite: {
      enabled: false
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource sonekym5oiptlc5ki_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: sonekym5oiptlc5ki
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      enabled: false
    }
    staticWebsite: {
      enabled: false
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource storesocmailassets_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: storesocmailassets
  name: 'default'
  properties: {
    containerDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      days: 7
      enabled: true
    }
    staticWebsite: {
      enabled: false
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource stphishinganalyzer_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: stphishinganalyzer
  name: 'default'
  properties: {
    containerDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      days: 7
      enabled: true
    }
    staticWebsite: {
      enabled: false
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_impervawafkym5oiptlc5ki_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: impervawafkym5oiptlc5ki
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
    shareDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_pikeofsstorage19615_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: pikeofsstorage19615
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
    shareDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_ppointconn1kym5oiptlc5ki_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: ppointconn1kym5oiptlc5ki
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
    shareDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_ppointconnkym5oiptlc5ki_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: ppointconnkym5oiptlc5ki
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
    shareDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_proofpointkym5oiptlc5ki_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: proofpointkym5oiptlc5ki
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
    shareDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_rgitsecsentinelb255_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: rgitsecsentinelb255
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
    shareDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_safunctenablekym5oiptlc_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: safunctenablekym5oiptlc
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
    shareDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_sonekym5oiptlc5ki_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sonekym5oiptlc5ki
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
    shareDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_storesocmailassets_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: storesocmailassets
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {
        encryptionInTransit: {
          required: true
        }
      }
    }
    shareDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_stphishinganalyzer_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: stphishinganalyzer
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {
        encryptionInTransit: {
          required: true
        }
      }
    }
    shareDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource proofpointtap_connection_ProofpointTAP_AddForensicsInfoToIncident 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'proofpointtap-connection-ProofpointTAP-AddForensicsInfoToIncident'
  properties: {
    api: {
      brandColor: '#FFFFFF'
      description: 'ProofpointTAP API Connector'
      displayName: 'ProofpointTAP'
      iconUri: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAowAAAKMCAYAAABhM+nWAAAABmJLR0QA/wD/AP+gvaeTAAAp7ElEQVR42u3dB7wlZX038F0wr0ksMSZKhN0zc+697KIk5FXUGEtEgwWNvUdfjCZEUWN51WiCJYnGBlYssRuiYsMSo1FRJPYoEhFRbJFEqRYgSGfXPP85Z3F3veWUZ8o59/v9fOajC8s9584888xvnrphAwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAU4qiuFF/c/92S73+PRbK8iGLvf6fLxb9py70yqfFsVSWT4p/lv7dIxaL4j7puONSUdxsS6+34OwBAMyhFPZumoLgs1LwO36xKC9Mx88mPZxN6pbK6ZNTWTtr+qN4srMJAKs4YK+9rrXYKx+fjm9NExAFRhp/wSnLv8lRVuPnOJsAsILFsnxQal35fs6gKDAiMALAHDjwwAN/KQXF19cRFAVGBEYAmIewWJYfqDMsCowIjAAww1LL4tF1h0WBEYFx3dczadWE/knTH8V9nE2Ahi30Fg5uIiwKjAiM6zwwVktwZahL0s9xNgGatUeqgE8TGBEYBUaBEYBlLRTF3ZsKiwIjAqPAKDACzGIFXpbvEhgRGAVGgRGAZe2///7/J1W+/yMwIjAKjAIjACtU3r0DmwyLAiMCo8AoMALM2oO1KP5UYERgFBgFRgBWrryL4jkZw+Bl6fjXtEbaUQu98tnpYfuk6uGw2+GsIzAKjAIjwCw9WIvyjVkq77L84tI+S5ucUQRGBEaAuau8y3dkqLy39/v9rc4mHQqMB0XYy3Ac5GwKjAAq7175/gyV9+nOJCAwAsyphbL85+kr7+J4ZxIQGAEExpXHeRXFB51JQGAEEBhXPOJnOJOAwMjENm3a9CvVwsC9/qHV8h1l+dqlov/WaiuywfHaagmOsjw8/fs7Li4u3nCdnqo9e73er2/p9RZSa81NFzcv/nb1/5eWrtvkl9haFP20r/Dd4nos9crnV9eqKN8XXY7pOn0mHSelP58Yf05/791p/NtbYmB4+vuPWOj1/jBNfNhrzsvz9fub+7db6vX/XzoXz6xmGEc57pUfSeflk4PzE+cpzlf5vjh/cR7T+Xl0+meHxPkVGDttj4VNC/umsn3fdL2OSMfR6dq+eUd9la73m9I/e0X6Z3+5tLl/z8VNi0vpv9k4b+U8Zrsv9ft3TvX2Yak8Pzf9zsek63xcVa7L8lNVOa/+tyrnxw3+farf09+P/85s+Q7d3wsLvxb1Vjxfmn6eCIysXRhS6Euh5zGD9djKSycYD3XqQtF/cQoit5/HyjiUZXm9KmQV/Tek3/nkdFzRxg1RhdMUfNJnfSgd52Vai++MeLimdfie0MWANO6DswrPEZx75bcynZ/zBuc7AmdxM4GxXbE1YhUQIxhOdg+cHYEpnYOHxAvyTJbzXu8m6X592nAC1FmZyvmZ1c9L4XrforixJ2Otz5NfTmXwDtVSQlH3FuV/pD9ftMJ1uSquTXqR/fdB0O8/ZaG3cNuDNmy4hsDIhtTq87tRGUx1FMX91iwE6W07VQ6vSRfykowLAX8zCnSdb0bp/BTLLS48zhE/Y6QbpShunX6n9w4XOG7lhojWy1RZvDT9/O81satHapX5SrWI84y0OkQrafXwTOsKxnIxDZyjCNgvT597QCvluihPyfA7nDLO/bJqgLvB/teeur5Kx5qt6Vu3XifqlnRPfj/jtTw/WiVTq86WGWh52pLK3QszvgitWZenQPOCaMFtJAS3sKxOBONpnyVxbNl7y2+u9VkHHnjgL8WLTowfzvTMvSAdb+/3+neKlvaJny8pB6x1bw5apbOUqeNGqQtSOX+4JNhgml+tBSHeboaLpF5WY2Xzo7jw8Vn5367795g6FKWfsWrlnCrJiW6SfIFxj/Qgu0/6mSc0vQ3cTi3HV0Y3drzNdjQo3nLYBX95e+eoPDGVpftPU2HnLNdtbA24dfPmvev+jMG5yRoUdz+2RUtPqq/KjhXzjTHkZNj7s72l678tHR9O5+euNQfGxhfuztdy1jtwpc/Ye++9fzVabdPfO7fGa/T1dI88YJIevm7WO/2TJMEOBMaqS7O5N9RorfrGwuaFm89SYEwV9ENTF8FP22pyTxXerdLP+ly3buDi+NwtalO2tLyrY5Xcaanc3F1gzPsZMZ5rMCa3sXJ+UYzr60Q537xwi/TS/W9dKgepXvxCXS+Q8xgYU53wyIxDBkY5Thj3pUdgFBiXDYzRYjVxEJqypSoVgGdsyDS+scbAuOewi76VMRrRtZqx6b+m61gcHW/MbdwXMd4sld+XrDh+tAsP1HTfFUVxI4Fx+s9Y2rx5MVpO2vh9o9swJh60Uc6ryQ6DlvPtHS0P21MQ+qf4ngLj8oEx6oD0zPuXlq7PBTGhUWAUGCcOjINZzVXXQpsF4e1pbOM1OxoYN6Yw9Pq2BvVWMxybfROdqtW46ckfaZD//pnG7jURrH+YWkDvLTBO/hnRml2dx7bLeQqtjdb9aSJEzV3v+Y5e+d85t+Gbl8CY6sbfr7n7eZTj8lHrIIFRYNwlMA6WFGk9LA6+V+piOWCvva7VtcCYKunXtTQLbGM6J8/rcGvCahVSIwOT0+f8Sc3jbesKjkeO06ouMO405KAoz+nI735eTEJspAt6MLlg24yV8/R9+08VGAeBMcYzZ55EOs1xSUzaFBgFxpEDYxpv8keDrsQOddv1yo/G0hhdCYzpTfnx+d66xwqMe2YLqi11TY1TOU/4EH3CDIbpnVqp+u8ZdeKXwDjsykstVx37/c+peaZw9G4cOcP1QLwcvWLDlBO/Zj0wRovecAmcLl2bH6w1dEBgFBirwDgcA3R+R7sz3jHpmMacgTEm5GRtvRo9MO7Z7GD+GkNRWui6pu65F83D+YkZprGkhsC4+pH6Nq/RtUkeuyylVM8mBRtT0PjHuSjnaVOAacapz3JgTM/bp7e8WsMqE5X6bxAYBca1bpqPpf/9cpcrmHSTPbHNwFgtd1CU381baY4WGNNN/Mo5CUNTXcuVw2Kstzc/5yeNh3vbWg/T9R4YZ+AF4YR40cv8UnTkXJXztG7jumxh7HYvyFWx0LvAKDDOagHecVyxb1n+XluBsdoaK/tb9tqBcbhTy8/m7NgWs/DzTHDpP3CWu6FXCUR/JzDOdp2VWkCflfGl6HFzWA/Ey+Ph6zAwdn1ozFsFRoFxHo6vjdJdl7uAD8fGXdp0YIw1zDo4ziXbrhmj7qCzYvhIWxOmn3PhnJ6fbastdyEwzkTovzLHeqSxe1Mt9U83jssmmSgkMNZ7TVbajUZgFBhn7Bhvll2mAv6jesbxrBwYh4sQnzHX17IsPzVpt12MYeveguX5B6Hvt88+vyEwznRo/PQ0Y/WqfYTL8qtzfp5OG3efboGx7jGmyz+bBEaBcdYq4IvGGVDe5QfraoExPSRe28SbZPUwKssPxOK6w888djG2Fhvs8FP7sh2Tdkk1NG7xquF5+HB1XtL5qRZJTucrlcNTmxi4vtIg9NjXNsaArXWk7/ntHPfcKJ+14xAYf+HF6EFTdEX/fRMtocP1Uj8Y42cH5bx82/DP32hm5YzVh2AIjI0f713uHIyyh331LMlS96WfM8Le3LHntiTYxUJcPTz7R6Wb7F6p4GzdMQU/FtiOEBdjDAcXsXxH+vsXd2Gm7SwGxmEXVF1d0T+JSTSxiO5aS7ikf3+9avmHwdZ6dYWjc1P5ue44ZT5a3Wqc0R+z4I+NMh6//2rfI1pFYvHk9FB9dY3f56pp1vaLFRAyfIczc9VXDQfG82M2brrPDo2lTKKbbbhE1x6xM0u14HdZPjj9nX+odfHk9FI2SStj6mXo1bdOX3oJKMo3pXJ+l/1vsP+1V/se8e/T3z8kzmWNu39dvLTP0iaBcVBHR2CLJdyqrV83LS5Fj1PVq5Kes6le2q9aw3FQbs+u696ZtGU83/JD02+dSyuFuP+ZVGHccZwCFCEguo9r6s69cNStpmYyMEYLXy0Ls/afsXXr1utMFDzi4dUr31zHZINxl9pJD+CX17FOZNWyMsZDa/chBKly/9s6Fg2PVQwExvG68tO1fNQ43ZwRJFNd8bDsKyH8PDSOv5vPYMu/7K2JMcN8pTFqa957KbCk3+VltbzQpiWD1nlgPCMmN42znWpsbDGcGJm93tnS6y0IjALjWK0tqVvisdOMwYkKJro2agixT5nHwDhc6zF7C0fsiJGlvEVLw+ANOGtrRwSukR9Y+SvH84YvRFMbbkt4eu5rmFrDbikwjjbDc9wW618YM5gWlq7hu504zveIh3UNQ0K+t/s+xhOX88GWdj+ooTV9pIlw8xYYU6/Pq6bZCjd1y94t/8SoyVayEBjXZWBMYwUzPUSjC6iGtQS/1sHAeFbVlVAUT652zen1bhMBIir/5Y7lHmy5F+aNxY2neYCu8FDdbzHzXtYxE33EwHpE7rf6Sd+kV+mqvn66jl/M+0Ap/klgzDsObo3zdnjmwLZ9nL2mY+hP5vNzSgpje+Us59EaPxzjm/Pl9oXrLDBeFdvxZsoCh3VhvVyBcf0Fxm1Lm/v3zPxVY0urY7IW6M0Lt+hAYIw1BY8f7gazcaprmb31rDh11Ja7ccW4usFLRb7xsRvW2C6sGsOTdyu4n8RY3DrOT3T55ZlwcvVx+SQP/PUSGNfaoWKy1vRqSE3jgXa4SUDOVvz/ivNeRzkfLm11br4W4vLHowwlmJ/AWDw54+XYI++LavEigVFgzD6mbLzunvLrGQv0ke0Gxv5JOdZZ2+kB9bh8D9DypzGTts6yl1q9Hpm58rz1qiG1179TF7pcRj4/g+EFV2QM1Y8XGJc9Th53fdbR78noMcj2PU8fsVfkgVnHLKaejprrgbvlHNscEzrWRWAsy3fWkAcOzRje3yQwCoxrBY3/nGYsxdrft3ebnC1obQXGVEm+e61ZxhM8nE7IOFHirxopf6l1tanuqBjnk/P6NXF+0nd+ccZy9wmBcZnJSpnG5a3Qkr5XzsXhU51RjlAPHJvxnnp5M/VAvu88yvCLOQiMV+QeCjNslLlexhUtjhUYBca1KpiH1/4QzfMQqx4WWzZt2qeFwPjh3C0a1bi3fOudnZk7zK7SinaLjOf1m2sMafh+tvUV01IVTZyfYQV+Ya7WoignAmOzwT+2+Ms4LuzRq31WzNZOf++CXOPQV1r4vYZyXmasv36yVv0664GxjiEUO4X3z2fq0Xi/wCgwrrom3nCdsrpbpe6QsfviYQ0HxrMmXZKiqW6oploXr76eaceWXN89xkQt+9DetPA7GWfSvqfJ85OGeLw0Y3l/gMC480Ol3u7WMFz389ImuiHTvXv7jD0wr2i4HnhnU9d15gNjb+Hg+jJBtfxZjpebfxYYBcbVxuQd1dDXTq1F5XcydaG/pMnAmMLGn3W863JbURQ3avhB8ScZW7gfvOx1TOc9Y6C+S5PnJ2fYHWXc7joKjKc3dQ2rHVDyXL9vr/Gw/8tsoSSVu0ZfjNJ9la+eLf7/HAfGS+rsAUot4k8TGKk9MO7b7/9BY98737IRn2wwMJ5d3+D64tNtrPeWQyyinmtyx0ovAMNdDRrp7qopcHwj4/7bAuMYS7DkeaEr7ptrGM1qKxdEF3sDwztqEfdVzHLO1B36jjkOjCfWnAkOExipuxBf1uSDNFX2d80VAJoLjLV18eyZbyvF4ohWymFRfi7T9//0Cj//y3XukVr/+SmOzjX7fcMayw+tl8AYs3MbC/zVzlV5ZgKn7sjbrnIffS/TGLlXtlQPHJfp+n53jgPj22t+uXmowEjdhfjkJr93dJtmnHl4vSYCY7oR71fLNVxMu0fPYCvxboHoyFytuCs8iC7IVAk+sZXzE3sW59qya42JXuslMI5zHjKV8Szraq60UPNwwsu2TJ/xwDbKeXQl55qYtloDxmwHxnrHlqbf6V4CIzVfnPItLbyNnlv3WJ2MgXF7LKxdyxthanHI9RAddY/tGsphrvW/tu8+vmfYupOrlfiOrTxIB1sGNrJe5XoIjNH12fQ1zNVdnELVXy9bRtJOMBlfovdro5znXCt1tSWIZjkwxp7z9dY1eZ55AqPAOPEg43oCY//jmR6ghzQQGM/pehfCSq1zjTxMMy6vs/u+1zknjTTdKrVr61GeZUdSRf4QLYzlCS20oh+RKey+eoWfn2n1iOLKNsbpVvVtbBeYb3La7ec0MP5NrddAYKTuixODuluogF9X99qRGQPjaTUG51xbkJ3SVjlMCxwXGR8UB+1yDfv9O+f62W09SIfl/YdNbyc2xy2Mb2r8+pXlg+pc1inji+N5bZXxYbf6z+p+MRIYBUbaDIw1rgu1csta+ZJMBfvw+gPj8pMxstzgmSq/tJzCv7XWwphmftY1mSE9qO+dccJIe/dqrqWk0kLS6z4wprUtWwj8h2Qq4x9aIZA+KuO+7G2W80vqXsJMYBQYafHipBaiWzbefZHGctTdnZ4vMPb/pcaWixe2eYNnskfGAfv33+385Jowcma7D9L+SU3v9T6/XdLF37UQGG9d51JgMSEr07n5UsuB8ay6904XGAVGWrw4aVD+TVp4gGbqiu0/o6s3z4gPokxLrqy9B2vND4oLMlUUh+72IH1Epgf111s+P59oen/guQ2MaYHrxl9wM01cSi3dX1j256fJMJnqw4+3Wc5zrTmayu7TBUaBkS52SS8s9BrvxkxdyXXOOpyVwBiD4DM9RN/cbiDKM0YvBd9H7lJO0p8zBa2vtnuvlh+pc9LEegqM6Z5/TOP1VaojM724fH6FF+hnZKoHPtJqOU/3We0NAQKjwEirgXFLCy2MT6l7bb1ZCIwZtwU8ruUWtMvr2B4wBcY/znR+zmj5/Hy+6e0B5zgwNr6qQyxVk6kcfqLO+jAW0W+5nP9X7UONBEaBkRYDY1oWpYUWqedkChiPmuXAmB4Uz531rqi99977V7PNkt7cv+duLRb3zvSzz5+Hrrpx1nGb28BY81p2K4SUW2UKQh9cvnwUj+n6ig4jBsYLM9W5jxYYBUY6GBhjwdUWAmOWsXsr7ZwwO4Exz/pubQ52z7lzz+4z9lMFe5dMP3vbhjG21avhQXpW3WO71ktgTC8RL2shMN4l03d/1wrXKtdY3R+0+EjKNvlt97HMAqPASEcC4+4zU5sQkzTqDrszERhzLaeRlm1pqxzuWxQ3ztbCWBQ33bWM9w7MuCj4r7UYGC/OVJEetu4DYwvjdXOtw7jS1nDZ6qoWl4+KbVozLq91d4FRYKSDgbGNWYepAv5i3dtgzUgLY6713a5obYeHjHt2b9q06fq7/OylpRvUFUabknMP5VjIfL0HxjbWHE2f+exMQ0eeutzPT0ub/W7GbfV+q41ynoY23TzbFpibF39bYBQY6WJgLMt3Nvm9hzsCXJbju+9/g/2vPcuBMWvrXAvLIw0fpk/L9Dv8z/Kt0eVPM7WkP6yd87NwcK5rnILF1nXfwlgUF21oeHhBjD2sY1LX1dcq4+L3be2ZnnFP+Z/FHvICo8BIFwNjw92Z+boZix92+eYZxQF77XWt9Bnb61iSpsHu1vdmup6nrvDzT8tzfvqvbOf8ZFoyJY0PSy2wvyIwrt6zUFMZPztTK/fvr/IZ52e6j45o5cWo6L8q09JRP161XhcYBUZaDYzbd+8KrPltPdOMwOL4WQ+MwwfFNzOdj2NaKIYx0P28OhcfTw+Qt2Uq519rqQX2o5kepN8Y63PnODCuNtktt4x7pV8VL4ir1AOfbKJerK8eK06tc+khgVFgpBuBsdHuulgCJlP3zgvnITDmmgCUjp9Ed3+TZXDffv8P8nWl9R+3QvB5YhtdujkMJwLkWaNyzMke8xwY03FsY4E/X/lbdbehXNuExnjmJhsAqrp28+bFjPXA3wuMAqOE1+HAWOd+ybsU6H2WNqU30SszFeqHzEULY6//FxmD/z2aLYPlazKGuVuu0HJx64zl/JmNPkiL/p9lnLQz1g4n8x0Yi4u2bt16nYZecE/K1EL8tjVeHO+X7fyMMZs+Uyv6s7J997T2qsAoMEp4nQ6M5baFTQv71v4A7ZXPz9WNHg+geQiMOWdINtkdNWg9Ky7K9N0vXKl1NH3OL2f8nDObbIVNIeErGSc17S8w7jJb+gn1B6GF22YMcX++Rj2wV7Z1DAfjgTc2UcZjdYYoJ7m67bfsveU3BUaBUcLrdmBMb8D9t9b6fRcXbxgzYTN931O6fvOM14pRfjfXdYxu4mZaXjLt1jM43r5G68u7M7bUPbaR85Nvl5oIAN+eoCt1rgNjfLfVxgRmal38eK7vu7Uo+iPUA5/N2NvwgGZeiorHZrymJ675eQKjwEj7gTFa7fqb+7ersXvurRkfoEd2/eYZs+X1pRmv45frXpNxS6+3kD7nkozdUA9eIzA+NGPZ+eFarRjTGmyXWHw7Y1f6UQLjsg/gF9TWupiGvOR7SRltwlKs05jx/HxvtWXHstQD6T7KNelt1H3CBUaBkW4ExjjO2G+ffX4je+Wb9YG/+vIUs9nCmHOcXrQulM+v67setGHDNdKD7TMZv+/Fa+3CMpw8ki2gDq9pbV12uZYY2elBcyuBcfkuzDrWHYzWwJhElrH7/HljvIhty9cNXr6lxmprY/qM9+UcFpXu81JgnOnAeJjAuL4CYxyfz/lmmir0O6SfeWnG73f6LNw8E3R/nZSztTiF6j+t4yGRWkvemLW89cp/GDGEvSFvOS9eVFMX3WMy348nT9hCth4CYxzn71uW/zfbfZiGzkSLYM7vOM7s/PT3P5z55fqva6mv8s3qHqueFRg7HRgPFRjXX2CsHlIxozlDy+L9snZdDm66v5rHwBgBL3vrS698fK7vF5NFMi4BtPPD9ICRynvaLizXIuc7dYW/fEPGXUNiIkbWFqLBd3y4wLjmccE42yaueM7SxL9866JefXx2zBfsQ7Kfn7zlfGOu0LZLPdDr30lgnO3AmD7/gZnO05MkvNkKjNWbezQxRxfkuN9tMLaleF0N3+mSmE04j4ExdvHItaPE7mvWTTtmbxDWsraA7uiq++iYrbAfr+H8fGKUrrDVDGe4vreG73ZmzBIXGEdrVU91ztGTDKmJOm7QMpxtNv7OC9I/dIKu3tOyn59e+ZHUero5Q1f9CTUE2q+OOkREYOx0YLxHnlbx8k0S3uwFxqtnaMZg7FFm+aU39N+JAfrxxl/Tdzl6Vm6eCa/pYbW1wJTl347bahxL/sTNm2vtzN3HLKWH9E3HOz/VtpLbavgul6aH1ssWNy0ujRXKFhZ6qbw/N+Ps/2zbPa7DwHj1Ek3Ropa6qX8vfeyeq32nFMZ/K1rhY5hLXXXnWt9hhZ6Zu9d0bi5Je7O/ZIJyviXOafrvL6vle5XlXUeu1wXGzj7z0jJUB+ca156eDTeT8mYyMO46KSYW+Y59eWOGYhypUnxF+ucfyrgW10rH5fGAnufAGA+XjFtsLRvSBhNWiudE90Eslh0D7eMYdMelyTcxDmXwcDit1us54YD8OrrFd3t4fbEan1WWD4rQseP8xBHna9DtUoXEz9UUXndeOmpPgXHKXpK05V689Oyor1Ld9eJ0bd85vM+21/n5sXD7xPV7avmuuTX2SzGON2aDxyTC2K0lynj8b/x5MEu8OLKOnoXdQtTHxgpFAmN3A+PmhZtnLBtXpOO4GINbnf9UH8dSUTsfqQHhNpJgtwNje8caWwHOSWCMCvGgmoNIF44frbXw+orDHTZt2ifnDNaOHldNu8SVwNj2UZw6zfJWwzG7l875ebokLUh/E4FxTgJjWu2iyfIzyfeMsbLDF8bvD5+zF6Q/fyr9rEfXvRydwNhc5fv9cWduz2pgrK5t5hmIXTuilW6qMFQU953v8r76froCY+eP7Skc3D7DNXziXNcDEyyiLzB2+5mX/vtzuxgYY5H/nTaAOK3qbSjLw9M4+mfHyjA7xtJGC7vAOPuti/eexZtnUjEjue6uoBbD/+uyVI7V2Mp5DNPlv+d40xUYWy3jr8902mICzL/OaVj84IYJ1kIVGLseGLOu0Zvlex5UrR1cDfG4fLjP+sblGyGqSW9njDqxVmDs4BHjJWf15snwgD1jzq7niUtLS9fMF6qL4+etJT3HclYCY6vHN7du3XqdbCFgaem6aaLKf8xbd30sxj/hkB2BscuBcTD+vVOBcccOSrFiwXAXriPSGPrXpO/62mhp3LGd7nBJq+1rbVW7vgNjWX6gw5XLlyddVmTWA2PYtyhunFrSfjwnD4qv9Xq9X89aQaaHaTo/X5mXcZ2prO+X69zMbWDsdn11cYw99PK4+kvRNMv7CIxdb2GsYR3RKb7nsHXx3BinuHM9FD05g0m71eTFtMTbwh/tVG9un3aptbkNjPGml95g/7ODlct3J50YMS+BsSrAg5ln58z4g+LkWMKkjvNTFMWN5qAF5pxYMihruZnTwFjd12X5jx28hlekFoy71VYPDBYV/+6Ml/PvjLukj8A4W8+8YUA7syuBMbZVHa75+4RdAuPwWsSkq+GfXzA8hw8bDpl4jMC4zDH4WdX6dhd2qGI5a9rBp/MSGKtCPlgw9/TZfEj0Px4tgbWO+UwTomZ4rNd3IgxkDxhzHBhjAHvHxvhui2Vo6q4HBgvEz+rY5uJLOcaGCYzdf+al//7pXQmMg+Whfj4P4uf1UAxnqpZHOyWGkcSSUsMW0lsPuq/LlwiMKwTGqrCltbfqWoB47AdoWih2Xm6eXGK3lhgoPkszRWMR96aWKhhsXZgWJa55bb3Ma1G+f5KdSdZ7YIyfFz0jg7UEW7+Ol6WH0YObqgeql6NutrCuVs7fHCE/SygSGDv/zIthZOmaf6sTgTGNWxwGxgfvWg+lF6+0FnAMBYr1HmOntWoYWBrPOPz3RwmMqwTGYUvjbdI/O6/F1qjPTLuN3bwGxp2u+6EpGP20612sdXbPrVpB9Hp/mD7/B11ff27YRbKxtvMw54ExRNhO/+yzLV7H86JFopVyXhT3m4HxzRdMsDWiwDgHz7zUmnxA3Q1QI3VJDxrCokXxyOW6pKuNKnbawjP9+S+GP/twgXGNwFi1ZA0WRv5cw90VV8YYgmglmsebJ/u1T4PG0zk7poOtaZfHLLlJZ0DmbIUZPlgu7Vyra1m+a0f3R62BYh0Exh1jpoaD15tuNfvINGOsc/U6DGal1rJ155Q7ShXH1DFuWWCcnWfecPz9WS3Pkt5zuDbkefFc2D0wDod7/Wy47fAewy7qq0x6GTEw7ujeiy15GmrJ+nwqWLeY95unDrF1XTy4OhAcL4t1EdNbZdGl8xM3/bDb4bL2H6Dlh+so5+s9MO7U4nb3wb739Y+vTuf2EXW2Do9f1/X2T9sQvicedC2PU7wyXohidYfafleBcaaeeamr9/ppabw3DLf6a2lZneLJw27pd8Z4+up67jTJMNUdf5zO3f3TzOnnD8vxMRvmTZ2B8eoCmNaES0HgjfW01BSnxkWqq+JdD4Fxp+b/rcM9vc9vuJXlv6s1rRYXb9jx8xOTBZ4x+L4N72WcWoByjMkVGFcPjNU9n9b4TF39T6unVaP4YSpDz8w1Fq+Wa76w0Bs+9M5tuJyfm87786ZZLkdgnO9nXjQmxP0zXAZtW5PfM8bR/3zN3uL43bejHPSqVj121eosEXIFxgkC404V8Q2GM59OmfLzfhIXJq15dNu6z08s0Bldf9MedS0HU0tXbLQM9/t3Tjflq2tat21bbJ8Us8uGrWUbZ+y22Rjfu3q4pReWmlpmvxeLzceepW3uTRrldtqyn7PFuInAuMsDIg1yTw/oj03ZunxFzPKvWiAyLTjfkD1j8H4qhy+OGaA1hcTTY2LAcM/zPTfMsWiVyvEsyb0O7aw+82LP6RhrHuMEowzFAtpV699gUucnBisBVKsBnDgIeinkRQt6ar2uFttOz7dqGEpZPnzkZ2NMFuuV79ip/H59uLLGyTsCbOpR/ULbw0zmIjDunsajSyZVRq+KynQ4weCKX9yhJXVnR7ioNvruP3M4OHyuK5auiTUK0411r9ibOGaCDW7CaCkZZYZztZZWTCh4ezU8obdwcNzo83R+BhXXwsFVK2n6PYe/75kjBsnzhpVanNfnxnmO863UtR8YdxYtgvHfVA+YNCt9GKAuXnb8bQr7MXQgBsjHMhw5d2xpU4x1jEloVetceujGgzH9nmePeM7Prv5+qscH++4Wh+SamAiN56aiuEMq08dWC8gP7vlzquFC6aUw/es95vcXbykwrvIWds1oyh2+Re2haHZXvInGDNN4m4zxRjGeI7pNY8xfXL+ck49mUfz+cR5iQHSclzg/cZ7ifMV5i/OnFM1GYFzFHnGNo86asdbDbGL5kzgHw1al/aKcx//uaA2bdJctQGAEmJfACCAwCoyAwAiAwAgIjAAIjIDAKDACCIyAwCgwAgiMgMAoMAIIjAACI4DACCAwAgiMAAIjgMAoMAICI4DAKDACAiMAAiMgMAIgMAICo8AIIDACAqPACCAwAgiMAAIjgMAIIDACCIwAAiOAwAggMAqMgMAIIDAKjIDACIDACAiMAAiMgMAoMAJMrd/v33KpLF8w7eFMAnVbWlq6bo76at+iuLGzCQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAALPifwEeja13DUs6EQAAAABJRU5ErkJggg=='
      id: resourceId('Microsoft.Web/customApis', 'ProofpointTAP')
      name: 'ProofpointTAP'
      type: 'Microsoft.Web/customApis'
    }
    changedTime: '2026-08-18T13:39:24.9217688Z'
    createdTime: '2026-08-18T13:39:24.9217688Z'
    customParameterValues: {}
    displayName: 'proofpointtap-connection-ProofpointTAP-AddForensicsInfoToIncident'
    nonSecretParameterValues: {}
    statuses: [
      {
        error: {}
        status: 'Error'
        target: 'username'
      }
      {
        error: {}
        status: 'Error'
        target: 'password'
      }
    ]
    testLinks: []
  }
}

resource Microsoft_Web_sites_func_itsec_tenable_dataconnectorkym5oiptlc5ki 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'functionapp,linux'
  location: 'East US'
  name: 'func-itsec-tenable-dataconnectorkym5oiptlc5ki'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: '79D7B94045C657157337420D47321D9F423469AE2BD19326F1AA0F4C610A8366'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'func-itsec-tenable-dataconnectorkym5oiptlc5ki.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'func-itsec-tenable-dataconnectorkym5oiptlc5ki.scm.azurewebsites.net'
        sslState: 'Disabled'
      }
    ]
    hostNamesDisabled: false
    httpsOnly: true
    hyperV: false
    ipMode: 'IPv4'
    isXenon: false
    keyVaultReferenceIdentity: 'SystemAssigned'
    outboundVnetRouting: {
      allTraffic: false
      applicationTraffic: false
      backupRestoreTraffic: false
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: true
    scmSiteAlsoStopped: false
    serverFarmId: EastUSLinuxDynamicPlan.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 200
      http20Enabled: false
      linuxFxVersion: 'python|3.12'
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    Tenable: 'AzureSentinel'
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/microsoft.insights/components/func-itsec-tenable-dataconnectorkym5oiptlc5ki'
  }
}

resource Microsoft_Web_sites_impervawafkym5oiptlc5ki 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'functionapp,linux'
  location: 'East US'
  name: 'impervawafkym5oiptlc5ki'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: '79D7B94045C657157337420D47321D9F423469AE2BD19326F1AA0F4C610A8366'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'impervawafkym5oiptlc5ki.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'impervawafkym5oiptlc5ki.scm.azurewebsites.net'
        sslState: 'Disabled'
      }
    ]
    hostNamesDisabled: false
    httpsOnly: true
    hyperV: false
    ipMode: 'IPv4'
    isXenon: false
    keyVaultReferenceIdentity: 'SystemAssigned'
    outboundVnetRouting: {
      allTraffic: false
      applicationTraffic: false
      backupRestoreTraffic: false
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: true
    scmSiteAlsoStopped: false
    serverFarmId: EastUSLinuxDynamicPlan.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 200
      http20Enabled: false
      linuxFxVersion: 'python|3.11'
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=b6d22a0c-a397-4d6f-aac8-cb0b3bba605c;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=19d4ea29-af6c-4ad9-9a87-3b3c0089ce38'
    'hidden-link: /app-insights-instrumentation-key': 'b6d22a0c-a397-4d6f-aac8-cb0b3bba605c'
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/microsoft.insights/components/impervawafkym5oiptlc5ki'
  }
}

resource Microsoft_Web_sites_pikeofsusercreation 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'functionapp,linux'
  location: 'East US'
  name: 'pikeofsusercreation'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: '79D7B94045C657157337420D47321D9F423469AE2BD19326F1AA0F4C610A8366'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'pikeofsusercreation.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'pikeofsusercreation.scm.azurewebsites.net'
        sslState: 'Disabled'
      }
    ]
    hostNamesDisabled: false
    httpsOnly: false
    hyperV: false
    ipMode: 'IPv4'
    isXenon: false
    keyVaultReferenceIdentity: 'SystemAssigned'
    outboundVnetRouting: {
      allTraffic: false
      applicationTraffic: false
      backupRestoreTraffic: false
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: true
    scmSiteAlsoStopped: false
    serverFarmId: EastUSLinuxDynamicPlan.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 200
      http20Enabled: true
      linuxFxVersion: 'Python|3.11'
      minimumElasticInstanceCount: 1
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/microsoft.insights/components/pikeofsusercreation'
  }
}

resource fn_phishing_analyzer_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_fn_phishing_analyzer
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/microsoft.insights/components/fn-phishing-analyzer-insights'
  }
}

resource fn_phishing_analyzer_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_fn_phishing_analyzer
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/microsoft.insights/components/fn-phishing-analyzer-insights'
  }
}

resource func_cisa_kev_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_func_cisa_kev
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/microsoft.insights/components/func-cisa-kev'
  }
}

resource func_cisa_kev_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_func_cisa_kev
  location: 'East US'
  name: 'scm'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/microsoft.insights/components/func-cisa-kev'
  }
}

resource func_itsec_tenable_dataconnectorkym5oiptlc5ki_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_func_itsec_tenable_dataconnectorkym5oiptlc5ki
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    Tenable: 'AzureSentinel'
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/microsoft.insights/components/func-itsec-tenable-dataconnectorkym5oiptlc5ki'
  }
}

resource func_itsec_tenable_dataconnectorkym5oiptlc5ki_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_func_itsec_tenable_dataconnectorkym5oiptlc5ki
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    Tenable: 'AzureSentinel'
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/microsoft.insights/components/func-itsec-tenable-dataconnectorkym5oiptlc5ki'
  }
}

resource impervawafkym5oiptlc5ki_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_impervawafkym5oiptlc5ki
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=b6d22a0c-a397-4d6f-aac8-cb0b3bba605c;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=19d4ea29-af6c-4ad9-9a87-3b3c0089ce38'
    'hidden-link: /app-insights-instrumentation-key': 'b6d22a0c-a397-4d6f-aac8-cb0b3bba605c'
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/microsoft.insights/components/impervawafkym5oiptlc5ki'
  }
}

resource impervawafkym5oiptlc5ki_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_impervawafkym5oiptlc5ki
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=b6d22a0c-a397-4d6f-aac8-cb0b3bba605c;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=19d4ea29-af6c-4ad9-9a87-3b3c0089ce38'
    'hidden-link: /app-insights-instrumentation-key': 'b6d22a0c-a397-4d6f-aac8-cb0b3bba605c'
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/microsoft.insights/components/impervawafkym5oiptlc5ki'
  }
}

resource pikeofsusercreation_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_pikeofsusercreation
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/microsoft.insights/components/pikeofsusercreation'
  }
}

resource pikeofsusercreation_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_pikeofsusercreation
  location: 'East US'
  name: 'scm'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/microsoft.insights/components/pikeofsusercreation'
  }
}

resource fn_phishing_analyzer_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_fn_phishing_analyzer
  location: 'East US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: false
    autoHealEnabled: false
    azureStorageAccounts: {}
    defaultDocuments: [
      'Default.htm'
      'Default.html'
      'Default.asp'
      'index.htm'
      'index.html'
      'iisstart.htm'
      'default.aspx'
      'index.php'
    ]
    detailedErrorLoggingEnabled: false
    experiments: {
      rampUpRules: []
    }
    ftpsState: 'FtpsOnly'
    functionAppScaleLimit: 100
    functionsRuntimeScaleMonitoringEnabled: false
    http20Enabled: false
    http20ProxyFlag: 0
    httpLoggingEnabled: false
    ipSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 35
    managedPipelineMode: 'Integrated'
    managedServiceIdentityId: 28208
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publishingUsername: '$fn-phishing-analyzer'
    remoteDebuggingEnabled: false
    requestTracingEnabled: false
    scmIpSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    scmIpSecurityRestrictionsUseMain: false
    scmMinTlsVersion: '1.2'
    scmType: 'None'
    use32BitWorkerProcess: false
    virtualApplications: [
      {
        physicalPath: 'site\\wwwroot'
        preloadEnabled: false
        virtualPath: '/'
      }
    ]
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: false
    webSocketsEnabled: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/microsoft.insights/components/fn-phishing-analyzer-insights'
  }
}

resource func_cisa_kev_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_func_cisa_kev
  location: 'East US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: false
    autoHealEnabled: false
    azureStorageAccounts: {}
    cors: {
      allowedOrigins: [
        'https://portal.azure.com'
      ]
      supportCredentials: false
    }
    defaultDocuments: [
      'Default.htm'
      'Default.html'
      'Default.asp'
      'index.htm'
      'index.html'
      'iisstart.htm'
      'default.aspx'
      'index.php'
    ]
    detailedErrorLoggingEnabled: false
    experiments: {
      rampUpRules: []
    }
    ftpsState: 'FtpsOnly'
    functionAppScaleLimit: 100
    functionsRuntimeScaleMonitoringEnabled: false
    http20Enabled: false
    http20ProxyFlag: 0
    httpLoggingEnabled: false
    ipSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 35
    managedPipelineMode: 'Integrated'
    managedServiceIdentityId: 22961
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publicNetworkAccess: 'Enabled'
    publishingUsername: 'REDACTED'
    remoteDebuggingEnabled: false
    requestTracingEnabled: false
    scmIpSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    scmIpSecurityRestrictionsUseMain: false
    scmMinTlsVersion: '1.2'
    scmType: 'None'
    use32BitWorkerProcess: false
    virtualApplications: [
      {
        physicalPath: 'site\\wwwroot'
        preloadEnabled: false
        virtualPath: '/'
      }
    ]
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: false
    webSocketsEnabled: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/microsoft.insights/components/func-cisa-kev'
  }
}

resource func_itsec_tenable_dataconnectorkym5oiptlc5ki_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_func_itsec_tenable_dataconnectorkym5oiptlc5ki
  location: 'East US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: false
    autoHealEnabled: false
    azureStorageAccounts: {}
    defaultDocuments: [
      'Default.htm'
      'Default.html'
      'Default.asp'
      'index.htm'
      'index.html'
      'iisstart.htm'
      'default.aspx'
      'index.php'
    ]
    detailedErrorLoggingEnabled: false
    experiments: {
      rampUpRules: []
    }
    ftpsState: 'FtpsOnly'
    functionAppScaleLimit: 200
    functionsRuntimeScaleMonitoringEnabled: false
    http20Enabled: false
    http20ProxyFlag: 0
    httpLoggingEnabled: false
    ipSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    linuxFxVersion: 'python|3.12'
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 35
    managedPipelineMode: 'Integrated'
    managedServiceIdentityId: 117581
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publishingUsername: '$func-itsec-tenable-dataconnectorkym5oiptlc5ki'
    remoteDebuggingEnabled: false
    requestTracingEnabled: false
    scmIpSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    scmIpSecurityRestrictionsUseMain: false
    scmMinTlsVersion: '1.2'
    scmType: 'None'
    use32BitWorkerProcess: false
    virtualApplications: [
      {
        physicalPath: 'site\\wwwroot'
        preloadEnabled: false
        virtualPath: '/'
      }
    ]
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: false
    webSocketsEnabled: false
  }
  tags: {
    Tenable: 'AzureSentinel'
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/microsoft.insights/components/func-itsec-tenable-dataconnectorkym5oiptlc5ki'
  }
}

resource impervawafkym5oiptlc5ki_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_impervawafkym5oiptlc5ki
  location: 'East US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: false
    autoHealEnabled: false
    azureStorageAccounts: {}
    defaultDocuments: [
      'Default.htm'
      'Default.html'
      'Default.asp'
      'index.htm'
      'index.html'
      'iisstart.htm'
      'default.aspx'
      'index.php'
    ]
    detailedErrorLoggingEnabled: false
    experiments: {
      rampUpRules: []
    }
    ftpsState: 'FtpsOnly'
    functionAppScaleLimit: 200
    functionsRuntimeScaleMonitoringEnabled: false
    http20Enabled: false
    http20ProxyFlag: 0
    httpLoggingEnabled: false
    ipSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    linuxFxVersion: 'python|3.11'
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 35
    managedPipelineMode: 'Integrated'
    managedServiceIdentityId: 115629
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publishingUsername: '$impervawafkym5oiptlc5ki'
    remoteDebuggingEnabled: false
    requestTracingEnabled: false
    scmIpSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    scmIpSecurityRestrictionsUseMain: false
    scmMinTlsVersion: '1.2'
    scmType: 'None'
    use32BitWorkerProcess: false
    virtualApplications: [
      {
        physicalPath: 'site\\wwwroot'
        preloadEnabled: false
        virtualPath: '/'
      }
    ]
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: false
    webSocketsEnabled: false
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=b6d22a0c-a397-4d6f-aac8-cb0b3bba605c;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=19d4ea29-af6c-4ad9-9a87-3b3c0089ce38'
    'hidden-link: /app-insights-instrumentation-key': 'b6d22a0c-a397-4d6f-aac8-cb0b3bba605c'
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/microsoft.insights/components/impervawafkym5oiptlc5ki'
  }
}

resource pikeofsusercreation_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_pikeofsusercreation
  location: 'East US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: false
    autoHealEnabled: false
    azureStorageAccounts: {}
    defaultDocuments: [
      'Default.htm'
      'Default.html'
      'Default.asp'
      'index.htm'
      'index.html'
      'iisstart.htm'
      'default.aspx'
      'index.php'
    ]
    detailedErrorLoggingEnabled: false
    experiments: {
      rampUpRules: []
    }
    ftpsState: 'FtpsOnly'
    functionAppScaleLimit: 200
    functionsRuntimeScaleMonitoringEnabled: false
    http20Enabled: true
    http20ProxyFlag: 0
    httpLoggingEnabled: false
    ipSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    linuxFxVersion: 'Python|3.11'
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 35
    managedPipelineMode: 'Integrated'
    managedServiceIdentityId: 122572
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 1
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publicNetworkAccess: 'Enabled'
    publishingUsername: 'REDACTED'
    remoteDebuggingEnabled: false
    requestTracingEnabled: false
    scmIpSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    scmIpSecurityRestrictionsUseMain: false
    scmMinTlsVersion: '1.2'
    scmType: 'None'
    use32BitWorkerProcess: false
    virtualApplications: [
      {
        physicalPath: 'site\\wwwroot'
        preloadEnabled: false
        virtualPath: '/'
      }
    ]
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: false
    webSocketsEnabled: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/microsoft.insights/components/pikeofsusercreation'
  }
}

resource fn_phishing_analyzer_fn_phishing_analyzer_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_fn_phishing_analyzer
  location: 'East US'
  name: 'fn-phishing-analyzer.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'fn-phishing-analyzer'
  }
}

resource func_cisa_kev_func_cisa_kev_asbjdmfth7a4abc3_eastus_01_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_func_cisa_kev
  location: 'East US'
  name: 'func-cisa-kev-asbjdmfth7a4abc3.eastus-01.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'func-cisa-kev'
  }
}

resource func_itsec_tenable_dataconnectorkym5oiptlc5ki_func_itsec_tenable_dataconnectorkym5oiptlc5ki_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_func_itsec_tenable_dataconnectorkym5oiptlc5ki
  location: 'East US'
  name: 'func-itsec-tenable-dataconnectorkym5oiptlc5ki.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'func-itsec-tenable-dataconnectorkym5oiptlc5ki'
  }
}

resource impervawafkym5oiptlc5ki_impervawafkym5oiptlc5ki_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_impervawafkym5oiptlc5ki
  location: 'East US'
  name: 'impervawafkym5oiptlc5ki.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'impervawafkym5oiptlc5ki'
  }
}

resource pikeofsusercreation_pikeofsusercreation_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_pikeofsusercreation
  location: 'East US'
  name: 'pikeofsusercreation.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'pikeofsusercreation'
  }
}

resource failure_anomalies_fn_phishing_analyzer 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - fn-phishing-analyzer'
  properties: {
    actionGroups: {
      groupIds: [
        Application_Insights_Smart_Detection.id
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      fn_phishing_analyzer.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource failure_anomalies_fn_phishing_analyzer_insights 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - fn-phishing-analyzer-insights'
  properties: {
    actionGroups: {
      groupIds: [
        Application_Insights_Smart_Detection.id
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      fn_phishing_analyzer_insights.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource failure_anomalies_func_cisa_kev 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - func-cisa-kev'
  properties: {
    actionGroups: {
      groupIds: [
        Application_Insights_Smart_Detection.id
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      func_cisa_kev.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource failure_anomalies_func_itsec_tenable_dataconnectorkym5oiptlc5ki 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - func-itsec-tenable-dataconnectorkym5oiptlc5ki'
  properties: {
    actionGroups: {
      groupIds: [
        Application_Insights_Smart_Detection.id
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      func_itsec_tenable_dataconnectorkym5oiptlc5ki.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource failure_anomalies_pikeofsusercreation 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - pikeofsusercreation'
  properties: {
    actionGroups: {
      groupIds: [
        Application_Insights_Smart_Detection.id
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      pikeofsusercreation.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource OFS_User_Creation_Resource_Health 'microsoft.insights/activitylogalerts@2026-01-01' = {
  location: 'global'
  name: 'OFS User Creation - Resource Health'
  properties: {
    actions: {
      actionGroups: [
        {
          actionGroupId: IT_Security.id
          webhookProperties: {}
        }
      ]
    }
    condition: {
      allOf: [
        {
          equals: 'ResourceHealth'
          field: 'category'
        }
        {
          anyOf: [
            {
              equals: 'Degraded'
              field: 'properties.currentHealthStatus'
            }
            {
              equals: 'Unavailable'
              field: 'properties.currentHealthStatus'
            }
          ]
        }
        {
          anyOf: [
            {
              equals: 'rg-itsec-sentinel'
              field: 'resourceGroup'
            }
          ]
        }
        {
          anyOf: [
            {
              equals: Microsoft_Web_sites_pikeofsusercreation.id
              field: 'resourceId'
            }
          ]
        }
        {
          anyOf: [
            {
              equals: 'microsoft.web/sites'
              field: 'resourceType'
            }
          ]
        }
      ]
    }
    enabled: true
    scopes: [
      '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764'
    ]
  }
}

resource DCR_CISA_KEV 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'DCR_CISA_KEV'
  properties: {
    dataCollectionEndpointId: DCE_CISA_KEV.id
    dataFlows: [
      {
        destinations: [
          'e61a64c67b79402e8674d1d4180878bf'
        ]
        outputStream: 'Custom-CISA_KEV_CL'
        streams: [
          'Custom-CISA_KEV_CL'
        ]
        transformKql: 'source'
      }
    ]
    dataSources: {}
    destinations: {
      logAnalytics: [
        {
          name: 'e61a64c67b79402e8674d1d4180878bf'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
    streamDeclarations: {
      'Custom-CISA_KEV_CL': {
        columns: [
          {
            name: 'CVE'
            type: 'string'
          }
          {
            name: 'VendorProject'
            type: 'string'
          }
          {
            name: 'Product'
            type: 'string'
          }
          {
            name: 'VulnerabilityName'
            type: 'string'
          }
          {
            name: 'DateAdded'
            type: 'datetime'
          }
          {
            name: 'DueDate'
            type: 'datetime'
          }
          {
            name: 'KnownRansomwareCampaignUse'
            type: 'string'
          }
          {
            name: 'ForensicTriage'
            type: 'string'
          }
          {
            name: 'ShortDescription'
            type: 'string'
          }
          {
            name: 'RequiredAction'
            type: 'string'
          }
          {
            name: 'Notes'
            type: 'string'
          }
          {
            name: 'CWEs'
            type: 'string'
          }
          {
            name: 'CatalogVersion'
            type: 'string'
          }
          {
            name: 'CatalogReleaseDate'
            type: 'datetime'
          }
          {
            name: 'TimeGenerated'
            type: 'datetime'
          }
        ]
      }
    }
  }
}

resource dcr_boomi_container 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'dcr-boomi-container'
  properties: {
    dataCollectionEndpointId: dce_boomi_sentinel.id
    dataFlows: [
      {
        destinations: [
          'e61a64c67b79402e8674d1d4180878bf'
        ]
        outputStream: 'Custom-BoomiContainerLogs_CL'
        streams: [
          'Custom-BoomiContainerLogs_CL'
        ]
        transformKql: 'source'
      }
    ]
    dataSources: {}
    destinations: {
      logAnalytics: [
        {
          name: 'e61a64c67b79402e8674d1d4180878bf'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
    streamDeclarations: {
      'Custom-BoomiContainerLogs_CL': {
        columns: [
          {
            name: 'containerId'
            type: 'string'
          }
          {
            name: 'documentId'
            type: 'string'
          }
          {
            name: 'accountId'
            type: 'string'
          }
          {
            name: 'userId'
            type: 'string'
          }
          {
            name: 'TimeGenerated'
            type: 'datetime'
          }
          {
            name: 'message'
            type: 'string'
          }
          {
            name: 'executionType'
            type: 'string'
          }
          {
            name: 'action'
            type: 'string'
          }
          {
            name: 'modifier'
            type: 'string'
          }
          {
            name: 'level'
            type: 'string'
          }
          {
            name: 'source'
            type: 'string'
          }
          {
            name: 'name'
            type: 'string'
          }
          {
            name: 'value'
            type: 'string'
          }
        ]
      }
    }
  }
}

resource dcr_boomi_execution 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'dcr-boomi-execution'
  properties: {
    dataCollectionEndpointId: dce_boomi_sentinel.id
    dataFlows: [
      {
        destinations: [
          'e61a64c67b79402e8674d1d4180878bf'
        ]
        outputStream: 'Custom-BoomiExecutionLogs_CL'
        streams: [
          'Custom-BoomiExecutionLogs_CL'
        ]
        transformKql: 'source'
      }
    ]
    dataSources: {}
    destinations: {
      logAnalytics: [
        {
          name: 'e61a64c67b79402e8674d1d4180878bf'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
    streamDeclarations: {
      'Custom-BoomiExecutionLogs_CL': {
        columns: [
          {
            name: 'executionId'
            type: 'string'
          }
          {
            name: 'account'
            type: 'string'
          }
          {
            name: 'executionTime'
            type: 'datetime'
          }
          {
            name: 'status'
            type: 'string'
          }
          {
            name: 'executionType'
            type: 'string'
          }
          {
            name: 'processName'
            type: 'string'
          }
          {
            name: 'processId'
            type: 'string'
          }
          {
            name: 'atomName'
            type: 'string'
          }
          {
            name: 'atomId'
            type: 'string'
          }
          {
            name: 'inboundDocumentCount'
            type: 'string'
          }
          {
            name: 'inboundErrorDocumentCount'
            type: 'string'
          }
          {
            name: 'outboundDocumentCount'
            type: 'string'
          }
          {
            name: 'executionDuration'
            type: 'string'
          }
          {
            name: 'message'
            type: 'string'
          }
          {
            name: 'inboundDocumentSize'
            type: 'string'
          }
          {
            name: 'outboundDocumentSize'
            type: 'string'
          }
          {
            name: 'nodeId'
            type: 'string'
          }
          {
            name: 'recordedDate'
            type: 'datetime'
          }
          {
            name: 'TimeGenerated'
            type: 'datetime'
          }
        ]
      }
    }
  }
}

resource dcr_boomi_http 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'dcr-boomi-http'
  properties: {
    dataCollectionEndpointId: dce_boomi_sentinel.id
    dataFlows: [
      {
        destinations: [
          'e61a64c67b79402e8674d1d4180878bf'
        ]
        outputStream: 'Custom-BoomiHttpLogs_CL'
        streams: [
          'Custom-BoomiHttpLogs_CL'
        ]
        transformKql: 'source'
      }
    ]
    dataSources: {}
    destinations: {
      logAnalytics: [
        {
          name: 'e61a64c67b79402e8674d1d4180878bf'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
    streamDeclarations: {
      'Custom-BoomiHttpLogs_CL': {
        columns: [
          {
            name: 'clientIp'
            type: 'string'
          }
          {
            name: 'user'
            type: 'string'
          }
          {
            name: 'TimeGenerated'
            type: 'datetime'
          }
          {
            name: 'endpoint'
            type: 'string'
          }
          {
            name: 'status'
            type: 'string'
          }
          {
            name: 'responseSize'
            type: 'string'
          }
          {
            name: 'userAgent'
            type: 'string'
          }
          {
            name: 'processId'
            type: 'string'
          }
          {
            name: 'executionId'
            type: 'string'
          }
          {
            name: 'duration'
            type: 'string'
          }
          {
            name: 'method'
            type: 'string'
          }
          {
            name: 'protocol'
            type: 'datetime'
          }
        ]
      }
    }
  }
}

resource dcr_func_itsec_tenable_dataconnector 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'dcr-func-itsec-tenable-dataconnector'
  properties: {
    dataCollectionEndpointId: dce_func_itsec_tenable_dataconnector.id
    dataFlows: [
      {
        destinations: [
          'RuleDestAkym5oiptlc5ki'
        ]
        outputStream: 'Custom-Tenable_VM_Asset_CL'
        streams: [
          'Custom-Tenable_VM_Asset'
        ]
        transformKql: 'source\n| extend TimeGenerated = todatetime(now()), json_ratings = parse_json(ratings)\n| extend json_ratings_acr = parse_json(json_ratings.acr), json_ratings_aes = parse_json(json_ratings.aes)\n| extend ratings_acr_score = toreal(json_ratings_acr.score), ratings_aes_score = toreal(json_ratings_aes.score)\n| project-away json_ratings, ratings, json_ratings_acr, json_ratings_aes'
      }
      {
        destinations: [
          'RuleDestAkym5oiptlc5ki'
        ]
        outputStream: 'Custom-Tenable_VM_Vuln_CL'
        streams: [
          'Custom-Tenable_VM_Vuln'
        ]
        transformKql: 'source\n| extend TimeGenerated = todatetime(now()), json_asset = parse_json(asset), json_plugin = parse_json(plugin), json_port = parse_json(port), json_scan = parse_json(scan)\n| extend json_plugin_cvss3_temporal_vector = parse_json(json_plugin.cvss3_temporal_vector), json_plugin_cvss3_vector = parse_json(json_plugin.cvss3_vector), json_plugin_cvss_temporal_vector = parse_json(json_plugin.cvss_temporal_vector), json_plugin_cvss_vector = parse_json(json_plugin.cvss_vector), json_plugin_vpr = parse_json(json_plugin.vpr)\n| extend json_plugin_vpr_drivers = parse_json(json_plugin_vpr.drivers)\n| extend json_plugin_vpr_drivers_age_of_vuln = parse_json(json_plugin_vpr_drivers.age_of_vuln)\n| extend asset_agent_uuid = tostring(json_asset.agent_uuid), asset_bios_uuid = tostring(json_asset.bios_uuid), asset_device_type = tostring(json_asset.device_type), asset_hostname = tostring(json_asset.hostname), asset_uuid = tostring(json_asset.uuid), asset_last_authenticated_results = todatetime(json_asset.last_authenticated_results), asset_last_scan_target = tostring(json_asset.last_scan_target), asset_mac_address = tostring(json_asset.mac_address), asset_netbios_name = tostring(json_asset.netbios_name), asset_operating_system = todynamic(json_asset.operating_system), asset_network_id = tostring(json_asset.network_id), asset_tracked = tobool(json_asset.tracked), asset_fqdn = tostring(json_asset.fqdn), asset_ipv4 = tostring(json_asset.ipv4), asset_ipv6 = tostring(json_asset.ipv6), asset_serial_number = tostring(json_asset.serial_number), plugin_bid = todynamic(json_plugin.bid), plugin_checks_for_default_account = tobool(json_plugin.checks_for_default_account), plugin_checks_for_malware = tobool(json_plugin.checks_for_malware), plugin_cpe = todynamic(json_plugin.cpe), plugin_description = tostring(json_plugin.description), plugin_exploit_available = tobool(json_plugin.exploit_available), plugin_exploit_framework_canvas = tobool(json_plugin.exploit_framework_canvas), plugin_exploit_framework_core = tobool(json_plugin.exploit_framework_core), plugin_exploit_framework_d2_elliot = tobool(json_plugin.exploit_framework_d2_elliot), plugin_exploit_framework_exploithub = tobool(json_plugin.exploit_framework_exploithub), plugin_exploit_framework_metasploit = tobool(json_plugin.exploit_framework_metasploit), plugin_exploited_by_malware = tobool(json_plugin.exploited_by_malware), plugin_exploited_by_nessus = tobool(json_plugin.exploited_by_nessus), plugin_family = tostring(json_plugin.family), plugin_family_id = toreal(json_plugin.family_id), plugin_has_patch = tobool(json_plugin.has_patch), plugin_id = toreal(json_plugin.id), plugin_in_the_news = tobool(json_plugin.in_the_news), plugin_name = tostring(json_plugin.name), plugin_modification_date = todatetime(json_plugin.modification_date), plugin_publication_date = todatetime(json_plugin.publication_date), plugin_risk_factor = tostring(json_plugin.risk_factor), plugin_synopsis = tostring(json_plugin.synopsis), plugin_unsupported_by_vendor = tobool(json_plugin.unsupported_by_vendor), plugin_version = tostring(json_plugin.version), plugin_xrefs = todynamic(json_plugin.xrefs), plugin_has_workaround = tobool(json_plugin.has_workaround), plugin_type = tostring(json_plugin.type), plugin_cvss3_base_score = toreal(json_plugin.cvss3_base_score), plugin_cvss3_temporal_score = toreal(json_plugin.cvss3_temporal_score), plugin_cvss3_temporal_vector_exploitability = tostring(json_plugin_cvss3_temporal_vector.exploitability), plugin_cvss3_temporal_vector_remediation_level = tostring(json_plugin_cvss3_temporal_vector.remediation_level), plugin_cvss3_temporal_vector_report_confidence = tostring(json_plugin_cvss3_temporal_vector.report_confidence), plugin_cvss3_temporal_vector_raw = tostring(json_plugin_cvss3_temporal_vector.raw), plugin_cvss3_vector_access_complexity = tostring(json_plugin_cvss3_vector.access_complexity), plugin_cvss3_vector_access_vector = tostring(json_plugin_cvss3_vector.access_vector), plugin_cvss3_vector_availability_impact = tostring(json_plugin_cvss3_vector.availability_impact), plugin_cvss3_vector_confidentiality_impact = tostring(json_plugin_cvss3_vector.confidentiality_impact), plugin_cvss3_vector_integrity_impact = tostring(json_plugin_cvss3_vector.integrity_impact), plugin_cvss3_vector_raw = tostring(json_plugin_cvss3_vector.raw), plugin_cvss_base_score = toreal(json_plugin.cvss_base_score), plugin_cvss_temporal_score = toreal(json_plugin.cvss_temporal_score), plugin_cvss_temporal_vector_exploitability = tostring(json_plugin_cvss_temporal_vector.exploitability), plugin_cvss_temporal_vector_remediation_level = tostring(json_plugin_cvss_temporal_vector.remediation_level), plugin_cvss_temporal_vector_report_confidence = tostring(json_plugin_cvss_temporal_vector.report_confidence), plugin_cvss_temporal_vector_raw = tostring(json_plugin_cvss_temporal_vector.raw), plugin_cvss_vector_access_complexity = tostring(json_plugin_cvss_vector.access_complexity), plugin_cvss_vector_access_vector = tostring(json_plugin_cvss_vector.access_vector), plugin_cvss_vector_authentication = tostring(json_plugin_cvss_vector.authentication), plugin_cvss_vector_availability_impact = tostring(json_plugin_cvss_vector.availability_impact), plugin_cvss_vector_confidentiality_impact = tostring(json_plugin_cvss_vector.confidentiality_impact), plugin_cvss_vector_integrity_impact = tostring(json_plugin_cvss_vector.integrity_impact), plugin_cvss_vector_raw = tostring(json_plugin_cvss_vector.raw), plugin_exploitability_ease = tostring(json_plugin.exploitability_ease), plugin_ms_bulletin = todynamic(json_plugin.ms_bulletin), plugin_patch_publication_date = todatetime(json_plugin.patch_publication_date), plugin_see_also = todynamic(json_plugin.see_also), plugin_solution = tostring(json_plugin.solution), plugin_stig_severity = tostring(json_plugin.stig_severity), plugin_vuln_publication_date = todatetime(json_plugin.vuln_publication_date), plugin_vpr_score = toreal(json_plugin_vpr.score), plugin_vpr_drivers_age_of_vuln_lower_bound = toreal(json_plugin_vpr_drivers_age_of_vuln.lower_bound), plugin_vpr_drivers_exploit_code_maturity = tostring(json_plugin_vpr_drivers.exploit_code_maturity), plugin_vpr_drivers_cvss_impact_score_predicted = tobool(json_plugin_vpr_drivers.cvss_impact_score_predicted), plugin_vpr_drivers_cvss3_impact_score = toreal(json_plugin_vpr_drivers.cvss3_impact_score), plugin_vpr_drivers_threat_intensity_last28 = tostring(json_plugin_vpr_drivers.threat_intensity_last28), plugin_vpr_drivers_threat_sources_last28 = todynamic(json_plugin_vpr_drivers.threat_sources_last28), plugin_vpr_drivers_product_coverage = tostring(json_plugin_vpr_drivers.product_coverage), plugin_vpr_updated = todatetime(json_plugin_vpr.updated), plugin_workaround = tostring(json_plugin.workaround), plugin_workaround_type = tostring(json_plugin.workaround_type), plugin_workaround_published = todatetime(json_plugin.workaround_published), plugin_vendor_unpatched = tobool(json_plugin.vendor_unpatched), plugin_vendor_severity = tostring(json_plugin.vendor_severity), plugin_cve = todynamic(json_plugin.cve), port_port = toreal(json_port.port), port_protocol = tostring(json_port.protocol), port_service = tostring(json_port.service), scan_schedule_uuid = tostring(json_scan.schedule_uuid), scan_started_at = todatetime(json_scan.started_at), scan_uuid = tostring(json_scan.uuid), scan_target = tostring(json_scan.target), scan_last_scan_target = tostring(json_scan.last_scan_target)\n| project-away json_asset, asset, json_plugin, plugin, json_plugin_cvss3_temporal_vector, json_plugin_cvss3_vector, json_plugin_cvss_temporal_vector, json_plugin_cvss_vector, json_plugin_vpr, json_plugin_vpr_drivers, json_plugin_vpr_drivers_age_of_vuln, json_port, port, json_scan, scan'
      }
      {
        destinations: [
          'RuleDestAkym5oiptlc5ki'
        ]
        outputStream: 'Custom-Tenable_WAS_Vuln_CL'
        streams: [
          'Custom-Tenable_WAS_Vuln'
        ]
        transformKql: 'source\n| extend TimeGenerated = todatetime(now()), json_plugin = parse_json(plugin), json_asset = parse_json(asset), json_scan = parse_json(scan)\n| extend json_plugin_vpr = parse_json(json_plugin.vpr), json_plugin_cvss2_vector = parse_json(json_plugin.cvss2_vector), json_plugin_cvss3_vector = parse_json(json_plugin.cvss3_vector)\n| extend json_plugin_vpr_drivers = parse_json(json_plugin_vpr.drivers)\n| extend json_plugin_vpr_drivers_age_of_vuln = parse_json(json_plugin_vpr_drivers.age_of_vuln)\n| extend plugin_bid = todynamic(json_plugin.bid), plugin_id = toreal(json_plugin.id), plugin_risk_factor = tostring(json_plugin.risk_factor), plugin_original_risk_factor_num = toreal(json_plugin.original_risk_factor_num), plugin_locale = tostring(json_plugin.locale), plugin_type = tostring(json_plugin.type), plugin_intel_type = tostring(json_plugin.intel_type), plugin_name = tostring(json_plugin.name), plugin_publication_date = todatetime(json_plugin.publication_date), plugin_modification_date = todatetime(json_plugin.modification_date), plugin_see_also = todynamic(json_plugin.see_also), plugin_solution = tostring(json_plugin.solution), plugin_synopsis = tostring(json_plugin.synopsis), plugin_description = tostring(json_plugin.description), plugin_patch_publication_date = todatetime(json_plugin.patch_publication_date), plugin_exploitability_ease = tostring(json_plugin.exploitability_ease), plugin_public_display = toreal(json_plugin.public_display), plugin_policy = todynamic(json_plugin.policy), plugin_xrefs = todynamic(json_plugin.xrefs), plugin_cpe = todynamic(json_plugin.cpe), plugin_cve = todynamic(json_plugin.cve), plugin_cwe = todynamic(json_plugin.cwe), plugin_wasc = todynamic(json_plugin.wasc), plugin_in_the_news = tobool(json_plugin.in_the_news), plugin_exploited_by_malware = tobool(json_plugin.exploited_by_malware), plugin_exploit_frameworks = todynamic(json_plugin.exploit_frameworks), plugin_vpr_score = toreal(json_plugin_vpr.score), plugin_vpr_drivers_age_of_vuln_lower_bound = toreal(json_plugin_vpr_drivers_age_of_vuln.lower_bound), plugin_vpr_drivers_exploit_code_maturity = tostring(json_plugin_vpr_drivers.exploit_code_maturity), plugin_vpr_drivers_cvss_impact_score_predicted = tobool(json_plugin_vpr_drivers.cvss_impact_score_predicted), plugin_vpr_drivers_cvss3_impact_score = toreal(json_plugin_vpr_drivers.cvss3_impact_score), plugin_vpr_drivers_threat_intensity_last28 = tostring(json_plugin_vpr_drivers.threat_intensity_last28), plugin_vpr_drivers_threat_sources_last28 = todynamic(json_plugin_vpr_drivers.threat_sources_last28), plugin_vpr_drivers_product_coverage = tostring(json_plugin_vpr_drivers.product_coverage), plugin_vpr_updated = todatetime(json_plugin_vpr.updated), plugin_cvss2_base_score = toreal(json_plugin.cvss2_base_score), plugin_cvss2_vector_access_complexity = tostring(json_plugin_cvss2_vector.access_complexity), plugin_cvss2_vector_access_vector = tostring(json_plugin_cvss2_vector.access_vector), plugin_cvss2_vector_authentication = tostring(json_plugin_cvss2_vector.authentication), plugin_cvss2_vector_availability_impact = tostring(json_plugin_cvss2_vector.availability_impact), plugin_cvss2_vector_confidentiality_impact = tostring(json_plugin_cvss2_vector.confidentiality_impact), plugin_cvss2_vector_integrity_impact = tostring(json_plugin_cvss2_vector.integrity_impact), plugin_cvss2_vector_raw = tostring(json_plugin_cvss2_vector.raw), plugin_cvss3_base_score = toreal(json_plugin.cvss3_base_score), plugin_cvss3_vector_access_complexity = tostring(json_plugin_cvss3_vector.access_complexity), plugin_cvss3_vector_access_vector = tostring(json_plugin_cvss3_vector.access_vector), plugin_cvss3_vector_availability_impact = tostring(json_plugin_cvss3_vector.availability_impact), plugin_cvss3_vector_confidentiality_impact = tostring(json_plugin_cvss3_vector.confidentiality_impact), plugin_cvss3_vector_integrity_impact = tostring(json_plugin_cvss3_vector.integrity_impact), plugin_cvss3_vector_raw = tostring(json_plugin_cvss3_vector.raw), plugin_owasp_2010 = todynamic(json_plugin.owasp_2010), plugin_owasp_2013 = todynamic(json_plugin.owasp_2013), plugin_owasp_2017 = todynamic(json_plugin.owasp_2017), plugin_owasp_2021 = todynamic(json_plugin.owasp_2021), plugin_owasp_api_2019 = todynamic(json_plugin.owasp_api_2019), asset_uuid = tostring(json_asset.uuid), asset_fqdn = tostring(json_asset.fqdn), asset_ipv4s = todynamic(json_asset.ipv4s), asset_ipv4 = tostring(json_asset.ipv4), scan_completed_at = todatetime(json_scan.completed_at), scan_uuid = tostring(json_scan.uuid)\n| project-away json_plugin, plugin, json_plugin_vpr, plugin_vpr, json_plugin_vpr_drivers, plugin_vpr_drivers, json_plugin_vpr_drivers_age_of_vuln, plugin_vpr_drivers_age_of_vuln, json_plugin_cvss2_vector, plugin_cvss2_vector, json_plugin_cvss3_vector, plugin_cvss3_vector, json_asset, asset, json_scan, scan'
      }
      {
        destinations: [
          'RuleDestAkym5oiptlc5ki'
        ]
        outputStream: 'Custom-Tenable_VM_Compliance_CL'
        streams: [
          'Custom-Tenable_VM_Compliance'
        ]
        transformKql: 'source\n| extend TimeGenerated = todatetime(now()), json_asset = parse_json(asset)\n| extend asset_id = tostring(json_asset.id), asset_ipv4_addresses = todynamic(json_asset.ipv4_addresses), asset_ipv6_addresses = todynamic(json_asset.ipv6_addresses), asset_fqdns = todynamic(json_asset.fqdns), asset_name = tostring(json_asset.name), asset_agent_name = tostring(json_asset.agent_name), asset_agent_uuid = tostring(json_asset.agent_uuid), asset_netbios_name = tostring(json_asset.netbios_name), asset_mac_addresses = todynamic(json_asset.mac_addresses), asset_operating_systems = todynamic(json_asset.operating_systems), asset_system_type = tostring(json_asset.system_type), asset_network_id = tostring(json_asset.network_id), asset_tags = todynamic(json_asset.tags)\n| project-away json_asset, asset'
      }
      {
        destinations: [
          'RuleDestAkym5oiptlc5ki'
        ]
        outputStream: 'Custom-Tenable_WAS_Asset_CL'
        streams: [
          'Custom-Tenable_WAS_Asset'
        ]
        transformKql: 'source\n| extend TimeGenerated = todatetime(now()), json_scan = parse_json(scan), json_cloud = parse_json(cloud), json_third_party_ids = parse_json(third_party_ids), json_network = parse_json(network), json_timestamps = parse_json(timestamps), json_ratings = parse_json(ratings)\n| extend json_cloud_azure = parse_json(json_cloud.azure), json_cloud_gcp = parse_json(json_cloud.gcp), json_cloud_aws = parse_json(json_cloud.aws), json_ratings_acr = parse_json(json_ratings.acr), json_ratings_aes = parse_json(json_ratings.aes)\n| extend scan_first_scan_time = todatetime(json_scan.first_scan_time), scan_last_scan_time = todatetime(json_scan.last_scan_time), scan_last_authenticated_scan_date = todatetime(json_scan.last_authenticated_scan_date), scan_last_licensed_scan_date = todatetime(json_scan.last_licensed_scan_date), scan_last_scan_id = tostring(json_scan.last_scan_id), scan_last_schedule_id = tostring(json_scan.last_schedule_id), scan_last_authentication_attempt_date = todatetime(json_scan.last_authentication_attempt_date), scan_last_authentication_success_date = todatetime(json_scan.last_authentication_success_date), scan_last_authentication_scan_status = tostring(json_scan.last_authentication_scan_status), scan_last_scan_target = tostring(json_scan.last_scan_target), cloud_azure_vm_id = tostring(json_cloud_azure.vm_id), cloud_azure_resource_id = tostring(json_cloud_azure.resource_id), cloud_gcp_project_id = tostring(json_cloud_gcp.project_id), cloud_gcp_zone = tostring(json_cloud_gcp.zone), cloud_gcp_instance_id = tostring(json_cloud_gcp.instance_id), cloud_aws_ec2_instance_ami_id = tostring(json_cloud_aws.ec2_instance_ami_id), cloud_aws_ec2_instance_id = tostring(json_cloud_aws.ec2_instance_id), cloud_aws_owner_id = tostring(json_cloud_aws.owner_id), cloud_aws_availability_zone = tostring(json_cloud_aws.availability_zone), cloud_aws_region = tostring(json_cloud_aws.region), cloud_aws_vpc_id = tostring(json_cloud_aws.vpc_id), cloud_aws_ec2_instance_group_name = tostring(json_cloud_aws.ec2_instance_group_name), cloud_aws_ec2_instance_state_name = tostring(json_cloud_aws.ec2_instance_state_name), cloud_aws_ec2_instance_type = tostring(json_cloud_aws.ec2_instance_type), cloud_aws_subnet_id = tostring(json_cloud_aws.subnet_id), cloud_aws_ec2_product_code = tostring(json_cloud_aws.ec2_product_code), cloud_aws_ec2_name = tostring(json_cloud_aws.ec2_name), third_party_ids_mcafee_epo_guid = tostring(json_third_party_ids.mcafee_epo_guid), third_party_ids_mcafee_epo_agent_guid = tostring(json_third_party_ids.mcafee_epo_agent_guid), third_party_ids_servicenow_sysid = tostring(json_third_party_ids.servicenow_sysid), third_party_ids_bigfix_asset_id = tostring(json_third_party_ids.bigfix_asset_id), third_party_ids_qualys_asset_ids = todynamic(json_third_party_ids.qualys_asset_ids), third_party_ids_qualys_host_ids = todynamic(json_third_party_ids.qualys_host_ids), third_party_ids_symantec_ep_hardware_keys = todynamic(json_third_party_ids.symantec_ep_hardware_keys), network_network_id = tostring(json_network.network_id), network_network_name = tostring(json_network.network_name), network_bios_uuid = tostring(json_network.bios_uuid), network_ipv4s = todynamic(json_network.ipv4s), network_ipv6s = todynamic(json_network.ipv6s), network_fqdns = todynamic(json_network.fqdns), network_mac_addresses = todynamic(json_network.mac_addresses), network_netbios_names = todynamic(json_network.netbios_names), network_hostnames = todynamic(json_network.hostnames), network_ssh_fingerprints = todynamic(json_network.ssh_fingerprints), network_network_interfaces = todynamic(json_network.network_interfaces), network_open_ports = todynamic(json_network.open_ports), timestamps_created_at = todatetime(json_timestamps.created_at), timestamps_updated_at = todatetime(json_timestamps.updated_at), timestamps_deleted_at = todatetime(json_timestamps.deleted_at), timestamps_terminated_at = todatetime(json_timestamps.terminated_at), timestamps_first_seen = todatetime(json_timestamps.first_seen), timestamps_last_seen = todatetime(json_timestamps.last_seen), ratings_acr_score = toreal(json_ratings_acr.score), ratings_aes_score = toreal(json_ratings_aes.score)\n| project-away json_scan, scan, json_cloud, cloud, json_cloud_azure, cloud_azure, json_cloud_gcp, cloud_gcp, json_cloud_aws, cloud_aws, json_third_party_ids, third_party_ids, json_network, network, json_timestamps, timestamps, json_ratings, ratings, json_ratings_acr, ratings_acr, json_ratings_aes, ratings_aes'
      }
    ]
    destinations: {
      logAnalytics: [
        {
          name: 'RuleDestAkym5oiptlc5ki'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
    streamDeclarations: {
      'Custom-Tenable_VM_Asset': {
        columns: [
          {
            name: 'id'
            type: 'string'
          }
          {
            name: 'has_agent'
            type: 'boolean'
          }
          {
            name: 'has_plugin_results'
            type: 'boolean'
          }
          {
            name: 'created_at'
            type: 'datetime'
          }
          {
            name: 'terminated_at'
            type: 'datetime'
          }
          {
            name: 'terminated_by'
            type: 'string'
          }
          {
            name: 'updated_at'
            type: 'datetime'
          }
          {
            name: 'deleted_at'
            type: 'datetime'
          }
          {
            name: 'deleted_by'
            type: 'string'
          }
          {
            name: 'first_seen'
            type: 'datetime'
          }
          {
            name: 'last_seen'
            type: 'datetime'
          }
          {
            name: 'first_scan_time'
            type: 'datetime'
          }
          {
            name: 'last_scan_time'
            type: 'datetime'
          }
          {
            name: 'last_authenticated_scan_date'
            type: 'datetime'
          }
          {
            name: 'last_licensed_scan_date'
            type: 'datetime'
          }
          {
            name: 'last_scan_id'
            type: 'string'
          }
          {
            name: 'last_schedule_id'
            type: 'string'
          }
          {
            name: 'azure_vm_id'
            type: 'string'
          }
          {
            name: 'azure_resource_id'
            type: 'string'
          }
          {
            name: 'gcp_project_id'
            type: 'string'
          }
          {
            name: 'gcp_zone'
            type: 'string'
          }
          {
            name: 'gcp_instance_id'
            type: 'string'
          }
          {
            name: 'aws_ec2_instance_ami_id'
            type: 'string'
          }
          {
            name: 'aws_ec2_instance_id'
            type: 'string'
          }
          {
            name: 'agent_uuid'
            type: 'string'
          }
          {
            name: 'bios_uuid'
            type: 'string'
          }
          {
            name: 'aws_owner_id'
            type: 'string'
          }
          {
            name: 'aws_availability_zone'
            type: 'string'
          }
          {
            name: 'aws_region'
            type: 'string'
          }
          {
            name: 'aws_vpc_id'
            type: 'string'
          }
          {
            name: 'aws_ec2_instance_group_name'
            type: 'string'
          }
          {
            name: 'aws_ec2_instance_state_name'
            type: 'string'
          }
          {
            name: 'aws_ec2_instance_type'
            type: 'string'
          }
          {
            name: 'aws_subnet_id'
            type: 'string'
          }
          {
            name: 'aws_ec2_product_code'
            type: 'string'
          }
          {
            name: 'aws_ec2_name'
            type: 'string'
          }
          {
            name: 'mcafee_epo_guid'
            type: 'string'
          }
          {
            name: 'mcafee_epo_agent_guid'
            type: 'string'
          }
          {
            name: 'servicenow_sysid'
            type: 'string'
          }
          {
            name: 'bigfix_asset_id'
            type: 'string'
          }
          {
            name: 'agent_names'
            type: 'dynamic'
          }
          {
            name: 'installed_software'
            type: 'dynamic'
          }
          {
            name: 'ipv4s'
            type: 'dynamic'
          }
          {
            name: 'ipv6s'
            type: 'dynamic'
          }
          {
            name: 'fqdns'
            type: 'dynamic'
          }
          {
            name: 'mac_addresses'
            type: 'dynamic'
          }
          {
            name: 'netbios_names'
            type: 'dynamic'
          }
          {
            name: 'operating_systems'
            type: 'dynamic'
          }
          {
            name: 'system_types'
            type: 'dynamic'
          }
          {
            name: 'hostnames'
            type: 'dynamic'
          }
          {
            name: 'ssh_fingerprints'
            type: 'dynamic'
          }
          {
            name: 'qualys_asset_ids'
            type: 'dynamic'
          }
          {
            name: 'qualys_host_ids'
            type: 'dynamic'
          }
          {
            name: 'manufacturer_tpm_ids'
            type: 'dynamic'
          }
          {
            name: 'symantec_ep_hardware_keys'
            type: 'dynamic'
          }
          {
            name: 'sources'
            type: 'dynamic'
          }
          {
            name: 'tags'
            type: 'dynamic'
          }
          {
            name: 'network_interfaces'
            type: 'dynamic'
          }
          {
            name: 'open_ports'
            type: 'dynamic'
          }
          {
            name: 'serial_number'
            type: 'string'
          }
          {
            name: 'last_authentication_attempt_date'
            type: 'datetime'
          }
          {
            name: 'last_authentication_success_date'
            type: 'datetime'
          }
          {
            name: 'last_authentication_scan_status'
            type: 'string'
          }
          {
            name: 'last_scan_target'
            type: 'string'
          }
          {
            name: 'acr_score'
            type: 'string'
          }
          {
            name: 'exposure_score'
            type: 'string'
          }
          {
            name: 'ratings'
            type: 'dynamic'
          }
          {
            name: 'ratings_acr'
            type: 'dynamic'
          }
          {
            name: 'ratings_acr_score'
            type: 'real'
          }
          {
            name: 'ratings_aes'
            type: 'dynamic'
          }
          {
            name: 'ratings_aes_score'
            type: 'real'
          }
          {
            name: 'tenable_agent_days_since_active'
            type: 'real'
          }
          {
            name: 'network_id'
            type: 'string'
          }
          {
            name: 'network_name'
            type: 'string'
          }
          {
            name: 'resource_tags'
            type: 'dynamic'
          }
          {
            name: 'TimeGenerated'
            type: 'datetime'
          }
        ]
      }
      'Custom-Tenable_VM_Compliance': {
        columns: [
          {
            name: 'asset_uuid'
            type: 'string'
          }
          {
            name: 'first_seen'
            type: 'datetime'
          }
          {
            name: 'last_seen'
            type: 'datetime'
          }
          {
            name: 'audit_file'
            type: 'string'
          }
          {
            name: 'audit_description'
            type: 'string'
          }
          {
            name: 'check_id'
            type: 'string'
          }
          {
            name: 'check_name'
            type: 'string'
          }
          {
            name: 'check_info'
            type: 'string'
          }
          {
            name: 'expected_value'
            type: 'string'
          }
          {
            name: 'actual_value'
            type: 'string'
          }
          {
            name: 'status'
            type: 'string'
          }
          {
            name: 'reference'
            type: 'dynamic'
          }
          {
            name: 'see_also'
            type: 'string'
          }
          {
            name: 'solution'
            type: 'string'
          }
          {
            name: 'db_type'
            type: 'string'
          }
          {
            name: 'plugin_id'
            type: 'real'
          }
          {
            name: 'state'
            type: 'string'
          }
          {
            name: 'description'
            type: 'string'
          }
          {
            name: 'compliance_benchmark_name'
            type: 'string'
          }
          {
            name: 'compliance_benchmark_version'
            type: 'string'
          }
          {
            name: 'compliance_control_id'
            type: 'string'
          }
          {
            name: 'compliance_full_id'
            type: 'string'
          }
          {
            name: 'compliance_functional_id'
            type: 'string'
          }
          {
            name: 'compliance_informational_id'
            type: 'string'
          }
          {
            name: 'synopsis'
            type: 'string'
          }
          {
            name: 'last_fixed'
            type: 'datetime'
          }
          {
            name: 'last_observed'
            type: 'datetime'
          }
          {
            name: 'metadata_id'
            type: 'string'
          }
          {
            name: 'uname_output'
            type: 'string'
          }
          {
            name: 'indexed_at'
            type: 'datetime'
          }
          {
            name: 'plugin_name'
            type: 'string'
          }
          {
            name: 'asset'
            type: 'dynamic'
          }
          {
            name: 'asset_id'
            type: 'string'
          }
          {
            name: 'asset_ipv4_addresses'
            type: 'dynamic'
          }
          {
            name: 'asset_ipv6_addresses'
            type: 'dynamic'
          }
          {
            name: 'asset_fqdns'
            type: 'dynamic'
          }
          {
            name: 'asset_name'
            type: 'string'
          }
          {
            name: 'asset_agent_name'
            type: 'string'
          }
          {
            name: 'asset_agent_uuid'
            type: 'string'
          }
          {
            name: 'asset_netbios_name'
            type: 'string'
          }
          {
            name: 'asset_mac_addresses'
            type: 'dynamic'
          }
          {
            name: 'asset_operating_systems'
            type: 'dynamic'
          }
          {
            name: 'asset_system_type'
            type: 'string'
          }
          {
            name: 'asset_network_id'
            type: 'string'
          }
          {
            name: 'asset_tags'
            type: 'dynamic'
          }
          {
            name: 'check_error'
            type: 'string'
          }
          {
            name: 'profile_name'
            type: 'string'
          }
          {
            name: 'TimeGenerated'
            type: 'datetime'
          }
        ]
      }
      'Custom-Tenable_VM_Vuln': {
        columns: [
          {
            name: 'asset'
            type: 'dynamic'
          }
          {
            name: 'asset_bios_uuid'
            type: 'string'
          }
          {
            name: 'asset_device_type'
            type: 'string'
          }
          {
            name: 'asset_fqdn'
            type: 'string'
          }
          {
            name: 'asset_hostname'
            type: 'string'
          }
          {
            name: 'asset_uuid'
            type: 'string'
          }
          {
            name: 'asset_ipv4'
            type: 'string'
          }
          {
            name: 'asset_ipv6'
            type: 'string'
          }
          {
            name: 'asset_last_authenticated_results'
            type: 'datetime'
          }
          {
            name: 'asset_mac_address'
            type: 'string'
          }
          {
            name: 'asset_netbios_name'
            type: 'string'
          }
          {
            name: 'asset_operating_system'
            type: 'dynamic'
          }
          {
            name: 'asset_serial_number'
            type: 'string'
          }
          {
            name: 'asset_network_id'
            type: 'string'
          }
          {
            name: 'asset_tracked'
            type: 'boolean'
          }
          {
            name: 'asset_agent_uuid'
            type: 'string'
          }
          {
            name: 'asset_last_scan_target'
            type: 'string'
          }
          {
            name: 'output'
            type: 'string'
          }
          {
            name: 'plugin'
            type: 'dynamic'
          }
          {
            name: 'plugin_bid'
            type: 'dynamic'
          }
          {
            name: 'plugin_checks_for_default_account'
            type: 'boolean'
          }
          {
            name: 'plugin_checks_for_malware'
            type: 'boolean'
          }
          {
            name: 'plugin_cpe'
            type: 'dynamic'
          }
          {
            name: 'plugin_cvss3_base_score'
            type: 'real'
          }
          {
            name: 'plugin_cvss3_temporal_score'
            type: 'real'
          }
          {
            name: 'plugin_cvss3_temporal_vector'
            type: 'dynamic'
          }
          {
            name: 'plugin_cvss3_temporal_vector_exploitability'
            type: 'string'
          }
          {
            name: 'plugin_cvss3_temporal_vector_remediation_level'
            type: 'string'
          }
          {
            name: 'plugin_cvss3_temporal_vector_report_confidence'
            type: 'string'
          }
          {
            name: 'plugin_cvss3_temporal_vector_raw'
            type: 'string'
          }
          {
            name: 'plugin_cvss3_vector'
            type: 'dynamic'
          }
          {
            name: 'plugin_cvss3_vector_access_complexity'
            type: 'string'
          }
          {
            name: 'plugin_cvss3_vector_access_vector'
            type: 'string'
          }
          {
            name: 'plugin_cvss3_vector_availability_impact'
            type: 'string'
          }
          {
            name: 'plugin_cvss3_vector_confidentiality_impact'
            type: 'string'
          }
          {
            name: 'plugin_cvss3_vector_integrity_impact'
            type: 'string'
          }
          {
            name: 'plugin_cvss3_vector_raw'
            type: 'string'
          }
          {
            name: 'plugin_cvss_base_score'
            type: 'real'
          }
          {
            name: 'plugin_cvss_temporal_score'
            type: 'real'
          }
          {
            name: 'plugin_cvss_temporal_vector'
            type: 'dynamic'
          }
          {
            name: 'plugin_cvss_temporal_vector_exploitability'
            type: 'string'
          }
          {
            name: 'plugin_cvss_temporal_vector_remediation_level'
            type: 'string'
          }
          {
            name: 'plugin_cvss_temporal_vector_report_confidence'
            type: 'string'
          }
          {
            name: 'plugin_cvss_temporal_vector_raw'
            type: 'string'
          }
          {
            name: 'plugin_cvss_vector'
            type: 'dynamic'
          }
          {
            name: 'plugin_cvss_vector_access_complexity'
            type: 'string'
          }
          {
            name: 'plugin_cvss_vector_access_vector'
            type: 'string'
          }
          {
            name: 'plugin_cvss_vector_authentication'
            type: 'string'
          }
          {
            name: 'plugin_cvss_vector_availability_impact'
            type: 'string'
          }
          {
            name: 'plugin_cvss_vector_confidentiality_impact'
            type: 'string'
          }
          {
            name: 'plugin_cvss_vector_integrity_impact'
            type: 'string'
          }
          {
            name: 'plugin_cvss_vector_raw'
            type: 'string'
          }
          {
            name: 'plugin_description'
            type: 'string'
          }
          {
            name: 'plugin_exploit_available'
            type: 'boolean'
          }
          {
            name: 'plugin_exploit_framework_canvas'
            type: 'boolean'
          }
          {
            name: 'plugin_exploit_framework_core'
            type: 'boolean'
          }
          {
            name: 'plugin_exploit_framework_d2_elliot'
            type: 'boolean'
          }
          {
            name: 'plugin_exploit_framework_exploithub'
            type: 'boolean'
          }
          {
            name: 'plugin_exploit_framework_metasploit'
            type: 'boolean'
          }
          {
            name: 'plugin_exploitability_ease'
            type: 'string'
          }
          {
            name: 'plugin_exploited_by_malware'
            type: 'boolean'
          }
          {
            name: 'plugin_exploited_by_nessus'
            type: 'boolean'
          }
          {
            name: 'plugin_family'
            type: 'string'
          }
          {
            name: 'plugin_family_id'
            type: 'real'
          }
          {
            name: 'plugin_has_patch'
            type: 'boolean'
          }
          {
            name: 'plugin_id'
            type: 'real'
          }
          {
            name: 'plugin_in_the_news'
            type: 'boolean'
          }
          {
            name: 'plugin_ms_bulletin'
            type: 'dynamic'
          }
          {
            name: 'plugin_name'
            type: 'string'
          }
          {
            name: 'plugin_patch_publication_date'
            type: 'datetime'
          }
          {
            name: 'plugin_modification_date'
            type: 'datetime'
          }
          {
            name: 'plugin_publication_date'
            type: 'datetime'
          }
          {
            name: 'plugin_risk_factor'
            type: 'string'
          }
          {
            name: 'plugin_see_also'
            type: 'dynamic'
          }
          {
            name: 'plugin_solution'
            type: 'string'
          }
          {
            name: 'plugin_stig_severity'
            type: 'string'
          }
          {
            name: 'plugin_synopsis'
            type: 'string'
          }
          {
            name: 'plugin_unsupported_by_vendor'
            type: 'boolean'
          }
          {
            name: 'plugin_version'
            type: 'string'
          }
          {
            name: 'plugin_vuln_publication_date'
            type: 'datetime'
          }
          {
            name: 'plugin_xrefs'
            type: 'dynamic'
          }
          {
            name: 'plugin_vpr'
            type: 'dynamic'
          }
          {
            name: 'plugin_vpr_score'
            type: 'real'
          }
          {
            name: 'plugin_vpr_drivers'
            type: 'dynamic'
          }
          {
            name: 'plugin_vpr_drivers_age_of_vuln'
            type: 'dynamic'
          }
          {
            name: 'plugin_vpr_drivers_age_of_vuln_lower_bound'
            type: 'real'
          }
          {
            name: 'plugin_vpr_drivers_exploit_code_maturity'
            type: 'string'
          }
          {
            name: 'plugin_vpr_drivers_cvss_impact_score_predicted'
            type: 'boolean'
          }
          {
            name: 'plugin_vpr_drivers_cvss3_impact_score'
            type: 'real'
          }
          {
            name: 'plugin_vpr_drivers_threat_intensity_last28'
            type: 'string'
          }
          {
            name: 'plugin_vpr_drivers_threat_sources_last28'
            type: 'dynamic'
          }
          {
            name: 'plugin_vpr_drivers_product_coverage'
            type: 'string'
          }
          {
            name: 'plugin_vpr_updated'
            type: 'datetime'
          }
          {
            name: 'plugin_workaround'
            type: 'string'
          }
          {
            name: 'plugin_workaround_type'
            type: 'string'
          }
          {
            name: 'plugin_workaround_published'
            type: 'datetime'
          }
          {
            name: 'plugin_vendor_unpatched'
            type: 'boolean'
          }
          {
            name: 'plugin_has_workaround'
            type: 'boolean'
          }
          {
            name: 'plugin_vendor_severity'
            type: 'string'
          }
          {
            name: 'plugin_cve'
            type: 'dynamic'
          }
          {
            name: 'plugin_type'
            type: 'string'
          }
          {
            name: 'port'
            type: 'dynamic'
          }
          {
            name: 'port_port'
            type: 'real'
          }
          {
            name: 'port_protocol'
            type: 'string'
          }
          {
            name: 'port_service'
            type: 'string'
          }
          {
            name: 'scan'
            type: 'dynamic'
          }
          {
            name: 'scan_schedule_uuid'
            type: 'string'
          }
          {
            name: 'scan_started_at'
            type: 'datetime'
          }
          {
            name: 'scan_last_scan_target'
            type: 'string'
          }
          {
            name: 'scan_uuid'
            type: 'string'
          }
          {
            name: 'scan_target'
            type: 'string'
          }
          {
            name: 'severity'
            type: 'string'
          }
          {
            name: 'severity_id'
            type: 'real'
          }
          {
            name: 'severity_default_id'
            type: 'real'
          }
          {
            name: 'severity_modification_type'
            type: 'string'
          }
          {
            name: 'first_found'
            type: 'datetime'
          }
          {
            name: 'last_found'
            type: 'datetime'
          }
          {
            name: 'state'
            type: 'string'
          }
          {
            name: 'indexed'
            type: 'datetime'
          }
          {
            name: 'source'
            type: 'string'
          }
          {
            name: 'finding_id'
            type: 'string'
          }
          {
            name: 'resurfaced_date'
            type: 'datetime'
          }
          {
            name: 'time_taken_to_fix'
            type: 'string'
          }
          {
            name: 'recast_rule_uuid'
            type: 'string'
          }
          {
            name: 'recast_reason'
            type: 'string'
          }
          {
            name: 'last_fixed'
            type: 'datetime'
          }
          {
            name: 'TimeGenerated'
            type: 'datetime'
          }
        ]
      }
      'Custom-Tenable_WAS_Asset': {
        columns: [
          {
            name: 'id'
            type: 'string'
          }
          {
            name: 'has_agent'
            type: 'boolean'
          }
          {
            name: 'has_plugin_results'
            type: 'boolean'
          }
          {
            name: 'agent_uuid'
            type: 'string'
          }
          {
            name: 'is_licensed'
            type: 'boolean'
          }
          {
            name: 'terminated_by'
            type: 'string'
          }
          {
            name: 'deleted_by'
            type: 'string'
          }
          {
            name: 'types'
            type: 'dynamic'
          }
          {
            name: 'agent_names'
            type: 'dynamic'
          }
          {
            name: 'operating_systems'
            type: 'dynamic'
          }
          {
            name: 'system_types'
            type: 'dynamic'
          }
          {
            name: 'manufacturer_tpm_ids'
            type: 'dynamic'
          }
          {
            name: 'installed_software'
            type: 'dynamic'
          }
          {
            name: 'is_public'
            type: 'boolean'
          }
          {
            name: 'network_device_serial_identifier'
            type: 'string'
          }
          {
            name: 'custom_attributes'
            type: 'dynamic'
          }
          {
            name: 'sources'
            type: 'dynamic'
          }
          {
            name: 'tags'
            type: 'dynamic'
          }
          {
            name: 'scan'
            type: 'dynamic'
          }
          {
            name: 'scan_first_scan_time'
            type: 'datetime'
          }
          {
            name: 'scan_last_scan_time'
            type: 'datetime'
          }
          {
            name: 'scan_last_authenticated_scan_date'
            type: 'datetime'
          }
          {
            name: 'scan_last_licensed_scan_date'
            type: 'datetime'
          }
          {
            name: 'scan_last_scan_id'
            type: 'string'
          }
          {
            name: 'scan_last_schedule_id'
            type: 'string'
          }
          {
            name: 'scan_last_authentication_attempt_date'
            type: 'datetime'
          }
          {
            name: 'scan_last_authentication_success_date'
            type: 'datetime'
          }
          {
            name: 'scan_last_authentication_scan_status'
            type: 'string'
          }
          {
            name: 'scan_last_scan_target'
            type: 'string'
          }
          {
            name: 'cloud'
            type: 'dynamic'
          }
          {
            name: 'cloud_azure'
            type: 'dynamic'
          }
          {
            name: 'cloud_azure_vm_id'
            type: 'string'
          }
          {
            name: 'cloud_azure_resource_id'
            type: 'string'
          }
          {
            name: 'cloud_gcp'
            type: 'dynamic'
          }
          {
            name: 'cloud_gcp_project_id'
            type: 'string'
          }
          {
            name: 'cloud_gcp_zone'
            type: 'string'
          }
          {
            name: 'cloud_gcp_instance_id'
            type: 'string'
          }
          {
            name: 'cloud_aws'
            type: 'dynamic'
          }
          {
            name: 'cloud_aws_ec2_instance_ami_id'
            type: 'string'
          }
          {
            name: 'cloud_aws_ec2_instance_id'
            type: 'string'
          }
          {
            name: 'cloud_aws_owner_id'
            type: 'string'
          }
          {
            name: 'cloud_aws_availability_zone'
            type: 'string'
          }
          {
            name: 'cloud_aws_region'
            type: 'string'
          }
          {
            name: 'cloud_aws_vpc_id'
            type: 'string'
          }
          {
            name: 'cloud_aws_ec2_instance_group_name'
            type: 'string'
          }
          {
            name: 'cloud_aws_ec2_instance_state_name'
            type: 'string'
          }
          {
            name: 'cloud_aws_ec2_instance_type'
            type: 'string'
          }
          {
            name: 'cloud_aws_subnet_id'
            type: 'string'
          }
          {
            name: 'cloud_aws_ec2_product_code'
            type: 'string'
          }
          {
            name: 'cloud_aws_ec2_name'
            type: 'string'
          }
          {
            name: 'third_party_ids'
            type: 'dynamic'
          }
          {
            name: 'third_party_ids_mcafee_epo_guid'
            type: 'string'
          }
          {
            name: 'third_party_ids_mcafee_epo_agent_guid'
            type: 'string'
          }
          {
            name: 'third_party_ids_servicenow_sysid'
            type: 'string'
          }
          {
            name: 'third_party_ids_bigfix_asset_id'
            type: 'string'
          }
          {
            name: 'third_party_ids_qualys_asset_ids'
            type: 'dynamic'
          }
          {
            name: 'third_party_ids_qualys_host_ids'
            type: 'dynamic'
          }
          {
            name: 'third_party_ids_symantec_ep_hardware_keys'
            type: 'dynamic'
          }
          {
            name: 'network'
            type: 'dynamic'
          }
          {
            name: 'network_network_id'
            type: 'string'
          }
          {
            name: 'network_network_name'
            type: 'string'
          }
          {
            name: 'network_bios_uuid'
            type: 'string'
          }
          {
            name: 'network_ipv4s'
            type: 'dynamic'
          }
          {
            name: 'network_ipv6s'
            type: 'dynamic'
          }
          {
            name: 'network_fqdns'
            type: 'dynamic'
          }
          {
            name: 'network_mac_addresses'
            type: 'dynamic'
          }
          {
            name: 'network_netbios_names'
            type: 'dynamic'
          }
          {
            name: 'network_hostnames'
            type: 'dynamic'
          }
          {
            name: 'network_ssh_fingerprints'
            type: 'dynamic'
          }
          {
            name: 'network_network_interfaces'
            type: 'dynamic'
          }
          {
            name: 'network_open_ports'
            type: 'dynamic'
          }
          {
            name: 'timestamps'
            type: 'dynamic'
          }
          {
            name: 'timestamps_created_at'
            type: 'datetime'
          }
          {
            name: 'timestamps_updated_at'
            type: 'datetime'
          }
          {
            name: 'timestamps_deleted_at'
            type: 'datetime'
          }
          {
            name: 'timestamps_terminated_at'
            type: 'datetime'
          }
          {
            name: 'timestamps_first_seen'
            type: 'datetime'
          }
          {
            name: 'timestamps_last_seen'
            type: 'datetime'
          }
          {
            name: 'tenable_agent_days_since_active'
            type: 'real'
          }
          {
            name: 'acr_score'
            type: 'string'
          }
          {
            name: 'exposure_score'
            type: 'string'
          }
          {
            name: 'ratings'
            type: 'dynamic'
          }
          {
            name: 'ratings_acr'
            type: 'dynamic'
          }
          {
            name: 'ratings_acr_score'
            type: 'real'
          }
          {
            name: 'ratings_aes'
            type: 'dynamic'
          }
          {
            name: 'ratings_aes_score'
            type: 'real'
          }
          {
            name: 'resource_tags'
            type: 'dynamic'
          }
          {
            name: 'serial_number'
            type: 'string'
          }
          {
            name: 'TimeGenerated'
            type: 'datetime'
          }
        ]
      }
      'Custom-Tenable_WAS_Vuln': {
        columns: [
          {
            name: 'finding_id'
            type: 'string'
          }
          {
            name: 'url'
            type: 'string'
          }
          {
            name: 'output'
            type: 'string'
          }
          {
            name: 'state'
            type: 'string'
          }
          {
            name: 'severity'
            type: 'string'
          }
          {
            name: 'severity_id'
            type: 'real'
          }
          {
            name: 'severity_default_id'
            type: 'real'
          }
          {
            name: 'severity_modification_type'
            type: 'string'
          }
          {
            name: 'first_found'
            type: 'datetime'
          }
          {
            name: 'last_found'
            type: 'datetime'
          }
          {
            name: 'indexed_at'
            type: 'datetime'
          }
          {
            name: 'plugin'
            type: 'dynamic'
          }
          {
            name: 'plugin_bid'
            type: 'dynamic'
          }
          {
            name: 'plugin_id'
            type: 'real'
          }
          {
            name: 'plugin_risk_factor'
            type: 'string'
          }
          {
            name: 'plugin_original_risk_factor_num'
            type: 'real'
          }
          {
            name: 'plugin_locale'
            type: 'string'
          }
          {
            name: 'plugin_type'
            type: 'string'
          }
          {
            name: 'plugin_intel_type'
            type: 'string'
          }
          {
            name: 'plugin_name'
            type: 'string'
          }
          {
            name: 'plugin_publication_date'
            type: 'datetime'
          }
          {
            name: 'plugin_modification_date'
            type: 'datetime'
          }
          {
            name: 'plugin_see_also'
            type: 'dynamic'
          }
          {
            name: 'plugin_solution'
            type: 'string'
          }
          {
            name: 'plugin_synopsis'
            type: 'string'
          }
          {
            name: 'plugin_description'
            type: 'string'
          }
          {
            name: 'plugin_patch_publication_date'
            type: 'datetime'
          }
          {
            name: 'plugin_exploitability_ease'
            type: 'string'
          }
          {
            name: 'plugin_public_display'
            type: 'real'
          }
          {
            name: 'plugin_policy'
            type: 'dynamic'
          }
          {
            name: 'plugin_xrefs'
            type: 'dynamic'
          }
          {
            name: 'plugin_cpe'
            type: 'dynamic'
          }
          {
            name: 'plugin_cve'
            type: 'dynamic'
          }
          {
            name: 'plugin_cwe'
            type: 'dynamic'
          }
          {
            name: 'plugin_wasc'
            type: 'dynamic'
          }
          {
            name: 'plugin_in_the_news'
            type: 'boolean'
          }
          {
            name: 'plugin_exploited_by_malware'
            type: 'boolean'
          }
          {
            name: 'plugin_exploit_frameworks'
            type: 'dynamic'
          }
          {
            name: 'plugin_vpr'
            type: 'dynamic'
          }
          {
            name: 'plugin_vpr_score'
            type: 'real'
          }
          {
            name: 'plugin_vpr_drivers'
            type: 'dynamic'
          }
          {
            name: 'plugin_vpr_drivers_age_of_vuln'
            type: 'dynamic'
          }
          {
            name: 'plugin_vpr_drivers_age_of_vuln_lower_bound'
            type: 'real'
          }
          {
            name: 'plugin_vpr_drivers_exploit_code_maturity'
            type: 'string'
          }
          {
            name: 'plugin_vpr_drivers_cvss_impact_score_predicted'
            type: 'boolean'
          }
          {
            name: 'plugin_vpr_drivers_cvss3_impact_score'
            type: 'real'
          }
          {
            name: 'plugin_vpr_drivers_threat_intensity_last28'
            type: 'string'
          }
          {
            name: 'plugin_vpr_drivers_threat_sources_last28'
            type: 'dynamic'
          }
          {
            name: 'plugin_vpr_drivers_product_coverage'
            type: 'string'
          }
          {
            name: 'plugin_vpr_updated'
            type: 'datetime'
          }
          {
            name: 'plugin_cvss2_base_score'
            type: 'real'
          }
          {
            name: 'plugin_cvss2_temporal_vector'
            type: 'dynamic'
          }
          {
            name: 'plugin_cvss2_vector'
            type: 'dynamic'
          }
          {
            name: 'plugin_cvss2_vector_access_complexity'
            type: 'string'
          }
          {
            name: 'plugin_cvss2_vector_access_vector'
            type: 'string'
          }
          {
            name: 'plugin_cvss2_vector_authentication'
            type: 'string'
          }
          {
            name: 'plugin_cvss2_vector_availability_impact'
            type: 'string'
          }
          {
            name: 'plugin_cvss2_vector_confidentiality_impact'
            type: 'string'
          }
          {
            name: 'plugin_cvss2_vector_integrity_impact'
            type: 'string'
          }
          {
            name: 'plugin_cvss2_vector_raw'
            type: 'string'
          }
          {
            name: 'plugin_cvss3_base_score'
            type: 'real'
          }
          {
            name: 'plugin_cvss3_temporal_vector'
            type: 'dynamic'
          }
          {
            name: 'plugin_cvss3_vector'
            type: 'dynamic'
          }
          {
            name: 'plugin_cvss3_vector_access_complexity'
            type: 'string'
          }
          {
            name: 'plugin_cvss3_vector_access_vector'
            type: 'string'
          }
          {
            name: 'plugin_cvss3_vector_availability_impact'
            type: 'string'
          }
          {
            name: 'plugin_cvss3_vector_confidentiality_impact'
            type: 'string'
          }
          {
            name: 'plugin_cvss3_vector_integrity_impact'
            type: 'string'
          }
          {
            name: 'plugin_cvss3_vector_raw'
            type: 'string'
          }
          {
            name: 'plugin_owasp_2010'
            type: 'dynamic'
          }
          {
            name: 'plugin_owasp_2013'
            type: 'dynamic'
          }
          {
            name: 'plugin_owasp_2017'
            type: 'dynamic'
          }
          {
            name: 'plugin_owasp_2021'
            type: 'dynamic'
          }
          {
            name: 'plugin_owasp_api_2019'
            type: 'dynamic'
          }
          {
            name: 'asset'
            type: 'dynamic'
          }
          {
            name: 'asset_uuid'
            type: 'string'
          }
          {
            name: 'asset_fqdn'
            type: 'string'
          }
          {
            name: 'asset_ipv4s'
            type: 'dynamic'
          }
          {
            name: 'asset_ipv4'
            type: 'string'
          }
          {
            name: 'scan'
            type: 'dynamic'
          }
          {
            name: 'scan_completed_at'
            type: 'datetime'
          }
          {
            name: 'scan_uuid'
            type: 'string'
          }
          {
            name: 'last_observed'
            type: 'datetime'
          }
          {
            name: 'input_type'
            type: 'string'
          }
          {
            name: 'input_name'
            type: 'string'
          }
          {
            name: 'http_method'
            type: 'string'
          }
          {
            name: 'proof'
            type: 'string'
          }
          {
            name: 'payload'
            type: 'string'
          }
          {
            name: 'recast_reason'
            type: 'string'
          }
          {
            name: 'recast_rule_uuid'
            type: 'string'
          }
          {
            name: 'last_fixed'
            type: 'datetime'
          }
          {
            name: 'TimeGenerated'
            type: 'datetime'
          }
        ]
      }
    }
  }
}

resource dcr_pp_threatprotection_custom 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'dcr-pp-threatprotection-custom'
  properties: {
    dataCollectionEndpointId: dce_pp_threatprotection_custom.id
    dataFlows: [
      {
        destinations: [
          'e61a64c67b79402e8674d1d4180878bf'
        ]
        outputStream: 'Custom-proofpointThreatProtectionMessagesV2_CL'
        streams: [
          'Custom-proofpointThreatProtectionMessagesV2_CL'
        ]
        transformKql: 'source\n| extend TimeGenerated = todatetime(received_time)\n'
      }
    ]
    dataSources: {}
    destinations: {
      logAnalytics: [
        {
          name: 'e61a64c67b79402e8674d1d4180878bf'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
    streamDeclarations: {
      'Custom-proofpointThreatProtectionMessagesV2_CL': {
        columns: [
          {
            name: 'id'
            type: 'string'
          }
          {
            name: 'vap'
            type: 'boolean'
          }
          {
            name: 'sources'
            type: 'dynamic'
          }
          {
            name: 'email_id'
            type: 'string'
          }
          {
            name: 'pps_guid'
            type: 'string'
          }
          {
            name: 'incidents'
            type: 'dynamic'
          }
          {
            name: 'sender_id'
            type: 'string'
          }
          {
            name: 'tenant_id'
            type: 'string'
          }
          {
            name: 'created_at'
            type: 'datetime'
          }
          {
            name: 'message_id'
            type: 'string'
          }
          {
            name: 'updated_at'
            type: 'datetime'
          }
          {
            name: 'disposition'
            type: 'string'
          }
          {
            name: 'received_at'
            type: 'datetime'
          }
          {
            name: 'tap_cleared'
            type: 'boolean'
          }
          {
            name: 'body_expired'
            type: 'boolean'
          }
          {
            name: 'body_present'
            type: 'boolean'
          }
          {
            name: 'clear_verdict'
            type: 'string'
          }
          {
            name: 'email_subject'
            type: 'string'
          }
          {
            name: 'message_status'
            type: 'dynamic'
          }
          {
            name: 'sender_address'
            type: 'string'
          }
          {
            name: 'last_known_type'
            type: 'string'
          }
          {
            name: 'clear_confidence'
            type: 'string'
          }
          {
            name: 'tap_threat_types'
            type: 'dynamic'
          }
          {
            name: 'recipient_address'
            type: 'string'
          }
          {
            name: 'email_message_size'
            type: 'int'
          }
          {
            name: 'email_recipient_id'
            type: 'string'
          }
          {
            name: 'remediation_status'
            type: 'string'
          }
          {
            name: 'tap_false_positive'
            type: 'boolean'
          }
          {
            name: 'abuse_reporter_rank'
            type: 'string'
          }
          {
            name: 'quarantine_strategy'
            type: 'string'
          }
          {
            name: 'mime_content_expired'
            type: 'boolean'
          }
          {
            name: 'mime_content_present'
            type: 'boolean'
          }
          {
            name: 'click_block_exclusive'
            type: 'boolean'
          }
          {
            name: 'remediation_status_context'
            type: 'dynamic'
          }
          {
            name: 'received_time'
            type: 'datetime'
          }
          {
            name: 'tapThreats'
            type: 'dynamic'
          }
          {
            name: 'tapCampaigns'
            type: 'dynamic'
          }
          {
            name: 'urls'
            type: 'dynamic'
          }
          {
            name: 'attachments'
            type: 'dynamic'
          }
        ]
      }
    }
  }
}

resource dcr_sentinelone_storyline_events 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'dcr-sentinelone-storyline-events'
  properties: {
    dataCollectionEndpointId: dce_sentinelone_storyline_events.id
    dataFlows: [
      {
        destinations: [
          'e61a64c67b79402e8674d1d4180878bf'
        ]
        outputStream: 'Custom-SentinelOne_StorylineEvents_CL'
        streams: [
          'Custom-SentinelOne_StorylineEvents_CL'
        ]
        transformKql: 'source\n| extend TimeGenerated = datetime(1970-01-01) + tolong(EventTime) * 1ms\n'
      }
    ]
    dataSources: {}
    destinations: {
      logAnalytics: [
        {
          name: 'e61a64c67b79402e8674d1d4180878bf'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
    streamDeclarations: {
      'Custom-SentinelOne_StorylineEvents_CL': {
        columns: [
          {
            name: 'TimeGenerated'
            type: 'datetime'
          }
          {
            name: 'EventTime'
            type: 'long'
          }
          {
            name: 'EventCategory'
            type: 'string'
          }
          {
            name: 'EventType'
            type: 'string'
          }
          {
            name: 'EndpointName'
            type: 'string'
          }
          {
            name: 'SrcProcessUser'
            type: 'string'
          }
          {
            name: 'SrcProcessImagePath'
            type: 'string'
          }
          {
            name: 'SrcProcessImageSha256'
            type: 'string'
          }
          {
            name: 'SrcProcessCmdline'
            type: 'string'
          }
          {
            name: 'SrcIpAddress'
            type: 'string'
          }
          {
            name: 'SrcPortNumber'
            type: 'int'
          }
          {
            name: 'DstIpAddress'
            type: 'string'
          }
          {
            name: 'DstPortNumber'
            type: 'string'
          }
          {
            name: 'NetworkDirection'
            type: 'string'
          }
          {
            name: 'ConnectionStatus'
            type: 'string'
          }
          {
            name: 'DnsRequest'
            type: 'string'
          }
          {
            name: 'DnsResponse'
            type: 'string'
          }
          {
            name: 'UrlAddress'
            type: 'string'
          }
          {
            name: 'TargetLoginUsername'
            type: 'string'
          }
          {
            name: 'LoginSuccessful'
            type: 'boolean'
          }
          {
            name: 'RegistryOldValue'
            type: 'string'
          }
          {
            name: 'RegistryNewValue'
            type: 'string'
          }
          {
            name: 'RegistryKeyPath'
            type: 'string'
          }
          {
            name: 'IncidentGUID'
            type: 'string'
          }
          {
            name: 'IncidentNumber'
            type: 'int'
          }
        ]
      }
    }
  }
}

resource e61a64c6_7b79_402e_8674_d1d4180878bf_ms_sentinel_asimdnsactivity 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  kind: 'Windows'
  location: 'eastus'
  name: 'e61a64c6-7b79-402e-8674-d1d4180878bf-ms-sentinel-asimdnsactivity'
  properties: {
    dataCollectionEndpointId: Microsoft_Sentinel_fcbeffbffafeffeedbeacf.id
    dataFlows: [
      {
        destinations: [
          'DataCollectionEvent'
        ]
        streams: [
          'Microsoft-ASimDnsActivityLogs'
        ]
      }
    ]
    dataSources: {
      extensions: [
        {
          extensionName: 'MicrosoftDnsAgent'
          extensionSettings: {
            Filters: []
          }
          name: 'ASimDnsActivityLogsTypeExtension'
          streams: [
            'Microsoft-ASimDnsActivityLogs'
          ]
        }
      ]
    }
    destinations: {
      logAnalytics: [
        {
          name: 'DataCollectionEvent'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
  }
  tags: {
    createdBy: 'Sentinel'
  }
}

resource Microsoft_Sentinel_Netskope_DCR_e61a64c6_7b7 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'Microsoft-Sentinel-Netskope_DCR-e61a64c6-7b7'
  properties: {
    dataCollectionEndpointId: ASI_e61a64c6_7b79_402e_8674_d1d4180878bf.id
    dataFlows: [
      {
        destinations: [
          'clv2ws1'
        ]
        outputStream: 'Custom-NetskopeAlerts_CL'
        streams: [
          'Custom-NetskopeAlerts'
        ]
        transformKql: 'source | extend TimeGenerated = datetime(1970-01-01) + timestamp * 1sec | extend app_sessionid = tostring(app_session_id), browser_sessionid = tostring(browser_session_id), connectionid = tostring(connection_id), dlp_incidentid = tostring(dlp_incident_id), dlp_parentid = tostring(dlp_parent_id), requestid = tostring(request_id), transactionid = tostring(transaction_id) | project-rename count_i = [\'count\'], title_s = [\'title\'], type_s = [\'type\'] | project-away _id '
      }
      {
        destinations: [
          'clv2ws1'
        ]
        outputStream: 'Custom-NetskopeEventsApplication_CL'
        streams: [
          'Custom-NetskopeEventsApplication'
        ]
        transformKql: 'source | extend TimeGenerated = datetime(1970-01-01) + timestamp * 1sec | extend app_sessionid = tostring(app_session_id), browser_sessionid = tostring(browser_session_id), connectionid = tostring(connection_id), dlp_incidentid = tostring(dlp_incident_id), dlp_parentid = tostring(dlp_parent_id), requestid = tostring(request_id), transactionid = tostring(transaction_id) | project-rename count_i = [\'count\'], title_s = [\'title\'], type_s = [\'type\'] | project-away _id '
      }
      {
        destinations: [
          'clv2ws1'
        ]
        outputStream: 'Custom-NetskopeEventsAudit_CL'
        streams: [
          'Custom-NetskopeEventsAudit'
        ]
        transformKql: 'source | extend TimeGenerated = datetime(1970-01-01) + timestamp * 1sec | project-rename count_i = [\'count\'], type_s = [\'type\'] | project-away _id '
      }
      {
        destinations: [
          'clv2ws1'
        ]
        outputStream: 'Custom-NetskopeEventsConnection_CL'
        streams: [
          'Custom-NetskopeEventsConnection'
        ]
        transformKql: 'source | extend TimeGenerated = datetime(1970-01-01) + timestamp * 1sec | extend app_sessionid = tostring(app_session_id), browser_sessionid = tostring(browser_session_id), connectionid = tostring(connection_id), requestid = tostring(request_id), transactionid = tostring(transaction_id) | project-rename count_i = [\'count\'], type_s = [\'type\'] | project-away _id '
      }
      {
        destinations: [
          'clv2ws1'
        ]
        outputStream: 'Custom-NetskopeEventsDLP_CL'
        streams: [
          'Custom-NetskopeEventsDLP'
        ]
        transformKql: 'source | extend TimeGenerated = datetime(1970-01-01) + timestamp * 1sec | extend app_sessionid = tostring(app_session_id), connectionid = tostring(connection_id), dlp_incidentid = tostring(dlp_incident_id), dlp_parentid = tostring(dlp_parent_id), latest_incidentid = tostring(latest_incident_id) | project-rename title_s = [\'title\'] | project-away _id '
      }
      {
        destinations: [
          'clv2ws1'
        ]
        outputStream: 'Custom-NetskopeEventsEndpoint_CL'
        streams: [
          'Custom-NetskopeEventsEndpoint'
        ]
        transformKql: 'source | extend TimeGenerated = datetime(1970-01-01) + timestamp * 1sec | extend dlp_incidentid = tostring(dlp_incident_id) | project-rename type_s = [\'type\'] | project-away _id '
      }
      {
        destinations: [
          'clv2ws1'
        ]
        outputStream: 'Custom-NetskopeEventsInfrastructure_CL'
        streams: [
          'Custom-NetskopeEventsInfrastructure'
        ]
        transformKql: 'source | extend TimeGenerated = datetime(1970-01-01) + timestamp * 1sec | project-away _id '
      }
      {
        destinations: [
          'clv2ws1'
        ]
        outputStream: 'Custom-NetskopeEventsNetwork_CL'
        streams: [
          'Custom-NetskopeEventsNetwork'
        ]
        transformKql: 'source | extend TimeGenerated = datetime(1970-01-01) + timestamp * 1sec | project-rename count_i = [\'count\'], type_s = [\'type\'] | project-away _id '
      }
      {
        destinations: [
          'clv2ws1'
        ]
        outputStream: 'Custom-NetskopeEventsPage_CL'
        streams: [
          'Custom-NetskopeEventsPage'
        ]
        transformKql: 'source | extend TimeGenerated = datetime(1970-01-01) + timestamp * 1sec | extend app_sessionid = tostring(app_session_id), browser_sessionid = tostring(browser_session_id), connectionid = tostring(connection_id), requestid = tostring(request_id), transactionid = tostring(transaction_id) | project-rename count_i = [\'count\'], type_s = [\'type\'] | project-away _id '
      }
    ]
    destinations: {
      logAnalytics: [
        {
          name: 'clv2ws1'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
    streamDeclarations: {
      'Custom-NetskopeAlerts': {
        columns: [
          {
            name: '_id'
            type: 'string'
          }
          {
            name: 'access_method'
            type: 'string'
          }
          {
            name: 'account_id'
            type: 'string'
          }
          {
            name: 'account_name'
            type: 'string'
          }
          {
            name: 'acked'
            type: 'string'
          }
          {
            name: 'action'
            type: 'string'
          }
          {
            name: 'activity'
            type: 'string'
          }
          {
            name: 'alert'
            type: 'string'
          }
          {
            name: 'alert_id'
            type: 'string'
          }
          {
            name: 'alert_name'
            type: 'string'
          }
          {
            name: 'alert_type'
            type: 'string'
          }
          {
            name: 'app'
            type: 'string'
          }
          {
            name: 'app_activity'
            type: 'string'
          }
          {
            name: 'app_session_id'
            type: 'long'
          }
          {
            name: 'appcategory'
            type: 'string'
          }
          {
            name: 'appsuite'
            type: 'string'
          }
          {
            name: 'asset_id'
            type: 'string'
          }
          {
            name: 'asset_object_id'
            type: 'string'
          }
          {
            name: 'breach_date'
            type: 'int'
          }
          {
            name: 'breach_description'
            type: 'string'
          }
          {
            name: 'breach_id'
            type: 'string'
          }
          {
            name: 'breach_media_references'
            type: 'string'
          }
          {
            name: 'breach_score'
            type: 'string'
          }
          {
            name: 'breach_target_references'
            type: 'string'
          }
          {
            name: 'browser'
            type: 'string'
          }
          {
            name: 'browser_session_id'
            type: 'long'
          }
          {
            name: 'browser_version'
            type: 'string'
          }
          {
            name: 'bypass_traffic'
            type: 'string'
          }
          {
            name: 'category'
            type: 'string'
          }
          {
            name: 'cci'
            type: 'int'
          }
          {
            name: 'ccl'
            type: 'string'
          }
          {
            name: 'client_bytes'
            type: 'int'
          }
          {
            name: 'compliance_standards'
            type: 'dynamic'
          }
          {
            name: 'conn_duration'
            type: 'int'
          }
          {
            name: 'conn_endtime'
            type: 'int'
          }
          {
            name: 'conn_starttime'
            type: 'int'
          }
          {
            name: 'connection_id'
            type: 'long'
          }
          {
            name: 'CononicalName'
            type: 'string'
          }
          {
            name: 'count'
            type: 'int'
          }
          {
            name: 'data_type'
            type: 'string'
          }
          {
            name: 'device'
            type: 'string'
          }
          {
            name: 'device_classification'
            type: 'string'
          }
          {
            name: 'dlp_file'
            type: 'string'
          }
          {
            name: 'dlp_incident_id'
            type: 'long'
          }
          {
            name: 'dlp_is_unique_count'
            type: 'string'
          }
          {
            name: 'dlp_mail_parent_id'
            type: 'string'
          }
          {
            name: 'dlp_parent_id'
            type: 'long'
          }
          {
            name: 'dlp_profile'
            type: 'string'
          }
          {
            name: 'dlp_rule'
            type: 'string'
          }
          {
            name: 'dlp_rule_count'
            type: 'int'
          }
          {
            name: 'dlp_rule_severity'
            type: 'string'
          }
          {
            name: 'dlp_unique_count'
            type: 'int'
          }
          {
            name: 'domain'
            type: 'string'
          }
          {
            name: 'dst_country'
            type: 'string'
          }
          {
            name: 'dst_geoip_src'
            type: 'int'
          }
          {
            name: 'dst_latitude'
            type: 'int'
          }
          {
            name: 'dst_location'
            type: 'string'
          }
          {
            name: 'dst_longitude'
            type: 'int'
          }
          {
            name: 'dst_region'
            type: 'string'
          }
          {
            name: 'dst_timezone'
            type: 'string'
          }
          {
            name: 'dst_zipcode'
            type: 'string'
          }
          {
            name: 'dstip'
            type: 'string'
          }
          {
            name: 'dsthost'
            type: 'string'
          }
          {
            name: 'dstport'
            type: 'int'
          }
          {
            name: 'email_source'
            type: 'string'
          }
          {
            name: 'event_type'
            type: 'string'
          }
          {
            name: 'evt_src_chnl'
            type: 'string'
          }
          {
            name: 'exposure'
            type: 'string'
          }
          {
            name: 'external_collaborator_count'
            type: 'int'
          }
          {
            name: 'external_email'
            type: 'int'
          }
          {
            name: 'file_cls_encrypted'
            type: 'boolean'
          }
          {
            name: 'file_lang'
            type: 'string'
          }
          {
            name: 'file_path'
            type: 'string'
          }
          {
            name: 'file_size'
            type: 'int'
          }
          {
            name: 'file_type'
            type: 'string'
          }
          {
            name: 'from_user'
            type: 'string'
          }
          {
            name: 'fromlogs'
            type: 'string'
          }
          {
            name: 'hostname'
            type: 'string'
          }
          {
            name: 'http_transaction_count'
            type: 'int'
          }
          {
            name: 'iaas_asset_tags'
            type: 'dynamic'
          }
          {
            name: 'iaas_remediated'
            type: 'string'
          }
          {
            name: 'instance'
            type: 'string'
          }
          {
            name: 'instance_id'
            type: 'string'
          }
          {
            name: 'internal_collaborator_count'
            type: 'int'
          }
          {
            name: 'justification_reason'
            type: 'string'
          }
          {
            name: 'justification_type'
            type: 'string'
          }
          {
            name: 'last_app'
            type: 'string'
          }
          {
            name: 'last_country'
            type: 'string'
          }
          {
            name: 'last_device'
            type: 'string'
          }
          {
            name: 'last_location'
            type: 'string'
          }
          {
            name: 'last_region'
            type: 'string'
          }
          {
            name: 'last_timestamp'
            type: 'int'
          }
          {
            name: 'log_file_name'
            type: 'string'
          }
          {
            name: 'malicious'
            type: 'string'
          }
          {
            name: 'malsite_category'
            type: 'dynamic'
          }
          {
            name: 'malsite_country'
            type: 'string'
          }
          {
            name: 'malsite_id'
            type: 'string'
          }
          {
            name: 'malsite_ip_host'
            type: 'string'
          }
          {
            name: 'malsite_latitude'
            type: 'int'
          }
          {
            name: 'malsite_longitude'
            type: 'int'
          }
          {
            name: 'malsite_region'
            type: 'string'
          }
          {
            name: 'managed_app'
            type: 'string'
          }
          {
            name: 'managementID'
            type: 'string'
          }
          {
            name: 'matched_username'
            type: 'string'
          }
          {
            name: 'md5'
            type: 'string'
          }
          {
            name: 'mime_type'
            type: 'string'
          }
          {
            name: 'modified'
            type: 'int'
          }
          {
            name: 'netskope_activity'
            type: 'string'
          }
          {
            name: 'netskope_pop'
            type: 'string'
          }
          {
            name: 'notify_template'
            type: 'string'
          }
          {
            name: 'nsdeviceuid'
            type: 'string'
          }
          {
            name: 'numbytes'
            type: 'int'
          }
          {
            name: 'object'
            type: 'string'
          }
          {
            name: 'object_id'
            type: 'string'
          }
          {
            name: 'object_type'
            type: 'string'
          }
          {
            name: 'org'
            type: 'string'
          }
          {
            name: 'organization_unit'
            type: 'string'
          }
          {
            name: 'orig_ty'
            type: 'string'
          }
          {
            name: 'orignal_file_path'
            type: 'string'
          }
          {
            name: 'os'
            type: 'string'
          }
          {
            name: 'os_version'
            type: 'string'
          }
          {
            name: 'other_categories'
            type: 'dynamic'
          }
          {
            name: 'outer_doc_type'
            type: 'int'
          }
          {
            name: 'owner'
            type: 'string'
          }
          {
            name: 'page'
            type: 'string'
          }
          {
            name: 'page_site'
            type: 'string'
          }
          {
            name: 'parent_id'
            type: 'string'
          }
          {
            name: 'password_type'
            type: 'string'
          }
          {
            name: 'policy'
            type: 'string'
          }
          {
            name: 'policy_actions'
            type: 'dynamic'
          }
          {
            name: 'policy_id'
            type: 'string'
          }
          {
            name: 'profile_id'
            type: 'string'
          }
          {
            name: 'protocol'
            type: 'string'
          }
          {
            name: 'referer'
            type: 'string'
          }
          {
            name: 'region_id'
            type: 'string'
          }
          {
            name: 'region_name'
            type: 'string'
          }
          {
            name: 'req_cnt'
            type: 'int'
          }
          {
            name: 'request_id'
            type: 'long'
          }
          {
            name: 'resource_category'
            type: 'string'
          }
          {
            name: 'resource_group'
            type: 'string'
          }
          {
            name: 'resp_cnt'
            type: 'int'
          }
          {
            name: 'sa_profile_id'
            type: 'int'
          }
          {
            name: 'sa_profile_name'
            type: 'string'
          }
          {
            name: 'sa_rule_id'
            type: 'string'
          }
          {
            name: 'sa_rule_name'
            type: 'string'
          }
          {
            name: 'sa_rule_severity'
            type: 'string'
          }
          {
            name: 'sAMAccountName'
            type: 'string'
          }
          {
            name: 'sanctioned_instance'
            type: 'string'
          }
          {
            name: 'scan_type'
            type: 'string'
          }
          {
            name: 'serial'
            type: 'string'
          }
          {
            name: 'server_bytes'
            type: 'int'
          }
          {
            name: 'sessionid'
            type: 'string'
          }
          {
            name: 'severity'
            type: 'string'
          }
          {
            name: 'severity_level'
            type: 'string'
          }
          {
            name: 'severity_level_id'
            type: 'int'
          }
          {
            name: 'sfwder'
            type: 'string'
          }
          {
            name: 'sha256'
            type: 'string'
          }
          {
            name: 'shared_domains'
            type: 'string'
          }
          {
            name: 'shared_with'
            type: 'string'
          }
          {
            name: 'site'
            type: 'string'
          }
          {
            name: 'src_country'
            type: 'string'
          }
          {
            name: 'src_geoip_src'
            type: 'int'
          }
          {
            name: 'src_latitude'
            type: 'int'
          }
          {
            name: 'src_location'
            type: 'string'
          }
          {
            name: 'src_longitude'
            type: 'int'
          }
          {
            name: 'src_region'
            type: 'string'
          }
          {
            name: 'src_time'
            type: 'string'
          }
          {
            name: 'src_timezone'
            type: 'string'
          }
          {
            name: 'src_zipcode'
            type: 'string'
          }
          {
            name: 'srcip'
            type: 'string'
          }
          {
            name: 'suppression_end_time'
            type: 'int'
          }
          {
            name: 'suppression_key'
            type: 'string'
          }
          {
            name: 'suppression_start_time'
            type: 'int'
          }
          {
            name: 'telemetry_app'
            type: 'string'
          }
          {
            name: 'threat_match_field'
            type: 'string'
          }
          {
            name: 'threat_match_value'
            type: 'string'
          }
          {
            name: 'threat_source_id'
            type: 'int'
          }
          {
            name: 'threshold'
            type: 'int'
          }
          {
            name: 'threshold_time'
            type: 'int'
          }
          {
            name: 'timestamp'
            type: 'int'
          }
          {
            name: 'title'
            type: 'string'
          }
          {
            name: 'to_object'
            type: 'string'
          }
          {
            name: 'total_collaborator_count'
            type: 'int'
          }
          {
            name: 'traffic_type'
            type: 'string'
          }
          {
            name: 'transaction_id'
            type: 'long'
          }
          {
            name: 'true_obj_category'
            type: 'string'
          }
          {
            name: 'true_obj_type'
            type: 'string'
          }
          {
            name: 'tss_mode'
            type: 'string'
          }
          {
            name: 'two_factor_auth'
            type: 'string'
          }
          {
            name: 'type'
            type: 'string'
          }
          {
            name: 'universal_connector'
            type: 'string'
          }
          {
            name: 'ur_normalized'
            type: 'string'
          }
          {
            name: 'url'
            type: 'string'
          }
          {
            name: 'user'
            type: 'string'
          }
          {
            name: 'user_generated'
            type: 'string'
          }
          {
            name: 'user_id'
            type: 'string'
          }
          {
            name: 'useragent'
            type: 'string'
          }
          {
            name: 'userip'
            type: 'string'
          }
          {
            name: 'userkey'
            type: 'string'
          }
          {
            name: 'userPrincipalName'
            type: 'string'
          }
          {
            name: 'web_universal_connector'
            type: 'string'
          }
        ]
      }
      'Custom-NetskopeEventsApplication': {
        columns: [
          {
            name: '_id'
            type: 'string'
          }
          {
            name: 'access_method'
            type: 'string'
          }
          {
            name: 'action'
            type: 'string'
          }
          {
            name: 'activity'
            type: 'string'
          }
          {
            name: 'alert'
            type: 'string'
          }
          {
            name: 'alert_type'
            type: 'string'
          }
          {
            name: 'app'
            type: 'string'
          }
          {
            name: 'app_activity'
            type: 'string'
          }
          {
            name: 'app_session_id'
            type: 'long'
          }
          {
            name: 'appcategory'
            type: 'string'
          }
          {
            name: 'appsuite'
            type: 'string'
          }
          {
            name: 'audit_category'
            type: 'string'
          }
          {
            name: 'audit_type'
            type: 'string'
          }
          {
            name: 'browser'
            type: 'string'
          }
          {
            name: 'browser_session_id'
            type: 'long'
          }
          {
            name: 'browser_version'
            type: 'string'
          }
          {
            name: 'category'
            type: 'string'
          }
          {
            name: 'cci'
            type: 'int'
          }
          {
            name: 'ccl'
            type: 'string'
          }
          {
            name: 'channel_id'
            type: 'string'
          }
          {
            name: 'client_bytes'
            type: 'int'
          }
          {
            name: 'conn_duration'
            type: 'int'
          }
          {
            name: 'connection_id'
            type: 'long'
          }
          {
            name: 'CononicalName'
            type: 'string'
          }
          {
            name: 'count'
            type: 'int'
          }
          {
            name: 'custom_connector'
            type: 'string'
          }
          {
            name: 'data_center'
            type: 'string'
          }
          {
            name: 'data_type'
            type: 'string'
          }
          {
            name: 'device'
            type: 'string'
          }
          {
            name: 'device_classification'
            type: 'string'
          }
          {
            name: 'dlp_file'
            type: 'string'
          }
          {
            name: 'dlp_incident_id'
            type: 'long'
          }
          {
            name: 'dlp_is_unique_count'
            type: 'string'
          }
          {
            name: 'dlp_mail_parent_id'
            type: 'string'
          }
          {
            name: 'dlp_parent_id'
            type: 'long'
          }
          {
            name: 'dlp_profile'
            type: 'string'
          }
          {
            name: 'dlp_rule'
            type: 'string'
          }
          {
            name: 'dlp_rule_count'
            type: 'int'
          }
          {
            name: 'dlp_rule_severity'
            type: 'string'
          }
          {
            name: 'dlp_unique_count'
            type: 'int'
          }
          {
            name: 'dst_country'
            type: 'string'
          }
          {
            name: 'dst_geoip_src'
            type: 'int'
          }
          {
            name: 'dst_latitude'
            type: 'int'
          }
          {
            name: 'dst_location'
            type: 'string'
          }
          {
            name: 'dst_longitude'
            type: 'int'
          }
          {
            name: 'dst_region'
            type: 'string'
          }
          {
            name: 'dst_timezone'
            type: 'string'
          }
          {
            name: 'dst_zipcode'
            type: 'string'
          }
          {
            name: 'dsthost'
            type: 'string'
          }
          {
            name: 'dstip'
            type: 'string'
          }
          {
            name: 'dstport'
            type: 'int'
          }
          {
            name: 'exposure'
            type: 'string'
          }
          {
            name: 'file_lang'
            type: 'string'
          }
          {
            name: 'file_path'
            type: 'string'
          }
          {
            name: 'file_size'
            type: 'int'
          }
          {
            name: 'file_type'
            type: 'string'
          }
          {
            name: 'from_user'
            type: 'string'
          }
          {
            name: 'from_user_category'
            type: 'string'
          }
          {
            name: 'fromlogs'
            type: 'string'
          }
          {
            name: 'hostname'
            type: 'string'
          }
          {
            name: 'instance'
            type: 'string'
          }
          {
            name: 'instance_id'
            type: 'string'
          }
          {
            name: 'internal_collaborator_count'
            type: 'int'
          }
          {
            name: 'log_file_name'
            type: 'string'
          }
          {
            name: 'logintype'
            type: 'string'
          }
          {
            name: 'loginurl'
            type: 'string'
          }
          {
            name: 'managed_app'
            type: 'string'
          }
          {
            name: 'managementID'
            type: 'string'
          }
          {
            name: 'md5'
            type: 'string'
          }
          {
            name: 'mime_type'
            type: 'string'
          }
          {
            name: 'modified'
            type: 'int'
          }
          {
            name: 'netskope_activity'
            type: 'string'
          }
          {
            name: 'netskope_pop'
            type: 'string'
          }
          {
            name: 'notify_template'
            type: 'string'
          }
          {
            name: 'nsdeviceuid'
            type: 'string'
          }
          {
            name: 'numbytes'
            type: 'int'
          }
          {
            name: 'object'
            type: 'string'
          }
          {
            name: 'object_id'
            type: 'string'
          }
          {
            name: 'object_type'
            type: 'string'
          }
          {
            name: 'org'
            type: 'string'
          }
          {
            name: 'organization_unit'
            type: 'string'
          }
          {
            name: 'orignal_file_path'
            type: 'string'
          }
          {
            name: 'os'
            type: 'string'
          }
          {
            name: 'os_version'
            type: 'string'
          }
          {
            name: 'other_categories'
            type: 'dynamic'
          }
          {
            name: 'outer_doc_type'
            type: 'int'
          }
          {
            name: 'owner'
            type: 'string'
          }
          {
            name: 'page'
            type: 'string'
          }
          {
            name: 'page_site'
            type: 'string'
          }
          {
            name: 'parent_id'
            type: 'string'
          }
          {
            name: 'policy'
            type: 'string'
          }
          {
            name: 'policy_id'
            type: 'string'
          }
          {
            name: 'protocol'
            type: 'string'
          }
          {
            name: 'referer'
            type: 'string'
          }
          {
            name: 'req_cnt'
            type: 'int'
          }
          {
            name: 'request_id'
            type: 'long'
          }
          {
            name: 'resp_cnt'
            type: 'int'
          }
          {
            name: 'sAMAccountName'
            type: 'string'
          }
          {
            name: 'sanctioned_instance'
            type: 'string'
          }
          {
            name: 'scan_type'
            type: 'string'
          }
          {
            name: 'serial'
            type: 'string'
          }
          {
            name: 'server_bytes'
            type: 'int'
          }
          {
            name: 'sessionid'
            type: 'string'
          }
          {
            name: 'severity'
            type: 'string'
          }
          {
            name: 'sfwder'
            type: 'string'
          }
          {
            name: 'sha256'
            type: 'string'
          }
          {
            name: 'shared_with'
            type: 'string'
          }
          {
            name: 'site'
            type: 'string'
          }
          {
            name: 'smtp_to'
            type: 'dynamic'
          }
          {
            name: 'src_country'
            type: 'string'
          }
          {
            name: 'src_geoip_src'
            type: 'int'
          }
          {
            name: 'src_latitude'
            type: 'int'
          }
          {
            name: 'src_location'
            type: 'string'
          }
          {
            name: 'src_longitude'
            type: 'int'
          }
          {
            name: 'src_region'
            type: 'string'
          }
          {
            name: 'src_time'
            type: 'string'
          }
          {
            name: 'src_timezone'
            type: 'string'
          }
          {
            name: 'src_zipcode'
            type: 'string'
          }
          {
            name: 'srcip'
            type: 'string'
          }
          {
            name: 'suppression_end_time'
            type: 'int'
          }
          {
            name: 'suppression_key'
            type: 'string'
          }
          {
            name: 'suppression_start_time'
            type: 'int'
          }
          {
            name: 'telemetry_app'
            type: 'string'
          }
          {
            name: 'timestamp'
            type: 'int'
          }
          {
            name: 'title'
            type: 'string'
          }
          {
            name: 'to_user'
            type: 'string'
          }
          {
            name: 'total_collaborator_count'
            type: 'int'
          }
          {
            name: 'traffic_type'
            type: 'string'
          }
          {
            name: 'transaction_id'
            type: 'long'
          }
          {
            name: 'true_obj_category'
            type: 'string'
          }
          {
            name: 'true_obj_type'
            type: 'string'
          }
          {
            name: 'tss_mode'
            type: 'string'
          }
          {
            name: 'type'
            type: 'string'
          }
          {
            name: 'universal_connector'
            type: 'string'
          }
          {
            name: 'ur_normalized'
            type: 'string'
          }
          {
            name: 'url'
            type: 'string'
          }
          {
            name: 'user'
            type: 'string'
          }
          {
            name: 'user_category'
            type: 'string'
          }
          {
            name: 'user_id'
            type: 'string'
          }
          {
            name: 'useragent'
            type: 'string'
          }
          {
            name: 'userip'
            type: 'string'
          }
          {
            name: 'userkey'
            type: 'string'
          }
          {
            name: 'userPrincipalName'
            type: 'string'
          }
          {
            name: 'web_universal_connector'
            type: 'string'
          }
          {
            name: 'workspace'
            type: 'string'
          }
          {
            name: 'workspace_id'
            type: 'string'
          }
        ]
      }
      'Custom-NetskopeEventsAudit': {
        columns: [
          {
            name: '_id'
            type: 'string'
          }
          {
            name: 'audit_log_event'
            type: 'string'
          }
          {
            name: 'ccl'
            type: 'string'
          }
          {
            name: 'count'
            type: 'int'
          }
          {
            name: 'organization_unit'
            type: 'string'
          }
          {
            name: 'sAMAccountName'
            type: 'string'
          }
          {
            name: 'severity_level'
            type: 'int'
          }
          {
            name: 'supporting_data'
            type: 'dynamic'
          }
          {
            name: 'timestamp'
            type: 'int'
          }
          {
            name: 'type'
            type: 'string'
          }
          {
            name: 'ur_normalized'
            type: 'string'
          }
          {
            name: 'user'
            type: 'string'
          }
          {
            name: 'userPrincipalName'
            type: 'string'
          }
        ]
      }
      'Custom-NetskopeEventsConnection': {
        columns: [
          {
            name: '_id'
            type: 'string'
          }
          {
            name: 'access_method'
            type: 'string'
          }
          {
            name: 'app'
            type: 'string'
          }
          {
            name: 'app_session_id'
            type: 'long'
          }
          {
            name: 'appcategory'
            type: 'string'
          }
          {
            name: 'browser'
            type: 'string'
          }
          {
            name: 'browser_session_id'
            type: 'long'
          }
          {
            name: 'browser_version'
            type: 'string'
          }
          {
            name: 'bypass_reason'
            type: 'string'
          }
          {
            name: 'bypass_traffic'
            type: 'string'
          }
          {
            name: 'category'
            type: 'string'
          }
          {
            name: 'cci'
            type: 'int'
          }
          {
            name: 'ccl'
            type: 'string'
          }
          {
            name: 'client_bytes'
            type: 'int'
          }
          {
            name: 'conn_duration'
            type: 'int'
          }
          {
            name: 'conn_endtime'
            type: 'int'
          }
          {
            name: 'conn_starttime'
            type: 'int'
          }
          {
            name: 'connection_id'
            type: 'long'
          }
          {
            name: 'CononicalName'
            type: 'string'
          }
          {
            name: 'count'
            type: 'int'
          }
          {
            name: 'device'
            type: 'string'
          }
          {
            name: 'domain'
            type: 'string'
          }
          {
            name: 'dst_country'
            type: 'string'
          }
          {
            name: 'dst_geoip_src'
            type: 'int'
          }
          {
            name: 'dst_latitude'
            type: 'int'
          }
          {
            name: 'dst_location'
            type: 'string'
          }
          {
            name: 'dst_longitude'
            type: 'int'
          }
          {
            name: 'dst_region'
            type: 'string'
          }
          {
            name: 'dst_timezone'
            type: 'string'
          }
          {
            name: 'dst_zipcode'
            type: 'string'
          }
          {
            name: 'dsthost'
            type: 'string'
          }
          {
            name: 'dstip'
            type: 'string'
          }
          {
            name: 'dstport'
            type: 'int'
          }
          {
            name: 'dynamic_classification'
            type: 'string'
          }
          {
            name: 'forward_to_proxy_profile'
            type: 'string'
          }
          {
            name: 'fromlogs'
            type: 'string'
          }
          {
            name: 'hostname'
            type: 'string'
          }
          {
            name: 'http_transaction_count'
            type: 'int'
          }
          {
            name: 'log_file_name'
            type: 'string'
          }
          {
            name: 'netskope_pop'
            type: 'string'
          }
          {
            name: 'network'
            type: 'string'
          }
          {
            name: 'numbytes'
            type: 'int'
          }
          {
            name: 'org'
            type: 'string'
          }
          {
            name: 'organization_unit'
            type: 'string'
          }
          {
            name: 'os'
            type: 'string'
          }
          {
            name: 'os_version'
            type: 'string'
          }
          {
            name: 'page'
            type: 'string'
          }
          {
            name: 'policy'
            type: 'string'
          }
          {
            name: 'protocol'
            type: 'string'
          }
          {
            name: 'req_cnt'
            type: 'int'
          }
          {
            name: 'request_id'
            type: 'long'
          }
          {
            name: 'resp_cnt'
            type: 'int'
          }
          {
            name: 'resp_content_len'
            type: 'int'
          }
          {
            name: 'resp_content_type'
            type: 'string'
          }
          {
            name: 'sAMAccountName'
            type: 'string'
          }
          {
            name: 'serial'
            type: 'string'
          }
          {
            name: 'server_bytes'
            type: 'int'
          }
          {
            name: 'sessionid'
            type: 'string'
          }
          {
            name: 'severity'
            type: 'string'
          }
          {
            name: 'sfwder'
            type: 'string'
          }
          {
            name: 'site'
            type: 'string'
          }
          {
            name: 'src_country'
            type: 'string'
          }
          {
            name: 'src_geoip_src'
            type: 'int'
          }
          {
            name: 'src_latitude'
            type: 'int'
          }
          {
            name: 'src_location'
            type: 'string'
          }
          {
            name: 'src_longitude'
            type: 'int'
          }
          {
            name: 'src_region'
            type: 'string'
          }
          {
            name: 'src_time'
            type: 'string'
          }
          {
            name: 'src_timezone'
            type: 'string'
          }
          {
            name: 'src_zipcode'
            type: 'string'
          }
          {
            name: 'srcip'
            type: 'string'
          }
          {
            name: 'ssl_decrypt_policy'
            type: 'string'
          }
          {
            name: 'suppression_end_time'
            type: 'int'
          }
          {
            name: 'suppression_start_time'
            type: 'int'
          }
          {
            name: 'timestamp'
            type: 'int'
          }
          {
            name: 'traffic_type'
            type: 'string'
          }
          {
            name: 'transaction_id'
            type: 'long'
          }
          {
            name: 'type'
            type: 'string'
          }
          {
            name: 'ur_normalized'
            type: 'string'
          }
          {
            name: 'url'
            type: 'string'
          }
          {
            name: 'user'
            type: 'string'
          }
          {
            name: 'user_generated'
            type: 'string'
          }
          {
            name: 'useragent'
            type: 'string'
          }
          {
            name: 'userip'
            type: 'string'
          }
          {
            name: 'userkey'
            type: 'string'
          }
          {
            name: 'userPrincipalName'
            type: 'string'
          }
        ]
      }
      'Custom-NetskopeEventsDLP': {
        columns: [
          {
            name: '_id'
            type: 'string'
          }
          {
            name: 'title'
            type: 'string'
          }
          {
            name: 'object'
            type: 'string'
          }
          {
            name: 'app'
            type: 'string'
          }
          {
            name: 'site'
            type: 'string'
          }
          {
            name: 'status'
            type: 'string'
          }
          {
            name: 'assignee'
            type: 'string'
          }
          {
            name: 'severity'
            type: 'string'
          }
          {
            name: 'instance_id'
            type: 'string'
          }
          {
            name: 'timestamp'
            type: 'int'
          }
          {
            name: 'exposure'
            type: 'string'
          }
          {
            name: 'acting_user'
            type: 'string'
          }
          {
            name: 'user'
            type: 'string'
          }
          {
            name: 'file_path'
            type: 'string'
          }
          {
            name: 'file_size'
            type: 'int'
          }
          {
            name: 'file_type'
            type: 'string'
          }
          {
            name: 'dlp_match_info'
            type: 'dynamic'
          }
          {
            name: 'inline_dlp_match_info'
            type: 'dynamic'
          }
          {
            name: 'access_method'
            type: 'string'
          }
          {
            name: 'activity'
            type: 'string'
          }
          {
            name: 'instance'
            type: 'string'
          }
          {
            name: 'url'
            type: 'string'
          }
          {
            name: 'object_type'
            type: 'string'
          }
          {
            name: 'owner'
            type: 'string'
          }
          {
            name: 'owner_pdl'
            type: 'string'
          }
          {
            name: 'file_lang'
            type: 'string'
          }
          {
            name: 'true_obj_category'
            type: 'string'
          }
          {
            name: 'true_obj_type'
            type: 'string'
          }
          {
            name: 'dlp_incident_id'
            type: 'long'
          }
          {
            name: 'latest_incident_id'
            type: 'long'
          }
          {
            name: 'dlp_parent_id'
            type: 'long'
          }
          {
            name: 'from_user'
            type: 'string'
          }
          {
            name: 'md5'
            type: 'string'
          }
          {
            name: 'connection_id'
            type: 'long'
          }
          {
            name: 'app_session_id'
            type: 'long'
          }
          {
            name: 'referer'
            type: 'string'
          }
          {
            name: 'dst_location'
            type: 'string'
          }
          {
            name: 'src_location'
            type: 'string'
          }
          {
            name: 'channel'
            type: 'string'
          }
          {
            name: 'to_user'
            type: 'string'
          }
          {
            name: 'cc'
            type: 'string'
          }
          {
            name: 'bcc'
            type: 'string'
          }
          {
            name: 'classification'
            type: 'string'
          }
          {
            name: 'user_id'
            type: 'string'
          }
          {
            name: 'destination_app'
            type: 'string'
          }
          {
            name: 'destination_instance_id'
            type: 'string'
          }
          {
            name: 'zip_file_id'
            type: 'string'
          }
          {
            name: 'original_file_snapshot_id'
            type: 'string'
          }
          {
            name: 'dlp_file'
            type: 'string'
          }
        ]
      }
      'Custom-NetskopeEventsEndpoint': {
        columns: [
          {
            name: '_id'
            type: 'string'
          }
          {
            name: 'access_method'
            type: 'string'
          }
          {
            name: 'action'
            type: 'string'
          }
          {
            name: 'activity'
            type: 'string'
          }
          {
            name: 'activity_type'
            type: 'string'
          }
          {
            name: 'alert'
            type: 'string'
          }
          {
            name: 'alert_generated'
            type: 'boolean'
          }
          {
            name: 'alert_name'
            type: 'string'
          }
          {
            name: 'alert_type'
            type: 'string'
          }
          {
            name: 'app'
            type: 'string'
          }
          {
            name: 'computer_name'
            type: 'string'
          }
          {
            name: 'connection_type'
            type: 'string'
          }
          {
            name: 'destination_file_directory'
            type: 'string'
          }
          {
            name: 'destination_file_name'
            type: 'string'
          }
          {
            name: 'destination_file_path'
            type: 'string'
          }
          {
            name: 'device'
            type: 'string'
          }
          {
            name: 'device_id'
            type: 'string'
          }
          {
            name: 'device_name'
            type: 'string'
          }
          {
            name: 'device_sn'
            type: 'string'
          }
          {
            name: 'device_type'
            type: 'string'
          }
          {
            name: 'dlp_incident_id'
            type: 'long'
          }
          {
            name: 'dlp_profile'
            type: 'string'
          }
          {
            name: 'dlp_profile_name'
            type: 'string'
          }
          {
            name: 'dlp_rule'
            type: 'string'
          }
          {
            name: 'driver'
            type: 'string'
          }
          {
            name: 'event_recovered'
            type: 'boolean'
          }
          {
            name: 'executable_hash'
            type: 'string'
          }
          {
            name: 'executable_signed'
            type: 'boolean'
          }
          {
            name: 'file_origin'
            type: 'string'
          }
          {
            name: 'file_size'
            type: 'int'
          }
          {
            name: 'file_type'
            type: 'string'
          }
          {
            name: 'incident_id'
            type: 'long'
          }
          {
            name: 'justification'
            type: 'string'
          }
          {
            name: 'location'
            type: 'string'
          }
          {
            name: 'md5'
            type: 'string'
          }
          {
            name: 'os'
            type: 'string'
          }
          {
            name: 'os_details'
            type: 'string'
          }
          {
            name: 'os_user_name'
            type: 'string'
          }
          {
            name: 'pid'
            type: 'string'
          }
          {
            name: 'policy_action'
            type: 'string'
          }
          {
            name: 'policy_action_enforced'
            type: 'string'
          }
          {
            name: 'policy_name'
            type: 'string'
          }
          {
            name: 'policy_name_enforced'
            type: 'string'
          }
          {
            name: 'policy_version'
            type: 'string'
          }
          {
            name: 'port'
            type: 'string'
          }
          {
            name: 'printer_identifier'
            type: 'string'
          }
          {
            name: 'process_cert_subject'
            type: 'string'
          }
          {
            name: 'process_name'
            type: 'string'
          }
          {
            name: 'process_path'
            type: 'string'
          }
          {
            name: 'product_id'
            type: 'string'
          }
          {
            name: 'sha256'
            type: 'string'
          }
          {
            name: 'source_file_directory'
            type: 'string'
          }
          {
            name: 'source_file_name'
            type: 'string'
          }
          {
            name: 'sub_type'
            type: 'string'
          }
          {
            name: 'timestamp'
            type: 'int'
          }
          {
            name: 'type'
            type: 'string'
          }
          {
            name: 'unc_path'
            type: 'string'
          }
          {
            name: 'user'
            type: 'string'
          }
          {
            name: 'vendor_id'
            type: 'string'
          }
        ]
      }
      'Custom-NetskopeEventsInfrastructure': {
        columns: [
          {
            name: '_id'
            type: 'string'
          }
          {
            name: 'boolean_metric_value'
            type: 'string'
          }
          {
            name: 'hostname'
            type: 'string'
          }
          {
            name: 'metric_name'
            type: 'string'
          }
          {
            name: 'metric_true_count'
            type: 'string'
          }
          {
            name: 'metric_type'
            type: 'string'
          }
          {
            name: 'metric_value'
            type: 'string'
          }
          {
            name: 'package_version'
            type: 'string'
          }
          {
            name: 'serial'
            type: 'string'
          }
          {
            name: 'timestamp'
            type: 'int'
          }
        ]
      }
      'Custom-NetskopeEventsNetwork': {
        columns: [
          {
            name: '_id'
            type: 'string'
          }
          {
            name: 'access_method'
            type: 'string'
          }
          {
            name: 'action'
            type: 'string'
          }
          {
            name: 'app'
            type: 'string'
          }
          {
            name: 'appcategory'
            type: 'string'
          }
          {
            name: 'category'
            type: 'string'
          }
          {
            name: 'cci'
            type: 'int'
          }
          {
            name: 'ccl'
            type: 'string'
          }
          {
            name: 'client_bytes'
            type: 'int'
          }
          {
            name: 'client_packets'
            type: 'int'
          }
          {
            name: 'count'
            type: 'int'
          }
          {
            name: 'device'
            type: 'string'
          }
          {
            name: 'domain'
            type: 'string'
          }
          {
            name: 'dst_country'
            type: 'string'
          }
          {
            name: 'dst_geoip_src'
            type: 'int'
          }
          {
            name: 'dst_latitude'
            type: 'int'
          }
          {
            name: 'dst_location'
            type: 'string'
          }
          {
            name: 'dst_longitude'
            type: 'int'
          }
          {
            name: 'dst_region'
            type: 'string'
          }
          {
            name: 'dst_zipcode'
            type: 'string'
          }
          {
            name: 'dsthost'
            type: 'string'
          }
          {
            name: 'dstip'
            type: 'string'
          }
          {
            name: 'dstport'
            type: 'int'
          }
          {
            name: 'end_time'
            type: 'string'
          }
          {
            name: 'flow_status'
            type: 'string'
          }
          {
            name: 'hostname'
            type: 'string'
          }
          {
            name: 'ip_protocol'
            type: 'string'
          }
          {
            name: 'netskope_pop'
            type: 'string'
          }
          {
            name: 'network_session_id'
            type: 'string'
          }
          {
            name: 'num_sessions'
            type: 'int'
          }
          {
            name: 'numbytes'
            type: 'int'
          }
          {
            name: 'organization_unit'
            type: 'string'
          }
          {
            name: 'os'
            type: 'string'
          }
          {
            name: 'os_version'
            type: 'string'
          }
          {
            name: 'policy'
            type: 'string'
          }
          {
            name: 'pop_id'
            type: 'string'
          }
          {
            name: 'protocol'
            type: 'string'
          }
          {
            name: 'protocol_port'
            type: 'string'
          }
          {
            name: 'publisher_cn'
            type: 'string'
          }
          {
            name: 'publisher_name'
            type: 'string'
          }
          {
            name: 'sAMAccountName'
            type: 'string'
          }
          {
            name: 'server_bytes'
            type: 'int'
          }
          {
            name: 'server_packets'
            type: 'int'
          }
          {
            name: 'session_duration'
            type: 'int'
          }
          {
            name: 'site'
            type: 'string'
          }
          {
            name: 'src_country'
            type: 'string'
          }
          {
            name: 'src_geoip_src'
            type: 'int'
          }
          {
            name: 'src_latitude'
            type: 'int'
          }
          {
            name: 'src_location'
            type: 'string'
          }
          {
            name: 'src_longitude'
            type: 'int'
          }
          {
            name: 'src_region'
            type: 'string'
          }
          {
            name: 'src_zipcode'
            type: 'string'
          }
          {
            name: 'srcip'
            type: 'string'
          }
          {
            name: 'srcport'
            type: 'int'
          }
          {
            name: 'start_time'
            type: 'string'
          }
          {
            name: 'timestamp'
            type: 'int'
          }
          {
            name: 'total_packets'
            type: 'int'
          }
          {
            name: 'traffic_type'
            type: 'string'
          }
          {
            name: 'tunnel_id'
            type: 'string'
          }
          {
            name: 'tunnel_type'
            type: 'string'
          }
          {
            name: 'tunnel_up_time'
            type: 'int'
          }
          {
            name: 'type'
            type: 'string'
          }
          {
            name: 'ur_normalized'
            type: 'string'
          }
          {
            name: 'user'
            type: 'string'
          }
          {
            name: 'userip'
            type: 'string'
          }
          {
            name: 'userkey'
            type: 'string'
          }
          {
            name: 'userPrincipalName'
            type: 'string'
          }
        ]
      }
      'Custom-NetskopeEventsPage': {
        columns: [
          {
            name: '_id'
            type: 'string'
          }
          {
            name: 'access_method'
            type: 'string'
          }
          {
            name: 'app'
            type: 'string'
          }
          {
            name: 'app_session_id'
            type: 'long'
          }
          {
            name: 'appcategory'
            type: 'string'
          }
          {
            name: 'browser'
            type: 'string'
          }
          {
            name: 'browser_session_id'
            type: 'long'
          }
          {
            name: 'browser_version'
            type: 'string'
          }
          {
            name: 'bypass_reason'
            type: 'string'
          }
          {
            name: 'bypass_traffic'
            type: 'string'
          }
          {
            name: 'category'
            type: 'string'
          }
          {
            name: 'cci'
            type: 'int'
          }
          {
            name: 'ccl'
            type: 'string'
          }
          {
            name: 'client_bytes'
            type: 'int'
          }
          {
            name: 'conn_duration'
            type: 'int'
          }
          {
            name: 'conn_endtime'
            type: 'int'
          }
          {
            name: 'conn_starttime'
            type: 'int'
          }
          {
            name: 'connection_id'
            type: 'long'
          }
          {
            name: 'CononicalName'
            type: 'string'
          }
          {
            name: 'count'
            type: 'int'
          }
          {
            name: 'device'
            type: 'string'
          }
          {
            name: 'domain'
            type: 'string'
          }
          {
            name: 'dst_country'
            type: 'string'
          }
          {
            name: 'dst_geoip_src'
            type: 'int'
          }
          {
            name: 'dst_latitude'
            type: 'int'
          }
          {
            name: 'dst_location'
            type: 'string'
          }
          {
            name: 'dst_longitude'
            type: 'int'
          }
          {
            name: 'dst_region'
            type: 'string'
          }
          {
            name: 'dst_timezone'
            type: 'string'
          }
          {
            name: 'dst_zipcode'
            type: 'string'
          }
          {
            name: 'dsthost'
            type: 'string'
          }
          {
            name: 'dstip'
            type: 'string'
          }
          {
            name: 'dstport'
            type: 'int'
          }
          {
            name: 'dynamic_classification'
            type: 'string'
          }
          {
            name: 'forward_to_proxy_profile'
            type: 'string'
          }
          {
            name: 'fromlogs'
            type: 'string'
          }
          {
            name: 'hostname'
            type: 'string'
          }
          {
            name: 'http_transaction_count'
            type: 'int'
          }
          {
            name: 'log_file_name'
            type: 'string'
          }
          {
            name: 'netskope_pop'
            type: 'string'
          }
          {
            name: 'network'
            type: 'string'
          }
          {
            name: 'numbytes'
            type: 'int'
          }
          {
            name: 'org'
            type: 'string'
          }
          {
            name: 'organization_unit'
            type: 'string'
          }
          {
            name: 'os'
            type: 'string'
          }
          {
            name: 'os_version'
            type: 'string'
          }
          {
            name: 'page'
            type: 'string'
          }
          {
            name: 'policy'
            type: 'string'
          }
          {
            name: 'protocol'
            type: 'string'
          }
          {
            name: 'req_cnt'
            type: 'int'
          }
          {
            name: 'request_id'
            type: 'long'
          }
          {
            name: 'resp_cnt'
            type: 'int'
          }
          {
            name: 'resp_content_len'
            type: 'int'
          }
          {
            name: 'resp_content_type'
            type: 'string'
          }
          {
            name: 'sAMAccountName'
            type: 'string'
          }
          {
            name: 'serial'
            type: 'string'
          }
          {
            name: 'server_bytes'
            type: 'int'
          }
          {
            name: 'sessionid'
            type: 'string'
          }
          {
            name: 'severity'
            type: 'string'
          }
          {
            name: 'sfwder'
            type: 'string'
          }
          {
            name: 'site'
            type: 'string'
          }
          {
            name: 'src_country'
            type: 'string'
          }
          {
            name: 'src_geoip_src'
            type: 'int'
          }
          {
            name: 'src_latitude'
            type: 'int'
          }
          {
            name: 'src_location'
            type: 'string'
          }
          {
            name: 'src_longitude'
            type: 'int'
          }
          {
            name: 'src_region'
            type: 'string'
          }
          {
            name: 'src_time'
            type: 'string'
          }
          {
            name: 'src_timezone'
            type: 'string'
          }
          {
            name: 'src_zipcode'
            type: 'string'
          }
          {
            name: 'srcip'
            type: 'string'
          }
          {
            name: 'ssl_decrypt_policy'
            type: 'string'
          }
          {
            name: 'suppression_end_time'
            type: 'int'
          }
          {
            name: 'suppression_start_time'
            type: 'int'
          }
          {
            name: 'timestamp'
            type: 'int'
          }
          {
            name: 'traffic_type'
            type: 'string'
          }
          {
            name: 'transaction_id'
            type: 'long'
          }
          {
            name: 'type'
            type: 'string'
          }
          {
            name: 'ur_normalized'
            type: 'string'
          }
          {
            name: 'url'
            type: 'string'
          }
          {
            name: 'user'
            type: 'string'
          }
          {
            name: 'user_generated'
            type: 'string'
          }
          {
            name: 'useragent'
            type: 'string'
          }
          {
            name: 'userip'
            type: 'string'
          }
          {
            name: 'userkey'
            type: 'string'
          }
          {
            name: 'userPrincipalName'
            type: 'string'
          }
        ]
      }
    }
  }
  tags: {
    createdBy: 'Sentinel'
  }
}

resource Microsoft_Sentinel_PP_Admin_e61a64c6_7b7 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'Microsoft-Sentinel-PP-Admin-e61a64c6-7b7'
  properties: {
    dataCollectionEndpointId: ASI_e61a64c6_7b79_402e_8674_d1d4180878bf.id
    dataFlows: [
      {
        destinations: [
          'clv2ws1'
        ]
        outputStream: 'Microsoft-PowerPlatformAdminActivity'
        streams: [
          'Microsoft-PowerPlatformAdminActivity'
        ]
        transformKql: 'source'
      }
    ]
    destinations: {
      logAnalytics: [
        {
          name: 'clv2ws1'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
  }
  tags: {
    createdBy: 'Sentinel'
  }
}

resource Microsoft_Sentinel_PP_Automate_e61a64c6_7b7 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'Microsoft-Sentinel-PP-Automate-e61a64c6-7b7'
  properties: {
    dataCollectionEndpointId: ASI_e61a64c6_7b79_402e_8674_d1d4180878bf.id
    dataFlows: [
      {
        destinations: [
          'clv2ws1'
        ]
        outputStream: 'Microsoft-PowerAutomateActivity'
        streams: [
          'Microsoft-PowerAutomateActivity'
        ]
        transformKql: 'source'
      }
    ]
    destinations: {
      logAnalytics: [
        {
          name: 'clv2ws1'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
  }
  tags: {
    createdBy: 'Sentinel'
  }
}

resource Microsoft_Sentinel_PP_Dataverse_e61a64c6_7b7 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'Microsoft-Sentinel-PP-Dataverse-e61a64c6-7b7'
  properties: {
    dataCollectionEndpointId: ASI_e61a64c6_7b79_402e_8674_d1d4180878bf.id
    dataFlows: [
      {
        destinations: [
          'clv2ws1'
        ]
        outputStream: 'Microsoft-DataverseActivity'
        streams: [
          'Microsoft-DataverseActivity'
        ]
        transformKql: 'source'
      }
    ]
    destinations: {
      logAnalytics: [
        {
          name: 'clv2ws1'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
  }
  tags: {
    createdBy: 'Sentinel'
  }
}

resource Microsoft_Sentinel_ProofpointPodDCR_e61a64c6_7b7 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'Microsoft-Sentinel-ProofpointPodDCR-e61a64c6-7b7'
  properties: {
    dataCollectionEndpointId: ASI_e61a64c6_7b79_402e_8674_d1d4180878bf.id
    dataFlows: [
      {
        destinations: [
          'clv2ws1'
        ]
        outputStream: 'Custom-ProofpointPODMessage_CL'
        streams: [
          'Custom-ProofpointPodMessage'
        ]
        transformKql: 'source | extend TimeGenerated = now() | project TimeGenerated, connection, eventTime = todatetime(ts), envelope, pps, msg, guid, metadata, [\'filter\'] = [\'filter\'], msgParts'
      }
      {
        destinations: [
          'clv2ws1'
        ]
        outputStream: 'Custom-ProofpointPODMailLog_CL'
        streams: [
          'Custom-ProofpointPodMailLog'
        ]
        transformKql: 'source | extend TimeGenerated = now() | project TimeGenerated, eventTime = todatetime(ts), data, id, pps, metadata, sm, tls'
      }
    ]
    destinations: {
      logAnalytics: [
        {
          name: 'clv2ws1'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
    streamDeclarations: {
      'Custom-ProofpointPodMailLog': {
        columns: [
          {
            name: 'TimeGenerated'
            type: 'datetime'
          }
          {
            name: 'id'
            type: 'string'
          }
          {
            name: 'data'
            type: 'string'
          }
          {
            name: 'ts'
            type: 'string'
          }
          {
            name: 'metadata'
            type: 'dynamic'
          }
          {
            name: 'pps'
            type: 'dynamic'
          }
          {
            name: 'sm'
            type: 'dynamic'
          }
          {
            name: 'tls'
            type: 'dynamic'
          }
        ]
      }
      'Custom-ProofpointPodMessage': {
        columns: [
          {
            name: 'TimeGenerated'
            type: 'datetime'
          }
          {
            name: 'guid'
            type: 'string'
          }
          {
            name: 'ts'
            type: 'string'
          }
          {
            name: 'connection'
            type: 'dynamic'
          }
          {
            name: 'envelope'
            type: 'dynamic'
          }
          {
            name: 'msg'
            type: 'dynamic'
          }
          {
            name: 'pps'
            type: 'dynamic'
          }
          {
            name: 'metadata'
            type: 'dynamic'
          }
          {
            name: 'filter'
            type: 'dynamic'
          }
          {
            name: 'msgParts'
            type: 'dynamic'
          }
        ]
      }
    }
  }
  tags: {
    createdBy: 'Sentinel'
  }
}

resource Microsoft_Sentinel_ProofpointTAPDCR_e61a64c6_7b7 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'Microsoft-Sentinel-ProofpointTAPDCR-e61a64c6-7b7'
  properties: {
    dataCollectionEndpointId: ASI_e61a64c6_7b79_402e_8674_d1d4180878bf.id
    dataFlows: [
      {
        destinations: [
          'clv2ws1'
        ]
        outputStream: 'Custom-ProofPointTAPClicksBlockedV2_CL'
        streams: [
          'Custom-ProofPointTAPClicksBlockedV2_CL'
        ]
        transformKql: 'source\n| extend TimeGenerated = now()\n'
      }
      {
        destinations: [
          'clv2ws1'
        ]
        outputStream: 'Custom-ProofPointTAPMessagesBlockedV2_CL'
        streams: [
          'Custom-ProofPointTAPMessagesBlockedV2_CL'
        ]
        transformKql: 'source\n| extend TimeGenerated = now()\n'
      }
      {
        destinations: [
          'clv2ws1'
        ]
        outputStream: 'Custom-ProofPointTAPMessagesDeliveredV2_CL'
        streams: [
          'Custom-ProofPointTAPMessagesDeliveredV2_CL'
        ]
        transformKql: 'source\n| extend TimeGenerated = now()\n'
      }
      {
        destinations: [
          'clv2ws1'
        ]
        outputStream: 'Custom-ProofPointTAPClicksPermittedV2_CL'
        streams: [
          'Custom-ProofPointTAPClicksPermittedV2_CL'
        ]
        transformKql: 'source\n| extend TimeGenerated = now()\n'
      }
    ]
    dataSources: {}
    destinations: {
      logAnalytics: [
        {
          name: 'clv2ws1'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
    streamDeclarations: {
      'Custom-ProofPointTAPClicksBlockedV2_CL': {
        columns: [
          {
            name: 'url'
            type: 'string'
          }
          {
            name: 'classification'
            type: 'string'
          }
          {
            name: 'clickTime'
            type: 'datetime'
          }
          {
            name: 'threatTime'
            type: 'datetime'
          }
          {
            name: 'userAgent'
            type: 'string'
          }
          {
            name: 'campaignId'
            type: 'string'
          }
          {
            name: 'id'
            type: 'string'
          }
          {
            name: 'clickIP'
            type: 'string'
          }
          {
            name: 'sender'
            type: 'string'
          }
          {
            name: 'recipient'
            type: 'string'
          }
          {
            name: 'senderIP'
            type: 'string'
          }
          {
            name: 'GUID'
            type: 'string'
          }
          {
            name: 'threatID'
            type: 'string'
          }
          {
            name: 'threatURL'
            type: 'string'
          }
          {
            name: 'threatStatus'
            type: 'string'
          }
          {
            name: 'messageID'
            type: 'string'
          }
        ]
      }
      'Custom-ProofPointTAPClicksPermittedV2_CL': {
        columns: [
          {
            name: 'url'
            type: 'string'
          }
          {
            name: 'classification'
            type: 'string'
          }
          {
            name: 'clickTime'
            type: 'datetime'
          }
          {
            name: 'threatTime'
            type: 'datetime'
          }
          {
            name: 'userAgent'
            type: 'string'
          }
          {
            name: 'campaignId'
            type: 'string'
          }
          {
            name: 'id'
            type: 'string'
          }
          {
            name: 'clickIP'
            type: 'string'
          }
          {
            name: 'sender'
            type: 'string'
          }
          {
            name: 'recipient'
            type: 'string'
          }
          {
            name: 'senderIP'
            type: 'string'
          }
          {
            name: 'GUID'
            type: 'string'
          }
          {
            name: 'threatID'
            type: 'string'
          }
          {
            name: 'threatURL'
            type: 'string'
          }
          {
            name: 'threatStatus'
            type: 'string'
          }
          {
            name: 'messageID'
            type: 'string'
          }
        ]
      }
      'Custom-ProofPointTAPMessagesBlockedV2_CL': {
        columns: [
          {
            name: 'spamScore'
            type: 'int'
          }
          {
            name: 'phishScore'
            type: 'int'
          }
          {
            name: 'threatsInfoMap'
            type: 'dynamic'
          }
          {
            name: 'messageTime'
            type: 'datetime'
          }
          {
            name: 'impostorScore'
            type: 'int'
          }
          {
            name: 'malwareScore'
            type: 'int'
          }
          {
            name: 'cluster'
            type: 'string'
          }
          {
            name: 'subject'
            type: 'string'
          }
          {
            name: 'quarantineFolder'
            type: 'string'
          }
          {
            name: 'quarantineRule'
            type: 'string'
          }
          {
            name: 'policyRoutes'
            type: 'dynamic'
          }
          {
            name: 'modulesRun'
            type: 'dynamic'
          }
          {
            name: 'messageSize'
            type: 'int'
          }
          {
            name: 'headerFrom'
            type: 'string'
          }
          {
            name: 'headerReplyTo'
            type: 'string'
          }
          {
            name: 'fromAddress'
            type: 'dynamic'
          }
          {
            name: 'ccAddresses'
            type: 'dynamic'
          }
          {
            name: 'replyToAddress'
            type: 'dynamic'
          }
          {
            name: 'toAddresses'
            type: 'dynamic'
          }
          {
            name: 'xmailer'
            type: 'dynamic'
          }
          {
            name: 'messageParts'
            type: 'dynamic'
          }
          {
            name: 'completelyRewritten'
            type: 'boolean'
          }
          {
            name: 'id'
            type: 'string'
          }
          {
            name: 'QID'
            type: 'string'
          }
          {
            name: 'GUID'
            type: 'string'
          }
          {
            name: 'sender'
            type: 'string'
          }
          {
            name: 'recipient'
            type: 'dynamic'
          }
          {
            name: 'senderIP'
            type: 'string'
          }
          {
            name: 'messageID'
            type: 'string'
          }
        ]
      }
      'Custom-ProofPointTAPMessagesDeliveredV2_CL': {
        columns: [
          {
            name: 'spamScore'
            type: 'int'
          }
          {
            name: 'phishScore'
            type: 'int'
          }
          {
            name: 'threatsInfoMap'
            type: 'dynamic'
          }
          {
            name: 'messageTime'
            type: 'datetime'
          }
          {
            name: 'impostorScore'
            type: 'int'
          }
          {
            name: 'malwareScore'
            type: 'int'
          }
          {
            name: 'cluster'
            type: 'string'
          }
          {
            name: 'subject'
            type: 'string'
          }
          {
            name: 'quarantineFolder'
            type: 'string'
          }
          {
            name: 'quarantineRule'
            type: 'string'
          }
          {
            name: 'policyRoutes'
            type: 'dynamic'
          }
          {
            name: 'modulesRun'
            type: 'dynamic'
          }
          {
            name: 'messageSize'
            type: 'int'
          }
          {
            name: 'headerFrom'
            type: 'string'
          }
          {
            name: 'headerReplyTo'
            type: 'string'
          }
          {
            name: 'fromAddress'
            type: 'dynamic'
          }
          {
            name: 'ccAddresses'
            type: 'dynamic'
          }
          {
            name: 'replyToAddress'
            type: 'dynamic'
          }
          {
            name: 'toAddresses'
            type: 'dynamic'
          }
          {
            name: 'xmailer'
            type: 'dynamic'
          }
          {
            name: 'messageParts'
            type: 'dynamic'
          }
          {
            name: 'completelyRewritten'
            type: 'boolean'
          }
          {
            name: 'id'
            type: 'string'
          }
          {
            name: 'QID'
            type: 'string'
          }
          {
            name: 'GUID'
            type: 'string'
          }
          {
            name: 'sender'
            type: 'string'
          }
          {
            name: 'recipient'
            type: 'dynamic'
          }
          {
            name: 'senderIP'
            type: 'string'
          }
          {
            name: 'messageID'
            type: 'string'
          }
        ]
      }
    }
  }
  tags: {
    createdBy: 'Sentinel'
  }
}

resource Microsoft_Sentinel_RedCanary_DCR_e61a64c6_7b7 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'Microsoft-Sentinel-RedCanary_DCR-e61a64c6-7b7'
  properties: {
    dataCollectionEndpointId: ASI_e61a64c6_7b79_402e_8674_d1d4180878bf.id
    dataFlows: [
      {
        destinations: [
          'clv2ws1'
        ]
        outputStream: 'Custom-RedCanaryDetections_CL'
        streams: [
          'Custom-RedCanaryDetections'
        ]
        transformKql: 'source\n| extend\n    detection_object = todynamic(iif(isempty(tostring(detection)), \'{}\', tostring(detection))),\n    host_object = todynamic(iif(isempty(tostring(host)), \'{}\', tostring(host)))\n| project\n    TimeGenerated = now(),\n    child_process_iocs_s = iif(isnotempty(tostring(child_process_iocs_s)), tostring(child_process_iocs_s), tostring(child_process_iocs)),\n    cross_process_iocs_s = iif(isnotempty(tostring(cross_process_iocs_s)), tostring(cross_process_iocs_s), tostring(cross_process_iocs)),\n    host_os_family_s = iif(isnotempty(tostring(host_os_family_s)), tostring(host_os_family_s), iif(isnotempty(tostring(host_os_family)), tostring(host_os_family), tostring(host_object.os_family))),\n    host_os_version_s = iif(isnotempty(tostring(host_os_version_s)), tostring(host_os_version_s), iif(isnotempty(tostring(host_os_version)), tostring(host_os_version), tostring(host_object.os_version))),\n    host_name_s = iif(isnotempty(tostring(host_name_s)), tostring(host_name_s), iif(isnotempty(tostring(host_name)), tostring(host_name), tostring(host_object.name))),\n    host_full_name_s = iif(isnotempty(tostring(host_full_name_s)), tostring(host_full_name_s), iif(isnotempty(tostring(host_full_name)), tostring(host_full_name), tostring(host_object.full_name))),\n    identities_s = iif(isnotempty(tostring(identities_s)), tostring(identities_s), tostring(identities)),\n    tactics_s = iif(isnotempty(tostring(tactics_s)), tostring(tactics_s), tostring(tactics)),\n    process_iocs_s = iif(isnotempty(tostring(process_iocs_s)), tostring(process_iocs_s), tostring(process_iocs)),\n    file_modification_iocs_s = iif(isnotempty(tostring(file_modification_iocs_s)), tostring(file_modification_iocs_s), tostring(file_modification_iocs)),\n    network_connection_iocs_s = iif(isnotempty(tostring(network_connection_iocs_s)), tostring(network_connection_iocs_s), tostring(network_connection_iocs)),\n    registry_modification_iocs_s = iif(isnotempty(tostring(registry_modification_iocs_s)), tostring(registry_modification_iocs_s), tostring(registry_modification_iocs)),\n    detection_id_s = iif(isnotempty(tostring(detection_id_s)), tostring(detection_id_s), iif(isnotempty(tostring(detection_id)), tostring(detection_id), tostring(detection_object.id))),\n    detection_url_s = iif(isnotempty(tostring(detection_url_s)), tostring(detection_url_s), iif(isnotempty(tostring(detection_url)), tostring(detection_url), tostring(detection_object.url))),\n    detection_headline_s = iif(isnotempty(tostring(detection_headline_s)), tostring(detection_headline_s), iif(isnotempty(tostring(detection_headline)), tostring(detection_headline), tostring(detection_object.headline))),\n    detection_details_s = iif(isnotempty(tostring(detection_details_s)), tostring(detection_details_s), iif(isnotempty(tostring(detection_details)), tostring(detection_details), tostring(detection_object.details))),\n    detection_severity_s = iif(isnotempty(tostring(detection_severity_s)), tostring(detection_severity_s), iif(isnotempty(tostring(detection_severity)), tostring(detection_severity), tostring(detection_object.severity)))'
      }
    ]
    destinations: {
      logAnalytics: [
        {
          name: 'clv2ws1'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
    streamDeclarations: {
      'Custom-RedCanaryDetections': {
        columns: [
          {
            name: 'detection'
            type: 'dynamic'
          }
          {
            name: 'host'
            type: 'dynamic'
          }
          {
            name: 'child_process_iocs_s'
            type: 'dynamic'
          }
          {
            name: 'child_process_iocs'
            type: 'dynamic'
          }
          {
            name: 'cross_process_iocs_s'
            type: 'dynamic'
          }
          {
            name: 'cross_process_iocs'
            type: 'dynamic'
          }
          {
            name: 'host_os_family_s'
            type: 'string'
          }
          {
            name: 'host_os_family'
            type: 'string'
          }
          {
            name: 'host_os_version_s'
            type: 'string'
          }
          {
            name: 'host_os_version'
            type: 'string'
          }
          {
            name: 'host_name_s'
            type: 'string'
          }
          {
            name: 'host_name'
            type: 'string'
          }
          {
            name: 'host_full_name_s'
            type: 'string'
          }
          {
            name: 'host_full_name'
            type: 'string'
          }
          {
            name: 'identities_s'
            type: 'dynamic'
          }
          {
            name: 'identities'
            type: 'dynamic'
          }
          {
            name: 'tactics_s'
            type: 'string'
          }
          {
            name: 'tactics'
            type: 'string'
          }
          {
            name: 'process_iocs_s'
            type: 'dynamic'
          }
          {
            name: 'process_iocs'
            type: 'dynamic'
          }
          {
            name: 'file_modification_iocs_s'
            type: 'dynamic'
          }
          {
            name: 'file_modification_iocs'
            type: 'dynamic'
          }
          {
            name: 'network_connection_iocs_s'
            type: 'dynamic'
          }
          {
            name: 'network_connection_iocs'
            type: 'dynamic'
          }
          {
            name: 'registry_modification_iocs_s'
            type: 'dynamic'
          }
          {
            name: 'registry_modification_iocs'
            type: 'dynamic'
          }
          {
            name: 'detection_id_s'
            type: 'string'
          }
          {
            name: 'detection_id'
            type: 'string'
          }
          {
            name: 'detection_url_s'
            type: 'string'
          }
          {
            name: 'detection_url'
            type: 'string'
          }
          {
            name: 'detection_headline_s'
            type: 'string'
          }
          {
            name: 'detection_headline'
            type: 'string'
          }
          {
            name: 'detection_details_s'
            type: 'string'
          }
          {
            name: 'detection_details'
            type: 'string'
          }
          {
            name: 'detection_severity_s'
            type: 'string'
          }
          {
            name: 'detection_severity'
            type: 'string'
          }
        ]
      }
    }
  }
  tags: {
    createdBy: 'Sentinel'
  }
}

resource Microsoft_Sentinel_SentinelOneActivitiesDCR_e61a64c6_7b7 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'Microsoft-Sentinel-SentinelOneActivitiesDCR-e61a64c6-7b7'
  properties: {
    dataCollectionEndpointId: ASI_e61a64c6_7b79_402e_8674_d1d4180878bf.id
    dataFlows: [
      {
        destinations: [
          'clv2ws1'
        ]
        outputStream: 'Custom-SentinelOneActivities_CL'
        streams: [
          'Custom-SentinelOneActivities_API'
        ]
        transformKql: 'source | project TimeGenerated = createdAt, AgentUpdatedVersion = agentUpdatedVersion, UserId = userId, ThreatId = threatId, PrimaryDescription = primaryDescription, SecondaryDescription = secondaryDescription, Id = id, GroupId = groupId, CreatedAt = createdAt, AccountName = accountName, Data = data, AgentId = agentId, Hash = hash, UpdatedAt = todatetime(updatedAt), Description = description, ActivityUuid = activityUuid, SiteId = siteId, ActivityType = activityType, SiteName = siteName, AccountId = accountId, OsFamily = osFamily, GroupName = groupName, Comments = comments'
      }
      {
        destinations: [
          'clv2ws1'
        ]
        outputStream: 'Custom-SentinelOneAgents_CL'
        streams: [
          'Custom-SentinelOneAgents_API'
        ]
        transformKql: 'source | project TimeGenerated = createdAt, Uuid = uuid, MitigationMode = mitigationMode, NetworkStatus = networkStatus, InstallerType = installerType, MitigationModeSuspicious = mitigationModeSuspicious, IsPendingUninstall = isPendingUninstall, InRemoteShellSession = inRemoteShellSession, LastLoggedInUserName = lastLoggedInUserName, OsRevision = osRevision, OsArch = osArch, Id = id, ComputerName = computerName, TotalMemory = totalMemory, CreatedAt = createdAt, GroupId = groupId, LastActiveDate = todatetime(lastActiveDate), FullDiskScanLastUpdatedAt = fullDiskScanLastUpdatedAt, AllowRemoteShell = allowRemoteShell, RangerVersion = rangerVersion, AccountName = accountName, ScanStatus = scanStatus, Domain = domain, MissingPermissions = missingPermissions, IsActive = isActive, GroupIp = groupIp, ThreatRebootRequired = threatRebootRequired, GroupUpdatedAt = groupUpdatedAt, ExternalId = externalId, MachineType = machineType, RegisteredAt = todatetime(registeredAt), AppsVulnerabilityStatus = appsVulnerabilityStatus, CoreCount = coreCount, Locations = locations, ScanFinishedAt = todatetime(scanFinishedAt), UpdatedAt = todatetime(updatedAt), ExternalIp = externalIp, LocationType = locationType, PolicyUpdatedAt = policyUpdatedAt, IsDecommissioned = isDecommissioned, CpuId = cpuId, NetworkInterfaces = networkInterfaces, IsUninstalled = isUninstalled, ActiveDirectory = activeDirectory, ScanStartedAt = todatetime(scanStartedAt), RangerStatus = rangerStatus, SiteId = siteId, AgentVersion = agentVersion, OsUsername = osUsername, EncryptedApplications = encryptedApplications, LastIpToMgmt = lastIpToMgmt, CpuCount = cpuCount, ScanAbortedAt = scanAbortedAt, SiteName = siteName, ActiveThreats = activeThreats, Infected = infected, ConsoleMigrationStatus = consoleMigrationStatus, OsType = osType, AccountId = accountId, GroupName = groupName, OsName = osName, IsUpToDate = isUpToDate, LicenseKey = licenseKey, UserActionsNeeded = userActionsNeeded, ModelName = modelName, OsStartTime = todatetime(osStartTime), NetworkQuarantineEnabled=networkQuarantineEnabled,OperationalStateExpiration=operationalStateExpiration,RemoteProfilingState=remoteProfilingState'
      }
      {
        destinations: [
          'clv2ws1'
        ]
        outputStream: 'Custom-SentinelOneAlerts_CL'
        streams: [
          'Custom-SentinelOneAlerts_API'
        ]
        transformKql: 'source | project TimeGenerated = todatetime(parse_json(todynamic(alertInfo)).createdAt), SourceProcessInfo = sourceProcessInfo, AlertInfo = alertInfo, AgentDetectionInfo = agentDetectionInfo, RuleInfo = ruleInfo, ContainerInfo = containerInfo, SourceParentProcessInfo = sourceParentProcessInfo, TargetProcessInfo = targetProcessInfo, KubernetesInfo = kubernetesInfo'
      }
      {
        destinations: [
          'clv2ws1'
        ]
        outputStream: 'Custom-SentinelOneGroups_CL'
        streams: [
          'Custom-SentinelOneGroups_API'
        ]
        transformKql: 'source | project TimeGenerated = createdAt, Creator = creator, RegistrationToken = registrationToken, IsDefault = tostring(isDefault), UpdatedAt = todatetime(updatedAt), TotalAgents = tostring(totalAgents), Inherits = tostring(inherits), Name = name, Rank = rank, FilterName = filterName, GroupType = type, Id = id, CreatedAt = createdAt, CreatorId = creatorId, SiteId = siteId, FilterId = filterId'
      }
      {
        destinations: [
          'clv2ws1'
        ]
        outputStream: 'Custom-SentinelOneThreats_CL'
        streams: [
          'Custom-SentinelOneThreats_API'
        ]
        transformKql: 'source | extend ThreatInfo = parse_json(todynamic(threatInfo)), AgentDetectionInfo=parse_json(todynamic(agentDetectionInfo)), AgentRealtimeInfo=parse_json(todynamic(agentRealtimeInfo)) | project TimeGenerated = todatetime(ThreatInfo.createdAt), FilePath = tostring(ThreatInfo.filePath), CloudVerdict = tostring(ThreatInfo.cloudVerdict), MitigationMode = tostring(AgentDetectionInfo.mitigationMode), AgentOsType = tostring(AgentRealtimeInfo.agentOsType), AgentInfected = tobool(AgentRealtimeInfo.agentInfected), InitiatingUserId = tostring(ThreatInfo.initiatingUserId), Engines = tostring(ThreatInfo.engines), Id = id, FileExtensionType = tostring(ThreatInfo.fileExtensionType), MitigationStatus = tostring(ThreatInfo.mitigationStatus), AgentDomain = tostring(AgentDetectionInfo.agentDomain), CreatedAt = todatetime(ThreatInfo.createdAt), IsCertValid = tobool(ThreatInfo.isValidCertificate), FileDisplayName = tostring(ThreatInfo.filePath), AgentIp = tostring(AgentDetectionInfo.agentIpV4), AccountName = tostring(AgentRealtimeInfo.accountName), AgentMachineType = tostring(AgentRealtimeInfo.agentMachineType), FileVerificationType = tostring(ThreatInfo.fileVerificationType), Indicators = indicators, InitiatedByDescription = tostring(ThreatInfo.initiatedByDescription), AutomaticallyResolved = tobool(ThreatInfo.automaticallyResolved), AgentId = tostring(AgentRealtimeInfo.agentId), ProcessArguments = tostring(ThreatInfo.maliciousProcessArguments), MitigationReport = tostring(AgentDetectionInfo.mitigationReport), ThreatName = tostring(ThreatInfo.threatName), ClassificationSource = tostring(ThreatInfo.classificationSource), UpdatedAt = todatetime(ThreatInfo.updatedAt), InitiatedBy = tostring(ThreatInfo.initiatedBy), AgentNetworkStatus = tostring(AgentRealtimeInfo.agentNetworkStatus), AgentComputerName = tostring(AgentRealtimeInfo.agentComputerName), Classification = tostring(ThreatInfo.classification), CertId = tostring(ThreatInfo.certificateId), AgentIsActive = tobool(AgentRealtimeInfo.agentIsActive), SiteId = tostring(AgentDetectionInfo.siteId), AgentVersion = tostring(AgentDetectionInfo.agentVersion), FileContentHash = tostring(ThreatInfo.md5), WhiteningOptions = whiteningOptions,FileSha256 = tostring(ThreatInfo.sha256), Username = tostring(ThreatInfo.initiatingUsername), AgentIsDecommissioned = tobool(AgentDetectionInfo.agentIsDecommissioned), CollectionId = tostring(ThreatInfo.collectionId), SiteName = tostring(AgentDetectionInfo.siteName), AccountId = tostring(AgentDetectionInfo.accountId), ThreatInfo, AgentDetectionInfo, AgentRealtimeInfo'
      }
    ]
    destinations: {
      logAnalytics: [
        {
          name: 'clv2ws1'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'law-itsec-sentinel'
          )
        }
      ]
    }
    streamDeclarations: {
      'Custom-SentinelOneActivities_API': {
        columns: [
          {
            name: 'agentUpdatedVersion'
            type: 'string'
          }
          {
            name: 'userId'
            type: 'string'
          }
          {
            name: 'threatId'
            type: 'string'
          }
          {
            name: 'primaryDescription'
            type: 'string'
          }
          {
            name: 'secondaryDescription'
            type: 'string'
          }
          {
            name: 'id'
            type: 'string'
          }
          {
            name: 'groupId'
            type: 'string'
          }
          {
            name: 'createdAt'
            type: 'datetime'
          }
          {
            name: 'accountName'
            type: 'string'
          }
          {
            name: 'data'
            type: 'string'
          }
          {
            name: 'agentId'
            type: 'string'
          }
          {
            name: 'hash'
            type: 'string'
          }
          {
            name: 'updatedAt'
            type: 'string'
          }
          {
            name: 'description'
            type: 'string'
          }
          {
            name: 'activityUuid'
            type: 'string'
          }
          {
            name: 'siteId'
            type: 'string'
          }
          {
            name: 'activityType'
            type: 'real'
          }
          {
            name: 'siteName'
            type: 'string'
          }
          {
            name: 'accountId'
            type: 'string'
          }
          {
            name: 'osFamily'
            type: 'string'
          }
          {
            name: 'groupName'
            type: 'string'
          }
          {
            name: 'comments'
            type: 'string'
          }
        ]
      }
      'Custom-SentinelOneAgents_API': {
        columns: [
          {
            name: 'uuid'
            type: 'string'
          }
          {
            name: 'mitigationMode'
            type: 'string'
          }
          {
            name: 'networkStatus'
            type: 'string'
          }
          {
            name: 'installerType'
            type: 'string'
          }
          {
            name: 'mitigationModeSuspicious'
            type: 'string'
          }
          {
            name: 'isPendingUninstall'
            type: 'boolean'
          }
          {
            name: 'inRemoteShellSession'
            type: 'boolean'
          }
          {
            name: 'lastLoggedInUserName'
            type: 'string'
          }
          {
            name: 'osRevision'
            type: 'string'
          }
          {
            name: 'osArch'
            type: 'string'
          }
          {
            name: 'id'
            type: 'string'
          }
          {
            name: 'computerName'
            type: 'string'
          }
          {
            name: 'totalMemory'
            type: 'real'
          }
          {
            name: 'createdAt'
            type: 'datetime'
          }
          {
            name: 'groupId'
            type: 'string'
          }
          {
            name: 'lastActiveDate'
            type: 'string'
          }
          {
            name: 'fullDiskScanLastUpdatedAt'
            type: 'datetime'
          }
          {
            name: 'allowRemoteShell'
            type: 'boolean'
          }
          {
            name: 'rangerVersion'
            type: 'string'
          }
          {
            name: 'accountName'
            type: 'string'
          }
          {
            name: 'scanStatus'
            type: 'string'
          }
          {
            name: 'domain'
            type: 'string'
          }
          {
            name: 'missingPermissions'
            type: 'string'
          }
          {
            name: 'isActive'
            type: 'boolean'
          }
          {
            name: 'groupIp'
            type: 'string'
          }
          {
            name: 'threatRebootRequired'
            type: 'boolean'
          }
          {
            name: 'groupUpdatedAt'
            type: 'datetime'
          }
          {
            name: 'externalId'
            type: 'string'
          }
          {
            name: 'machineType'
            type: 'string'
          }
          {
            name: 'registeredAt'
            type: 'string'
          }
          {
            name: 'appsVulnerabilityStatus'
            type: 'string'
          }
          {
            name: 'coreCount'
            type: 'real'
          }
          {
            name: 'locations'
            type: 'string'
          }
          {
            name: 'scanFinishedAt'
            type: 'string'
          }
          {
            name: 'updatedAt'
            type: 'string'
          }
          {
            name: 'externalIp'
            type: 'string'
          }
          {
            name: 'locationType'
            type: 'string'
          }
          {
            name: 'policyUpdatedAt'
            type: 'datetime'
          }
          {
            name: 'isDecommissioned'
            type: 'boolean'
          }
          {
            name: 'cpuId'
            type: 'string'
          }
          {
            name: 'networkInterfaces'
            type: 'string'
          }
          {
            name: 'isUninstalled'
            type: 'boolean'
          }
          {
            name: 'activeDirectory'
            type: 'string'
          }
          {
            name: 'scanStartedAt'
            type: 'string'
          }
          {
            name: 'rangerStatus'
            type: 'string'
          }
          {
            name: 'siteId'
            type: 'string'
          }
          {
            name: 'agentVersion'
            type: 'string'
          }
          {
            name: 'osUsername'
            type: 'string'
          }
          {
            name: 'encryptedApplications'
            type: 'boolean'
          }
          {
            name: 'lastIpToMgmt'
            type: 'string'
          }
          {
            name: 'cpuCount'
            type: 'real'
          }
          {
            name: 'scanAbortedAt'
            type: 'datetime'
          }
          {
            name: 'siteName'
            type: 'string'
          }
          {
            name: 'activeThreats'
            type: 'real'
          }
          {
            name: 'infected'
            type: 'boolean'
          }
          {
            name: 'consoleMigrationStatus'
            type: 'string'
          }
          {
            name: 'osType'
            type: 'string'
          }
          {
            name: 'accountId'
            type: 'string'
          }
          {
            name: 'groupName'
            type: 'string'
          }
          {
            name: 'osName'
            type: 'string'
          }
          {
            name: 'isUpToDate'
            type: 'boolean'
          }
          {
            name: 'licenseKey'
            type: 'string'
          }
          {
            name: 'userActionsNeeded'
            type: 'string'
          }
          {
            name: 'modelName'
            type: 'string'
          }
          {
            name: 'networkQuarantineEnabled'
            type: 'boolean'
          }
          {
            name: 'operationalStateExpiration'
            type: 'string'
          }
          {
            name: 'remoteProfilingState'
            type: 'string'
          }
          {
            name: 'osStartTime'
            type: 'string'
          }
        ]
      }
      'Custom-SentinelOneAlerts_API': {
        columns: [
          {
            name: 'sourceProcessInfo'
            type: 'string'
          }
          {
            name: 'alertInfo'
            type: 'string'
          }
          {
            name: 'agentDetectionInfo'
            type: 'string'
          }
          {
            name: 'ruleInfo'
            type: 'string'
          }
          {
            name: 'containerInfo'
            type: 'string'
          }
          {
            name: 'sourceParentProcessInfo'
            type: 'string'
          }
          {
            name: 'targetProcessInfo'
            type: 'string'
          }
          {
            name: 'kubernetesInfo'
            type: 'string'
          }
        ]
      }
      'Custom-SentinelOneGroups_API': {
        columns: [
          {
            name: 'creator'
            type: 'string'
          }
          {
            name: 'registrationToken'
            type: 'string'
          }
          {
            name: 'isDefault'
            type: 'boolean'
          }
          {
            name: 'updatedAt'
            type: 'string'
          }
          {
            name: 'totalAgents'
            type: 'real'
          }
          {
            name: 'inherits'
            type: 'boolean'
          }
          {
            name: 'name'
            type: 'string'
          }
          {
            name: 'rank'
            type: 'real'
          }
          {
            name: 'filterName'
            type: 'string'
          }
          {
            name: 'type'
            type: 'string'
          }
          {
            name: 'id'
            type: 'string'
          }
          {
            name: 'createdAt'
            type: 'datetime'
          }
          {
            name: 'creatorId'
            type: 'string'
          }
          {
            name: 'siteId'
            type: 'string'
          }
          {
            name: 'filterId'
            type: 'string'
          }
        ]
      }
      'Custom-SentinelOneThreats_API': {
        columns: [
          {
            name: 'threatInfo'
            type: 'string'
          }
          {
            name: 'agentDetectionInfo'
            type: 'string'
          }
          {
            name: 'agentRealtimeInfo'
            type: 'string'
          }
          {
            name: 'indicators'
            type: 'string'
          }
          {
            name: 'whiteningOptions'
            type: 'string'
          }
          {
            name: 'id'
            type: 'string'
          }
        ]
      }
    }
  }
  tags: {
    createdBy: 'Sentinel'
  }
}

resource Get_VirusTotalIPReport_EntityTrigger 'Microsoft.Logic/workflows@2017-07-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'Get-VirusTotalIPReport-EntityTrigger'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        Check_if_ARMId_exist: {
          actions: {
            'Add_comment_to_incident_(V3)': {
              inputs: {
                body: {
                  incidentArmId: '@triggerBody()?[\'IncidentArmID\']'
                  message: '<p>@{outputs(\'Compose\')}<br>\n<br>\n<strong>Harmless: </strong><strong>@{body(\'Get_an_IP_report\')?[\'data\']?[\'attributes\']?[\'last_analysis_stats\']?[\'harmless\']}</strong><strong><br>\nMalicious: </strong><strong>@{body(\'Get_an_IP_report\')?[\'data\']?[\'attributes\']?[\'last_analysis_stats\']?[\'malicious\']}</strong><strong></strong><br>\n<strong>Suspicious: </strong><strong>@{body(\'Get_an_IP_report\')?[\'data\']?[\'attributes\']?[\'last_analysis_stats\']?[\'suspicious\']}</strong><strong></strong><br>\n<strong>Timeout: </strong><strong>@{body(\'Get_an_IP_report\')?[\'data\']?[\'attributes\']?[\'last_analysis_stats\']?[\'timeout\']}</strong><strong></strong><br>\n<strong>Undetected: </strong><strong>@{body(\'Get_an_IP_report\')?[\'data\']?[\'attributes\']?[\'last_analysis_stats\']?[\'undetected\']}</strong><strong></strong><br>\n<br>\n<strong>Country: </strong><strong>@{body(\'Get_an_IP_report\')?[\'data\']?[\'attributes\']?[\'country\']}</strong><strong></strong><br>\n<strong>Continent: </strong><strong>@{body(\'Get_an_IP_report\')?[\'data\']?[\'attributes\']?[\'continent\']}</strong><strong></strong><br>\n<strong>Owner: </strong><strong>@{body(\'Get_an_IP_report\')?[\'data\']?[\'attributes\']?[\'as_owner\']}</strong><strong></strong><br>\n<strong>Total votes harmless: </strong><strong>@{body(\'Get_an_IP_report\')?[\'data\']?[\'attributes\']?[\'total_votes\']?[\'harmless\']}</strong><strong></strong><br>\n<strong>Total votes malicious: </strong><strong>@{body(\'Get_an_IP_report\')?[\'data\']?[\'attributes\']?[\'total_votes\']?[\'malicious\']}</strong><strong></strong><br>\n<strong>Reputation: </strong><strong>@{body(\'Get_an_IP_report\')?[\'data\']?[\'attributes\']?[\'reputation\']}</strong><strong></strong></p>'
                }
                host: {
                  connection: {
                    name: '@parameters(\'$connections\')[\'microsoftsentinel\'][\'connectionId\']'
                  }
                }
                method: 'post'
                path: '/Incidents/Comment'
              }
              type: 'ApiConnection'
            }
          }
          expression: {
            and: [
              {
                not: {
                  equals: [
                    '@triggerBody()?[\'IncidentArmID\']'
                    '@null'
                  ]
                }
              }
            ]
          }
          runAfter: {
            Compose: [
              'Succeeded'
            ]
          }
          type: 'If'
        }
        Compose: {
          inputs: '<h2>VirusTotal report for IP: @{triggerBody()?[\'Entity\']?[\'properties\']?[\'Address\']}</h2>'
          runAfter: {
            Get_an_IP_report: [
              'Succeeded'
            ]
          }
          type: 'Compose'
        }
        Get_an_IP_report: {
          inputs: {
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'virustotal\'][\'connectionId\']'
              }
            }
            method: 'get'
            path: '/api/v3/ip_addresses/connectorV2/@{encodeURIComponent(triggerBody()?[\'Entity\']?[\'properties\']?[\'Address\'])}'
          }
          type: 'ApiConnection'
        }
      }
      contentVersion: '1.0.0.0'
      parameters: {
        '$connections': {
          type: 'Object'
        }
      }
      triggers: {
        Microsoft_Sentinel_entity: {
          inputs: {
            body: {
              callback_url: '@{listCallbackUrl()}'
            }
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'microsoftsentinel\'][\'connectionId\']'
              }
            }
            path: '/entity/@{encodeURIComponent(\'IP\')}'
          }
          type: 'ApiConnectionWebhook'
        }
      }
    }
    parameters: {
      '$connections': {
        value: {
          microsoftsentinel: {
            connectionId: microsoftsentinel_Get_VirusTotalIPReport_EntityTrigger.id
            connectionName: 'microsoftsentinel-Get-VirusTotalIPReport-EntityTrigger'
            connectionProperties: {
              authentication: {
                type: 'ManagedServiceIdentity'
              }
            }
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
          }
          virustotal: {
            connectionId: virustotal_Get_VirusTotalIPReport_EntityTrigger.id
            connectionName: 'virustotal-Get-VirusTotalIPReport-EntityTrigger'
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/virustotal'
          }
        }
      }
    }
    state: 'Enabled'
  }
  tags: {
    LogicAppsCategory: 'security'
    'hidden-SentinelTemplateName': 'VirusTotalIPReport-EntityTrigger'
    'hidden-SentinelTemplateVersion': '1.0'
    'hidden-SentinelWorkspaceId': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/microsoft.OperationalInsights/Workspaces/law-itsec-sentinel'
  }
}

resource invoke_promptbook_sentinel_investigation 'Microsoft.Logic/workflows@2017-07-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'northcentralus'
  name: 'invoke_promptbook_sentinel_investigation'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        'Add_comment_to_incident_(V3)': {
          inputs: {
            body: {
              incidentArmId: '@triggerBody()?[\'object\']?[\'id\']'
              message: '<p class="editor-paragraph">@{variables(\'CopilotComment\')}</p>'
            }
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'azuresentinel\'][\'connectionId\']'
              }
            }
            method: 'post'
            path: '/Incidents/Comment'
          }
          runAfter: {
            For_each: [
              'Succeeded'
            ]
          }
          type: 'ApiConnection'
        }
        For_each: {
          actions: {
            Append_to_string_variable: {
              inputs: {
                name: 'CopilotComment'
                value: 'Prompt:\n@{item()?[\'promptContent\']}\n\nResult:\n@{item()?[\'EvaluationResultContent\']}'
              }
              type: 'AppendToStringVariable'
            }
          }
          foreach: '@body(\'Run_a_Security_Copilot_promptbook\')?[\'evaluationResults\']'
          runAfter: {
            Initialize_variables: [
              'Succeeded'
            ]
          }
          type: 'Foreach'
        }
        Initialize_variables: {
          inputs: {
            variables: [
              {
                name: 'CopilotComment'
                type: 'string'
                value: '=====Security Copilot Promptbook Investigation====='
              }
            ]
          }
          runAfter: {
            Run_a_Security_Copilot_promptbook: [
              'Succeeded'
            ]
          }
          type: 'InitializeVariable'
        }
        Run_a_Security_Copilot_promptbook: {
          inputs: {
            body: {
              PromptbookId: 'c5904e36-adeb-44ac-bd74-de6d78d25c21'
              PromptbookInputs: {
                SENTINEL_INCIDENT_ID: '@{triggerBody()?[\'object\']?[\'properties\']?[\'incidentNumber\']}'
              }
            }
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'securitycopilot\'][\'connectionId\']'
              }
            }
            method: 'post'
            path: '/run-promptbook'
          }
          runAfter: {}
          type: 'ApiConnection'
        }
      }
      contentVersion: '1.0.0.0'
      metadata: {
        notes: {}
      }
      outputs: {}
      parameters: {
        '$connections': {
          defaultValue: {}
          type: 'Object'
        }
      }
      triggers: {
        Microsoft_Sentinel_incident: {
          inputs: {
            body: {
              callback_url: '@listCallbackUrl()'
            }
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'azuresentinel\'][\'connectionId\']'
              }
            }
            path: '/incident-creation'
          }
          type: 'ApiConnectionWebhook'
        }
      }
    }
    parameters: {
      '$connections': {
        value: {
          azuresentinel: {
            connectionId: azuresentinel_7.id
            connectionName: 'azuresentinel-7'
            connectionProperties: {
              authentication: {
                type: 'ManagedServiceIdentity'
              }
            }
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/northcentralus/managedApis/azuresentinel'
          }
          securitycopilot: {
            connectionId: securitycopilot.id
            connectionName: 'securitycopilot'
            connectionProperties: {}
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/northcentralus/managedApis/securitycopilot'
          }
        }
      }
    }
    state: 'Enabled'
  }
}

resource oka_automation_failure_email 'Microsoft.Logic/workflows@2017-07-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'oka-automation-failure-email'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        Compose_Job_Link: {
          inputs: '@concat(\'<a href="\',variables(\'JobURL\'),\'">View Automation Job</a>\')'
          runAfter: {
            Initialize_variables: [
              'Succeeded'
            ]
          }
          type: 'Compose'
        }
        Condition: {
          actions: {
            'Send_an_email_(V2)-copy': {
              inputs: {
                body: {
                  Body: '<p class="editor-paragraph">Runbook: @{variables(\'RunbookName\')}</p><br><p class="editor-paragraph">JobID: @{variables(\'JobId\')}<br><br>@{outputs(\'Compose_Job_Link\')}</p><br>'
                  Importance: 'High'
                  Subject: 'Hybrid Worker Automation - @{variables(\'RunbookName\')} - @{variables(\'ResultType\')} '
                  To: 'security@pike.com'
                }
                host: {
                  connection: {
                    name: '@parameters(\'$connections\')[\'office365\'][\'connectionId\']'
                  }
                }
                method: 'post'
                path: '/v2/Mail'
              }
              type: 'ApiConnection'
            }
          }
          else: {
            actions: {}
          }
          expression: {
            and: [
              {
                not: {
                  equals: [
                    '@variables(\'RunbookName\')'
                    'Offboarding_DEV'
                  ]
                }
              }
            ]
          }
          runAfter: {
            Compose_Job_Link: [
              'Succeeded'
            ]
          }
          type: 'If'
        }
        Initialize_variables: {
          inputs: {
            variables: [
              {
                name: 'RunbookName'
                type: 'string'
                value: '@{body(\'Parse_JSON\')?[\'RunbookName\'][0]}'
              }
              {
                name: 'JobId'
                type: 'string'
                value: '@{body(\'Parse_JSON\')?[\'JobId\'][0]}'
              }
              {
                name: 'JobURL'
                type: 'string'
                value: '@{body(\'Parse_JSON\')?[\'JobURL\']?[0]}'
              }
              {
                name: 'ResultType'
                type: 'string'
                value: '@{body(\'Parse_JSON\')?[\'ResultType\'][0]}'
              }
            ]
          }
          runAfter: {
            Parse_JSON: [
              'Succeeded'
            ]
          }
          type: 'InitializeVariable'
        }
        Parse_JSON: {
          inputs: {
            content: '@triggerBody()?[\'object\']?[\'properties\']?[\'alerts\']?[0]?[\'properties\']?[\'additionalData\']?[\'Custom Details\']'
            schema: {
              properties: {
                JobId: {
                  items: {
                    type: 'string'
                  }
                  type: 'array'
                }
                JobURL: {
                  items: {
                    type: 'string'
                  }
                  type: 'array'
                }
                ResultType: {
                  items: {
                    type: 'string'
                  }
                  type: 'array'
                }
                RunbookName: {
                  items: {
                    type: 'string'
                  }
                  type: 'array'
                }
              }
              type: 'object'
            }
          }
          runAfter: {}
          type: 'ParseJson'
        }
        Update_incident: {
          inputs: {
            body: {
              classification: {
                ClassificationAndReason: 'BenignPositive - SuspiciousButExpected'
                ClassificationReasonText: 'Hybrid Worker Automation Error'
              }
              incidentArmId: '@triggerBody()?[\'object\']?[\'id\']'
              severity: 'High'
              status: 'Closed'
            }
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'azuresentinel\'][\'connectionId\']'
              }
            }
            method: 'put'
            path: '/Incidents'
          }
          runAfter: {
            Condition: [
              'Succeeded'
            ]
          }
          type: 'ApiConnection'
        }
      }
      contentVersion: '1.0.0.0'
      metadata: {
        notes: {}
      }
      outputs: {}
      parameters: {
        '$connections': {
          defaultValue: {}
          type: 'Object'
        }
      }
      triggers: {
        Microsoft_Sentinel_incident: {
          inputs: {
            body: {
              callback_url: '@listCallbackUrl()'
            }
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'azuresentinel\'][\'connectionId\']'
              }
            }
            path: '/incident-creation'
          }
          type: 'ApiConnectionWebhook'
        }
      }
    }
    parameters: {
      '$connections': {
        value: {
          azuresentinel: {
            connectionId: azuresentinel_proofpoint_trap_analysis.id
            connectionName: 'azuresentinel-proofpoint_trap_analysis'
            connectionProperties: {
              authentication: {
                type: 'ManagedServiceIdentity'
              }
            }
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
          }
          office365: {
            connectionId: office365_6.id
            connectionName: 'office365-6'
            connectionProperties: {}
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/office365'
          }
        }
      }
    }
    state: 'Enabled'
  }
}

resource proofpoint_block_sender 'Microsoft.Logic/workflows@2017-07-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'proofpoint_block_sender'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        For_each: {
          actions: {
            Compose: {
              inputs: '@body(\'Parse_JSON\')?[\'sender\'][0]'
              runAfter: {
                Parse_JSON: [
                  'Succeeded'
                ]
              }
              type: 'Compose'
            }
            Condition: {
              actions: {
                Append_to_array_variable: {
                  inputs: {
                    name: 'uniqueSenders'
                    value: '@outputs(\'Compose\')'
                  }
                  runAfter: {
                    HTTP_1: [
                      'Succeeded'
                    ]
                  }
                  type: 'AppendToArrayVariable'
                }
                HTTP_1: {
                  inputs: {
                    body: {
                      action: 'add'
                      attribute: '$hfrom'
                      comment: 'blocked via Sentinel SOAR'
                      operator: 'equal'
                      value: '@outputs(\'Compose\')'
                    }
                    headers: {
                      Authorization: '@{concat(\'Bearer \',body(\'Parse_JSON_1\')?[\'access_token\'])}'
                      'Content-Type': 'application/json'
                    }
                    method: 'POST'
                    uri: 'https://threatprotection-api.proofpoint.com/api/v1/emailProtection/modules/spam/orgBlockList?clusterId=pikeelectric_hosted'
                  }
                  runtimeConfiguration: {
                    contentTransfer: {
                      transferMode: 'Chunked'
                    }
                  }
                  type: 'Http'
                }
              }
              else: {
                actions: {}
              }
              expression: {
                and: [
                  {
                    equals: [
                      '@not(contains(variables(\'uniqueSenders\'), outputs(\'Compose\')))'
                      true
                    ]
                  }
                ]
              }
              runAfter: {
                Parse_JSON_1: [
                  'Succeeded'
                ]
              }
              type: 'If'
            }
            Get_secret: {
              inputs: {
                host: {
                  connection: {
                    name: '@parameters(\'$connections\')[\'keyvault\'][\'connectionId\']'
                  }
                }
                method: 'get'
                path: '/secrets/@{encodeURIComponent(\'proofpoint-clientid\')}/value'
              }
              runAfter: {
                Compose: [
                  'Succeeded'
                ]
              }
              type: 'ApiConnection'
            }
            Get_secret_1: {
              inputs: {
                host: {
                  connection: {
                    name: '@parameters(\'$connections\')[\'keyvault\'][\'connectionId\']'
                  }
                }
                method: 'get'
                path: '/secrets/@{encodeURIComponent(\'proofpoint-secret\')}/value'
              }
              runAfter: {
                Get_secret: [
                  'Succeeded'
                ]
              }
              type: 'ApiConnection'
            }
            HTTP: {
              inputs: {
                body: 'grant_type=client_credentials&client_id=@{body(\'Get_secret\')?[\'value\']}&client_secret=@{body(\'Get_secret_1\')?[\'value\']}'
                headers: {
                  'Content-Type': 'application/x-www-form-urlencoded'
                }
                method: 'POST'
                uri: 'https://auth.proofpoint.com/v1/token'
              }
              runAfter: {
                Get_secret_1: [
                  'Succeeded'
                ]
              }
              runtimeConfiguration: {
                contentTransfer: {
                  transferMode: 'Chunked'
                }
                secureData: {
                  properties: [
                    'inputs'
                    'outputs'
                  ]
                }
              }
              type: 'Http'
            }
            Parse_JSON: {
              inputs: {
                content: '@items(\'For_each\')?[\'properties\']?[\'additionalData\']?[\'Custom Details\']'
                schema: {
                  properties: {
                    alerts: {
                      items: {
                        properties: {
                          id: {
                            type: 'string'
                          }
                          kind: {
                            type: 'string'
                          }
                          properties: {
                            properties: {
                              additionalData: {
                                properties: {
                                  'Alert generation status': {
                                    type: 'string'
                                  }
                                  AlertMessageEnqueueTime: {
                                    type: 'string'
                                  }
                                  'Analytic Rule Ids': {
                                    type: 'string'
                                  }
                                  'Analytic Rule Name': {
                                    type: 'string'
                                  }
                                  'Correlation Id': {
                                    type: 'string'
                                  }
                                  'Custom Details': {
                                    type: 'string'
                                  }
                                  'Data Sources': {
                                    type: 'string'
                                  }
                                  'Event Grouping': {
                                    type: 'string'
                                  }
                                  ProcessedBySentinel: {
                                    type: 'string'
                                  }
                                  Query: {
                                    type: 'string'
                                  }
                                  'Query End Time UTC': {
                                    type: 'string'
                                  }
                                  'Query Period': {
                                    type: 'string'
                                  }
                                  'Query Start Time UTC': {
                                    type: 'string'
                                  }
                                  'Search Query Results Overall Count': {
                                    type: 'string'
                                  }
                                  'Trigger Operator': {
                                    type: 'string'
                                  }
                                  'Trigger Threshold': {
                                    type: 'string'
                                  }
                                }
                                type: 'object'
                              }
                              alertDisplayName: {
                                type: 'string'
                              }
                              alertType: {
                                type: 'string'
                              }
                              confidenceLevel: {
                                type: 'string'
                              }
                              description: {
                                type: 'string'
                              }
                              endTimeUtc: {
                                type: 'string'
                              }
                              friendlyName: {
                                type: 'string'
                              }
                              processingEndTime: {
                                type: 'string'
                              }
                              productComponentName: {
                                type: 'string'
                              }
                              productName: {
                                type: 'string'
                              }
                              providerAlertId: {
                                type: 'string'
                              }
                              resourceIdentifiers: {
                                items: {
                                  properties: {
                                    resourceGroup: {
                                      type: 'string'
                                    }
                                    subscriptionId: {
                                      type: 'string'
                                    }
                                    type: {
                                      type: 'string'
                                    }
                                    workspaceId: {
                                      type: 'string'
                                    }
                                  }
                                  required: [
                                    'type'
                                    'workspaceId'
                                    'subscriptionId'
                                    'resourceGroup'
                                  ]
                                  type: 'object'
                                }
                                type: 'array'
                              }
                              severity: {
                                type: 'string'
                              }
                              startTimeUtc: {
                                type: 'string'
                              }
                              status: {
                                type: 'string'
                              }
                              systemAlertId: {
                                type: 'string'
                              }
                              tactics: {
                                type: 'array'
                              }
                              timeGenerated: {
                                type: 'string'
                              }
                              vendorName: {
                                type: 'string'
                              }
                            }
                            type: 'object'
                          }
                          type: {
                            type: 'string'
                          }
                        }
                        required: [
                          'id'
                          'type'
                          'kind'
                          'properties'
                        ]
                        type: 'object'
                      }
                      type: 'array'
                    }
                  }
                  type: 'object'
                }
              }
              type: 'ParseJson'
            }
            Parse_JSON_1: {
              inputs: {
                content: '@body(\'HTTP\')'
                schema: {
                  access_token: 'string'
                  expires_in: 3600
                  token_type: 'string'
                }
              }
              runAfter: {
                HTTP: [
                  'Succeeded'
                ]
              }
              type: 'ParseJson'
            }
          }
          foreach: '@triggerBody()?[\'object\']?[\'properties\']?[\'Alerts\']'
          runAfter: {
            Initialize_variables: [
              'Succeeded'
            ]
          }
          runtimeConfiguration: {
            concurrency: {
              repetitions: 1
            }
          }
          type: 'Foreach'
        }
        Initialize_variables: {
          inputs: {
            variables: [
              {
                name: 'uniqueSenders'
                type: 'array'
                value: []
              }
            ]
          }
          runAfter: {}
          type: 'InitializeVariable'
        }
      }
      contentVersion: '1.0.0.0'
      outputs: {}
      parameters: {
        '$connections': {
          defaultValue: {}
          type: 'Object'
        }
      }
      triggers: {
        Microsoft_Sentinel_incident: {
          inputs: {
            body: {
              callback_url: '@listCallbackUrl()'
            }
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'azuresentinel\'][\'connectionId\']'
              }
            }
            path: '/incident-creation'
          }
          type: 'ApiConnectionWebhook'
        }
      }
    }
    parameters: {
      '$connections': {
        value: {
          azuresentinel: {
            connectionId: azuresentinel_Send_email_with_formatted_incident_report.id
            connectionName: 'azuresentinel-Send-email-with-formatted-incident-report'
            connectionProperties: {
              authentication: {
                type: 'ManagedServiceIdentity'
              }
            }
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
          }
          keyvault: {
            connectionId: keyvault_2.id
            connectionName: 'keyvault-2'
            connectionProperties: {
              authentication: {
                type: 'ManagedServiceIdentity'
              }
            }
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/keyvault'
          }
        }
      }
    }
    state: 'Enabled'
  }
}

resource proofpoint_email_analyzer 'Microsoft.Logic/workflows@2017-07-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'proofpoint_email_analyzer'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        Get_secret: {
          inputs: {
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'keyvault-3\'][\'connectionId\']'
              }
            }
            method: 'get'
            path: '/secrets/@{encodeURIComponent(\'fn-phishing-analyzer-api-key\')}/value'
          }
          runAfter: {
            Initialize_MessageId: [
              'Succeeded'
            ]
          }
          runtimeConfiguration: {
            secureData: {
              properties: [
                'inputs'
                'outputs'
              ]
            }
          }
          type: 'ApiConnection'
        }
        HTTP: {
          inputs: {
            body: {
              entities: [
                {
                  properties: {
                    additionalData: {
                      Value: '@variables(\'MessageId\')'
                    }
                    friendlyName: 'MessageId'
                  }
                }
              ]
              incidentId: '@triggerBody()?[\'object\']?[\'name\']'
            }
            headers: {
              'Content-Type': 'application/json'
            }
            method: 'POST'
            uri: 'https://fn-phishing-analyzer.azurewebsites.net/api/analyze?code=@{body(\'Get_secret\')?[\'value\']}'
          }
          runAfter: {
            Get_secret: [
              'Succeeded'
            ]
          }
          runtimeConfiguration: {
            contentTransfer: {
              transferMode: 'Chunked'
            }
          }
          type: 'Http'
        }
        Initialize_MessageId: {
          inputs: {
            variables: [
              {
                name: 'MessageId'
                type: 'string'
                value: '@{body(\'Parse_Custom_Details\')?[\'MessageId\']?[0]}'
              }
            ]
          }
          runAfter: {
            Parse_Custom_Details: [
              'Succeeded'
            ]
          }
          type: 'InitializeVariable'
        }
        Parse_Custom_Details: {
          inputs: {
            content: '@triggerBody()?[\'object\']?[\'properties\']?[\'alerts\']?[0]?[\'properties\']?[\'additionalData\']?[\'Custom Details\']'
            schema: {
              properties: {
                MessageId: {
                  items: {
                    type: 'string'
                  }
                  type: 'array'
                }
                Sender: {
                  items: {
                    type: 'string'
                  }
                  type: 'array'
                }
              }
              type: 'object'
            }
          }
          runAfter: {}
          type: 'ParseJson'
        }
      }
      contentVersion: '1.0.0.0'
      metadata: {
        notes: {}
      }
      outputs: {}
      parameters: {
        '$connections': {
          defaultValue: {}
          type: 'Object'
        }
      }
      triggers: {
        Microsoft_Sentinel_incident: {
          inputs: {
            body: {
              callback_url: '@{listCallbackUrl()}'
            }
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'azuresentinel\'][\'connectionId\']'
              }
            }
            path: '/incident-creation'
          }
          type: 'ApiConnectionWebhook'
        }
      }
    }
    parameters: {
      '$connections': {
        value: {
          azuresentinel: {
            connectionId: azuresentinel_proofpoint_email_analyzer.id
            connectionName: 'azuresentinel-proofpoint_email_analyzer'
            connectionProperties: {
              authentication: {
                type: 'ManagedServiceIdentity'
              }
            }
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
          }
          'keyvault-3': {
            connectionId: keyvault_3.id
            connectionName: 'keyvault-3'
            connectionProperties: {
              authentication: {
                type: 'ManagedServiceIdentity'
              }
            }
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/keyvault'
          }
        }
      }
    }
    state: 'Enabled'
  }
}

resource proofpoint_trap_messages 'Microsoft.Logic/workflows@2017-07-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'proofpoint_trap_messages'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        Get_secret: {
          inputs: {
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'keyvault\'][\'connectionId\']'
              }
            }
            method: 'get'
            path: '/secrets/@{encodeURIComponent(\'proofpoint-clientid\')}/value'
          }
          runAfter: {}
          runtimeConfiguration: {
            secureData: {
              properties: [
                'inputs'
                'outputs'
              ]
            }
          }
          type: 'ApiConnection'
        }
        Get_secret_1: {
          inputs: {
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'keyvault\'][\'connectionId\']'
              }
            }
            method: 'get'
            path: '/secrets/@{encodeURIComponent(\'proofpoint-secret\')}/value'
          }
          runAfter: {
            Get_secret: [
              'Succeeded'
            ]
          }
          runtimeConfiguration: {
            secureData: {
              properties: [
                'inputs'
                'outputs'
              ]
            }
          }
          type: 'ApiConnection'
        }
        HTTP: {
          inputs: {
            body: 'grant_type=client_credentials&client_id=@{body(\'Get_secret\')?[\'value\']}&client_secret=@{body(\'Get_secret_1\')?[\'value\']}'
            headers: {
              'Content-Type': 'application/x-www-form-urlencoded'
            }
            method: 'POST'
            uri: 'https://auth.proofpoint.com/v1/token'
          }
          runAfter: {
            Get_secret_1: [
              'Succeeded'
            ]
          }
          runtimeConfiguration: {
            contentTransfer: {
              transferMode: 'Chunked'
            }
            secureData: {
              properties: [
                'inputs'
                'outputs'
              ]
            }
          }
          type: 'Http'
        }
        Initialize_variables: {
          inputs: {
            variables: [
              {
                name: 'start'
                type: 'integer'
                value: 0
              }
              {
                name: 'pageSize'
                type: 'integer'
                value: 50
              }
              {
                name: 'total'
                type: 'integer'
                value: 1
              }
            ]
          }
          runAfter: {
            Parse_JSON: [
              'Succeeded'
            ]
          }
          type: 'InitializeVariable'
        }
        Parse_JSON: {
          inputs: {
            content: '@body(\'HTTP\')'
            schema: {
              access_token: 'string'
              expires_in: 3600
              token_type: 'Bearer'
            }
          }
          runAfter: {
            HTTP: [
              'Succeeded'
            ]
          }
          runtimeConfiguration: {
            secureData: {
              properties: [
                'inputs'
              ]
            }
          }
          type: 'ParseJson'
        }
        Until: {
          actions: {
            HTTP_1: {
              inputs: {
                body: {
                  endRow: '@add(variables(\'start\'), variables(\'pageSize\'))'
                  filters: {
                    time_range_filter: {
                      end: '@{formatDateTime(utcNow(), \'yyyy-MM-dd HH:mm:ss\')}'
                      start: '@{formatDateTime(addMinutes(utcNow(), -10), \'yyyy-MM-dd HH:mm:ss\')}'
                    }
                  }
                  sortParams: [
                    {
                      colId: 'received_time'
                      sort: 'desc'
                    }
                  ]
                  startRow: '@variables(\'start\')'
                }
                headers: {
                  Authorization: '@{concat(\'Bearer \', body(\'Parse_JSON\')?[\'access_token\'])}'
                  'Content-Type': 'application/json'
                }
                method: 'POST'
                uri: 'https://threatprotection-api.proofpoint.com/api/v1/tric/messages'
              }
              runtimeConfiguration: {
                contentTransfer: {
                  transferMode: 'Chunked'
                }
                secureData: {
                  properties: [
                    'inputs'
                  ]
                }
              }
              type: 'Http'
            }
            HTTP_2: {
              inputs: {
                authentication: {
                  audience: 'https://monitor.azure.com'
                  type: 'ManagedServiceIdentity'
                }
                body: '@body(\'Parse_JSON_1\')?[\'messages\']'
                headers: {
                  'Content-Type': 'application/json'
                }
                method: 'POST'
                uri: 'https://dce-pp-threatprotection-custom-v4oa.eastus-1.ingest.monitor.azure.com/dataCollectionRules/dcr-0df19b81e9d54a1b8cd67f5cb2aac8de/streams/Custom-proofpointThreatProtectionMessagesV2_CL?api-version=2023-01-01'
              }
              runAfter: {
                Set_variable: [
                  'Succeeded'
                ]
              }
              runtimeConfiguration: {
                contentTransfer: {
                  transferMode: 'Chunked'
                }
              }
              type: 'Http'
            }
            Parse_JSON_1: {
              inputs: {
                content: '@body(\'HTTP_1\')'
                schema: {
                  endRow: 200
                  messages: [
                    {
                      abuse_reporter_rank: 'first_reporter'
                      body_expired: false
                      body_present: true
                      clear_confidence: 'high'
                      clear_verdict: 'low_risk'
                      created_at: '2024-11-27T15:51:35.409961'
                      disposition: 'low_risk'
                      email_id: '4b1f1ab7-40e7-4485-a17c-64332b616cce'
                      email_message_size: 138123
                      email_recipient_id: '3c7243a9-a9dd-46e5-be06-cb9bdfb57736'
                      email_subject: 'Last chance to get a $25 Amazon card!'
                      id: '3c7243a9-a9dd-46e5-be06-cb9bdfb57736'
                      incident_display_id_for_sorting: 853
                      incidents: [
                        {
                          display_id: 853
                          id: 'c9038bc6-1de4-4b70-aa03-98d412d272f0'
                          link_attribute: null
                          title: 'vindrayan[@]tricorion[.]tk reported a message "Last chance to get a $25 Amazon card!"'
                        }
                      ]
                      last_known_type: 'unknown'
                      message_id: '<LV3PR13MB652850A9745AAFDAF940466194282@LV3PR13MB6528.namprd13.prod.outlook.com>'
                      message_status: {
                        is_read: true
                        message_delivered: false
                        permitted_clicks: 0
                      }
                      mime_content_expired: false
                      mime_content_present: true
                      pps_guid: 'o_McOUXi2H5t3z_H9YPbOUf2qFOhX-vb'
                      quarantine_strategy: 'forward_and_delete'
                      received_at: '2024-11-27T15:50:23+00:00'
                      recipient_address: 'vindrayan@tricorion.tk'
                      remediation_status: 'not_attempted'
                      remediation_status_context: null
                      sender_address: 'Daredevil@pfptproofpoint.onmicrosoft.com'
                      sender_id: '79306c37-766e-4708-8cfd-9b808b7a10d6'
                      sid: 133757358
                      source_type_for_sorting: 'AbuseMailbox'
                      sources: [
                        {
                          id: '7db836de-f748-44ba-8f3d-b7103b3555b8'
                          name: 'Abuse Mailbox for TRICORION.TK'
                          type: 'AbuseMailbox'
                        }
                      ]
                      tap_cleared: false
                      tap_threat_types: []
                      tenant_id: '35873022-0c7d-4118-bca8-ad1eebc682cb'
                      trap_received_time: '2024-11-27T15:51:35.409961+00:00'
                      updated_at: '2024-11-27T15:51:35.76'
                      vap: false
                      vip: false
                    }
                  ]
                  startRow: 0
                  total: 1
                }
              }
              runAfter: {
                HTTP_1: [
                  'Succeeded'
                ]
              }
              type: 'ParseJson'
            }
            Send_Data: {
              inputs: {
                body: '@body(\'Parse_JSON_1\')?[\'messages\']'
                headers: {
                  'Log-Type': 'proofpointThreatProtectionMessages_CL'
                }
                host: {
                  connection: {
                    name: '@parameters(\'$connections\')[\'azureloganalyticsdatacollector\'][\'connectionId\']'
                  }
                }
                method: 'post'
                path: '/api/logs'
              }
              runAfter: {
                HTTP_2: [
                  'Succeeded'
                ]
              }
              type: 'ApiConnection'
            }
            Set_variable: {
              inputs: {
                name: 'total'
                value: '@body(\'Parse_JSON_1\')?[\'total\']'
              }
              runAfter: {
                Parse_JSON_1: [
                  'Succeeded'
                ]
              }
              type: 'SetVariable'
            }
            Set_variable_1: {
              inputs: {
                name: 'start'
                value: '@body(\'Parse_JSON_1\')?[\'endRow\']'
              }
              runAfter: {
                Send_Data: [
                  'Succeeded'
                ]
              }
              type: 'SetVariable'
            }
          }
          expression: '@greaterOrEquals(variables(\'start\'), variables(\'total\'))'
          limit: {
            count: 60
            timeout: 'PT1H'
          }
          runAfter: {
            Initialize_variables: [
              'Succeeded'
            ]
          }
          type: 'Until'
        }
      }
      contentVersion: '1.0.0.0'
      outputs: {}
      parameters: {
        '$connections': {
          defaultValue: {}
          type: 'Object'
        }
      }
      triggers: {
        Recurrence: {
          evaluatedRecurrence: {
            frequency: 'Minute'
            interval: 5
            timeZone: 'UTC'
          }
          recurrence: {
            frequency: 'Minute'
            interval: 5
            timeZone: 'UTC'
          }
          type: 'Recurrence'
        }
      }
    }
    parameters: {
      '$connections': {
        value: {
          azureloganalyticsdatacollector: {
            connectionId: azureloganalyticsdatacollector.id
            connectionName: 'azureloganalyticsdatacollector'
            connectionProperties: {}
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azureloganalyticsdatacollector'
          }
          keyvault: {
            connectionId: keyvault_2.id
            connectionName: 'keyvault-2'
            connectionProperties: {
              authentication: {
                type: 'ManagedServiceIdentity'
              }
            }
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/keyvault'
          }
        }
      }
    }
    state: 'Enabled'
  }
}

resource Reset_EntraIDUserPassword_EntityTrigger 'Microsoft.Logic/workflows@2017-07-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'Reset-EntraIDUserPassword-EntityTrigger'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        'Condition_-_is_manager_available': {
          actions: {
            Condition_2: {
              actions: {
                'Add_comment_to_incident_-_manager_available': {
                  inputs: {
                    body: {
                      incidentArmId: '@triggerBody()?[\'IncidentArmID\']'
                      message: '<p>User @{variables(\'AccountDetails\')} password was reset in AAD and their manager @{body(\'Parse_JSON_-_HTTP_-_get_manager\')?[\'userPrincipalName\']} was contacted using playbook.</p>'
                    }
                    host: {
                      connection: {
                        name: '@parameters(\'$connections\')[\'microsoftsentinel\'][\'connectionId\']'
                      }
                    }
                    method: 'post'
                    path: '/Incidents/Comment'
                  }
                  type: 'ApiConnection'
                }
              }
              else: {
                actions: {}
              }
              expression: {
                and: [
                  {
                    not: {
                      equals: [
                        '@triggerBody()?[\'IncidentArmID\']'
                        '@null'
                      ]
                    }
                  }
                ]
              }
              runAfter: {
                'Send_an_email_-_to_manager_with_password_details': [
                  'Succeeded'
                ]
              }
              type: 'If'
            }
            'Parse_JSON_-_HTTP_-_get_manager': {
              inputs: {
                content: '@body(\'HTTP_-_get_manager\')'
                schema: {
                  properties: {
                    userPrincipalName: {
                      type: 'string'
                    }
                  }
                  type: 'object'
                }
              }
              type: 'ParseJson'
            }
            'Send_an_email_-_to_manager_with_password_details': {
              inputs: {
                body: {
                  Body: '<p>User, @{variables(\'AccountDetails\')}, was involved in part of a security incident. &nbsp;As part of remediation, the user password has been reset.<br>\n<br>\nThe temporary password is: @{variables(\'Password\')}<br>\n<br>\nThe user will be required to reset this password upon login.</p>'
                  Subject: 'A user password was reset due to security incident.'
                  To: '@body(\'Parse_JSON_-_HTTP_-_get_manager\')?[\'userPrincipalName\']'
                }
                host: {
                  connection: {
                    name: '@parameters(\'$connections\')[\'office365-1\'][\'connectionId\']'
                  }
                }
                method: 'post'
                path: '/v2/Mail'
              }
              runAfter: {
                'Parse_JSON_-_HTTP_-_get_manager': [
                  'Succeeded'
                ]
              }
              type: 'ApiConnection'
            }
          }
          else: {
            actions: {
              Condition: {
                actions: {
                  'Add_comment_to_incident_-_manager_not_available': {
                    inputs: {
                      body: {
                        incidentArmId: '@triggerBody()?[\'IncidentArmID\']'
                        message: '<p>User @{variables(\'AccountDetails\')} password was reset in AAD but the user doesn\'t have a manager.<br>\n<br>\nThe temporary password is: @{variables(\'Password\')}<br>\n<br>\nThe user will be required to reset this password upon login.</p>'
                      }
                      host: {
                        connection: {
                          name: '@parameters(\'$connections\')[\'microsoftsentinel\'][\'connectionId\']'
                        }
                      }
                      method: 'post'
                      path: '/Incidents/Comment'
                    }
                    type: 'ApiConnection'
                  }
                }
                else: {
                  actions: {}
                }
                expression: {
                  and: [
                    {
                      not: {
                        equals: [
                          '@triggerBody()?[\'IncidentArmID\']'
                          '@null'
                        ]
                      }
                    }
                  ]
                }
                type: 'If'
              }
            }
          }
          expression: {
            and: [
              {
                equals: [
                  '@outputs(\'HTTP_-_get_manager\')[\'statusCode\']'
                  200
                ]
              }
            ]
          }
          runAfter: {
            'HTTP_-_get_manager': [
              'Succeeded'
              'Failed'
            ]
          }
          type: 'If'
        }
        'HTTP_-_get_manager': {
          inputs: {
            authentication: {
              audience: 'https://graph.microsoft.com'
              type: 'ManagedServiceIdentity'
            }
            method: 'GET'
            uri: 'https://graph.microsoft.com/v1.0/users/@{variables(\'AccountDetails\')}/manager'
          }
          runAfter: {
            'HTTP_-_reset_a_password': [
              'Succeeded'
            ]
          }
          type: 'Http'
        }
        'HTTP_-_reset_a_password': {
          inputs: {
            authentication: {
              audience: 'https://graph.microsoft.com'
              type: 'ManagedServiceIdentity'
            }
            body: {
              passwordProfile: {
                forceChangePasswordNextSignIn: true
                forceChangePasswordNextSignInWithMfa: false
                password: '@{variables(\'Password\')}'
              }
            }
            method: 'PATCH'
            uri: 'https://graph.microsoft.com/v1.0/users/@{variables(\'AccountDetails\')}'
          }
          runAfter: {
            Initialize_variable_Account: [
              'Succeeded'
            ]
          }
          type: 'Http'
        }
        Initialize_variable: {
          inputs: {
            variables: [
              {
                name: 'Password'
                type: 'String'
                value: 'null'
              }
            ]
          }
          runAfter: {}
          type: 'InitializeVariable'
        }
        Initialize_variable_Account: {
          inputs: {
            variables: [
              {
                name: 'AccountDetails'
                type: 'string'
                value: '@{concat(triggerBody()?[\'Entity\']?[\'properties\']?[\'Name\'],\'@\',triggerBody()?[\'Entity\']?[\'properties\']?[\'UPNSuffix\'])}'
              }
            ]
          }
          runAfter: {
            'Set_variable_-_password': [
              'Succeeded'
            ]
          }
          type: 'InitializeVariable'
        }
        'Set_variable_-_password': {
          inputs: {
            name: 'Password'
            value: '@{substring(guid(), 0, 10)}'
          }
          runAfter: {
            Initialize_variable: [
              'Succeeded'
            ]
          }
          type: 'SetVariable'
        }
      }
      contentVersion: '1.0.0.0'
      parameters: {
        '$connections': {
          defaultValue: {}
          type: 'Object'
        }
      }
      triggers: {
        Microsoft_Sentinel_entity: {
          inputs: {
            body: {
              callback_url: '@{listCallbackUrl()}'
            }
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'microsoftsentinel\'][\'connectionId\']'
              }
            }
            path: '/entity/@{encodeURIComponent(\'Account\')}'
          }
          type: 'ApiConnectionWebhook'
        }
      }
    }
    parameters: {
      '$connections': {
        value: {
          microsoftsentinel: {
            connectionId: microsoftsentinel_Reset_EntraIDUserPassword_EntityTrigger.id
            connectionName: 'microsoftsentinel-Reset-EntraIDUserPassword-EntityTrigger'
            connectionProperties: {
              authentication: {
                type: 'ManagedServiceIdentity'
              }
            }
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
          }
          'office365-1': {
            connectionId: office365_1.id
            connectionName: 'office365-1'
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/office365'
          }
        }
      }
    }
    state: 'Enabled'
  }
  tags: {
    LogicAppsCategory: 'security'
    'hidden-SentinelTemplateName': 'Reset-AADUserPassword-EntityTrigger'
    'hidden-SentinelTemplateVersion': '1.1'
    'hidden-SentinelWorkspaceId': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/microsoft.OperationalInsights/Workspaces/law-itsec-sentinel'
  }
}

resource S1_Connect_Device 'Microsoft.Logic/workflows@2017-07-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'S1_Connect_Device'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        Get_secret: {
          inputs: {
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'keyvault\'][\'connectionId\']'
              }
            }
            method: 'get'
            path: '/secrets/@{encodeURIComponent(\'SentinelOneApiToken\')}/value'
          }
          runAfter: {}
          runtimeConfiguration: {
            secureData: {
              properties: [
                'inputs'
                'outputs'
              ]
            }
          }
          type: 'ApiConnection'
        }
        HTTP: {
          inputs: {
            body: {
              filter: {
                accountIds: [
                  '1200063463194950450'
                ]
                computerName: '@{triggerBody()?[\'Entity\']?[\'properties\']?[\'HostName\']}'
              }
            }
            headers: {
              Authorization: 'Bearer @{body(\'Get_secret\')?[\'value\']}'
              'Content-Type': 'application/json'
            }
            method: 'POST'
            uri: 'https://usea1-s1sy.sentinelone.net/web/api/v2.1/agents/actions/connect'
          }
          runAfter: {
            Get_secret: [
              'Succeeded'
            ]
          }
          runtimeConfiguration: {
            contentTransfer: {
              transferMode: 'Chunked'
            }
          }
          type: 'Http'
        }
      }
      contentVersion: '1.0.0.0'
      outputs: {}
      parameters: {
        '$connections': {
          defaultValue: {}
          type: 'Object'
        }
      }
      triggers: {
        Microsoft_Sentinel_entity: {
          inputs: {
            body: {
              callback_url: '@{listCallbackUrl()}'
            }
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'azuresentinel\'][\'connectionId\']'
              }
            }
            path: '/entity/@{encodeURIComponent(\'Host\')}'
          }
          type: 'ApiConnectionWebhook'
        }
      }
    }
    parameters: {
      '$connections': {
        value: {
          azuresentinel: {
            connectionId: azuresentinel_S1_Connect_Device.id
            connectionName: 'azuresentinel-S1_Connect_Device'
            connectionProperties: {
              authentication: {
                type: 'ManagedServiceIdentity'
              }
            }
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
          }
          keyvault: {
            connectionId: keyvault_1.id
            connectionName: 'keyvault-1'
            connectionProperties: {
              authentication: {
                type: 'ManagedServiceIdentity'
              }
            }
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/keyvault'
          }
        }
      }
    }
    state: 'Enabled'
  }
}

resource S1_Diconnect_Device 'Microsoft.Logic/workflows@2017-07-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'S1_Diconnect_Device'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        Get_secret: {
          inputs: {
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'keyvault\'][\'connectionId\']'
              }
            }
            method: 'get'
            path: '/secrets/@{encodeURIComponent(\'SentinelOneApiToken\')}/value'
          }
          runAfter: {}
          runtimeConfiguration: {
            secureData: {
              properties: [
                'inputs'
                'outputs'
              ]
            }
          }
          type: 'ApiConnection'
        }
        HTTP: {
          inputs: {
            body: {
              filter: {
                accountIds: [
                  '1200063463194950450'
                ]
                computerName: '@{triggerBody()?[\'Entity\']?[\'properties\']?[\'HostName\']}'
              }
            }
            headers: {
              Authorization: 'Bearer @{body(\'Get_secret\')?[\'value\']}'
              'Content-Type': 'application/json'
            }
            method: 'POST'
            uri: 'https://usea1-s1sy.sentinelone.net/web/api/v2.1/agents/actions/disconnect'
          }
          runAfter: {
            Get_secret: [
              'Succeeded'
            ]
          }
          runtimeConfiguration: {
            contentTransfer: {
              transferMode: 'Chunked'
            }
          }
          type: 'Http'
        }
      }
      contentVersion: '1.0.0.0'
      metadata: {
        notes: {}
      }
      outputs: {}
      parameters: {
        '$connections': {
          defaultValue: {}
          type: 'Object'
        }
      }
      triggers: {
        Microsoft_Sentinel_entity: {
          inputs: {
            body: {
              callback_url: '@{listCallbackUrl()}'
            }
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'azuresentinel\'][\'connectionId\']'
              }
            }
            path: '/entity/@{encodeURIComponent(\'Host\')}'
          }
          type: 'ApiConnectionWebhook'
        }
      }
    }
    parameters: {
      '$connections': {
        value: {
          azuresentinel: {
            connectionId: azuresentinel_S1_Diconnect_Device.id
            connectionName: 'azuresentinel-S1_Diconnect_Device'
            connectionProperties: {
              authentication: {
                type: 'ManagedServiceIdentity'
              }
            }
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
          }
          keyvault: {
            connectionId: keyvault_1.id
            connectionName: 'keyvault-1'
            connectionProperties: {
              authentication: {
                type: 'ManagedServiceIdentity'
              }
            }
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/keyvault'
          }
        }
      }
    }
    state: 'Enabled'
  }
}

resource Send_email_with_formatted_incident_report 'Microsoft.Logic/workflows@2017-07-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'Send-email-with-formatted-incident-report'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        Initialize_variables: {
          inputs: {
            variables: [
              {
                name: 'Sentinel Indident URL'
                type: 'string'
                value: '@{triggerBody()?[\'object\']?[\'properties\']?[\'incidentUrl\']}'
              }
              {
                name: 'Defender Incident URL'
                type: 'string'
                value: 'https://security.microsoft.com/incident2/@{triggerBody()?[\'object\']?[\'properties\']?[\'providerIncidentId\']}'
              }
            ]
          }
          runAfter: {}
          type: 'InitializeVariable'
        }
        'Send_an_email_(V2)': {
          inputs: {
            body: {
              Body: '<p class="editor-paragraph">@{triggerBody()?[\'object\']?[\'properties\']?[\'title\']}</p><p class="editor-paragraph">Severity: @{triggerBody()?[\'object\']?[\'properties\']?[\'severity\']}</p><p class="editor-paragraph">@{triggerBody()?[\'object\']?[\'properties\']?[\'description\']}</p><br><p><a href="@{variables(\'Sentinel Indident URL\')}">Sentinel Link</a></p><br><p><a href="@{variables(\'Defender Incident URL\')}">Defender Link</a></p>'
              Importance: 'Normal'
              Subject: '@triggerBody()?[\'object\']?[\'properties\']?[\'title\']'
              To: 'security@pike.com'
            }
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'office365-1\'][\'connectionId\']'
              }
            }
            method: 'post'
            path: '/v2/Mail'
          }
          runAfter: {
            Initialize_variables: [
              'Succeeded'
            ]
          }
          type: 'ApiConnection'
        }
      }
      contentVersion: '1.0.0.0'
      outputs: {}
      parameters: {
        '$connections': {
          defaultValue: {}
          type: 'Object'
        }
        'Company logo link': {
          defaultValue: 'https://azure.microsoft.com/svghandler/azure-sentinel'
          type: 'String'
        }
        'Report name': {
          defaultValue: 'PIKE'
          type: 'String'
        }
      }
      triggers: {
        Microsoft_Sentinel_incident: {
          inputs: {
            body: {
              callback_url: '@listCallbackUrl()'
            }
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'azuresentinel-2\'][\'connectionId\']'
              }
            }
            path: '/incident-creation'
          }
          type: 'ApiConnectionWebhook'
        }
      }
    }
    parameters: {
      '$connections': {
        value: {
          'azuresentinel-2': {
            connectionId: azuresentinel_5.id
            connectionName: 'azuresentinel-5'
            connectionProperties: {}
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
          }
          'office365-1': {
            connectionId: office365_6.id
            connectionName: 'office365-6'
            connectionProperties: {}
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/office365'
          }
        }
      }
    }
    state: 'Enabled'
  }
  tags: {
    'hidden-SentinelTemplateName': 'Send-email-with-formatted-incident-report'
    'hidden-SentinelTemplateVersion': '1.0'
  }
}

resource SendMail_PermittedVendor 'Microsoft.Logic/workflows@2017-07-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'SendMail_PermittedVendor'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        For_each: {
          actions: {
            For_each_1: {
              actions: {
                HTTP: {
                  inputs: {
                    authentication: {
                      audience: 'https://graph.microsoft.com'
                      type: 'ManagedServiceIdentity'
                    }
                    body: {
                      message: {
                        body: {
                          content: '<p>Dear @{first(body(\'Run_query_and_list_results\')?[\'value\'])?[\'username\']},</p><p>Thank you for reporting the suspected phishing email and for your continued vigilance!</p><p>SOC Team has analyzed the reported email from sender email address <strong>@{variables(\'Senderemail\')}</strong> with Subject: <strong>@{outputs(\'email_subject\')}</strong>, and below are our observations.</p><ul><li>Email header found to be clean.</li><li>Email attachment found to be non-suspicious.</li><li>Email URLs found to be non-suspicious.</li></ul><p>Additionally, our investigation confirmed that the sender\'s domain belongs to an authorized <strong>Pike vendor</strong>. Based on these findings, the email has been classified as <strong>benign</strong>, and no further action is required from the SOC team.</p><p>As a general best practice, we recommend the following:</p><ul><li>Ignore emails that are not relevant to your work.</li><li>Avoid clicking on links or downloading attachments from unknown or untrusted sources.</li><li>Continue to report any suspicious emails for verification.</li><li>If any external user is sending and spamming your mailbox, you can block that sender ID from your mailbox via the Proofpoint action. PFA screenshot:</li></ul><p><img src="https://storesocmailassets.blob.core.windows.net/email-images/mailbox_proofpoint_action.png" alt="Proofpoint block sender action" width="500" style="max-width:100%; height:auto; border:1px solid #ccc; border-radius:4px; display:block;"></p><p>Thank you once again for your proactive support in helping keep Pike secure.</p><p>Regards,<br>Pike SOC Team<br>socservices@pike.com</p>'
                          contentType: 'HTML'
                        }
                        subject: 'Pike-SOC|| Reporting Phishing - @{triggerBody()?[\'object\']?[\'properties\']?[\'incidentNumber\']}'
                        toRecipients: [
                          {
                            emailAddress: {
                              address: 'skadakol-ltimindtree@pike.com'
                            }
                          }
                        ]
                      }
                      saveToSentItems: 'true'
                    }
                    headers: {
                      'content-type': 'application/json'
                    }
                    method: 'POST'
                    uri: 'https://graph.microsoft.com/v1.0/users/socservices@pike.com/sendMail'
                  }
                  runtimeConfiguration: {
                    contentTransfer: {
                      transferMode: 'Chunked'
                    }
                  }
                  type: 'Http'
                }
              }
              foreach: '@body(\'Run_query_and_list_results\')?[\'value\']'
              runAfter: {
                Run_query_and_list_results: [
                  'Succeeded'
                ]
              }
              type: 'Foreach'
            }
            Recipient: {
              inputs: '@items(\'For_each\')'
              type: 'Compose'
            }
            Run_query_and_list_results: {
              inputs: {
                body: {
                  query: 'let emailid = "@{outputs(\'Recipient\')}";\nlet name = \ntoscalar(_GetWatchlist("intuneuserlist")\n| where SearchKey =~ emailid\n| project username\n| take 1\n);\nprint username = iff(isnotempty(name), name, emailid)'
                  timerange: 'Set in query'
                  timerangetype: 'Custom'
                }
                host: {
                  connection: {
                    name: '@parameters(\'$connections\')[\'azuremonitorlogs-1\'][\'connectionId\']'
                  }
                }
                method: 'post'
                path: '/queryDataV2'
                queries: {
                  resourcegroups: 'rg-itsec-sentinel'
                  resourcename: 'law-itsec-sentinel'
                  resourcetype: 'Log Analytics Workspace'
                  subscriptions: 'd6d77122-e24c-4324-872c-ef9856238764'
                }
              }
              runAfter: {
                Recipient: [
                  'Succeeded'
                ]
              }
              type: 'ApiConnection'
            }
          }
          foreach: '@variables(\'cleanedemaillist\')'
          runAfter: {
            Initialize_variables_1: [
              'Succeeded'
            ]
          }
          type: 'Foreach'
        }
        For_each_2: {
          actions: {
            Append_to_array_variable: {
              inputs: {
                name: 'emaillist'
                value: '@outputs(\'Compose\')'
              }
              runAfter: {
                Compose: [
                  'Succeeded'
                ]
              }
              type: 'AppendToArrayVariable'
            }
            Compose: {
              inputs: '@first(json(items(\'For_each_2\')?[\'properties\']?[\'additionalData\']?[\'Custom Details\'])?[\'ReporterMail\'])'
              type: 'Compose'
            }
            Sender: {
              inputs: '@first(json(items(\'For_each_2\')?[\'properties\']?[\'additionalData\']?[\'Custom Details\'])?[\'sender\'])'
              runAfter: {
                Append_to_array_variable: [
                  'Succeeded'
                ]
              }
              type: 'Compose'
            }
            Set_variable: {
              inputs: {
                name: 'Senderemail'
                value: '@replace(outputs(\'Sender\'),\'@\',\'&#8203;@&#8203;@\')'
              }
              runAfter: {
                Sender: [
                  'Succeeded'
                ]
              }
              type: 'SetVariable'
            }
            email_subject: {
              inputs: '@first(json(items(\'For_each_2\')?[\'properties\']?[\'additionalData\']?[\'Custom Details\'])?[\'email_subject\'])'
              runAfter: {
                Set_variable: [
                  'Succeeded'
                ]
              }
              type: 'Compose'
            }
          }
          foreach: '@triggerBody()?[\'object\']?[\'properties\']?[\'Alerts\']'
          runAfter: {
            Senderemail: [
              'Succeeded'
            ]
          }
          type: 'Foreach'
        }
        Initialize_variables: {
          inputs: {
            variables: [
              {
                name: 'emaillist'
                type: 'array'
                value: []
              }
            ]
          }
          runAfter: {}
          type: 'InitializeVariable'
        }
        Initialize_variables_1: {
          inputs: {
            variables: [
              {
                name: 'cleanedemaillist'
                type: 'array'
                value: '@union(variables(\'emaillist\'),variables(\'emaillist\'))'
              }
            ]
          }
          runAfter: {
            For_each_2: [
              'Succeeded'
            ]
          }
          type: 'InitializeVariable'
        }
        Senderemail: {
          inputs: {
            variables: [
              {
                name: 'Senderemail'
                type: 'string'
                value: '""'
              }
            ]
          }
          runAfter: {
            Initialize_variables: [
              'Succeeded'
            ]
          }
          type: 'InitializeVariable'
        }
      }
      contentVersion: '1.0.0.0'
      metadata: {
        notes: {}
      }
      outputs: {}
      parameters: {
        '$connections': {
          defaultValue: {}
          type: 'Object'
        }
      }
      triggers: {
        Microsoft_Sentinel_incident: {
          inputs: {
            body: {
              callback_url: '@listCallbackUrl()'
            }
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'azuresentinel\'][\'connectionId\']'
              }
            }
            path: '/incident-creation'
          }
          type: 'ApiConnectionWebhook'
        }
      }
    }
    parameters: {
      '$connections': {
        value: {
          'azuremonitorlogs-1': {
            connectionId: azuremonitorlogs_1.id
            connectionName: 'azuremonitorlogs-1'
            connectionProperties: {
              authentication: {
                type: 'ManagedServiceIdentity'
              }
            }
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuremonitorlogs'
          }
          azuresentinel: {
            connectionId: azuresentinel_8.id
            connectionName: 'azuresentinel-8'
            connectionProperties: {
              authentication: {
                type: 'ManagedServiceIdentity'
              }
            }
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
          }
        }
      }
    }
    state: 'Enabled'
  }
}

resource impervawafkym5oiptlc5ki_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: impervawafkym5oiptlc5ki_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    impervawafkym5oiptlc5ki
  ]
}

resource impervawafkym5oiptlc5ki_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: impervawafkym5oiptlc5ki_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    impervawafkym5oiptlc5ki
  ]
}

resource impervawafkym5oiptlc5ki_default_scm_releases 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: impervawafkym5oiptlc5ki_default
  name: 'scm-releases'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    impervawafkym5oiptlc5ki
  ]
}

resource pikeofsstorage19615_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeofsstorage19615_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeofsstorage19615
  ]
}

resource pikeofsstorage19615_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeofsstorage19615_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeofsstorage19615
  ]
}

resource pikeofsstorage19615_default_scm_releases 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeofsstorage19615_default
  name: 'scm-releases'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeofsstorage19615
  ]
}

resource ppointconn1kym5oiptlc5ki_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: ppointconn1kym5oiptlc5ki_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    ppointconn1kym5oiptlc5ki
  ]
}

resource ppointconn1kym5oiptlc5ki_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: ppointconn1kym5oiptlc5ki_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    ppointconn1kym5oiptlc5ki
  ]
}

resource ppointconn1kym5oiptlc5ki_default_scm_releases 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: ppointconn1kym5oiptlc5ki_default
  name: 'scm-releases'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    ppointconn1kym5oiptlc5ki
  ]
}

resource ppointconnkym5oiptlc5ki_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: ppointconnkym5oiptlc5ki_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    ppointconnkym5oiptlc5ki
  ]
}

resource ppointconnkym5oiptlc5ki_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: ppointconnkym5oiptlc5ki_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    ppointconnkym5oiptlc5ki
  ]
}

resource ppointconnkym5oiptlc5ki_default_scm_releases 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: ppointconnkym5oiptlc5ki_default
  name: 'scm-releases'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    ppointconnkym5oiptlc5ki
  ]
}

resource proofpointkym5oiptlc5ki_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: proofpointkym5oiptlc5ki_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    proofpointkym5oiptlc5ki
  ]
}

resource proofpointkym5oiptlc5ki_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: proofpointkym5oiptlc5ki_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    proofpointkym5oiptlc5ki
  ]
}

resource rgitsecsentinelb255_default_app_package_func_cisa_kev_862ce1c 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rgitsecsentinelb255_default
  name: 'app-package-func-cisa-kev-862ce1c'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rgitsecsentinelb255
  ]
}

resource rgitsecsentinelb255_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rgitsecsentinelb255_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rgitsecsentinelb255
  ]
}

resource rgitsecsentinelb255_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rgitsecsentinelb255_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rgitsecsentinelb255
  ]
}

resource safunctenablekym5oiptlc_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: safunctenablekym5oiptlc_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    safunctenablekym5oiptlc
  ]
}

resource safunctenablekym5oiptlc_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: safunctenablekym5oiptlc_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    safunctenablekym5oiptlc
  ]
}

resource safunctenablekym5oiptlc_default_funcitsectenabledataconnectorkym5oiptlc5ki_applease 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: safunctenablekym5oiptlc_default
  name: 'funcitsectenabledataconnectorkym5oiptlc5ki-applease'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    safunctenablekym5oiptlc
  ]
}

resource safunctenablekym5oiptlc_default_scm_releases 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: safunctenablekym5oiptlc_default
  name: 'scm-releases'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    safunctenablekym5oiptlc
  ]
}

resource sonekym5oiptlc5ki_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sonekym5oiptlc5ki_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sonekym5oiptlc5ki
  ]
}

resource sonekym5oiptlc5ki_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sonekym5oiptlc5ki_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sonekym5oiptlc5ki
  ]
}

resource sonekym5oiptlc5ki_default_scm_releases 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sonekym5oiptlc5ki_default
  name: 'scm-releases'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sonekym5oiptlc5ki
  ]
}

resource storesocmailassets_default_email_images 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: storesocmailassets_default
  name: 'email-images'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'Blob'
  }
  dependsOn: [
    storesocmailassets
  ]
}

resource stphishinganalyzer_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: stphishinganalyzer_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    stphishinganalyzer
  ]
}

resource stphishinganalyzer_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: stphishinganalyzer_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    stphishinganalyzer
  ]
}

resource stphishinganalyzer_default_scm_releases 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: stphishinganalyzer_default
  name: 'scm-releases'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    stphishinganalyzer
  ]
}

resource impervawafkym5oiptlc5ki_default_funcstatemarkershare 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_impervawafkym5oiptlc5ki_default
  name: 'funcstatemarkershare'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    impervawafkym5oiptlc5ki
  ]
}

resource impervawafkym5oiptlc5ki_default_impervawafkym5oiptlc5ki 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_impervawafkym5oiptlc5ki_default
  name: 'impervawafkym5oiptlc5ki'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 5120
  }
  dependsOn: [
    impervawafkym5oiptlc5ki
  ]
}

resource pikeofsstorage19615_default_pikeofsusercreationa06d88bab067 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_pikeofsstorage19615_default
  name: 'pikeofsusercreationa06d88bab067'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    pikeofsstorage19615
  ]
}

resource ppointconn1kym5oiptlc5ki_default_ppointconn1kym5oiptlc5ki 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_ppointconn1kym5oiptlc5ki_default
  name: 'ppointconn1kym5oiptlc5ki'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 5120
  }
  dependsOn: [
    ppointconn1kym5oiptlc5ki
  ]
}

resource ppointconnkym5oiptlc5ki_default_ppointconnkym5oiptlc5ki 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_ppointconnkym5oiptlc5ki_default
  name: 'ppointconnkym5oiptlc5ki'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 5120
  }
  dependsOn: [
    ppointconnkym5oiptlc5ki
  ]
}

resource proofpointkym5oiptlc5ki_default_proofpointkym5oiptlc5ki 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_proofpointkym5oiptlc5ki_default
  name: 'proofpointkym5oiptlc5ki'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 5120
  }
  dependsOn: [
    proofpointkym5oiptlc5ki
  ]
}

resource safunctenablekym5oiptlc_default_safunctenablekym5oiptlc 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_safunctenablekym5oiptlc_default
  name: 'safunctenablekym5oiptlc'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 5120
  }
  dependsOn: [
    safunctenablekym5oiptlc
  ]
}

resource sonekym5oiptlc5ki_default_funcstatemarkershare 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_sonekym5oiptlc5ki_default
  name: 'funcstatemarkershare'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    sonekym5oiptlc5ki
  ]
}

resource sonekym5oiptlc5ki_default_sonekym5oiptlc5ki 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_sonekym5oiptlc5ki_default
  name: 'sonekym5oiptlc5ki'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 5120
  }
  dependsOn: [
    sonekym5oiptlc5ki
  ]
}

resource safunctenablekym5oiptlc_default_funcitsectenabledataconnectorkym5oiptlc5ki_control_00 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'safunctenablekym5oiptlc/default/funcitsectenabledataconnectorkym5oiptlc5ki-control-00'
  properties: {
    metadata: {}
  }
  dependsOn: [
    safunctenablekym5oiptlc
  ]
}

resource safunctenablekym5oiptlc_default_funcitsectenabledataconnectorkym5oiptlc5ki_control_01 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'safunctenablekym5oiptlc/default/funcitsectenabledataconnectorkym5oiptlc5ki-control-01'
  properties: {
    metadata: {}
  }
  dependsOn: [
    safunctenablekym5oiptlc
  ]
}

resource safunctenablekym5oiptlc_default_funcitsectenabledataconnectorkym5oiptlc5ki_control_02 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'safunctenablekym5oiptlc/default/funcitsectenabledataconnectorkym5oiptlc5ki-control-02'
  properties: {
    metadata: {}
  }
  dependsOn: [
    safunctenablekym5oiptlc
  ]
}

resource safunctenablekym5oiptlc_default_funcitsectenabledataconnectorkym5oiptlc5ki_control_03 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'safunctenablekym5oiptlc/default/funcitsectenabledataconnectorkym5oiptlc5ki-control-03'
  properties: {
    metadata: {}
  }
  dependsOn: [
    safunctenablekym5oiptlc
  ]
}

resource safunctenablekym5oiptlc_default_funcitsectenabledataconnectorkym5oiptlc5ki_workitems 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'safunctenablekym5oiptlc/default/funcitsectenabledataconnectorkym5oiptlc5ki-workitems'
  properties: {
    metadata: {}
  }
  dependsOn: [
    safunctenablekym5oiptlc
  ]
}

resource impervawafkym5oiptlc5ki_default_AzureFunctionsDiagnosticEvents202511 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'impervawafkym5oiptlc5ki/default/AzureFunctionsDiagnosticEvents202511'
  properties: {}
  dependsOn: [
    impervawafkym5oiptlc5ki
  ]
}

resource ppointconn1kym5oiptlc5ki_default_AzureFunctionsDiagnosticEvents202505 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'ppointconn1kym5oiptlc5ki/default/AzureFunctionsDiagnosticEvents202505'
  properties: {}
  dependsOn: [
    ppointconn1kym5oiptlc5ki
  ]
}

resource ppointconnkym5oiptlc5ki_default_AzureFunctionsDiagnosticEvents202505 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'ppointconnkym5oiptlc5ki/default/AzureFunctionsDiagnosticEvents202505'
  properties: {}
  dependsOn: [
    ppointconnkym5oiptlc5ki
  ]
}

resource proofpointkym5oiptlc5ki_default_AzureFunctionsDiagnosticEvents202505 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'proofpointkym5oiptlc5ki/default/AzureFunctionsDiagnosticEvents202505'
  properties: {}
  dependsOn: [
    proofpointkym5oiptlc5ki
  ]
}

resource safunctenablekym5oiptlc_default_AzureFunctionsDiagnosticEvents202602 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safunctenablekym5oiptlc/default/AzureFunctionsDiagnosticEvents202602'
  properties: {}
  dependsOn: [
    safunctenablekym5oiptlc
  ]
}

resource safunctenablekym5oiptlc_default_funcitsectenabledataconnectorkym5oiptlc5kiHistory 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safunctenablekym5oiptlc/default/funcitsectenabledataconnectorkym5oiptlc5kiHistory'
  properties: {}
  dependsOn: [
    safunctenablekym5oiptlc
  ]
}

resource safunctenablekym5oiptlc_default_funcitsectenabledataconnectorkym5oiptlc5kiInstances 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safunctenablekym5oiptlc/default/funcitsectenabledataconnectorkym5oiptlc5kiInstances'
  properties: {}
  dependsOn: [
    safunctenablekym5oiptlc
  ]
}

resource safunctenablekym5oiptlc_default_funcitsectenabledataconnectorkym5oiptlc5kiPartitions 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safunctenablekym5oiptlc/default/funcitsectenabledataconnectorkym5oiptlc5kiPartitions'
  properties: {}
  dependsOn: [
    safunctenablekym5oiptlc
  ]
}

resource safunctenablekym5oiptlc_default_TenableAssetExportTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safunctenablekym5oiptlc/default/TenableAssetExportTable'
  properties: {}
  dependsOn: [
    safunctenablekym5oiptlc
  ]
}

resource safunctenablekym5oiptlc_default_TenableComplianceExportTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safunctenablekym5oiptlc/default/TenableComplianceExportTable'
  properties: {}
  dependsOn: [
    safunctenablekym5oiptlc
  ]
}

resource safunctenablekym5oiptlc_default_TenableExportCheckpointTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safunctenablekym5oiptlc/default/TenableExportCheckpointTable'
  properties: {}
  dependsOn: [
    safunctenablekym5oiptlc
  ]
}

resource safunctenablekym5oiptlc_default_TenableExportStatsTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safunctenablekym5oiptlc/default/TenableExportStatsTable'
  properties: {}
  dependsOn: [
    safunctenablekym5oiptlc
  ]
}

resource safunctenablekym5oiptlc_default_TenableVulnExportTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safunctenablekym5oiptlc/default/TenableVulnExportTable'
  properties: {}
  dependsOn: [
    safunctenablekym5oiptlc
  ]
}

resource safunctenablekym5oiptlc_default_TenableWASAssetExportTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safunctenablekym5oiptlc/default/TenableWASAssetExportTable'
  properties: {}
  dependsOn: [
    safunctenablekym5oiptlc
  ]
}

resource safunctenablekym5oiptlc_default_TenableWASVulnExportTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safunctenablekym5oiptlc/default/TenableWASVulnExportTable'
  properties: {}
  dependsOn: [
    safunctenablekym5oiptlc
  ]
}

resource sonekym5oiptlc5ki_default_AzureFunctionsDiagnosticEvents202505 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sonekym5oiptlc5ki/default/AzureFunctionsDiagnosticEvents202505'
  properties: {}
  dependsOn: [
    sonekym5oiptlc5ki
  ]
}

resource Microsoft_Web_sites_fn_phishing_analyzer 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'functionapp,linux'
  location: 'East US'
  name: 'fn-phishing-analyzer'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: '79D7B94045C657157337420D47321D9F423469AE2BD19326F1AA0F4C610A8366'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    functionAppConfig: {
      deployment: {
        storage: {
          authentication: {
            storageAccountConnectionStringName: 'AzureWebJobsStorage'
            type: 'StorageAccountConnectionString'
          }
          type: 'blobContainer'
          value: 'https://stphishinganalyzer.blob.core.windows.net/azure-webjobs-hosts'
        }
      }
      runtime: {
        name: 'python'
        version: '3.11'
      }
      scaleAndConcurrency: {
        instanceMemoryMB: 2048
        maximumInstanceCount: 10
      }
    }
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'fn-phishing-analyzer.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'fn-phishing-analyzer.scm.azurewebsites.net'
        sslState: 'Disabled'
      }
    ]
    hostNamesDisabled: false
    httpsOnly: false
    hyperV: false
    ipMode: 'IPv4'
    isXenon: false
    keyVaultReferenceIdentity: 'SystemAssigned'
    outboundVnetRouting: {
      allTraffic: false
      applicationTraffic: false
      backupRestoreTraffic: false
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: true
    scmSiteAlsoStopped: false
    serverFarmId: fn_phishing_analyzer_flex_plan.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 100
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/microsoft.insights/components/fn-phishing-analyzer-insights'
  }
  dependsOn: [
    stphishinganalyzer
  ]
}

resource Microsoft_Web_sites_func_cisa_kev 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'functionapp,linux'
  location: 'East US'
  name: 'func-cisa-kev'
  properties: {
    autoGeneratedDomainNameLabelScope: 'TenantReuse'
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: '79D7B94045C657157337420D47321D9F423469AE2BD19326F1AA0F4C610A8366'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    functionAppConfig: {
      deployment: {
        storage: {
          authentication: {
            storageAccountConnectionStringName: 'DEPLOYMENT_STORAGE_CONNECTION_STRING'
            type: 'StorageAccountConnectionString'
          }
          type: 'blobContainer'
          value: 'https://rgitsecsentinelb255.blob.core.windows.net/app-package-func-cisa-kev-862ce1c'
        }
      }
      runtime: {
        name: 'python'
        version: '3.14'
      }
      scaleAndConcurrency: {
        instanceMemoryMB: 2048
        maximumInstanceCount: 100
      }
    }
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'func-cisa-kev-asbjdmfth7a4abc3.eastus-01.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'func-cisa-kev-asbjdmfth7a4abc3.scm.eastus-01.azurewebsites.net'
        sslState: 'Disabled'
      }
    ]
    hostNamesDisabled: false
    httpsOnly: true
    hyperV: false
    ipMode: 'IPv4'
    isXenon: false
    keyVaultReferenceIdentity: 'SystemAssigned'
    outboundVnetRouting: {
      allTraffic: false
      applicationTraffic: false
      backupRestoreTraffic: false
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: true
    scmSiteAlsoStopped: false
    serverFarmId: ASP_rgitsecsentinel_9874.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 100
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-sentinel/providers/microsoft.insights/components/func-cisa-kev'
  }
  dependsOn: [
    rgitsecsentinelb255
  ]
}

resource create_jira_incidents 'Microsoft.Logic/workflows@2017-07-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'create_jira_incidents'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        Condition: {
          actions: {
            'Get_incident-copy': {
              inputs: {
                body: {
                  incidentArmId: '@triggerBody()?[\'object\']?[\'id\']'
                }
                host: {
                  connection: {
                    name: '@parameters(\'$connections\')[\'azuresentinel-1\'][\'connectionId\']'
                  }
                }
                method: 'post'
                path: '/Incidents'
              }
              type: 'ApiConnection'
            }
            Run_query_and_list_results_V2: {
              inputs: {
                body: {
                  query: '_GetWatchlist(\'intuneuserlist\')\n| where SearchKey has \n| project username'
                  timerangetype: '2'
                }
                host: {
                  connection: {
                    name: '@parameters(\'$connections\')[\'azuremonitorlogs\'][\'connectionId\']'
                  }
                }
                method: 'post'
                path: '/queryDataV2'
                queries: {
                  resourcegroups: 'rg-itsec-sentinel'
                  resourcename: 'law-itsec-sentinel'
                  resourcetype: 'Log Analytics Workspace'
                  subscriptions: 'd6d77122-e24c-4324-872c-ef9856238764'
                }
              }
              runAfter: {
                'Get_incident-copy': [
                  'Succeeded'
                ]
              }
              type: 'ApiConnection'
            }
            'Send_an_email_(V2)-copy': {
              inputs: {
                body: {
                  Body: '<p class="editor-paragraph">Dear <br>Thank you for reporting the suspected phishing email and for your continued vigilance!!!<br>SOC Team has analyzed reported email from sender email address and with Subject : and below are observations.<br><br>Email header found to be clean.<br>Email attachment found to be non-suspicious.<br>Email URLs found to be non-suspicious<br><br>Additionally, our investigation confirmed that the sender’s domain belongs to an authorized Pike vendor. Based on these findings, the email has been classified as benign, and no further action is required from the SOC team.<br>As a general best practice, we recommend the following:<br>Ignore emails that are not relevant to your work.<br>Avoid clicking on links or downloading attachments from unknown or untrusted sources<br>Continue to report any suspicious emails for verification<br>If any external user sending and spamming your mailbox, you can block that sender ID from your mailbox from proof point action. PFA screenshot:<br><br>Thank you once again for your proactive support in helping keep Pike secure.<br><br>Regards<br>Pike SOC Team<br>socservices@pike.com</p>'
                  Importance: 'Normal'
                  Subject: 'Pike-SOC|| Reporting Phishing- @{body(\'Get_incident-copy\')?[\'properties\']?[\'incidentNumber\']}'
                  To: 'skadakol-ltimindtree@pike.com'
                }
                host: {
                  connection: {
                    name: '@parameters(\'$connections\')[\'office365\'][\'connectionId\']'
                  }
                }
                method: 'post'
                path: '/v2/Mail'
              }
              runAfter: {
                Run_query_and_list_results_V2: [
                  'Succeeded'
                ]
              }
              type: 'ApiConnection'
            }
          }
          else: {
            actions: {
              Get_incident: {
                inputs: {
                  body: {
                    incidentArmId: '@triggerBody()?[\'object\']?[\'id\']'
                  }
                  host: {
                    connection: {
                      name: '@parameters(\'$connections\')[\'azuresentinel-1\'][\'connectionId\']'
                    }
                  }
                  method: 'post'
                  path: '/Incidents'
                }
                type: 'ApiConnection'
              }
              'Send_an_email_(V2)': {
                inputs: {
                  body: {
                    Body: '<p class="editor-paragraph">This is generic ticket details for testing purpose.</p><br><p class="editor-paragraph">Incident URL: @{body(\'Get_incident\')?[\'properties\']?[\'incidentUrl\']}</p><br><p class="editor-paragraph">sender_address - actionable item to block<br>recipient_address<br>sender domain<br>email_subject<br><br>Sender ip address - actionable item to block<br>urls -actionable item to block - subjective to reputation<br>attachments- actionable item to block-subjective to reputation</p>'
                    Importance: 'Normal'
                    Subject: '@concat(body(\'Get_incident\')?[\'properties\']?[\'incidentNumber\'],\':\', body(\'Get_incident\')?[\'properties\']?[\'title\'])'
                    To: 'skadakol-ltimindtree@pike.com'
                  }
                  host: {
                    connection: {
                      name: '@parameters(\'$connections\')[\'office365\'][\'connectionId\']'
                    }
                  }
                  method: 'post'
                  path: '/v2/Mail'
                }
                runAfter: {
                  Get_incident: [
                    'Succeeded'
                  ]
                }
                type: 'ApiConnection'
              }
            }
          }
          expression: {
            and: [
              {
                equals: [
                  1
                  1
                ]
              }
            ]
          }
          runAfter: {}
          type: 'If'
        }
      }
      contentVersion: '1.0.0.0'
      outputs: {}
      parameters: {
        '$connections': {
          defaultValue: {}
          type: 'Object'
        }
      }
      triggers: {
        Microsoft_Sentinel_incident: {
          inputs: {
            body: {
              callback_url: '@listCallbackUrl()'
            }
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'azuresentinel-1\'][\'connectionId\']'
              }
            }
            path: '/incident-creation'
          }
          type: 'ApiConnectionWebhook'
        }
      }
    }
    parameters: {
      '$connections': {
        value: {
          azuremonitorlogs: {
            connectionId: azuremonitorlogs.id
            connectionName: 'azuremonitorlogs'
            connectionProperties: {}
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuremonitorlogs'
          }
          'azuresentinel-1': {
            connectionId: azuresentinel_8.id
            connectionName: 'azuresentinel-8'
            connectionProperties: {
              authentication: {
                type: 'ManagedServiceIdentity'
              }
            }
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/azuresentinel'
          }
          office365: {
            connectionId: office365_6.id
            connectionName: 'office365-6'
            connectionProperties: {}
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/eastus/managedApis/office365'
          }
        }
      }
    }
    state: 'Enabled'
  }
}
