#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for modules/alerts-container-apps. No Azure access needed; runs
in CI.

.DESCRIPTION
The image-pull alert queries ContainerAppSystemLogs_CL, a table that only
exists once a Container Apps environment has sent logs to the workspace.
Against a new workspace Azure rejects the query at deploy time unless query
validation is skipped (found 2026-10-30: rg-mdm-dev's first deploy with its
own workspace failed on all five image-pull alerts).

Run: Invoke-Pester modules/alerts-container-apps/alerts.tests.ps1 -Output Detailed
#>

BeforeAll {
    $json = & az bicep build --file (Join-Path $PSScriptRoot "main.bicep") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for modules/alerts-container-apps/main.bicep" }
    $arm = ($json -join "`n") | ConvertFrom-Json -AsHashtable
    $all = if ($arm.resources -is [System.Collections.IDictionary]) { $arm.resources.Values } else { $arm.resources }
    $script:LogAlerts = @($all | Where-Object {
        $_.type -eq "Microsoft.Resources/deployments" -and
        ($_.properties.parameters.criterias | ConvertTo-Json -Depth 10) -match "_CL"
    })
}

Describe "modules/alerts-container-apps log alerts" {
    It "has at least one alert that queries a Container Apps log table" {
        $script:LogAlerts.Count | Should -BeGreaterThan 0
    }

    It "skips query validation on every alert that queries a Container Apps log table" {
        foreach ($a in $script:LogAlerts) {
            $a.properties.parameters.skipQueryValidation.value | Should -Be $true -Because "$($a.name) queries a table a new workspace doesn't have yet"
        }
    }
}
