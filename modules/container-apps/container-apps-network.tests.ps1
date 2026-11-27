#Requires -Modules Pester

<#
.SYNOPSIS
Static tests: how a Container Apps environment is reached. No Azure access
needed; runs in CI.

.DESCRIPTION
Found 2026-11-02: modules/container-apps never set publicNetworkAccess, so
every environment took AVM 0.16.0's default, Disabled, and had no private
endpoint either. MDM dev's environment was unreachable from every network
for two weeks. These tests pin the module's explicit setting and private
endpoint, and rg-mdm-dev's wiring: public access behind Entra sign-in and
no private endpoint on the environment (Azure refuses both together), with
the deploy identity granted join on the zones rg-mdm-dev still points at.

Run: Invoke-Pester modules/container-apps/container-apps-network.tests.ps1 -Output Detailed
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

    function Get-Params([string]$File) {
        $out = & az bicep build-params --file $File --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build-params failed for $File" }
        ((($out -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
    }

    $json = & az bicep build --file (Join-Path $PSScriptRoot "main.bicep") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for modules/container-apps/main.bicep" }
    $script:Module = ($json -join "`n") | ConvertFrom-Json -AsHashtable
    $all = if ($script:Module.resources -is [System.Collections.IDictionary]) { $script:Module.resources.Values } else { $script:Module.resources }
    $script:Cae = @($all | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.properties.parameters.ContainsKey("appLogsConfiguration") })[0]

    $script:MdmDev = "workloads/mdm/nonprod/rg-mdm-dev"
    $script:DevParams = Get-Params (Join-Path $script:RepoRoot "$script:MdmDev/main.bicepparam")
}

Describe "modules/container-apps network access" {
    It "sets publicNetworkAccess itself instead of taking the AVM default" {
        $script:Cae.properties.parameters.publicNetworkAccess.value | Should -Be "[parameters('publicNetworkAccess')]"
    }

    It "defaults publicNetworkAccess to Disabled, what every live environment already has" {
        $script:Module.parameters.publicNetworkAccess.defaultValue | Should -Be "Disabled"
        $script:Module.parameters.publicNetworkAccess.allowedValues | Should -Be @("Enabled", "Disabled")
    }

    It "creates a private endpoint only when privateEndpointSubnetId is set" {
        $pe = [string]$script:Cae.properties.parameters.privateEndpoints
        $pe | Should -Match "^\[if\(empty\(parameters\('privateEndpointSubnetId'\)\), createObject\('value', createArray\(\)\)"
    }

    It "names it pe-cae-{workload}-{env} and registers it in privateDnsZoneId" {
        $pe = [string]$script:Cae.properties.parameters.privateEndpoints
        $pe | Should -Match "'name', format\('pe-cae-\{0\}-\{1\}', parameters\('workloadName'\), parameters\('environment'\)\)"
        $pe | Should -Match "'subnetResourceId', parameters\('privateEndpointSubnetId'\)"
        $pe | Should -Match "'privateDnsZoneResourceId', parameters\('privateDnsZoneId'\)"
    }
}

Describe "rg-mdm-dev is public behind Entra sign-in, with no private endpoint on the environment" {
    BeforeAll {
        # The environment comes from modules/domain-platform tier.bicep (new-domain
        # plan A-3), deployed as 'domain-platform'; the unit sets its public access.
        $script:DevPlatform = @(Get-ArmResources (Join-Path $script:RepoRoot "$script:MdmDev/main.bicep") |
            Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.name -eq "domain-platform" })[0]
        $inner = if ($script:DevPlatform.properties.template.resources -is [System.Collections.IDictionary]) { $script:DevPlatform.properties.template.resources.Values } else { $script:DevPlatform.properties.template.resources }
        $script:DevCae = @($inner | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.name -eq "container-apps-environment" })[0]
    }

    # Joel Schrock, 2026-11-18 (CTE26-227): Pike people reach admin-ui
    # directly, with Entra sign-in as the gate; MDM's other apps are internal.
    # 2026-11-19: Azure refuses publicNetworkAccess Enabled on an environment
    # with a private endpoint (#496's deploy failed on exactly that).
    It "turns public access on and passes no private endpoint to the environment" {
        $p = $script:DevCae.properties.parameters
        $p.publicNetworkAccess.value | Should -Be "[parameters('publicNetworkAccess')]"
        $script:DevPlatform.properties.parameters.publicNetworkAccess.value | Should -Be "Enabled"
        $p.ContainsKey("privateEndpointSubnetId") | Should -BeFalse
        $p.ContainsKey("privateDnsZoneId") | Should -BeFalse
        $script:DevParams.ContainsKey("containerAppsPrivateDnsZoneId") | Should -BeFalse
    }

    It "keeps snet-pe-dev for the storage account's endpoint, in a subnet rg-mdm-shared creates, with no delegation" {
        $subnetId = $script:DevParams.privateEndpointSubnetId.value
        $subnetId | Should -Match "/resourceGroups/rg-mdm-shared/providers/Microsoft.Network/virtualNetworks/vnet-mdm-dev-eastus2-001/subnets/snet-pe-dev$"
        $shared = Get-Params (Join-Path $script:RepoRoot "workloads/mdm/nonprod/rg-mdm-shared/main.bicepparam")
        $subnet = @($shared.tierSubnets.value | Where-Object { $_.name -eq ($subnetId -split "/")[-1] })
        $subnet.Count | Should -Be 1
        $subnet[0].delegation | Should -BeNullOrEmpty
    }

    It "grants the deploy identity join on every zone rg-mdm-dev points at (<Param>)" -ForEach @(
        @{ Param = "postgresPrivateDnsZoneId" }
    ) {
        # The hub zone joins are a cloud team lead's deploy, apart from the
        # pipeline-applied grant (zone-instances/, 2026-11-09).
        $grant = Get-Params (Join-Path $script:RepoRoot "modules/iac-deploy-workloads-nonprod-rg-grant/zone-instances/mdm-nonprod-rg-mdm-dev.bicepparam")
        $grant.privateDnsZoneIds.value | Should -Contain $script:DevParams[$Param].value
    }
}
