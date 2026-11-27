// workloads/peng-distribution/prod/rg-peng-distribution-playbook/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-peng-distribution-playbook' (2b9c0fb8-e5a6-42cb-b513-13aad07fd16c), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (2 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   1  key-vault-key: key material is generated in the vault and can't be expressed in code (the export omits kty and keyOps, so the template wouldn't even round-trip), and declaring a key resource creates a new key version rather than describing the existing one
//   1  secret: secrets never belong in code; values are managed outside Git

resource kv_dapwai7qgelbw 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus2'
  name: 'kv-dapwai7qgelbw'
  properties: {
    accessPolicies: []
    enablePurgeProtection: true
    enableRbacAuthorization: true
    enableSoftDelete: true
    enabledForDeployment: true
    enabledForDiskEncryption: true
    enabledForTemplateDeployment: true
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    sku: {
      family: 'A'
      name: 'premium'
    }
    softDeleteRetentionInDays: 90
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://kv-dapwai7qgelbw.vault.azure.net/'
  }
}

resource id_KeyVaultCertificateCreator_eastus2 'Microsoft.ManagedIdentity/userAssignedIdentities@2025-05-31-preview' = {
  location: 'eastus2'
  name: 'id-KeyVaultCertificateCreator-eastus2'
  properties: {
    assignmentRestrictions: {
      providers: []
    }
    isolationScope: 'None'
  }
}

resource peng_distribution_playbook 'Microsoft.Web/staticSites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'East US 2'
  name: 'peng-distribution-playbook'
  properties: {
    allowConfigFileUpdates: true
    branch: 'main'
    deploymentAuthPolicy: 'DeploymentToken'
    enterpriseGradeCdnStatus: 'Enabled'
    provider: 'GitHub'
    publicNetworkAccess: 'Enabled'
    repositoryUrl: 'https://github.com/PikeElectric/peng-distribution-playbook'
    stagingEnvironmentPolicy: 'Enabled'
    trafficSplitting: {
      environmentDistribution: {
        default: 100
      }
    }
  }
  sku: {
    name: 'Standard'
    tier: 'Standard'
  }
  tags: {
    deployedSha: '77c1c849353964447e952049fb8e89b0256659c0'
    environment: 'prod'
    project: 'peng-distribution-playbook'
  }
}

resource peng_distribution_playbook_default 'Microsoft.Web/staticSites/basicAuth@2024-11-01' = {
  parent: peng_distribution_playbook
  location: 'East US 2'
  name: 'default'
  properties: {
    applicableEnvironmentsMode: 'SpecifiedEnvironments'
  }
}

resource peng_distribution_playbook_pengplaybook_pike_com 'Microsoft.Web/staticSites/customDomains@2024-11-01' = {
  parent: peng_distribution_playbook
  location: 'East US 2'
  name: 'pengplaybook.pike.com'
  properties: {}
}
