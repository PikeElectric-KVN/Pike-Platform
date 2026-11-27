#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for modules/alerts-job-runs. No Azure access needed; runs in CI.

.DESCRIPTION
A job's run alerts are log alerts on its Container Apps environment, filtered
to the job (Joel, 2026-11-20): they deploy before the job exists, and a log
alert counts no rows as 0, so the missed-run rule fires when nothing ran.
These pin the scope, the verified event names, the missed-run switch and
window, and ofs-spl's use of the module.

Run: Invoke-Pester modules/alerts-job-runs/alerts-job-runs.tests.ps1 -Output Detailed
#>

BeforeAll {
    function Get-Arm {
        param([string]$Path)
        $json = & az bicep build --file $Path --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for $Path" }
        return ($json -join "`n") | ConvertFrom-Json -AsHashtable
    }
    function Get-Resources($Arm) {
        if ($Arm.resources -is [System.Collections.IDictionary]) { @($Arm.resources.Values) } else { @($Arm.resources) }
    }
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $script:Module = Get-Arm (Join-Path $PSScriptRoot "main.bicep")
    $rules = Get-Resources $script:Module | Where-Object { $_.type -eq "Microsoft.Resources/deployments" }
    $script:Failed = @($rules | Where-Object { "$($_.name)" -match "jobrunfail" })[0]
    $script:Missed = @($rules | Where-Object { "$($_.name)" -match "jobmissed" })[0]
}

Describe "modules/alerts-job-runs" {
    It "scopes both rules to the environment, not a workspace or the job" {
        foreach ($r in @($script:Failed, $script:Missed)) {
            $r.properties.parameters.scopes.value | Should -Be @("[parameters('containerAppsEnvironmentId')]")
            $r.properties.parameters.targetResourceTypes.value | Should -Be @("Microsoft.App/managedEnvironments")
        }
    }

    It "alerts on a failed execution: retries exhausted or past its timeout" {
        $c = $script:Failed.properties.parameters.criterias.value.allOf[0]
        $c.query | Should -Match 'ContainerAppSystemLogs \| where JobName == "\$\{parameters\(.jobName.\)\}"|JobName =='
        $c.query | Should -Match '"BackoffLimitExceeded", "DeadlineExceeded"'
        $c.operator | Should -Be "GreaterThan"
        $c.threshold | Should -Be 0
    }

    It "alerts when fewer than one execution completed in the window" {
        $c = $script:Missed.properties.parameters.criterias.value.allOf[0]
        $c.query | Should -Match 'Reason == "Completed"'
        $c.timeAggregation | Should -Be "Count"
        $c.operator | Should -Be "LessThan"
        $c.threshold | Should -Be 1
        $script:Missed.properties.parameters.windowSize.value | Should -Match "missedRunHours"
    }

    It "deploys the missed-run rule only with a window, and none by default" {
        $script:Missed.condition | Should -Match "missedRunHours"
        $script:Module.parameters.missedRunHours.defaultValue | Should -Be 0
        $script:Module.parameters.missedRunHours.maxValue | Should -Be 48
    }

    It "skips query validation, so a new environment's workspace without the table doesn't fail the deploy" {
        foreach ($r in @($script:Failed, $script:Missed)) {
            $r.properties.parameters.skipQueryValidation.value | Should -BeTrue
        }
    }
}

Describe "ofs-spl's units use the job run alerts" {
    It "<_> deploys the alerts for the ofs-spl job on its tier's environment" -ForEach @(
        "workloads/field-services/nonprod/rg-ofs-spl-dev",
        "workloads/field-services/nonprod/rg-ofs-spl-qa",
        "workloads/field-services/nonprod/rg-ofs-spl-uat",
        "workloads/field-services/prod/rg-ofs-spl-prod"
    ) {
        $text = Get-Content -Raw (Join-Path $script:RepoRoot "$_/main.bicep")
        $text | Should -Match "module jobRunAlerts '../../../../modules/alerts-job-runs/main.bicep'"
        $param = Get-Content -Raw (Join-Path $script:RepoRoot "$_/main.bicepparam")
        $param | Should -Match "param jobAlertsEnabled = true"
    }
}
