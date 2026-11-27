// workloads/it-support/prod/rg-cim-comm-services/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-cim-comm-services' (27d60492-3256-4ab4-af18-a31162bd787a), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource comm_pike_itsupport_cim 'Microsoft.Communication/communicationServices@2026-03-18' = {
  identity: {
    type: 'None'
  }
  location: 'Global'
  name: 'comm-pike-itsupport-cim'
  properties: {
    dataLocation: 'United States'
  }
}
