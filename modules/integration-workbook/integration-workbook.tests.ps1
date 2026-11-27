#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for modules/integration-workbook. No Azure access needed; runs
in CI.

.DESCRIPTION
Plan item A7 (2026-11-06). workbook.json is the portal's own format, edited
by hand or pasted back from the Advanced Editor, so these check what an edit
could quietly break:
- it parses, and reads only the three resources main.bicep fills in;
- every tab has its link and every link its tab;
- the views A7 asks for are there: requests and failures per app, the record
  trace by correlation ID, per-entity active and dead-lettered messages, and
  container restarts (plus job runs and ingestion);
- the App filter's "all" value is what the queries test for;
- the record-trace grids stay hidden until an ID is entered.

The KQL itself was run against rg-mdm-dev's workspace when it was written
(PR description); App Insights queries use its standard schema.

Run: Invoke-Pester modules/integration-workbook/integration-workbook.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Raw = Get-Content -Raw (Join-Path $PSScriptRoot "workbook.json")
    $script:Workbook = $script:Raw | ConvertFrom-Json -AsHashtable
    $script:Tokens = @("__APP_INSIGHTS_ID__", "__WORKSPACE_ID__", "__SERVICE_BUS_ID__")

    function Get-Items($Items) {
        foreach ($i in $Items) {
            $i
            if ($i.type -eq 12) { Get-Items $i.content.items }
        }
    }
    $script:All = @(Get-Items $script:Workbook.items)
    $script:Queries = @($script:All | Where-Object { $_.type -eq 3 })
    $script:Tabs = @($script:Workbook.items | Where-Object { $_.type -eq 12 })
    $script:Links = ($script:Workbook.items | Where-Object { $_.type -eq 11 }).content.links

    $json = & az bicep build --file (Join-Path $PSScriptRoot "main.bicep") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for modules/integration-workbook/main.bicep" }
    $script:Arm = ($json -join "`n") | ConvertFrom-Json -AsHashtable
}

Describe "modules/integration-workbook workbook.json" {
    It "is a workbook (Notebook/1.0)" {
        $script:Workbook.version | Should -Be "Notebook/1.0"
    }

    It "names no resource except the three tokens" {
        $script:Raw | Should -Not -Match "/subscriptions/"
        $found = [regex]::Matches($script:Raw, "__[A-Z_]+__") | ForEach-Object Value | Sort-Object -Unique
        $found | Should -Be ($script:Tokens | Sort-Object)
    }

    It "points every query at one of the tokens, with the matching resource type" {
        $types = @{
            "__APP_INSIGHTS_ID__" = "microsoft.insights/components"
            "__WORKSPACE_ID__"    = "microsoft.operationalinsights/workspaces"
        }
        foreach ($q in $script:Queries) {
            $q.content.crossComponentResources.Count | Should -Be 1 -Because $q.name
            $r = $q.content.crossComponentResources[0]
            $types.Keys | Should -Contain $r -Because $q.name
            $q.content.resourceType | Should -Be $types[$r] -Because $q.name
            $q.content.timeContextFromParameter | Should -Be "TimeRange" -Because $q.name
        }
    }

    It "has one tab per link and one link per tab" {
        $tabKeys = $script:Tabs | ForEach-Object { $_.conditionalVisibility.value } | Sort-Object
        $linkKeys = $script:Links | ForEach-Object { $_.subTarget } | Sort-Object
        $tabKeys | Should -Be $linkKeys
        foreach ($l in $script:Links) { $l.cellValue | Should -Be "Tab" }
    }

    It "shows requests and failures per app from App Insights" {
        $q = $script:Queries | Where-Object name -eq "requests-per-app"
        $q.content.crossComponentResources[0] | Should -Be "__APP_INSIGHTS_ID__"
        $q.content.query | Should -Match "countif\(success == false\)"
        $q.content.query | Should -Match "cloud_RoleName"
    }

    It "traces a record by correlation ID across App Insights and console logs, only once one is entered" {
        foreach ($n in "trace-appi", "trace-console") {
            $q = $script:Queries | Where-Object name -eq $n
            $q.content.query | Should -Match "\{CorrelationId\}" -Because $n
            $q.conditionalVisibility.parameterName | Should -Be "CorrelationId" -Because $n
            $q.conditionalVisibility.comparison | Should -Be "isNotEqualTo" -Because $n
        }
        ($script:Queries | Where-Object name -eq "trace-appi").content.query | Should -Match "operation_Id"
    }

    It "shows active and dead-lettered messages per queue or topic" {
        $metrics = @($script:All | Where-Object { $_.type -eq 10 })
        $names = $metrics | ForEach-Object { $_.content.metrics[0].metric }
        $names | Should -Contain "microsoft.servicebus/namespaces--DeadletteredMessages"
        $names | Should -Contain "microsoft.servicebus/namespaces--ActiveMessages"
        foreach ($m in $metrics) {
            $m.content.resourceIds | Should -Be @("__SERVICE_BUS_ID__")
            $m.content.metrics[0].splitBy | Should -Be "EntityName"
        }
    }

    It "shows container restarts and job runs" {
        ($script:Queries | Where-Object name -eq "restarts-table").content.query | Should -Match "ContainerTerminated"
        ($script:Queries | Where-Object name -eq "job-runs").content.query | Should -Match "BackoffLimitExceeded"
    }

    It "filters by app with the value its 'all' option sends" {
        $app = $script:Workbook.items[1].content.parameters | Where-Object name -eq "App"
        $app.typeSettings.selectAllValue | Should -Be "*"
        $app.quote | Should -Be "'"
        foreach ($q in $script:Queries | Where-Object { $_.content.query -match "\{App\}" }) {
            $q.content.query | Should -Match ([regex]::Escape("'*' in ({App}) or App in ({App})")) -Because $q.name
        }
    }

    It "gives every App Insights query a no-data message (empty until apps send telemetry)" {
        foreach ($q in $script:Queries | Where-Object { $_.content.crossComponentResources[0] -eq "__APP_INSIGHTS_ID__" }) {
            $q.content.noDataMessage | Should -Not -BeNullOrEmpty -Because $q.name
        }
    }
}

Describe "modules/integration-workbook main.bicep" {
    It "saves workbook.json with all three tokens filled in" {
        $all = if ($script:Arm.resources -is [System.Collections.IDictionary]) { $script:Arm.resources.Values } else { $script:Arm.resources }
        ($all | Where-Object { $_.type -eq "Microsoft.Insights/workbooks" }).properties.serializedData | Should -Be "[variables('content')]"
        $content = $script:Arm.variables.content
        $content | Should -Match "__APP_INSIGHTS_ID__', parameters\('appInsightsResourceId'\)"
        $content | Should -Match "__WORKSPACE_ID__', parameters\('logAnalyticsWorkspaceId'\)"
        $content | Should -Match "__SERVICE_BUS_ID__', parameters\('serviceBusNamespaceId'\)"
    }

    It "allows dev, qa, uat and prod only (no stg)" {
        $script:Arm.parameters.environment.allowedValues | Should -Be @("dev", "qa", "uat", "prod")
    }
}
