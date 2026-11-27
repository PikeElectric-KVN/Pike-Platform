// workloads/microsoft-azure-enterprise/prod/PikeUATTeam/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'PikeUATTeam' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (16); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   16  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (784 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   4  app-artifact: functions are deployed by the app's own pipeline. Covers deployment slots too -- a slot has its own functions child, and the export writes read-only fields on it
//   26  app-insights-default: default smart-detection rules
//   698  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand
//   4  secret: secrets never belong in code; values are managed outside Git
//   13  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource piketeamuat 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'piketeamuat'
  properties: {
    Application_Type: 'web'
    Flow_Type: 'Redfield'
    IngestionMode: 'LogAnalytics'
    Request_Source: 'IbizaAIExtension'
    RetentionInDays: 90
    WorkspaceResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/ai_piketeamuat_4a2fbf23-5d1a-4349-a791-674359884146_managed/providers/Microsoft.OperationalInsights/workspaces/managed-piketeamuat-ws'
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
  tags: {
    'hidden-link:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PikeUATTeam/providers/Microsoft.Web/sites/PikeTeamUAT': 'Resource'
  }
}

resource piketeamwebutilityV2uat 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus2'
  name: 'piketeamwebutilityV2uat'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'Disabled'
    Request_Source: 'IbizaWebAppExtensionCreate'
    RetentionInDays: 90
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource piketeamkvuat 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus2'
  name: 'piketeamkvuat'
  properties: {
    accessPolicies: [
      {
        objectId: 'c61ee526-20f9-4b0b-a368-ae0e31722769'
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
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: '6790ff34-f708-43a8-82c9-bb618ea8f1b5'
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
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: '48efeeea-5033-469b-809d-017f9e6feb7d'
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
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: '9120a0fc-dfb9-4751-b3b7-a61969cc5ee3'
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
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: 'ca127a65-1fc2-4d6b-a470-21c6a4dc4f8d'
        permissions: {
          certificates: []
          keys: []
          secrets: [
            'Get'
            'List'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: 'e14de74d-0720-4d95-a72e-403dfd7b707f'
        permissions: {
          certificates: []
          keys: []
          secrets: [
            'Get'
            'List'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
    ]
    enablePurgeProtection: true
    enableRbacAuthorization: false
    enableSoftDelete: true
    enabledForDeployment: false
    enabledForDiskEncryption: false
    enabledForTemplateDeployment: false
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    sku: {
      family: 'A'
      name: 'standard'
    }
    softDeleteRetentionInDays: 90
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://piketeamkvuat.vault.azure.net/'
  }
  tags: {
    application: 'Team'
  }
}

resource teamuat 'microsoft.operationalinsights/workspaces@2025-07-01' = {
  location: 'eastus2'
  name: 'teamuat'
  properties: {
    features: {
      enableLogAccessUsingOnlyResourcePermissions: true
      legacy: 0
      searchVersion: 1
    }
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
    retentionInDays: 7
    sku: {
      name: 'free'
    }
    workspaceCapping: {
      dailyQuotaGb: json('0.5')
    }
  }
}

resource piketeamasdwuat 'Microsoft.Sql/servers@2025-02-01-preview' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'v12.0'
  location: 'eastus2'
  name: 'piketeamasdwuat'
  properties: {
    administratorLogin: 'PikeTeamSQLUAT'
    administrators: {
      administratorType: 'ActiveDirectory'
      login: 'Level 3 Admins'
      principalType: 'Group'
      sid: '43d06644-53b4-4dba-ae65-6efdf8e82694'
      tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    }
    minimalTlsVersion: '1.2'
    publicNetworkAccess: 'Enabled'
    restrictOutboundNetworkAccess: 'Disabled'
    retentionDays: 7
    version: '12.0'
  }
  tags: {
    application: 'Team'
  }
}

resource Microsoft_Sql_servers_piketeamuat 'Microsoft.Sql/servers@2025-02-01-preview' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'v12.0'
  location: 'eastus'
  name: 'piketeamuat'
  properties: {
    administratorLogin: 'PikeTeamSQLUAT'
    minimalTlsVersion: '1.2'
    publicNetworkAccess: 'Enabled'
    restrictOutboundNetworkAccess: 'Disabled'
    retentionDays: 7
    version: '12.0'
  }
}

resource a28a96a7c7d7c438b87b1f4b 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus2'
  name: 'a28a96a7c7d7c438b87b1f4b'
  properties: {
    allowBlobPublicAccess: true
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
    supportsHttpsTrafficOnly: false
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
  tags: {
    application: 'Team'
  }
}

resource piketeamblobstorageuat 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus2'
  name: 'piketeamblobstorageuat'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: true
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
  tags: {
    application: 'Team'
  }
}

resource piketeamuatblobstorage 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus2'
  name: 'piketeamuatblobstorage'
  properties: {
    allowBlobPublicAccess: true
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
    supportsHttpsTrafficOnly: false
  }
  sku: {
    name: 'Standard_RAGRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_piketeamwebutilityv2uat 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus2'
  name: 'piketeamwebutilityv2uat'
  properties: {
    allowBlobPublicAccess: true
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

resource piketeamzonarabsuat 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus2'
  name: 'piketeamzonarabsuat'
  properties: {
    allowBlobPublicAccess: true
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
    name: 'Standard_RAGRS'
    tier: 'Standard'
  }
}

resource sqlva7cyv6sds25syg 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus2'
  name: 'sqlva7cyv6sds25syg'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: true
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

resource sqlvagpv33h3j5ksh2 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'sqlvagpv33h3j5ksh2'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: true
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
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/providers/Microsoft.Web/locations/eastus/managedApis/office365'
      name: 'office365'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2025-09-22T19:17:25.0252621Z'
    createdTime: '2018-08-20T22:55:09.8825589Z'
    customParameterValues: {}
    displayName: 'PikeTeamELTUAT@pike.com'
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
        requestUri: 'https://management.azure.com:443/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PikeUATTeam/providers/Microsoft.Web/connections/office365/extensions/proxy/testconnection?api-version=2016-06-01'
      }
    ]
  }
  tags: {
    application: 'Team'
  }
}

