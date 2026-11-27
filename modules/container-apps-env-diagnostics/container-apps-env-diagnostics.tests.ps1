#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for modules/container-apps-env-diagnostics and the Field
Services environments that use it. No Azure access needed; runs in CI.

.DESCRIPTION
Field Services' four Container Apps environments use the 'azure-monitor'
logs destination, so their diagnostic setting decides where their console
and system logs go. The settings were made in the portal; they were codified
as live on 2026-11-19 (what-if NoChange on all four). These tests pin:
- the setting's shape: both log categories and AllMetrics on, the other
  categories listed and off (as Azure returns them);
- each Field Services unit's environment keeps the 'azure-monitor'
  destination, and its setting names that environment and a workspace.

Run: Invoke-Pester modules/container-apps-env-diagnostics/container-apps-env-diagnostics.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path

    function Get-ArmResources([string]$File) {
        $json = & az bicep build --file $File --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for $File" }
        $arm = ($json -join "`n") | ConvertFrom-Json -AsHashtable
        if ($arm.resources -is [System.Collections.IDictionary]) { @($arm.resources.Values) } else { @($arm.resources) }
    }

    $script:Arm = (& az bicep build --file (Join-Path $PSScriptRoot "main.bicep") --stdout 2>$null) -join "`n" | ConvertFrom-Json -AsHashtable
    $res = $script:Arm.resources
    $all = if ($res -is [System.Collections.IDictionary]) { @($res.Values) } else { @($res) }
    $script:Setting = @($all |
        Where-Object { $_.type -eq "Microsoft.Insights/diagnosticSettings" })[0]
}

Describe "modules/container-apps-env-diagnostics" {
    It "is one diagnostic setting on the environment" {
        $script:Setting | Should -Not -BeNullOrEmpty
        $script:Setting.scope | Should -Match "Microsoft.App/managedEnvironments"
        $script:Arm.parameters.settingName.defaultValue | Should -Match "diag-"
    }

    It "turns on console logs, system logs and AllMetrics" {
        $script:Arm.variables.enabledLogCategories | Should -Be @("ContainerAppConsoleLogs", "ContainerAppSystemLogs")
        $script:Setting.properties.metrics.Count | Should -Be 1
        $script:Setting.properties.metrics[0].category | Should -Be "AllMetrics"
        $script:Setting.properties.metrics[0].enabled | Should -BeTrue
    }

    It "lists the other categories off, as Azure returns them" {
        $script:Arm.variables.disabledLogCategories | Should -Contain "ContainerAppHTTPLogs"
        $script:Arm.variables.disabledLogCategories | Should -Not -Contain "ContainerAppConsoleLogs"
        $script:Arm.variables.disabledLogCategories | Should -Not -Contain "ContainerAppSystemLogs"
    }
}

Describe "Field Services environments' diagnostic settings" {
    It "<Unit> keeps the azure-monitor destination and sets its environment's diagnostic setting" -ForEach @(
        @{ Unit = "workloads/field-services/nonprod/rg-fieldservices-dev"; Tier = "dev" }
        @{ Unit = "workloads/field-services/nonprod/rg-fieldservices-qa"; Tier = "qa" }
        @{ Unit = "workloads/field-services/nonprod/rg-fieldservices-uat"; Tier = "uat" }
        @{ Unit = "workloads/field-services/prod/rg-fieldservices-prod"; Tier = "prod" }
    ) {
        $all = Get-ArmResources (Join-Path $script:RepoRoot "$Unit/main.bicep")
        $cae = @($all | Where-Object { $_.type -eq "Microsoft.App/managedEnvironments" })[0]
        $cae.name | Should -Be "cae-fieldservices-$Tier-eastus2-001"
        $cae.properties.appLogsConfiguration.destination | Should -Be "azure-monitor" -Because "with azure-monitor, the diagnostic setting is what sends the logs"

        $diag = @($all | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.name -eq "diag-cae-fieldservices-$Tier-eastus2-001" })[0]
        $diag | Should -Not -BeNullOrEmpty
        $diag.properties.parameters.environmentName.value | Should -Match "cae_fieldservices_$($Tier)_eastus2_001|cae-fieldservices-$Tier-eastus2-001"
        $diag.properties.parameters.workspaceId.value | Should -Match "log_fieldservices_$($Tier)_eastus2_001|log-fieldservices-$Tier-eastus2-001"
    }
}
