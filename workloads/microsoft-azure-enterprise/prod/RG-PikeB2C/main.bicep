// workloads/microsoft-azure-enterprise/prod/RG-PikeB2C/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'RG-PikeB2C' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource PikeB2C_onmicrosoft_com 'Microsoft.AzureActiveDirectory/b2cDirectories@2023-05-17-preview' = {
  location: 'United States'
  name: 'PikeB2C.onmicrosoft.com'
  properties: {
    // tenantId is required on PUT even for an existing tenant (ARM rejects a
    // null value with BadRequest) but az group export --skip-all-params never
    // writes it. Confirmed live via `az resource show` on this directory
    // 2026-10-06: properties.tenantId is '0881f6a7-a1b3-49e6-bbdc-e14915e30c2e'.
    // billingConfig and isGoLocalTenant are creation-time, read-only outputs
    // (export omits them too) and are not included here.
    tenantId: '0881f6a7-a1b3-49e6-bbdc-e14915e30c2e'
  }
  sku: {
    name: 'PremiumP1'
    tier: 'A0'
  }
}
