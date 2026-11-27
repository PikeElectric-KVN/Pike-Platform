// workloads/research-development/prod/LogAnalyticsDefaultResources/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'LogAnalyticsDefaultResources' (2fa45aec-148d-4cf7-b03e-5447c5a84162), in mode: adoption. Exports are a starting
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

resource DefaultQueryPack_84426438_67c9_43ef_a549_d8d9afde02a0 'microsoft.operationalInsights/querypacks/queries@2025-07-01' = {
  parent: DefaultQueryPack
  name: '84426438-67c9-43ef-a549-d8d9afde02a0'
  properties: {
    body: 'SigninLogs\r\n| where TimeGenerated >= ago(90d)\r\n| where DeviceDetail.operatingSystem =~ \'ios\'\r\n| where AppId in (\r\n    "ade2e030-a529-4ead-9bfe-e976aa81425f",\r\n    "19ce90a1-f833-42dd-acf0-e3ac765a83f3",\r\n    "463450f8-b419-4bae-afac-4d200ab32220"\r\n) and ResultType == 0\r\n| project CreatedDateTime, UserDisplayName, UserPrincipalName, AppDisplayName, DeviceDetail\r\n| sort by AppDisplayName asc, UserPrincipalName asc, CreatedDateTime asc\r\n| serialize\r\n| extend PreviousCreatedDateTime = prev(CreatedDateTime)\r\n| extend PreviousAppDisplayName = prev(AppDisplayName)\r\n| extend PreviousUserPrincipalName = prev(UserPrincipalName)\r\n| extend DaysSincePrevious = iif(\r\n    AppDisplayName == PreviousAppDisplayName and UserPrincipalName == PreviousUserPrincipalName,\r\n    datetime_diff(\'day\', CreatedDateTime, PreviousCreatedDateTime),\r\n    0\r\n)\r\n| project CreatedDateTime,UserDisplayName,UserPrincipalName,AppDisplayName,DaysSincePrevious\r\n| sort by AppDisplayName asc, UserPrincipalName asc, CreatedDateTime asc\r\n'
    displayName: 'OFS Login Deltas'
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