resource office365_1 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus2'
  name: 'office365-1'
  properties: {
    api: {
      brandColor: '#0078D4'
      description: 'Microsoft Office 365 is a cloud-based service that is designed to help meet your organization\'s needs for robust security, reliability, and user productivity.'
      displayName: 'Office 365 Outlook'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/office365/icon.png'
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/providers/Microsoft.Web/locations/eastus2/managedApis/office365'
      name: 'office365'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2025-09-22T19:17:28.295068Z'
    createdTime: '2018-08-21T13:59:09.0293629Z'
    customParameterValues: {}
    displayName: 'PikeTeamELTUAT@pike.com'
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
        requestUri: 'https://management.azure.com:443/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PikeUATTeam/providers/Microsoft.Web/connections/office365-1/extensions/proxy/testconnection?api-version=2016-06-01'
      }
    ]
  }
  tags: {
    application: 'Team'
  }
}

resource ASP_PikeUATTeam_8607 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US 2'
  name: 'ASP-PikeUATTeam-8607'
  properties: {
    asyncScalingEnabled: false
    elasticScaleEnabled: false
    hyperV: false
    isSpot: false
    isXenon: false
    maximumElasticWorkerCount: 0
    perSiteScaling: false
    reserved: false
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
  tags: {
    application: 'Team'
  }
}

