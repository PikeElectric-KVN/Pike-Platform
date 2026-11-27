// workloads/kbase/nonprod/rg-kbase-qa-foundry/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-kbase-qa-foundry' (917ba7ac-2fb3-4012-8c6e-0e0eb347ba0c), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (3 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   3  system-rai-policy: a Microsoft-defined Responsible AI policy (Microsoft.Default, Microsoft.DefaultV2, Microsoft.MAIDefault). Under Cognitive Services accounts Azure rejects the whole deployment if one is declared -- "This is system policy which can't be updated" -- and under Machine Learning workspace connections it reports them as resources to create, which an adoption unit must never do. Matched on any type ending /raiPolicies, because both paths exist. Custom policies do not start with Microsoft. and are kept

resource kbase_qa_foundry_prj 'Microsoft.CognitiveServices/accounts@2026-05-15-preview' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'AIServices'
  location: 'eastus'
  name: 'kbase-qa-foundry-prj'
  properties: {
    allowProjectManagement: true
    apiProperties: {}
    associatedProjects: [
      'kbase-qa-foundry-proj-default'
    ]
    customSubDomainName: 'kbase-qa-foundry-prj'
    defaultProject: 'kbase-qa-foundry-proj-default'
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
    usedBy: 'kbase-qa'
  }
}

resource kbase_qa_foundry_prj_Default 'Microsoft.CognitiveServices/accounts/defenderForAISettings@2026-05-15-preview' = {
  parent: kbase_qa_foundry_prj
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource kbase_qa_foundry_prj_claude_opus_4_8 'Microsoft.CognitiveServices/accounts/deployments@2026-05-15-preview' = {
  parent: kbase_qa_foundry_prj
  name: 'claude-opus-4-8'
  properties: {
    currentCapacity: 509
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
    capacity: 509
    name: 'GlobalStandard'
  }
}

resource kbase_qa_foundry_prj_claude_opus_5 'Microsoft.CognitiveServices/accounts/deployments@2026-05-15-preview' = {
  parent: kbase_qa_foundry_prj
  name: 'claude-opus-5'
  properties: {
    currentCapacity: 1000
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
    capacity: 1000
    name: 'GlobalStandard'
  }
}

resource kbase_qa_foundry_prj_text_embedding_ada_002 'Microsoft.CognitiveServices/accounts/deployments@2026-05-15-preview' = {
  parent: kbase_qa_foundry_prj
  name: 'text-embedding-ada-002'
  properties: {
    currentCapacity: 488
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
    capacity: 488
    name: 'Standard'
  }
}

resource kbase_qa_foundry_prj_kbase_qa_foundry_proj_default 'Microsoft.CognitiveServices/accounts/projects@2026-05-15-preview' = {
  parent: kbase_qa_foundry_prj
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'AIServices'
  location: 'eastus'
  name: 'kbase-qa-foundry-proj-default'
  properties: {
    description: 'Default project created with the resource'
    displayName: 'kbase-qa-foundry-proj-default'
  }
}
