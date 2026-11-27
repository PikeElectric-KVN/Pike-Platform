// workloads/kbase/nonprod/rg-kbase-dev-foundry/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-kbase-dev-foundry' (917ba7ac-2fb3-4012-8c6e-0e0eb347ba0c), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (3 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   3  system-rai-policy: a Microsoft-defined Responsible AI policy (Microsoft.Default, Microsoft.DefaultV2, Microsoft.MAIDefault). Under Cognitive Services accounts Azure rejects the whole deployment if one is declared -- "This is system policy which can't be updated" -- and under Machine Learning workspace connections it reports them as resources to create, which an adoption unit must never do. Matched on any type ending /raiPolicies, because both paths exist. Custom policies do not start with Microsoft. and are kept

resource kbase_dev_foundry 'Microsoft.CognitiveServices/accounts@2026-05-15-preview' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'AIServices'
  location: 'eastus'
  name: 'kbase-dev-foundry'
  properties: {
    allowProjectManagement: true
    apiProperties: {}
    associatedProjects: [
      'kbase-dev-default-prj'
    ]
    customSubDomainName: 'kbase-dev-foundry'
    defaultProject: 'kbase-dev-default-prj'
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
  tags: {
    'used by': 'k-base-dev'
  }
}

resource kbase_dev_foundry_Default 'Microsoft.CognitiveServices/accounts/defenderForAISettings@2026-05-15-preview' = {
  parent: kbase_dev_foundry
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource kbase_dev_foundry_claude_opus_4_8 'Microsoft.CognitiveServices/accounts/deployments@2026-05-15-preview' = {
  parent: kbase_dev_foundry
  name: 'claude-opus-4-8'
  properties: {
    currentCapacity: 1000
    deploymentState: 'Running'
    model: {
      format: 'Anthropic'
      name: 'claude-opus-4-8'
      version: '2'
    }
    modelProviderData: {
      countryCode: 'US'
      industry: 'technology'
      organizationName: 'Pike Enterprises, LLC'
    }
    raiPolicyName: 'Microsoft.DefaultV2'
    versionUpgradeOption: 'OnceNewDefaultVersionAvailable'
  }
  sku: {
    capacity: 1000
    name: 'GlobalStandard'
  }
}

resource kbase_dev_foundry_claude_opus_5 'Microsoft.CognitiveServices/accounts/deployments@2026-05-15-preview' = {
  parent: kbase_dev_foundry
  name: 'claude-opus-5'
  properties: {
    currentCapacity: 999
    deploymentState: 'Running'
    model: {
      format: 'Anthropic'
      name: 'claude-opus-5'
      version: '2'
    }
    modelProviderData: {
      countryCode: 'US'
      industry: 'technology'
      organizationName: 'Pike Enterprises, LLC'
    }
    raiPolicyName: 'Microsoft.DefaultV2'
    versionUpgradeOption: 'OnceNewDefaultVersionAvailable'
  }
  sku: {
    capacity: 999
    name: 'DataZoneStandard'
  }
}

resource kbase_dev_foundry_text_embedding_ada_002 'Microsoft.CognitiveServices/accounts/deployments@2026-05-15-preview' = {
  parent: kbase_dev_foundry
  name: 'text-embedding-ada-002'
  properties: {
    currentCapacity: 5000
    deploymentState: 'Running'
    model: {
      format: 'OpenAI'
      name: 'text-embedding-ada-002'
      version: '2'
    }
    raiPolicyName: 'Microsoft.DefaultV2'
    versionUpgradeOption: 'OnceNewDefaultVersionAvailable'
  }
  sku: {
    capacity: 5000
    name: 'GlobalStandard'
  }
}

resource kbase_dev_foundry_kbase_dev_default_prj 'Microsoft.CognitiveServices/accounts/projects@2026-05-15-preview' = {
  parent: kbase_dev_foundry
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'AIServices'
  location: 'eastus'
  name: 'kbase-dev-default-prj'
  properties: {
    description: 'Default project created with the resource'
    displayName: 'kbase-dev-default-prj'
  }
}