resource Microsoft_Web_serverfarms_PikeTeamUAT 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US 2'
  name: 'PikeTeamUAT'
  properties: {
    asyncScalingEnabled: false
    elasticScaleEnabled: false
    hyperV: false
    isSpot: false
    isXenon: false
    maximumElasticWorkerCount: 0
    perSiteScaling: false
    reserved: false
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

resource failure_anomalies_piketeamuat 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - piketeamuat'
  properties: {
    actionGroups: {
      groupIds: [
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourcegroups/pike-applicationinsights/providers/microsoft.insights/actiongroups/migration_ag1'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourcegroups/pike-applicationinsights/providers/microsoft.insights/actiongroups/migration_ag2'
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      piketeamuat.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
  tags: {
    'hidden-link:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourcegroups/PikeUATTeam/providers/microsoft.insights/components/piketeamuat': 'Resource'
  }
}

resource failure_anomalies_piketeamwebutilityv2uat 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - piketeamwebutilityv2uat'
  properties: {
    actionGroups: {
      groupIds: [
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourcegroups/luisbasicbot/providers/microsoft.insights/actiongroups/application%20insights%20smart%20detection'
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      piketeamwebutilityV2uat.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource Sendmail 'Microsoft.Logic/workflows@2017-07-01' = {
  location: 'eastus2'
  name: 'Sendmail'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        Send_an_email: {
          inputs: {
            body: {
              Body: '@triggerBody()?[\'message\']'
              Subject: '@triggerBody()?[\'Subject\']'
              To: '@triggerBody()?[\'receiver\']'
            }
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'office365\'][\'connectionId\']'
              }
            }
            method: 'post'
            path: '/Mail'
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
        manual: {
          inputs: {
            schema: {
              properties: {
                Subject: {
                  type: 'string'
                }
                dataFactoryName: {
                  type: 'string'
                }
                message: {
                  type: 'string'
                }
                receiver: {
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
          office365: {
            connectionId: office365_1.id
            connectionName: 'office365-1'
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/providers/Microsoft.Web/locations/eastus2/managedApis/office365'
          }
        }
      }
    }
    state: 'Enabled'
  }
}

resource SecurityCenterFree_teamuat 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US 2'
  name: 'SecurityCenterFree(teamuat)'
  plan: {
    name: 'SecurityCenterFree(teamuat)'
    product: 'OMSGallery/SecurityCenterFree'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: []
    workspaceResourceId: teamuat.id
  }
}

resource piketeamasdwuat_ActiveDirectory 'Microsoft.Sql/servers/administrators@2025-02-01-preview' = {
  parent: piketeamasdwuat
  name: 'ActiveDirectory'
  properties: {
    administratorType: 'ActiveDirectory'
    login: 'Level 3 Admins'
    sid: '43d06644-53b4-4dba-ae65-6efdf8e82694'
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
}

resource piketeamasdwuat_Default 'Microsoft.Sql/servers/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: piketeamasdwuat
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource piketeamuat_Default 'Microsoft.Sql/servers/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: Microsoft_Sql_servers_piketeamuat
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource piketeamasdwuat_CreateIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: piketeamasdwuat
  name: 'CreateIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource piketeamasdwuat_DbParameterization 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: piketeamasdwuat
  name: 'DbParameterization'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource piketeamasdwuat_DefragmentIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: piketeamasdwuat
  name: 'DefragmentIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource piketeamasdwuat_DropIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: piketeamasdwuat
  name: 'DropIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource piketeamasdwuat_ForceLastGoodPlan 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: piketeamasdwuat
  name: 'ForceLastGoodPlan'
  properties: {
    autoExecuteValue: 'Enabled'
  }
}

resource piketeamuat_CreateIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: Microsoft_Sql_servers_piketeamuat
  name: 'CreateIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource piketeamuat_DbParameterization 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: Microsoft_Sql_servers_piketeamuat
  name: 'DbParameterization'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource piketeamuat_DefragmentIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: Microsoft_Sql_servers_piketeamuat
  name: 'DefragmentIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource piketeamuat_DropIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: Microsoft_Sql_servers_piketeamuat
  name: 'DropIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource piketeamuat_ForceLastGoodPlan 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: Microsoft_Sql_servers_piketeamuat
  name: 'ForceLastGoodPlan'
  properties: {
    autoExecuteValue: 'Enabled'
  }
}

resource Microsoft_Sql_servers_auditingPolicies_piketeamasdwuat_Default 'Microsoft.Sql/servers/auditingPolicies@2014-04-01' = {
  parent: piketeamasdwuat
  location: 'East US 2'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
}

resource Microsoft_Sql_servers_auditingPolicies_piketeamuat_Default 'Microsoft.Sql/servers/auditingPolicies@2014-04-01' = {
  parent: Microsoft_Sql_servers_piketeamuat
  location: 'East US'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
}

resource Microsoft_Sql_servers_auditingSettings_piketeamuat_Default 'Microsoft.Sql/servers/auditingSettings@2025-02-01-preview' = {
  parent: Microsoft_Sql_servers_piketeamuat
  name: 'default'
  properties: {
    auditActionsAndGroups: []
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    isStorageSecondaryKeyInUse: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
}

resource Microsoft_Sql_servers_azureADOnlyAuthentications_piketeamasdwuat_Default 'Microsoft.Sql/servers/azureADOnlyAuthentications@2025-02-01-preview' = {
  parent: piketeamasdwuat
  name: 'Default'
  properties: {
    azureADOnlyAuthentication: false
  }
}

resource Microsoft_Sql_servers_connectionPolicies_piketeamasdwuat_default 'Microsoft.Sql/servers/connectionPolicies@2025-02-01-preview' = {
  parent: piketeamasdwuat
  location: 'eastus2'
  name: 'default'
  properties: {
    connectionType: 'Default'
  }
}

resource Microsoft_Sql_servers_connectionPolicies_piketeamuat_default 'Microsoft.Sql/servers/connectionPolicies@2025-02-01-preview' = {
  parent: Microsoft_Sql_servers_piketeamuat
  location: 'eastus'
  name: 'default'
  properties: {
    connectionType: 'Default'
  }
}

resource piketeamasdwuat_piketeamasdwbiz 'Microsoft.Sql/servers/databases@2025-02-01-preview' = {
  parent: piketeamasdwuat
  kind: 'v12.0,user,datawarehouse,gen2'
  location: 'eastus2'
  name: 'piketeamasdwbiz_'
  properties: {
    availabilityZone: 'NoPreference'
    catalogCollation: 'SQL_Latin1_General_CP1_CI_AS'
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
    maintenanceConfigurationId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/providers/Microsoft.Maintenance/publicMaintenanceConfigurations/SQL_Default'
    maxSizeBytes: 263882790666240
    readScale: 'Disabled'
    requestedBackupStorageRedundancy: 'Geo'
  }
  sku: {
    capacity: 13500
    name: 'DW1500c'
    tier: 'DataWarehouse'
  }
}

resource piketeamasdwuat_piketeamasdwUAT 'Microsoft.Sql/servers/databases@2025-02-01-preview' = {
  parent: piketeamasdwuat
  kind: 'v12.0,user,datawarehouse,gen2'
  location: 'eastus2'
  name: 'piketeamasdwUAT'
  properties: {
    availabilityZone: 'NoPreference'
    catalogCollation: 'SQL_Latin1_General_CP1_CI_AS'
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
    maintenanceConfigurationId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/providers/Microsoft.Maintenance/publicMaintenanceConfigurations/SQL_Default'
    maxSizeBytes: 263882790666240
    readScale: 'Disabled'
    requestedBackupStorageRedundancy: 'Geo'
  }
  sku: {
    capacity: 900
    name: 'DW100c'
    tier: 'DataWarehouse'
  }
}

resource piketeamuat_piketeam_uat 'Microsoft.Sql/servers/databases@2025-02-01-preview' = {
  parent: Microsoft_Sql_servers_piketeamuat
  kind: 'v12.0,user'
  location: 'eastus'
  name: 'piketeam_uat'
  properties: {
    availabilityZone: 'NoPreference'
    catalogCollation: 'SQL_Latin1_General_CP1_CI_AS'
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
    maintenanceConfigurationId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/providers/Microsoft.Maintenance/publicMaintenanceConfigurations/SQL_Default'
    maxSizeBytes: 268435456000
    readScale: 'Disabled'
    requestedBackupStorageRedundancy: 'Geo'
    zoneRedundant: false
  }
  sku: {
    capacity: 10
    name: 'S0'
    tier: 'Standard'
  }
  tags: {
    application: 'Team'
  }
}

resource piketeamuat_piketeamasdwbiz2 'Microsoft.Sql/servers/databases@2025-02-01-preview' = {
  parent: Microsoft_Sql_servers_piketeamuat
  kind: 'v12.0,user,datawarehouse,gen2'
  location: 'eastus'
  name: 'piketeamasdwbiz2'
  properties: {
    availabilityZone: 'NoPreference'
    catalogCollation: 'SQL_Latin1_General_CP1_CI_AS'
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
    maintenanceConfigurationId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/providers/Microsoft.Maintenance/publicMaintenanceConfigurations/SQL_Default'
    maxSizeBytes: 263882790666240
    readScale: 'Disabled'
    requestedBackupStorageRedundancy: 'Geo'
  }
  sku: {
    capacity: 3600
    name: 'DW400c'
    tier: 'DataWarehouse'
  }
}

resource piketeamasdwuat_master_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  name: 'piketeamasdwuat/master/Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    piketeamasdwuat
  ]
}

resource piketeamuat_master_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  name: 'piketeamuat/master/Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_piketeamasdwuat_master_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  location: 'East US 2'
  name: 'piketeamasdwuat/master/Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    piketeamasdwuat
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_piketeamuat_master_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  location: 'East US'
  name: 'piketeamuat/master/Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_piketeamasdwuat_master_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  name: 'piketeamasdwuat/master/Default'
  properties: {
    auditActionsAndGroups: []
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    isStorageSecondaryKeyInUse: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    piketeamasdwuat
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_piketeamuat_master_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  name: 'piketeamuat/master/Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_piketeamasdwuat_master_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  name: 'piketeamasdwuat/master/Default'
  properties: {
    auditActionsAndGroups: []
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    isStorageSecondaryKeyInUse: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    piketeamasdwuat
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_piketeamuat_master_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  name: 'piketeamuat/master/Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_piketeamasdwuat_master_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  name: 'piketeamasdwuat/master/Default'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    piketeamasdwuat
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_piketeamuat_master_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  name: 'piketeamuat/master/Default'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource piketeamasdwuat_master_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  name: 'piketeamasdwuat/master/Current'
  properties: {}
  dependsOn: [
    piketeamasdwuat
  ]
}

resource piketeamuat_master_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  name: 'piketeamuat/master/Current'
  properties: {}
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_piketeamasdwuat_master_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  name: 'piketeamasdwuat/master/Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    piketeamasdwuat
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_piketeamuat_master_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  name: 'piketeamuat/master/Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_piketeamasdwuat_master_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  name: 'piketeamasdwuat/master/Current'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    piketeamasdwuat
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_piketeamuat_master_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  name: 'piketeamuat/master/Current'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_piketeamasdwuat_master_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  name: 'piketeamasdwuat/master/Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    piketeamasdwuat
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_piketeamuat_master_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  name: 'piketeamuat/master/Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource Microsoft_Sql_servers_devOpsAuditingSettings_piketeamasdwuat_Default 'Microsoft.Sql/servers/devOpsAuditingSettings@2025-02-01-preview' = {
  parent: piketeamasdwuat
  name: 'Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
}

resource Microsoft_Sql_servers_devOpsAuditingSettings_piketeamuat_Default 'Microsoft.Sql/servers/devOpsAuditingSettings@2025-02-01-preview' = {
  parent: Microsoft_Sql_servers_piketeamuat
  name: 'Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
}

resource piketeamasdwuat_current 'Microsoft.Sql/servers/encryptionProtector@2025-02-01-preview' = {
  parent: piketeamasdwuat
  kind: 'servicemanaged'
  name: 'current'
  properties: {
    autoRotationEnabled: false
    serverKeyName: 'ServiceManaged'
    serverKeyType: 'ServiceManaged'
  }
}

resource piketeamuat_current 'Microsoft.Sql/servers/encryptionProtector@2025-02-01-preview' = {
  parent: Microsoft_Sql_servers_piketeamuat
  kind: 'servicemanaged'
  name: 'current'
  properties: {
    autoRotationEnabled: false
    serverKeyName: 'ServiceManaged'
    serverKeyType: 'ServiceManaged'
  }
}

resource Microsoft_Sql_servers_extendedAuditingSettings_piketeamuat_Default 'Microsoft.Sql/servers/extendedAuditingSettings@2025-02-01-preview' = {
  parent: Microsoft_Sql_servers_piketeamuat
  name: 'default'
  properties: {
    auditActionsAndGroups: []
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    isStorageSecondaryKeyInUse: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
}

resource piketeamasdwuat_AllowAllWindowsAzureIps 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: piketeamasdwuat
  name: 'AllowAllWindowsAzureIps'
  properties: {
    endIpAddress: '0.0.0.0'
    startIpAddress: '0.0.0.0'
  }
}

resource piketeamasdwuat_UAT 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: piketeamasdwuat
  name: 'UAT'
  properties: {
    endIpAddress: '255.255.255.255'
    startIpAddress: '0.0.0.0'
  }
}

resource piketeamuat_AllowAllWindowsAzureIps 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: Microsoft_Sql_servers_piketeamuat
  name: 'AllowAllWindowsAzureIps'
  properties: {
    endIpAddress: '0.0.0.0'
    startIpAddress: '0.0.0.0'
  }
}

resource piketeamuat_ClientIPAddress_2018_08_28_01_20_48 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: Microsoft_Sql_servers_piketeamuat
  name: 'ClientIPAddress_2018-08-28_01:20:48'
  properties: {
    endIpAddress: '40.69.230.4'
    startIpAddress: '40.69.230.4'
  }
}

resource piketeamuat_ClientIPAddress_2019_02_28_02_10_55 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: Microsoft_Sql_servers_piketeamuat
  name: 'ClientIPAddress_2019-02-28_02:10:55'
  properties: {
    endIpAddress: '128.136.69.60'
    startIpAddress: '128.136.69.60'
  }
}

