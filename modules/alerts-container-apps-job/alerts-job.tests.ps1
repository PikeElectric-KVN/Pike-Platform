#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for modules/alerts-container-apps-job's on/off switch. No Azure
access needed; runs in CI.

.DESCRIPTION
MDM dev's job alerts mailed a Sev2 every 15 minutes while every run failed
for want of a database (2026-10-31). Removing a component's alerts from the
template only detaches the rule (deployment stacks detach, never delete), so
the module takes `enabled` instead, and rg-mdm-dev turns it off until its
Postgres exists. These pin the pass-through and the default.

Run: Invoke-Pester modules/alerts-container-apps-job/alerts-job.tests.ps1 -Output Detailed
#>

BeforeAll {
    function Get-Arm {
        param([string]$Path)
        $json = & az bicep build --file $Path --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for $Path" }
        return ($json -join "`n") | ConvertFrom-Json -AsHashtable
    }
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $script:Module = Get-Arm (Join-Path $PSScriptRoot "main.bicep")
    $all = if ($script:Module.resources -is [System.Collections.IDictionary]) { $script:Module.resources.Values } else { $script:Module.resources }
    $script:Alert = @($all | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.properties.parameters.ContainsKey("criteria") })[0]
}

Describe "modules/alerts-container-apps-job enabled switch" {
    It "passes enabled through to the alert rule" {
        $script:Alert.properties.parameters.enabled.value | Should -Be "[parameters('enabled')]"
    }

    It "defaults to on, so other callers keep alerting" {
        $script:Module.parameters.enabled.defaultValue | Should -Be $true
    }

    It "rg-mdm-dev passes its jobFailureAlertsEnabled switch to every job alert" {
        $unit = Get-Arm (Join-Path $script:RepoRoot "workloads/mdm/nonprod/rg-mdm-dev/main.bicep")
        $allUnit = if ($unit.resources -is [System.Collections.IDictionary]) { $unit.resources.Values } else { $unit.resources }
        $jobAlerts = @($allUnit | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and "$($_.name)" -match "alerts-" -and $_.properties.parameters.ContainsKey("jobResourceId") })
        # The components' loop and the alert drill's job (ADR-0013 Phase 2).
        $jobAlerts.Count | Should -Be 2
        foreach ($a in $jobAlerts) { $a.properties.parameters.enabled.value | Should -Be "[parameters('jobFailureAlertsEnabled')]" }
    }
}

Describe "modules/alerts-container-apps-job repeated-failure threshold" {
    # MDM dev's 15-minute extractors mailed a Fired and a Resolved alert for
    # each single failed run while Oracle TEST was briefly unavailable
    # (2026-11-14). A job that runs often can ask for two failures within an
    # hour instead; a daily job keeps alerting on its first failure.
    It "alerts when failures in the window reach failuresToAlert" {
        $criterion = $script:Alert.properties.parameters.criteria.value.allof[0]
        $criterion.threshold | Should -Be "[sub(parameters('failuresToAlert'), 1)]"
        $criterion.operator | Should -Be "GreaterThan"
        $script:Alert.properties.parameters.windowSize.value | Should -Be "[parameters('failureWindow')]"
    }

    It "defaults to one failure in 15 minutes, so other callers are unchanged" {
        $script:Module.parameters.failuresToAlert.defaultValue | Should -Be 1
        $script:Module.parameters.failureWindow.defaultValue | Should -Be "PT15M"
    }

    It "accepts only window sizes Azure Monitor metric alerts allow" {
        $script:Module.parameters.failureWindow.allowedValues | Should -Be @("PT15M", "PT30M", "PT1H")
    }

    It "rg-mdm-dev asks for two failures within an hour only for the jobs it lists" {
        $unit = Get-Arm (Join-Path $script:RepoRoot "workloads/mdm/nonprod/rg-mdm-dev/main.bicep")
        $allUnit = if ($unit.resources -is [System.Collections.IDictionary]) { $unit.resources.Values } else { $unit.resources }
        $jobAlerts = @($allUnit | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and "$($_.name)" -match "alerts-" -and $_.properties.parameters.ContainsKey("jobResourceId") })
        # A conditional compiles to one if(...) expression for the whole
        # parameter, not a { value: ... } object.
        "$($jobAlerts[0].properties.parameters.failuresToAlert)" | Should -Match "contains\(parameters\('frequentJobs'\).*createObject\('value', 2\), createObject\('value', 1\)"
        "$($jobAlerts[0].properties.parameters.failureWindow)" | Should -Match "contains\(parameters\('frequentJobs'\).*createObject\('value', 'PT1H'\), createObject\('value', 'PT15M'\)"
    }

    It "rg-mdm-dev lists its jobs that run every 15 minutes" {
        $params = (& az bicep build-params --file (Join-Path $script:RepoRoot "workloads/mdm/nonprod/rg-mdm-dev/main.bicepparam") --stdout 2>$null | ConvertFrom-Json -AsHashtable)
        $parameters = ($params.parametersJson | ConvertFrom-Json -AsHashtable).parameters
        $parameters.frequentJobs.value | Should -Be @("hcm-extractor", "ppm-extractor", "change-publisher")
    }
}
