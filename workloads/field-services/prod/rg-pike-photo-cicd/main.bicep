// workloads/field-services/prod/rg-pike-photo-cicd/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-pike-photo-cicd' (368a720d-0c06-465b-aefe-9d5645f77283), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource id_pike_photo_acrpull 'Microsoft.ManagedIdentity/userAssignedIdentities@2025-05-31-preview' = {
  location: 'eastus'
  name: 'id-pike-photo-acrpull'
  properties: {
    assignmentRestrictions: {
      providers: []
    }
    isolationScope: 'None'
  }
}

resource id_pike_photo_app_deploy 'Microsoft.ManagedIdentity/userAssignedIdentities@2025-05-31-preview' = {
  location: 'eastus'
  name: 'id-pike-photo-app-deploy'
  properties: {
    assignmentRestrictions: {
      providers: []
    }
    isolationScope: 'None'
  }
}

resource id_pike_photo_infra 'Microsoft.ManagedIdentity/userAssignedIdentities@2025-05-31-preview' = {
  location: 'eastus'
  name: 'id-pike-photo-infra'
  properties: {
    assignmentRestrictions: {
      providers: []
    }
    isolationScope: 'None'
  }
}

resource id_pike_photo_app_deploy_github_app_deploy_prod 'Microsoft.ManagedIdentity/userAssignedIdentities/federatedIdentityCredentials@2025-05-31-preview' = {
  parent: id_pike_photo_app_deploy
  name: 'github-app-deploy-prod'
  properties: {
    audiences: [
      'api://AzureADTokenExchange'
    ]
    issuer: 'https://token.actions.githubusercontent.com'
    subject: 'repo:PikeElectric@2332488/pike-photo-conversion-pipeline@1318504239:environment:prod'
  }
}

resource id_pike_photo_infra_github_infra_platform_prod 'Microsoft.ManagedIdentity/userAssignedIdentities/federatedIdentityCredentials@2025-05-31-preview' = {
  parent: id_pike_photo_infra
  name: 'github-infra-platform-prod'
  properties: {
    audiences: [
      'api://AzureADTokenExchange'
    ]
    issuer: 'https://token.actions.githubusercontent.com'
    subject: 'repo:PikeElectric@2332488/pike-photo-conversion-pipeline@1318504239:environment:platform-prod'
  }
}

resource id_pike_photo_infra_github_infra_prod 'Microsoft.ManagedIdentity/userAssignedIdentities/federatedIdentityCredentials@2025-05-31-preview' = {
  parent: id_pike_photo_infra
  name: 'github-infra-prod'
  properties: {
    audiences: [
      'api://AzureADTokenExchange'
    ]
    issuer: 'https://token.actions.githubusercontent.com'
    subject: 'repo:PikeElectric@2332488/pike-photo-conversion-pipeline@1318504239:environment:prod'
  }
}