resource piketeamasdwuat_ServiceManaged 'Microsoft.Sql/servers/keys@2025-02-01-preview' = {
  parent: piketeamasdwuat
  kind: 'servicemanaged'
  name: 'ServiceManaged'
  properties: {
    serverKeyType: 'ServiceManaged'
  }
}

resource piketeamuat_ServiceManaged 'Microsoft.Sql/servers/keys@2025-02-01-preview' = {
  parent: Microsoft_Sql_servers_piketeamuat
  kind: 'servicemanaged'
  name: 'ServiceManaged'
  properties: {
    serverKeyType: 'ServiceManaged'
  }
}

resource Microsoft_Sql_servers_securityAlertPolicies_piketeamasdwuat_Default 'Microsoft.Sql/servers/securityAlertPolicies@2025-02-01-preview' = {
  parent: piketeamasdwuat
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: true
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
}

resource Microsoft_Sql_servers_securityAlertPolicies_piketeamuat_Default 'Microsoft.Sql/servers/securityAlertPolicies@2025-02-01-preview' = {
  parent: Microsoft_Sql_servers_piketeamuat
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
}

resource Microsoft_Sql_servers_sqlVulnerabilityAssessments_piketeamasdwuat_Default 'Microsoft.Sql/servers/sqlVulnerabilityAssessments@2025-02-01-preview' = {
  parent: piketeamasdwuat
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource Microsoft_Sql_servers_sqlVulnerabilityAssessments_piketeamuat_Default 'Microsoft.Sql/servers/sqlVulnerabilityAssessments@2025-02-01-preview' = {
  parent: Microsoft_Sql_servers_piketeamuat
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource Microsoft_Sql_servers_vulnerabilityAssessments_piketeamasdwuat_Default 'Microsoft.Sql/servers/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: piketeamasdwuat
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
    storageContainerPath: null
  }
}

