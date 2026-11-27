// workloads/it-infrastructure/prod/LogAnalyticsDefaultResources/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'LogAnalyticsDefaultResources' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource DefaultQueryPack 'microsoft.operationalInsights/querypacks@2025-07-01' = {
  location: 'centralindia'
  name: 'DefaultQueryPack'
  properties: {}
}

resource DefaultQueryPack_b491d1d9_79bb_464a_922b_7d795746a482 'microsoft.operationalInsights/querypacks/queries@2025-07-01' = {
  parent: DefaultQueryPack
  name: 'b491d1d9-79bb-464a-922b-7d795746a482'
  properties: {
    body: 'SigninLogs\r\n| where AppDisplayName startswith "[Storage"\r\n| project UserPrincipalName,CreatedDateTime\r\n| sort by UserPrincipalName,CreatedDateTime asc\r\n| serialize \r\n| extend SameUserAsPrevious = UserPrincipalName == prev(UserPrincipalName)\r\n| extend PreviousLoginTime = iif(SameUserAsPrevious, prev(CreatedDateTime), datetime(null))\r\n| extend TimeDifferenceInMinutes = datetime_diff("minute",CreatedDateTime,PreviousLoginTime)\r\n| extend IsInRange = iif(TimeDifferenceInMinutes between (59..61), true, iif(isnull(TimeDifferenceInMinutes), true, false))\r\n| extend Sequence = row_number(1, IsInRange != true or SameUserAsPrevious != true)\r\n| where Sequence >= 10\r\n| summarize max(Sequence) by UserPrincipalName'
    displayName: 'AVD Storage Login Counts'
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

resource DefaultQueryPack_c153998a_438a_46a2_9647_1ec5c12db48e 'microsoft.operationalInsights/querypacks/queries@2025-07-01' = {
  parent: DefaultQueryPack
  name: 'c153998a-438a-46a2-9647-1ec5c12db48e'
  properties: {
    body: 'let start = ago(30d);\nEvent\n| where TimeGenerated >= start\n| where RenderedDescription contains "Failed to reattach VHD"\n| extend User = tostring(parse_xml(EventData).DataItem.EventData.Data[5]["#text"])\n| extend Subscription = case(\n    _SubscriptionId == "1a56be6d-2f4e-4f61-b861-357a63643590", "LTI",\n    _SubscriptionId == "9e9fee84-0d2e-418e-b70d-44b491a4ee7b", "Hexaware",\n    _SubscriptionId == "f504c438-d687-4ff1-9477-20f902726e3a", "Offshore",\n    _SubscriptionId == "e8537a9a-e27d-4822-a7df-25e29b488d04", "OFS",\n    _SubscriptionId)\n| make-series UserCount=dcount(User) default=0 on TimeGenerated from start to now() step 1d by Subscription\n| render columnchart with (kind=unstacked)'
    displayName: 'AVD FSLogix Failed to reattach VHD'
    related: {
      categories: [
        'windowsvirtualdesktop'
      ]
      resourceTypes: [
        'microsoft.operationalinsights/workspaces'
      ]
    }
    tags: {
      labels: []
    }
  }
}
