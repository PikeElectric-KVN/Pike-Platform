// workloads/microsoft-azure-enterprise/prod/LogAnalyticsDefaultResources/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'LogAnalyticsDefaultResources' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource DefaultQueryPack 'microsoft.operationalInsights/querypacks@2025-07-01' = {
  location: 'eastus'
  name: 'DefaultQueryPack'
  properties: {}
}

resource DefaultQueryPack_4965cddb_18ce_4864_b111_7d52201b20bf 'microsoft.operationalInsights/querypacks/queries@2025-07-01' = {
  parent: DefaultQueryPack
  name: '4965cddb-18ce-4864-b111-7d52201b20bf'
  properties: {
    body: 'let users = dynamic([\n\'55e7be85-ce5c-401a-9aad-4333b6b0ddee\',\n\'f798b26b-e932-4416-95ae-ef0552b81aa4\',\n\'8c1799b6-831d-4ee9-9f65-4cb5962db0a6\',\n\'cf17c995-5396-4e42-b25d-85cdf0fd436f\',\n\'e555a1a5-25c9-4627-a38f-1af4bb068143\'\n]);\nSigninLogs\n| where UserId in (users)\n| where ClientAppUsed == "Browser"\n| where DeviceDetail.operatingSystem contains "Windows"\n| project UserId,UserDisplayName,Browser = tostring(DeviceDetail.browser),DeviceId = DeviceDetail.deviceId'
    displayName: 'SignInsDeviceBrowserDetail'
    related: {
      categories: []
      resourceTypes: [
        'microsoft.operationalinsights/workspaces'
      ]
    }
    tags: {
      labels: []
    }
  }
}

resource DefaultQueryPack_cb8e8f6f_1ee3_49cd_a2e3_2a95a9fe94db 'microsoft.operationalInsights/querypacks/queries@2025-07-01' = {
  parent: DefaultQueryPack
  name: 'cb8e8f6f-1ee3-49cd-a2e3-2a95a9fe94db'
  properties: {
    body: 'SigninLogs\r\n| where CreatedDateTime >= ago(7d)\r\n| where ResultType == 0\r\n| project CreatedDateTime,UserPrincipalName,UserDisplayName,IPAddress'
    displayName: 'Successful Sign Ins - 7 Days'
    related: {
      categories: []
      resourceTypes: [
        'microsoft.operationalinsights/workspaces'
      ]
    }
    tags: {
      labels: []
    }
  }
}
