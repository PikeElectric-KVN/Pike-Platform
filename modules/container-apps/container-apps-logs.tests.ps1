#Requires -Modules Pester

<#
.SYNOPSIS
Static tests: a Container Apps environment's console and system logs can
reach its Log Analytics workspace. No Azure access needed; runs in CI.

.DESCRIPTION
Found 2026-10-31: rg-mdm-dev's workspace took the AVM default
features.disableLocalAuth = true. modules/container-apps sends logs through the
'log-analytics' destination, which authenticates with the workspace shared
key, so the workspace rejected every row and no ContainerApp*_CL table ever
appeared. These tests pin both halves: the module's destination, and local
auth on for every workspace a unit creates for that module.

Run: Invoke-Pester modules/container-apps/container-apps-logs.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path

    function Get-ArmResources([string]$File) {
        $json = & az bicep build --file $File --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for $File" }
        $arm = ($json -join "`n") | ConvertFrom-Json -AsHashtable
        # Resources compile to an array or, with symbolic names, an object.
        if ($arm.resources -is [System.Collections.IDictionary]) { $arm.resources.Values } else { $arm.resources }
    }
}

Describe "modules/container-apps log destination" {
    It "sends app logs through the 'log-analytics' destination (shared key)" {
        $cae = @(Get-ArmResources (Join-Path $PSScriptRoot "main.bicep") |
            Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.properties.parameters.ContainsKey("appLogsConfiguration") })[0]
        # If this changes to 'azure-monitor', workspaces may disable local auth
        # again, and every *_CL query (alerts, runbooks, tier-0 correlation)
        # has to move to the resource-specific tables.
        $cae.properties.parameters.appLogsConfiguration.value.destination | Should -Be "log-analytics"
    }
}

Describe "workspaces that receive Container Apps logs allow local auth" {
    It "<Unit> creates its workspace with features.disableLocalAuth = false" -ForEach @(
        @{ Unit = "workloads/mdm/nonprod/rg-mdm-dev" }
    ) {
        # The workspace comes from modules/domain-platform tier.bicep (new-domain
        # plan A-3), deployed as 'domain-platform'.
        $platform = @(Get-ArmResources (Join-Path $script:RepoRoot "$Unit/main.bicep") |
            Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.name -eq "domain-platform" })[0]
        $inner = if ($platform.properties.template.resources -is [System.Collections.IDictionary]) { $platform.properties.template.resources.Values } else { $platform.properties.template.resources }
        $ws = @($inner | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.name -eq "log-analytics" })[0]
        $ws | Should -Not -BeNullOrEmpty
        $ws.properties.parameters.ContainsKey("features") | Should -BeTrue -Because "the AVM default for features.disableLocalAuth is true, which blocks shared-key ingestion"
        $ws.properties.parameters.features.value.disableLocalAuth | Should -BeFalse
    }
}
