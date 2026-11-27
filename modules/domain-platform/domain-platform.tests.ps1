#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for modules/domain-platform, a domain's platform (new-domain
plan A-3). No Azure access needed; runs in CI.

.DESCRIPTION
Three files, because a tier's components sit between its environment and the
services that grant them access:
- band.bicep: the band's container registry;
- tier.bicep: the tier's workspace (or the band's central one, ADR-0014) and
  its Container Apps environment;
- tier-services.bicep: App Insights, and optionally Service Bus and blob
  storage, granting the components' identities.

MDM's rg-mdm-shared and rg-mdm-dev were moved onto it with zero change: each
nested deployment keeps the name the unit used and deploys the same module
template as before. These tests pin that, so a later edit to the module
can't quietly change a live domain's platform.

Run: Invoke-Pester modules/domain-platform/domain-platform.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path

    function Get-Arm([string]$Path) {
        $json = & az bicep build --file $Path --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for $Path" }
        ($json -join "`n") | ConvertFrom-Json -AsHashtable
    }
    function Get-Resources($Arm) {
        if ($Arm.resources -is [System.Collections.IDictionary]) { @($Arm.resources.Values) } else { @($Arm.resources) }
    }
    function Get-Deployment($Arm, [string]$Name) {
        @(Get-Resources $Arm | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.name -eq $Name })[0]
    }
    function Get-DeploymentNames($Arm) {
        @(Get-Resources $Arm | Where-Object { $_.type -eq "Microsoft.Resources/deployments" } | ForEach-Object { $_.name } | Sort-Object)
    }
    function ConvertTo-Canonical($Value) { $Value | ConvertTo-Json -Depth 100 -Compress }

    $script:Band = Get-Arm (Join-Path $PSScriptRoot "band.bicep")
    $script:Tier = Get-Arm (Join-Path $PSScriptRoot "tier.bicep")
    $script:Services = Get-Arm (Join-Path $PSScriptRoot "tier-services.bicep")
    $script:Modules = @{
        registry = Get-Arm (Join-Path $script:RepoRoot "modules/container-registry/main.bicep")
        containerApps = Get-Arm (Join-Path $script:RepoRoot "modules/container-apps/main.bicep")
        appInsights = Get-Arm (Join-Path $script:RepoRoot "modules/app-insights/main.bicep")
        serviceBus = Get-Arm (Join-Path $script:RepoRoot "modules/service-bus/main.bicep")
        storage = Get-Arm (Join-Path $script:RepoRoot "modules/app-storage/main.bicep")
    }
}

Describe "modules/domain-platform nested deployments" {
    # The names rg-mdm-shared and rg-mdm-dev deployed before the move. AVM's
    # own nested names derive from them, so keeping them keeps those too.
    It "<File> deploys exactly <Names>" -ForEach @(
        @{ File = "band"; Names = @("registry") }
        @{ File = "tier"; Names = @("container-apps-environment", "log-analytics") }
        @{ File = "services"; Names = @("app-insights", "service-bus", "storage") }
    ) {
        $arm = @{ band = $script:Band; tier = $script:Tier; services = $script:Services }[$File]
        Get-DeploymentNames $arm | Should -Be $Names
    }

    It "<Name> deploys <Module>'s own template, unmodified" -ForEach @(
        @{ File = "band"; Name = "registry"; Module = "registry" }
        @{ File = "tier"; Name = "container-apps-environment"; Module = "containerApps" }
        @{ File = "services"; Name = "app-insights"; Module = "appInsights" }
        @{ File = "services"; Name = "service-bus"; Module = "serviceBus" }
        @{ File = "services"; Name = "storage"; Module = "storage" }
    ) {
        $arm = @{ band = $script:Band; tier = $script:Tier; services = $script:Services }[$File]
        ConvertTo-Canonical (Get-Deployment $arm $Name).properties.template | Should -Be (ConvertTo-Canonical $script:Modules[$Module])
    }
}

