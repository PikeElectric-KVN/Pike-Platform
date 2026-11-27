// workloads/sandbox/nonprod/rg-nathan-foundry/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-nathan-foundry' (2b456635-429a-44af-9a5b-22912f404e38), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (3 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   3  system-rai-policy: a Microsoft-defined Responsible AI policy (Microsoft.Default, Microsoft.DefaultV2, Microsoft.MAIDefault). Under Cognitive Services accounts Azure rejects the whole deployment if one is declared -- "This is system policy which can't be updated" -- and under Machine Learning workspace connections it reports them as resources to create, which an adoption unit must never do. Matched on any type ending /raiPolicies, because both paths exist. Custom policies do not start with Microsoft. and are kept

resource nathan_kbase_foundry 'Microsoft.CognitiveServices/accounts@2026-05-15-preview' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'AIServices'
  location: 'eastus'
  name: 'nathan-kbase-foundry'
  properties: {
    allowProjectManagement: true
    apiProperties: {}
    associatedProjects: [
      'proj-kbase-claude'
    ]
    customSubDomainName: 'nathan-kbase-foundry'
    defaultProject: 'proj-kbase-claude'
    networkAcls: {
      defaultAction: 'Allow'
      ipRules: []
      virtualNetworkRules: []
    }
    publicNetworkAccess: 'Enabled'
    storedCompletionsDisabled: false
  }
  sku: {
    name: 'S0'
  }
}

resource nathan_kbase_foundry_Default 'Microsoft.CognitiveServices/accounts/defenderForAISettings@2026-05-15-preview' = {
  parent: nathan_kbase_foundry
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource nathan_kbase_foundry_proj_kbase_claude 'Microsoft.CognitiveServices/accounts/projects@2026-05-15-preview' = {
  parent: nathan_kbase_foundry
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'AIServices'
  location: 'eastus'
  name: 'proj-kbase-claude'
  properties: {
    description: 'Default project created with the resource'
    displayName: 'proj-kbase-claude'
  }
}
