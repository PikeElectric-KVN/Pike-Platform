// workloads/it-infrastructure/prod/rg-mfa-howto-staticapp/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-mfa-howto-staticapp' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource mfa_tutorial 'Microsoft.Web/staticSites@2024-11-01' = {
  location: 'East US 2'
  name: 'mfa-tutorial'
  properties: {
    allowConfigFileUpdates: true
    branch: 'main'
    enterpriseGradeCdnStatus: 'Disabled'
    provider: 'GitHub'
    repositoryUrl: 'https://github.com/PikeElectric/mfa-tutorial-staticwebapp'
    stagingEnvironmentPolicy: 'Enabled'
  }
  sku: {
    name: 'Free'
    tier: 'Free'
  }
}

resource mfa_tutorial_default 'Microsoft.Web/staticSites/basicAuth@2024-11-01' = {
  parent: mfa_tutorial
  location: 'East US 2'
  name: 'default'
  properties: {
    applicableEnvironmentsMode: 'SpecifiedEnvironments'
  }
}

resource mfa_tutorial_mfa_howto_pike_com 'Microsoft.Web/staticSites/customDomains@2024-11-01' = {
  parent: mfa_tutorial
  location: 'East US 2'
  name: 'mfa-howto.pike.com'
  properties: {}
}