Describe "modules/domain-platform tier.bicep" {
    It "creates the tier's own workspace only when no workspace is passed (ADR-0014)" {
        $law = Get-Deployment $script:Tier "log-analytics"
        $law.condition | Should -Be "[variables('ownWorkspace')]"
        $script:Tier.variables.ownWorkspace | Should -Be "[empty(parameters('logAnalyticsWorkspaceId'))]"
        $script:Tier.parameters.logAnalyticsWorkspaceId.defaultValue | Should -Be ""
    }

    It "keeps local auth on the tier's own workspace (the environment's log destination uses the shared key)" {
        (Get-Deployment $script:Tier "log-analytics").properties.parameters.features.value.disableLocalAuth | Should -BeFalse
    }

    It "names the tier's own workspace log-DOMAIN-TIER-eastus2-001" {
        (Get-Deployment $script:Tier "log-analytics").properties.parameters.name.value |
            Should -Be "[format('log-{0}-{1}-{2}-001', parameters('workloadName'), parameters('environment'), variables('regionCode'))]"
    }

    It "sends the environment's logs to whichever workspace applies" {
        # Bicep inlines the workspaceId variable, since it reads a module output.
        [string](Get-Deployment $script:Tier "container-apps-environment").properties.parameters.logAnalyticsWorkspaceId |
            Should -Be "[if(variables('ownWorkspace'), createObject('value', reference('logAnalytics').outputs.resourceId.value), createObject('value', parameters('logAnalyticsWorkspaceId')))]"
    }

    It "keeps the environment closed to the internet unless a caller decides otherwise" {
        $script:Tier.parameters.publicNetworkAccess.defaultValue | Should -Be "Disabled"
    }
}

Describe "modules/domain-platform tier-services.bicep" {
    It "always creates App Insights, on the tier's workspace" {
        $appi = Get-Deployment $script:Services "app-insights"
        $appi.condition | Should -BeNullOrEmpty
        $appi.properties.parameters.logAnalyticsWorkspaceId.value | Should -Be "[parameters('logAnalyticsWorkspaceId')]"
    }

    It "creates <Name> only when <Switch> is on, off by default" -ForEach @(
        @{ Name = "service-bus"; Switch = "serviceBusEnabled" }
        @{ Name = "storage"; Switch = "storageEnabled" }
    ) {
        (Get-Deployment $script:Services $Name).condition | Should -Be "[parameters('$Switch')]"
        $script:Services.parameters[$Switch].defaultValue | Should -BeFalse
    }

    It "grants nothing unless asked: <Param> defaults to empty" -ForEach @(
        @{ Param = "metricsPublisherPrincipalIds" }
        @{ Param = "serviceBusGrants" }
        @{ Param = "storageGrants" }
    ) {
        @($script:Services.parameters[$Param].defaultValue).Count | Should -Be 0
    }
}

Describe "MDM's units on modules/domain-platform" {
    BeforeAll {
        $script:Dev = Get-Arm (Join-Path $script:RepoRoot "workloads/mdm/nonprod/rg-mdm-dev/main.bicep")
        $script:Shared = Get-Arm (Join-Path $script:RepoRoot "workloads/mdm/nonprod/rg-mdm-shared/main.bicep")
        $script:DevNames = Get-DeploymentNames $script:Dev
    }

    It "rg-mdm-shared deploys its registry only through band.bicep" {
        Get-DeploymentNames $script:Shared | Should -Be @("domain-network", "domain-platform")
        ConvertTo-Canonical (Get-Deployment $script:Shared "domain-platform").properties.template | Should -Be (ConvertTo-Canonical $script:Band)
    }

    It "rg-mdm-dev deploys <Name> only through the module" -ForEach @(
        @{ Name = "log-analytics" }, @{ Name = "container-apps-environment" }, @{ Name = "app-insights" }, @{ Name = "service-bus" }, @{ Name = "storage" }
    ) {
        $script:DevNames | Should -Not -Contain $Name
    }

    It "rg-mdm-dev deploys tier.bicep as 'domain-platform' and tier-services.bicep as 'domain-platform-services', unmodified" {
        ConvertTo-Canonical (Get-Deployment $script:Dev "domain-platform").properties.template | Should -Be (ConvertTo-Canonical $script:Tier)
        ConvertTo-Canonical (Get-Deployment $script:Dev "domain-platform-services").properties.template | Should -Be (ConvertTo-Canonical $script:Services)
    }

    It "rg-mdm-dev keeps its own workspace (ADR-0014: existing workspaces stay as they run)" {
        (Get-Deployment $script:Dev "domain-platform").properties.parameters.Keys | Should -Not -Contain "logAnalyticsWorkspaceId"
    }

    It "rg-mdm-dev keeps its Service Bus namespace and storage account on" {
        $p = (Get-Deployment $script:Dev "domain-platform-services").properties.parameters
        $p.serviceBusEnabled.value | Should -BeTrue
        $p.storageEnabled.value | Should -BeTrue
    }

    It "rg-mdm-dev's environment stays public (Joel, 2026-11-18, CTE26-227)" {
        (Get-Deployment $script:Dev "domain-platform").properties.parameters.publicNetworkAccess.value | Should -Be "Enabled"
    }
}