resource Microsoft_Sql_servers_vulnerabilityAssessments_piketeamuat_Default 'Microsoft.Sql/servers/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: Microsoft_Sql_servers_piketeamuat
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
    storageContainerPath: null
  }
}

resource a28a96a7c7d7c438b87b1f4b_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: a28a96a7c7d7c438b87b1f4b
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      enabled: false
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource piketeamblobstorageuat_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: piketeamblobstorageuat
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

resource piketeamuatblobstorage_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: piketeamuatblobstorage
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      days: 7
      enabled: true
    }
  }
  sku: {
    name: 'Standard_RAGRS'
    tier: 'Standard'
  }
}

resource piketeamwebutilityv2uat_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_piketeamwebutilityv2uat
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      enabled: false
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource piketeamzonarabsuat_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: piketeamzonarabsuat
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      days: 7
      enabled: true
    }
  }
  sku: {
    name: 'Standard_RAGRS'
    tier: 'Standard'
  }
}

resource sqlva7cyv6sds25syg_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: sqlva7cyv6sds25syg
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

resource sqlvagpv33h3j5ksh2_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: sqlvagpv33h3j5ksh2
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

resource Microsoft_Storage_storageAccounts_fileServices_a28a96a7c7d7c438b87b1f4b_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: a28a96a7c7d7c438b87b1f4b
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_piketeamblobstorageuat_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: piketeamblobstorageuat
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_piketeamuatblobstorage_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: piketeamuatblobstorage
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
  }
  sku: {
    name: 'Standard_RAGRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_piketeamwebutilityv2uat_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_piketeamwebutilityv2uat
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_piketeamzonarabsuat_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: piketeamzonarabsuat
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
  }
  sku: {
    name: 'Standard_RAGRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_sqlva7cyv6sds25syg_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sqlva7cyv6sds25syg
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_sqlvagpv33h3j5ksh2_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sqlvagpv33h3j5ksh2
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_tableServices_piketeamuatblobstorage_default 'Microsoft.Storage/storageAccounts/tableServices@2026-04-01' = {
  parent: piketeamuatblobstorage
  name: 'default'
  properties: {
    cors: {
      corsRules: [
        {
          allowedHeaders: [
            '*'
          ]
          allowedMethods: [
            'GET'
          ]
          allowedOrigins: [
            'https://sql2.ext.azure.com'
          ]
          exposedHeaders: [
            '*'
          ]
          maxAgeInSeconds: 0
        }
      ]
    }
  }
}

resource Microsoft_Web_sites_PikeTeamUAT 'Microsoft.Web/sites@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US 2'
  name: 'PikeTeamUAT'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: 'CE6E3171CF895029701B30D8A1D260EEF430B1DC4C90F4766DFF785D6DE1BCBC'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'piketeamuat.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'piketeamuat.scm.azurewebsites.net'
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
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: false
    scmSiteAlsoStopped: false
    serverFarmId: Microsoft_Web_serverfarms_PikeTeamUAT.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 0
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=9c678c25-582b-4de8-a7fa-6ee5b3c5f935;IngestionEndpoint=https://eastus-0.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=4a2fbf23-5d1a-4349-a791-674359884146'
    'hidden-link: /app-insights-instrumentation-key': '9c678c25-582b-4de8-a7fa-6ee5b3c5f935'
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PikeUATTeam/providers/microsoft.insights/components/piketeamuat'
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PikeUATTeam/providers/Microsoft.Web/serverfarms/PikeTeamUAT': 'empty'
  }
}

resource Microsoft_Web_sites_piketeamwebutilityV2uat 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'functionapp'
  location: 'East US 2'
  name: 'piketeamwebutilityV2uat'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: 'CE6E3171CF895029701B30D8A1D260EEF430B1DC4C90F4766DFF785D6DE1BCBC'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'piketeamwebutilityv2uat.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'piketeamwebutilityv2uat.scm.azurewebsites.net'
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
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: false
    scmSiteAlsoStopped: false
    serverFarmId: ASP_PikeUATTeam_8607.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 0
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PikeUATTeam/providers/microsoft.insights/components/piketeamwebutilityV2uat'
  }
}

resource PikeTeamUAT_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_PikeTeamUAT
  location: 'East US 2'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=9c678c25-582b-4de8-a7fa-6ee5b3c5f935;IngestionEndpoint=https://eastus-0.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=4a2fbf23-5d1a-4349-a791-674359884146'
    'hidden-link: /app-insights-instrumentation-key': '9c678c25-582b-4de8-a7fa-6ee5b3c5f935'
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PikeUATTeam/providers/microsoft.insights/components/piketeamuat'
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PikeUATTeam/providers/Microsoft.Web/serverfarms/PikeTeamUAT': 'empty'
  }
}

resource PikeTeamUAT_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_PikeTeamUAT
  location: 'East US 2'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=9c678c25-582b-4de8-a7fa-6ee5b3c5f935;IngestionEndpoint=https://eastus-0.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=4a2fbf23-5d1a-4349-a791-674359884146'
    'hidden-link: /app-insights-instrumentation-key': '9c678c25-582b-4de8-a7fa-6ee5b3c5f935'
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PikeUATTeam/providers/microsoft.insights/components/piketeamuat'
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PikeUATTeam/providers/Microsoft.Web/serverfarms/PikeTeamUAT': 'empty'
  }
}

resource piketeamwebutilityV2uat_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_piketeamwebutilityV2uat
  location: 'East US 2'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PikeUATTeam/providers/microsoft.insights/components/piketeamwebutilityV2uat'
  }
}

resource piketeamwebutilityV2uat_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_piketeamwebutilityV2uat
  location: 'East US 2'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PikeUATTeam/providers/microsoft.insights/components/piketeamwebutilityV2uat'
  }
}

