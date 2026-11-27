#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for modules/alerts-service-bus (plan A6). No Azure access; runs
in CI.

.DESCRIPTION
Pins a namespace's alerts: dead-letter and backlog per entity (always on),
per-entity backlog thresholds that leave the default rule, and throttled
requests and server errors behind serviceAlerts. Every rule splits by
EntityName and notifies the action group passed in.

Run: Invoke-Pester modules/alerts-service-bus/alerts-service-bus.tests.ps1 -Output Detailed
#>

BeforeAll {
    $json = & az bicep build --file (Join-Path $PSScriptRoot "main.bicep") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for modules/alerts-service-bus/main.bicep" }
    $script:Arm = ($json -join "`n") | ConvertFrom-Json -AsHashtable
    $script:R = $script:Arm.resources
    function Crit([string]$Name) { $script:R[$Name].properties.parameters.criteria.value.allof[0] }
}

Describe "modules/alerts-service-bus" {
    It "alerts on dead letters and backlog always, and on throttling and server errors only with serviceAlerts" {
        foreach ($n in "deadLetterAlert", "backlogAlert") { $script:R[$n].ContainsKey("condition") | Should -BeFalse }
        foreach ($n in "throttledAlert", "serverErrorsAlert") { $script:R[$n].condition | Should -Be "[parameters('serviceAlerts')]" }
        $script:Arm.parameters.serviceAlerts.defaultValue | Should -BeFalse
    }

    It "watches <Metric> with <Agg>, split by EntityName" -ForEach @(
        @{ Name = "deadLetterAlert"; Metric = "DeadletteredMessages"; Agg = "Maximum" }
        @{ Name = "backlogAlert"; Metric = "ActiveMessages"; Agg = "Minimum" }
        @{ Name = "backlogOverrideAlerts"; Metric = "ActiveMessages"; Agg = "Minimum" }
        @{ Name = "throttledAlert"; Metric = "ThrottledRequests"; Agg = "Total" }
        @{ Name = "serverErrorsAlert"; Metric = "ServerErrors"; Agg = "Total" }
    ) {
        $c = Crit $Name
        $c.metricName | Should -Be $Metric
        $c.metricNamespace | Should -Be "Microsoft.ServiceBus/namespaces"
        $c.timeAggregation | Should -Be $Agg
        $c.dimensions[0].name | Should -Be "EntityName"
        $script:R[$Name].properties.parameters.actions.value[0].actionGroupId | Should -Be "[parameters('actionGroupId')]"
    }

    It "leaves overridden entities out of the default backlog rule, and gives each its own" {
        $d = (Crit "backlogAlert").dimensions[0]
        $d.operator | Should -Be "[if(empty(variables('overridden')), 'Include', 'Exclude')]"
        $d.values | Should -Be "[if(empty(variables('overridden')), createArray('*'), variables('overridden'))]"
        $script:R.backlogOverrideAlerts.copy.count | Should -Be "[length(parameters('backlogOverrides'))]"
        $o = Crit "backlogOverrideAlerts"
        $o.threshold | Should -Be "[parameters('backlogOverrides')[copyIndex()].threshold]"
        $o.dimensions[0].operator | Should -Be "Include"
    }

    It "keeps the dead-letter rule's six-hour window and the backlog rule's names (what alerts-integration declared)" {
        $p = $script:R.deadLetterAlert.properties.parameters
        $p.windowSize.value | Should -Be "PT6H"
        $p.name.value | Should -Be "[take(format('alert-deadletter-{0}', parameters('namePrefix')), 63)]"
        $script:R.backlogAlert.properties.parameters.name.value | Should -Be "[take(format('alert-backlog-{0}', parameters('namePrefix')), 63)]"
    }
}
