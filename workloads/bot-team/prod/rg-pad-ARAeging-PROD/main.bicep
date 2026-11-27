// workloads/bot-team/prod/rg-pad-ARAeging-PROD/main.bicep
// DRAFT scaffolded 2026-09-29 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-pad-ARAeging-PROD' (b8e6a398-8a21-45ae-9737-bb7754600385), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (5 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   5  secret: secrets never belong in code; values are managed outside Git

resource kv_pike_pad_ARAeging_PRD 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'kv-pike-pad-ARAeging-PRD'
  properties: {
    accessPolicies: []
    enableRbacAuthorization: true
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
    vaultUri: 'https://kv-pike-pad-araeging-prd.vault.azure.net/'
  }
}
