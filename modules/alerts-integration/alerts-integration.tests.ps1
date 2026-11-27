#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for modules/alerts-integration. No Azure access needed; runs in
CI.

.DESCRIPTION
Plan item A7 (2026-11-06). Pins the three tier-level integration alerts
(the two Service Bus ones through modules/alerts-service-bus, plan A6):
which metric each watches, on which resource, split by which dimension (so
one rule fires per queue, topic or app), and that every one notifies the
tier's action group. Metric names and dimensions were read from live
resources, not guessed (module header).

Run: Invoke-Pester modules/alerts-integration/alerts-integration.tests.ps1 -Output Detailed
#>

BeforeAll {
    $json = & az bicep build --file (Join-Path $PSScriptRoot "main.bicep") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for modules/alerts-integration/main.bicep" }
    $script:Arm = ($json -join "`n") | ConvertFrom-Json -AsHashtable
    function Get-Resources($Template) { if ($Template.resources -is [System.Collections.IDictionary]) { $Template.resources.Values } else { $Template.resources } }
    $script:Sb = @(Get-Resources $script:Arm | Where-Object { $_.name -match "deploy-alerts-sb-" })[0]
    # The failed-requests alert here, and the Service Bus rules the module
    # always creates (not its conditional or per-override ones).
    $script:Alerts = @(Get-Resources $script:Arm | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_ -ne $script:Sb }) +
        @(Get-Resources $script:Sb.properties.template | Where-Object { -not $_.condition -and -not $_.copy })

    function Get-Alert([string]$Metric) {
        $script:Alerts | Where-Object { $_.properties.parameters.criteria.value.allof[0].metricName -eq $Metric }
    }
}

Describe "modules/alerts-integration" {
    It "creates exactly three alerts, each through AVM metric-alert" {
        $script:Alerts.Count | Should -Be 3
        $script:Sb.properties.parameters.ContainsKey("serviceAlerts") | Should -BeFalse -Because "throttle and server-error alerts stay off here, so MDM's alerts are unchanged"
        $script:Sb.properties.parameters.ContainsKey("backlogOverrides") | Should -BeFalse
        foreach ($a in $script:Alerts) {
            $a.properties.template.metadata.name | Should -Be "Metric Alerts"
            $a.name | Should -Match "deploy-alert-(deadletter|backlog|failedreq)-"
        }
    }

    It "sends every alert to the action group passed in" {
        foreach ($a in $script:Alerts) {
            $a.properties.parameters.actions.value[0].actionGroupId | Should -Be "[parameters('actionGroupId')]"
        }
        $script:Sb.properties.parameters.actionGroupId.value | Should -Be "[parameters('actionGroupId')]"
    }

    It "tags every alert with the mandatory tag set" {
        $tags = $script:Arm.variables.mandatoryTags
        foreach ($k in "CostCenter", "Environment", "Owner", "Application") { $tags.Keys | Should -Contain $k }
        $script:Sb.properties.parameters.tags.value | Should -Be "[variables('mandatoryTags')]"
        foreach ($a in $script:Alerts) { $a.properties.parameters.tags.value | Should -BeIn @("[variables('mandatoryTags')]", "[parameters('tags')]") }
    }

    It "alerts on any dead-lettered message, per entity, on the namespace" {
        $a = Get-Alert "DeadletteredMessages"
        $a.properties.parameters.scopes.value | Should -Be @("[parameters('serviceBusNamespaceId')]")
        $c = $a.properties.parameters.criteria.value.allof[0]
        $c.operator | Should -Be "GreaterThan"
        $c.threshold | Should -Be 0
        $c.timeAggregation | Should -Be "Maximum"
        $c.dimensions[0].name | Should -Be "EntityName"
        $c.dimensions[0].values | Should -Be @("*")
    }

    It "keeps the dead-letter alert fired across hours with no metric data" {
        # Service Bus reports DeadletteredMessages only while an entity has
        # traffic. With a 15-minute window, a quiet hour read as "no dead
        # letters" and the same 11 messages fired and resolved the alert
        # every hour in MDM dev (2026-11-13/14). Six hours spans the quiet
        # spells seen there; a new dead letter still fires within one
        # evaluation.
        $p = (Get-Alert "DeadletteredMessages").properties.parameters
        $p.windowSize.value | Should -Be "PT6H"
        $p.evaluationFrequency.value | Should -Be "PT15M"
    }

    It "alerts on a sustained backlog per entity, at the threshold parameter" {
        $c = (Get-Alert "ActiveMessages").properties.parameters.criteria.value.allof[0]
        $c.threshold | Should -Be "[parameters('activeMessagesThreshold')]"
        $script:Sb.properties.parameters.activeMessagesThreshold.value | Should -Be "[parameters('activeMessagesThreshold')]"
        # Minimum over the window: the backlog stayed above it the whole time.
        $c.timeAggregation | Should -Be "Minimum"
        $c.dimensions[0].name | Should -Be "EntityName"
    }

    It "alerts on failed requests per app, on App Insights" {
        $a = Get-Alert "requests/failed"
        $a.properties.parameters.scopes.value | Should -Be @("[parameters('appInsightsResourceId')]")
        $a.properties.parameters.targetResourceType.value | Should -Be "Microsoft.Insights/components"
        $c = $a.properties.parameters.criteria.value.allof[0]
        $c.threshold | Should -Be "[parameters('failedRequestsThreshold')]"
        $c.timeAggregation | Should -Be "Count"
        $c.dimensions[0].name | Should -Be "cloud/roleName"
    }

    It "allows dev, qa, uat and prod only (no stg)" {
        $script:Arm.parameters.environment.allowedValues | Should -Be @("dev", "qa", "uat", "prod")
    }

    It "keeps the Service Bus rules' names: the same name prefix goes to the module" {
        $script:Sb.properties.parameters.namePrefix.value | Should -Be "[variables('namePrefix')]"
        $script:Arm.variables.namePrefix | Should -Be "[format('{0}-{1}-{2}-{3}', parameters('workloadName'), parameters('environment'), parameters('regionCode'), parameters('instance'))]"
    }
}