resource PikeTeamUAT_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_PikeTeamUAT
  location: 'East US 2'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: false
    autoHealEnabled: false
    azureStorageAccounts: {}
    cors: {
      allowedOrigins: [
        'https://functions.azure.com'
        'https://functions-staging.azure.com'
        'https://functions-next.azure.com'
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
    ftpsState: 'AllAllowed'
    functionAppScaleLimit: 0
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
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publishingUsername: '$PikeTeamUAT'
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
    scmMinTlsVersion: '1.0'
    scmType: 'None'
    use32BitWorkerProcess: true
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
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=9c678c25-582b-4de8-a7fa-6ee5b3c5f935;IngestionEndpoint=https://eastus-0.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=4a2fbf23-5d1a-4349-a791-674359884146'
    'hidden-link: /app-insights-instrumentation-key': '9c678c25-582b-4de8-a7fa-6ee5b3c5f935'
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PikeUATTeam/providers/microsoft.insights/components/piketeamuat'
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PikeUATTeam/providers/Microsoft.Web/serverfarms/PikeTeamUAT': 'empty'
  }
}

resource piketeamwebutilityV2uat_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_piketeamwebutilityV2uat
  location: 'East US 2'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: false
    autoHealEnabled: false
    azureStorageAccounts: {}
    cors: {
      allowedOrigins: [
        'https://functions.azure.com'
        'https://functions-staging.azure.com'
        'https://functions-next.azure.com'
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
    ftpsState: 'AllAllowed'
    functionAppScaleLimit: 0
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
    managedServiceIdentityId: 35315
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publishingUsername: '$piketeamwebutilityV2uat'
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
    scmMinTlsVersion: '1.0'
    scmType: 'None'
    use32BitWorkerProcess: true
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
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PikeUATTeam/providers/microsoft.insights/components/piketeamwebutilityV2uat'
  }
}

resource PikeTeamUAT_piketeamuat_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_PikeTeamUAT
  location: 'East US 2'
  name: 'piketeamuat.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'PikeTeamUAT'
  }
}

resource piketeamwebutilityV2uat_piketeamwebutilityv2uat_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_piketeamwebutilityV2uat
  location: 'East US 2'
  name: 'piketeamwebutilityv2uat.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'piketeamwebutilityV2uat'
  }
}

resource Microsoft_Sql_servers_auditingSettings_piketeamasdwuat_Default 'Microsoft.Sql/servers/auditingSettings@2025-02-01-preview' = {
  parent: piketeamasdwuat
  name: 'default'
  properties: {
    auditActionsAndGroups: [
      'SUCCESSFUL_DATABASE_AUTHENTICATION_GROUP'
      'FAILED_DATABASE_AUTHENTICATION_GROUP'
      'BATCH_COMPLETED_GROUP'
    ]
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    isStorageSecondaryKeyInUse: false
    retentionDays: 60
    state: 'Enabled'
    storageAccountSubscriptionId: 'b0581a21-6e46-4017-b0f1-3530d11b35b3'
    storageEndpoint: 'https://piketeamuatblobstorage.blob.core.windows.net/'
  }
  dependsOn: [
    piketeamuatblobstorage
  ]
}

resource piketeamasdwuat_piketeamasdwbiz_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: piketeamasdwuat_piketeamasdwbiz
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    piketeamasdwuat
  ]
}

resource piketeamasdwuat_piketeamasdwUAT_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: piketeamasdwuat_piketeamasdwUAT
  name: 'Default'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    piketeamasdwuat
  ]
}

resource piketeamuat_piketeam_uat_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: piketeamuat_piketeam_uat
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource piketeamuat_piketeamasdwbiz2_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: piketeamuat_piketeamasdwbiz2
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_piketeamasdwuat_piketeamasdwbiz_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  parent: piketeamasdwuat_piketeamasdwbiz
  location: 'East US 2'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    piketeamasdwuat
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_piketeamasdwuat_piketeamasdwUAT_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  parent: piketeamasdwuat_piketeamasdwUAT
  location: 'East US 2'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    piketeamasdwuat
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_piketeamuat_piketeam_uat_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  parent: piketeamuat_piketeam_uat
  location: 'East US'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_piketeamuat_piketeamasdwbiz2_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  parent: piketeamuat_piketeamasdwbiz2
  location: 'East US'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_piketeamasdwuat_piketeamasdwbiz_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  parent: piketeamasdwuat_piketeamasdwbiz
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    piketeamasdwuat
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_piketeamasdwuat_piketeamasdwUAT_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  parent: piketeamasdwuat_piketeamasdwUAT
  name: 'default'
  properties: {
    auditActionsAndGroups: []
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    isStorageSecondaryKeyInUse: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    piketeamasdwuat
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_piketeamuat_piketeam_uat_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  parent: piketeamuat_piketeam_uat
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_piketeamuat_piketeamasdwbiz2_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  parent: piketeamuat_piketeamasdwbiz2
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource Microsoft_Sql_servers_databases_backupLongTermRetentionPolicies_piketeamuat_piketeam_uat_default 'Microsoft.Sql/servers/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: piketeamuat_piketeam_uat
  name: 'default'
  properties: {
    monthlyRetention: 'PT0S'
    timeBasedImmutability: 'Disabled'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource Microsoft_Sql_servers_databases_backupShortTermRetentionPolicies_piketeamuat_piketeam_uat_default 'Microsoft.Sql/servers/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: piketeamuat_piketeam_uat
  name: 'default'
  properties: {
    diffBackupIntervalInHours: 24
    retentionDays: 35
  }
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_piketeamasdwuat_piketeamasdwbiz_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  parent: piketeamasdwuat_piketeamasdwbiz
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    piketeamasdwuat
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_piketeamasdwuat_piketeamasdwUAT_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  parent: piketeamasdwuat_piketeamasdwUAT
  name: 'default'
  properties: {
    auditActionsAndGroups: []
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    isStorageSecondaryKeyInUse: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    piketeamasdwuat
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_piketeamuat_piketeam_uat_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  parent: piketeamuat_piketeam_uat
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_piketeamuat_piketeamasdwbiz2_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  parent: piketeamuat_piketeamasdwbiz2
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_piketeamasdwuat_piketeamasdwbiz_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  parent: piketeamasdwuat_piketeamasdwbiz
  name: 'Default'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    piketeamasdwuat
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_piketeamasdwuat_piketeamasdwUAT_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  parent: piketeamasdwuat_piketeamasdwUAT
  name: 'Default'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    piketeamasdwuat
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_piketeamuat_piketeam_uat_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  parent: piketeamuat_piketeam_uat
  name: 'Default'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_piketeamuat_piketeamasdwbiz2_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  parent: piketeamuat_piketeamasdwbiz2
  name: 'Default'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource piketeamasdwuat_piketeamasdwbiz_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: piketeamasdwuat_piketeamasdwbiz
  name: 'Current'
  properties: {}
  dependsOn: [
    piketeamasdwuat
  ]
}

resource piketeamasdwuat_piketeamasdwUAT_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: piketeamasdwuat_piketeamasdwUAT
  name: 'Current'
  properties: {}
  dependsOn: [
    piketeamasdwuat
  ]
}

resource piketeamuat_piketeam_uat_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: piketeamuat_piketeam_uat
  name: 'Current'
  properties: {}
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource piketeamuat_piketeamasdwbiz2_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: piketeamuat_piketeamasdwbiz2
  name: 'Current'
  properties: {}
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_piketeamasdwuat_piketeamasdwbiz_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: piketeamasdwuat_piketeamasdwbiz
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    piketeamasdwuat
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_piketeamuat_piketeam_uat_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: piketeamuat_piketeam_uat
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_piketeamuat_piketeamasdwbiz2_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: piketeamuat_piketeamasdwbiz2
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_piketeamasdwuat_piketeamasdwbiz_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: piketeamasdwuat_piketeamasdwbiz
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    piketeamasdwuat
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_piketeamasdwuat_piketeamasdwUAT_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: piketeamasdwuat_piketeamasdwUAT
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    piketeamasdwuat
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_piketeamuat_piketeam_uat_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: piketeamuat_piketeam_uat
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_piketeamuat_piketeamasdwbiz2_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: piketeamuat_piketeamasdwbiz2
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_piketeamasdwuat_piketeamasdwbiz_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: piketeamasdwuat_piketeamasdwbiz
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    piketeamasdwuat
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_piketeamasdwuat_piketeamasdwUAT_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: piketeamasdwuat_piketeamasdwUAT
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    piketeamasdwuat
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_piketeamuat_piketeam_uat_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: piketeamuat_piketeam_uat
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_piketeamuat_piketeamasdwbiz2_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: piketeamuat_piketeamasdwbiz2
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    Microsoft_Sql_servers_piketeamuat
  ]
}

