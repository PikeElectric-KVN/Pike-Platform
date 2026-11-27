// workloads/kiran-sandbox/prod/rg-identity/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-identity' (e631f338-0afb-4fc8-8046-8adb3b121302), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource umi_kiran_sandbox_deployment 'Microsoft.ManagedIdentity/userAssignedIdentities@2025-05-31-preview' = {
  location: 'eastus'
  name: 'umi-kiran-sandbox-deployment'
  properties: {
    assignmentRestrictions: {
      providers: []
    }
    isolationScope: 'None'
  }
}

resource umi_kiran_sandbox_deployment_gh_pike_control_plane_dev 'Microsoft.ManagedIdentity/userAssignedIdentities/federatedIdentityCredentials@2025-05-31-preview' = {
  parent: umi_kiran_sandbox_deployment
  name: 'gh-pike-control-plane-dev'
  properties: {
    audiences: [
      'api://AzureADTokenExchange'
    ]
    issuer: 'https://token.actions.githubusercontent.com'
    subject: 'repo:PikeElectric/pike-control-plane:ref:refs/heads/dev'
  }
}

resource umi_kiran_sandbox_deployment_gh_pike_control_plane_main 'Microsoft.ManagedIdentity/userAssignedIdentities/federatedIdentityCredentials@2025-05-31-preview' = {
  parent: umi_kiran_sandbox_deployment
  name: 'gh-pike-control-plane-main'
  properties: {
    audiences: [
      'api://AzureADTokenExchange'
    ]
    issuer: 'https://token.actions.githubusercontent.com'
    subject: 'repo:PikeElectric/pike-control-plane:ref:refs/heads/main'
  }
}
