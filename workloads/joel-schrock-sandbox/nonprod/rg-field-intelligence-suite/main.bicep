// workloads/joel-schrock-sandbox/nonprod/rg-field-intelligence-suite/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-field-intelligence-suite' (0bd53422-507a-4055-a1a3-d9a7aeef4815), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource field_intelligence_suite 'Microsoft.Web/staticSites@2024-11-01' = {
  location: 'East US 2'
  name: 'field-intelligence-suite'
  properties: {
    allowConfigFileUpdates: true
    branch: 'main'
    enterpriseGradeCdnStatus: 'Disabled'
    provider: 'GitHub'
    repositoryUrl: 'https://github.com/PikeElectric/field-intelligence-suite'
    stagingEnvironmentPolicy: 'Enabled'
  }
  sku: {
    name: 'Free'
    tier: 'Free'
  }
}

resource field_intelligence_suite_default 'Microsoft.Web/staticSites/basicAuth@2024-11-01' = {
  parent: field_intelligence_suite
  location: 'East US 2'
  name: 'default'
  properties: {
    applicableEnvironmentsMode: 'SpecifiedEnvironments'
  }
}