resource Microsoft_Sql_servers_extendedAuditingSettings_piketeamasdwuat_Default 'Microsoft.Sql/servers/extendedAuditingSettings@2025-02-01-preview' = {
  parent: piketeamasdwuat
  name: 'default'
  properties: {
    auditActionsAndGroups: [
      'SUCCESSFUL_DATABASE_AUTHENTICATION_GROUP'
      'FAILED_DATABASE_AUTHENTICATION_GROUP'
      'BATCH_COMPLETED_GROUP'
    ]
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    isStorageSecondaryKeyInUse: false
    retentionDays: 60
    state: 'Enabled'
    storageAccountSubscriptionId: 'b0581a21-6e46-4017-b0f1-3530d11b35b3'
    storageEndpoint: 'https://piketeamuatblobstorage.blob.core.windows.net/'
  }
  dependsOn: [
    piketeamuatblobstorage
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: a28a96a7c7d7c438b87b1f4b_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: a28a96a7c7d7c438b87b1f4b_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_dcvhdinsight_2018_08_30t21_16_04_426z 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: a28a96a7c7d7c438b87b1f4b_default
  name: 'dcvhdinsight-2018-08-30t21-16-04-426z'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource piketeamblobstorageuat_default_piketeamwebserviceutility 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeamblobstorageuat_default
  name: 'piketeamwebserviceutility'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    piketeamblobstorageuat
  ]
}

resource piketeamuatblobstorage_default_sqldbauditlogs 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeamuatblobstorage_default
  name: 'sqldbauditlogs'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    piketeamuatblobstorage
  ]
}

resource piketeamuatblobstorage_default_sqldbtdlogs 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeamuatblobstorage_default
  name: 'sqldbtdlogs'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    piketeamuatblobstorage
  ]
}

resource piketeamuatblobstorage_default_weathercsv 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeamuatblobstorage_default
  name: 'weathercsv'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    piketeamuatblobstorage
  ]
}

resource piketeamuatblobstorage_default_zonarmileage 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeamuatblobstorage_default
  name: 'zonarmileage'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    piketeamuatblobstorage
  ]
}

resource piketeamuatblobstorage_default_zonarpathcsv 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeamuatblobstorage_default
  name: 'zonarpathcsv'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    piketeamuatblobstorage
  ]
}

resource piketeamuatblobstorage_default_zonarpto 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeamuatblobstorage_default
  name: 'zonarpto'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    piketeamuatblobstorage
  ]
}

resource piketeamwebutilityv2uat_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeamwebutilityv2uat_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    Microsoft_Storage_storageAccounts_piketeamwebutilityv2uat
  ]
}

resource piketeamwebutilityv2uat_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeamwebutilityv2uat_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    Microsoft_Storage_storageAccounts_piketeamwebutilityv2uat
  ]
}

resource piketeamzonarabsuat_default_weathercsv 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeamzonarabsuat_default
  name: 'weathercsv'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'Container'
  }
  dependsOn: [
    piketeamzonarabsuat
  ]
}

resource piketeamzonarabsuat_default_zonarmileage 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeamzonarabsuat_default
  name: 'zonarmileage'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'Container'
  }
  dependsOn: [
    piketeamzonarabsuat
  ]
}

resource piketeamzonarabsuat_default_zonarpathcsv 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeamzonarabsuat_default
  name: 'zonarpathcsv'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'Container'
  }
  dependsOn: [
    piketeamzonarabsuat
  ]
}

