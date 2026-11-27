// workloads/edw/nonprod/rg-edw-nonprod-fc/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-edw-nonprod-fc' (f8220797-80f4-49f2-8d85-092193eee049), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (160 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   1  inline-duplicate: also declared inline in its parent; the inline form is kept
//   159  secret: secrets never belong in code; values are managed outside Git

resource fcuedwnonprod 'Microsoft.Fabric/capacities@2023-11-01' = {
  location: 'North Central US'
  name: 'fcuedwnonprod'
  properties: {
    administration: {
      members: [
        'NKothakapu@pike.com'
        'SKatta-adm@pike.com'
        'CKimbrell-adm@pike.com'
      ]
    }
  }
  sku: {
    name: 'F128'
    tier: 'Fabric'
  }
  tags: {
    'used by': 'edw team'
  }
}

resource kv_fc_edw_dev 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'kv-fc-edw-dev'
  properties: {
    accessPolicies: []
    enableRbacAuthorization: true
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
    vaultUri: 'https://kv-fc-edw-dev.vault.azure.net/'
  }
  tags: {
    'used by': 'edw team'
  }
}

resource kv_fc_edw_qa 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'kv-fc-edw-qa'
  properties: {
    accessPolicies: []
    enableRbacAuthorization: true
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
    vaultUri: 'https://kv-fc-edw-qa.vault.azure.net/'
  }
  tags: {
    usedBy: 'edw team'
  }
}

resource kv_fc_edw_uat 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'kv-fc-edw-uat'
  properties: {
    accessPolicies: []
    enableRbacAuthorization: true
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
    vaultUri: 'https://kv-fc-edw-uat.vault.azure.net/'
  }
}

resource vNet_Fabric_EDW_Dev 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'vNet-Fabric-EDW-Dev'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.0.0.0/16'
      ]
    }
    enableDdosProtection: false
    encryption: {
      enabled: false
      enforcement: 'AllowUnencrypted'
    }
    privateEndpointVNetPolicies: 'Disabled'
    subnets: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-Fabric-EDW-Dev', 'default')
        name: 'default'
        properties: {
          addressPrefixes: [
            '10.0.0.0/24'
          ]
          defaultOutboundAccess: false
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','vNet-Fabric-EDW-Dev','default')}/delegations/Microsoft.PowerPlatform/vnetaccesslinks'
              name: 'Microsoft.PowerPlatform/vnetaccesslinks'
              properties: {
                serviceName: 'Microsoft.PowerPlatform/vnetaccesslinks'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
    ]
    virtualNetworkPeerings: []
  }
  tags: {
    'used by': 'edw team'
  }
}

resource teams 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'teams'
  properties: {
    api: {
      description: 'Microsoft Teams enables you to get all your content, tools and conversations in the team workspace with Microsoft 365.'
      displayName: 'Microsoft Teams'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1829/1.0.1829.5052/teams/icon.png'
      id: '/subscriptions/f8220797-80f4-49f2-8d85-092193eee049/providers/Microsoft.Web/locations/eastus/managedApis/teams'
      name: 'teams'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-06-19T16:04:49.4877918Z'
    createdTime: '2026-06-19T16:04:49.4877918Z'
    customParameterValues: {}
    displayName: 'Microsoft Teams'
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
        requestUri: 'https://management.azure.com:443/subscriptions/f8220797-80f4-49f2-8d85-092193eee049/resourceGroups/rg-edw-nonprod-fc/providers/Microsoft.Web/connections/teams/extensions/proxy/beta/me/teamwork?api-version=2016-06-01'
      }
    ]
  }
}

resource teams_1 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'teams-1'
  properties: {
    api: {
      description: 'Microsoft Teams enables you to get all your content, tools and conversations in the team workspace with Microsoft 365.'
      displayName: 'Microsoft Teams'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1829/1.0.1829.5052/teams/icon.png'
      id: '/subscriptions/f8220797-80f4-49f2-8d85-092193eee049/providers/Microsoft.Web/locations/eastus/managedApis/teams'
      name: 'teams'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-09-25T15:21:38.4996685Z'
    createdTime: '2026-06-19T16:06:34.6204439Z'
    customParameterValues: {}
    displayName: 'NKothakapu@pike.com'
    nonSecretParameterValues: {}
    statuses: [
      {
        status: 'Connected'
      }
    ]
    testLinks: [
      {
        method: 'get'
        requestUri: 'https://management.azure.com:443/subscriptions/f8220797-80f4-49f2-8d85-092193eee049/resourceGroups/rg-edw-nonprod-fc/providers/Microsoft.Web/connections/teams-1/extensions/proxy/beta/me/teamwork?api-version=2016-06-01'
      }
    ]
  }
}

resource teams_16 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'teams-16'
  properties: {
    api: {
      description: 'Microsoft Teams enables you to get all your content, tools and conversations in the team workspace with Microsoft 365.'
      displayName: 'Microsoft Teams'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1829/1.0.1829.5052/teams/icon.png'
      id: '/subscriptions/f8220797-80f4-49f2-8d85-092193eee049/providers/Microsoft.Web/locations/eastus/managedApis/teams'
      name: 'teams'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-06-19T16:04:38.9367398Z'
    createdTime: '2026-06-19T16:04:38.9367398Z'
    customParameterValues: {}
    displayName: 'Microsoft Teams'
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
        requestUri: 'https://management.azure.com:443/subscriptions/f8220797-80f4-49f2-8d85-092193eee049/resourceGroups/rg-edw-nonprod-fc/providers/Microsoft.Web/connections/teams-16/extensions/proxy/beta/me/teamwork?api-version=2016-06-01'
      }
    ]
  }
}
