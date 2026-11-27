#Requires -Modules Pester

<#
.SYNOPSIS
Static test: every platform module that takes an `environment` parameter
accepts every Pike tier. No Azure access needed; runs in CI.

.DESCRIPTION
Pike's tiers are dev, qa, uat and prod. A module whose @allowed list is
missing one fails at deploy time for that tier (found 2026-11-05: qa and
uat database requests failed at the alerts job because
modules/alerts-database only allowed dev/stg/prod). Some modules still
allow stg too; removing it is a separate cleanup, so this test only
checks the four tiers are present. Modules on a different scheme
(container-registry's shared non-prod/prod registries) are skipped: only
lists that contain 'dev' are per-tier.

Run: Invoke-Pester modules/environments.tests.ps1 -Output Detailed
#>

BeforeDiscovery {
    $script:Modules = Get-ChildItem -Path $PSScriptRoot -Filter main.bicep -Recurse -Depth 1 |
        Where-Object { (Get-Content -Raw $_.FullName) -match '(?m)^param environment string' } |
        ForEach-Object { @{ Name = $_.Directory.Name; Path = $_.FullName } }
}

Describe "modules/<Name> environment parameter" -ForEach $script:Modules {
    BeforeAll {
        $json = & az bicep build --file $Path --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for modules/$Name/main.bicep" }
        $arm = ($json -join "`n") | ConvertFrom-Json -AsHashtable
        $script:Allowed = $arm.parameters.environment.allowedValues
    }

    It "accepts <_>" -ForEach @('dev', 'qa', 'uat', 'prod') {
        if ($script:Allowed -contains 'dev') {
            $script:Allowed | Should -Contain $_
        }
    }
}