resource piketeamzonarabsuat_default_zonarpto 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeamzonarabsuat_default
  name: 'zonarpto'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'Container'
  }
  dependsOn: [
    piketeamzonarabsuat
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_piketeamuat 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_a28a96a7c7d7c438b87b1f4b_default
  name: 'piketeamuat'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource piketeamwebutilityv2uat_default_piketeamwebutilityv2uatbbb8 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_piketeamwebutilityv2uat_default
  name: 'piketeamwebutilityv2uatbbb8'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    Microsoft_Storage_storageAccounts_piketeamwebutilityv2uat
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs201809 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs201809'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs201810 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs201810'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs201811 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs201811'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs201812 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs201812'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs201901 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs201901'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs201902 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs201902'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs201903 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs201903'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs201904 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs201904'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs201905 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs201905'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs201906 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs201906'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs201907 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs201907'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs201908 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs201908'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs201909 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs201909'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs201910 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs201910'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs201911 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs201911'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs201912 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs201912'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202001 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202001'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202002 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202002'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202003 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202003'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202004 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202004'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202005 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202005'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202006 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202006'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202007 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202007'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202008 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202008'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202009 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202009'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202010 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202010'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202011 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202011'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202012 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202012'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202101 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202101'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202102 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202102'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202103 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202103'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202104 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202104'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202105 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202105'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202106 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202106'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202107 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202107'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202108 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202108'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202109 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202109'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202110 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202110'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202111 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202111'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202112 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202112'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202201 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202201'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202202 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202202'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202203 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202203'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202204 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202204'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202205 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202205'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202206 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202206'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202207 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202207'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202208 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202208'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202209 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202209'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202210 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202210'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202211 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202211'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202212 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202212'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202301 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202301'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202302 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202302'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202303 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202303'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202304 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202304'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202305 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202305'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202306 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202306'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202307 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202307'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202308 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202308'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202309 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202309'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202310 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202310'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202311 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202311'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202312 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202312'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202401 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202401'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202402 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202402'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202403 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202403'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202404 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202404'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202405 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202405'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202406 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202406'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202407 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202407'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202408 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202408'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202409 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202409'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202410 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202410'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202411 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202411'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202412 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202412'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202501 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202501'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202502 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202502'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202503 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202503'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202504 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202504'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202505 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202505'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202506 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202506'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202507 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202507'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202508 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202508'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202509 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202509'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202510 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202510'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202511 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202511'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202512 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202512'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202601 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202601'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202602 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202602'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202603 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202603'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202604 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202604'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202605 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202605'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202606 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202606'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202607 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202607'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202608 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202608'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202609 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202609'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogs202610 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogs202610'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource a28a96a7c7d7c438b87b1f4b_default_AzureWebJobsHostLogscommon 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'a28a96a7c7d7c438b87b1f4b/default/AzureWebJobsHostLogscommon'
  properties: {}
  dependsOn: [
    a28a96a7c7d7c438b87b1f4b
  ]
}

resource piketeamuatblobstorage_default_SQLDBAuditLogsPiketeamasdwuatPiketeamasdwuat20181110 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_tableServices_piketeamuatblobstorage_default
  name: 'SQLDBAuditLogsPiketeamasdwuatPiketeamasdwuat20181110'
  properties: {}
  dependsOn: [
    piketeamuatblobstorage
  ]
}

resource piketeamuatblobstorage_default_SQLDBAuditLogsPiketeamasdwuatPiketeamasdwuat20181120 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_tableServices_piketeamuatblobstorage_default
  name: 'SQLDBAuditLogsPiketeamasdwuatPiketeamasdwuat20181120'
  properties: {}
  dependsOn: [
    piketeamuatblobstorage
  ]
}

resource piketeamuatblobstorage_default_SQLDBAuditLogsPiketeamasdwuatPiketeamasdwuat20181130 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_tableServices_piketeamuatblobstorage_default
  name: 'SQLDBAuditLogsPiketeamasdwuatPiketeamasdwuat20181130'
  properties: {}
  dependsOn: [
    piketeamuatblobstorage
  ]
}

resource piketeamuatblobstorage_default_SQLDBAuditLogsPiketeamasdwuatPiketeamasdwuat20181210 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_tableServices_piketeamuatblobstorage_default
  name: 'SQLDBAuditLogsPiketeamasdwuatPiketeamasdwuat20181210'
  properties: {}
  dependsOn: [
    piketeamuatblobstorage
  ]
}

resource piketeamuatblobstorage_default_SQLDBAuditLogsPiketeamasdwuatPiketeamasdwuat20181220 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_tableServices_piketeamuatblobstorage_default
  name: 'SQLDBAuditLogsPiketeamasdwuatPiketeamasdwuat20181220'
  properties: {}
  dependsOn: [
    piketeamuatblobstorage
  ]
}

resource piketeamuatblobstorage_default_SQLDBAuditLogsPiketeamasdwuatPiketeamasdwuat20181230 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_tableServices_piketeamuatblobstorage_default
  name: 'SQLDBAuditLogsPiketeamasdwuatPiketeamasdwuat20181230'
  properties: {}
  dependsOn: [
    piketeamuatblobstorage
  ]
}

resource piketeamuatblobstorage_default_SQLDBAuditLogsPiketeamasdwuatPiketeamasdwuat20190109 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_tableServices_piketeamuatblobstorage_default
  name: 'SQLDBAuditLogsPiketeamasdwuatPiketeamasdwuat20190109'
  properties: {}
  dependsOn: [
    piketeamuatblobstorage
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_piketeamasdwuat_piketeamasdwUAT_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: piketeamasdwuat_piketeamasdwUAT
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      'alerts@pike.com'
    ]
    retentionDays: 60
    state: 'Enabled'
    storageEndpoint: 'https://piketeamuatblobstorage.blob.core.windows.net/'
  }
  dependsOn: [
    piketeamasdwuat
    piketeamuatblobstorage
  ]
}
