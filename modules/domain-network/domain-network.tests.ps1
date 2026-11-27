#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for modules/domain-network, a domain's shared spoke network for
one band (new-domain plan A-2). No Azure access needed; runs in CI.

.DESCRIPTION
The module was factored out of workloads/mdm/nonprod/rg-mdm-shared with zero
change to what that unit deploys: same resources, same properties, and the
same nested deployment names ('network', 'dns-link-<zone>'). These tests pin
what made that true, so a later edit to the module can't quietly change a
live domain's network:

- one NSG per tier subnet, with the deny-outbound-management rule and the
  mandatory tags, attached to its subnet;
- every subnet setting a tier entry carries reaches modules/network;
- the hub peering (both halves) and the route table to the hub firewall,
  through modules/network;
- each DNS zone link deployed into the zone's own subscription and
  resource group;
- rg-mdm-shared declares its network only through this module.

Run: Invoke-Pester modules/domain-network/domain-network.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path

    function Get-Arm([string]$Path) {
        $json = & az bicep build --file $Path --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for $Path" }
        ($json -join "`n") | ConvertFrom-Json -AsHashtable
    }
    # Resources compile to an array or, with symbolic names, an object.
    function Get-Resources($Arm) {
        if ($Arm.resources -is [System.Collections.IDictionary]) { @($Arm.resources.Values) } else { @($Arm.resources) }
    }

    $script:Arm = Get-Arm (Join-Path $PSScriptRoot "main.bicep")
    $script:All = Get-Resources $script:Arm
    $script:Nsg = @($script:All | Where-Object { $_.type -eq "Microsoft.Network/networkSecurityGroups" })[0]
    $script:Network = @($script:All | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.name -eq "network" })[0]
    $script:DnsLinks = @($script:All | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.name -like "*dns-link-*" })[0]
    $script:Subnets = @($script:Arm.variables.copy | Where-Object { $_.name -eq "subnets" })[0]
}

Describe "modules/domain-network nested deployments" {
    # rg-mdm-shared deployed these names before the move; keeping them keeps
    # the deployments under them, and the AVM names derived from them, the same.
    It "deploys modules/network as 'network'" {
        $script:Network | Should -Not -BeNullOrEmpty
        $script:Network.properties.template | Should -Not -BeNullOrEmpty
    }

    It "names each DNS zone link deployment dns-link-ZONE" {
        $script:DnsLinks.name | Should -Be "[format('dns-link-{0}', last(split(parameters('privateDnsZoneIds')[copyIndex()], '/')))]"
    }

    It "deploys each DNS zone link into the zone's subscription and resource group" {
        $script:DnsLinks.subscriptionId | Should -Be "[split(parameters('privateDnsZoneIds')[copyIndex()], '/')[2]]"
        $script:DnsLinks.resourceGroup | Should -Be "[split(parameters('privateDnsZoneIds')[copyIndex()], '/')[4]]"
        $script:DnsLinks.copy.input ?? $script:DnsLinks.copy.count | Should -Match "privateDnsZoneIds"
    }

    It "links each zone to the VNet modules/network created" {
        [string]$script:DnsLinks.properties.parameters.virtualNetworkId.value | Should -Match "reference\('network'\)\.outputs\.vnetId\.value"
    }
}

Describe "modules/domain-network NSGs" {
    It "creates one NSG per tier subnet, named nsg-WORKLOAD-SUBNET" {
        $script:Nsg.copy.count | Should -Be "[length(parameters('tierSubnets'))]"
        $script:Nsg.name | Should -Be "[format('nsg-{0}-{1}', parameters('workloadName'), parameters('tierSubnets')[copyIndex()].name)]"
    }

    It "denies outbound management traffic (Azure.NSG.LateralTraversal)" {
        $rule = @($script:Nsg.properties.securityRules)[0]
        $rule.name | Should -Be "deny-outbound-management"
        $rule.properties.direction | Should -Be "Outbound"
        $rule.properties.access | Should -Be "Deny"
        $rule.properties.priority | Should -Be 200
        $rule.properties.destinationPortRanges | Should -Be @("22", "3389", "5985", "5986")
    }

    It "carries the mandatory tags, with Environment from the environment param" {
        $tags = $script:Nsg.tags
        foreach ($k in "CostCenter", "Environment", "Owner", "Application") { $tags.ContainsKey($k) | Should -BeTrue -Because "$k is mandatory" }
        $tags.Environment | Should -Be "[parameters('environment')]"
        $tags.ManagedBy | Should -Be "pike-platform"
    }

    It "attaches each tier's NSG to its subnet" {
        $script:Subnets.input.networkSecurityGroupResourceId | Should -Match "resourceId\('Microsoft\.Network/networkSecurityGroups', format\('nsg-\{0\}-\{1\}', parameters\('workloadName'\), parameters\('tierSubnets'\)\[copyIndex\('subnets'\)\]\.name\)\)"
    }
}

Describe "modules/domain-network subnets" {
    It "forwards <Key> from each tier entry" -ForEach @(
        @{ Key = "name" }
        @{ Key = "addressPrefix" }
        @{ Key = "delegation" }
        @{ Key = "privateEndpointNetworkPolicies" }
        @{ Key = "serviceEndpoints" }
    ) {
        $script:Subnets.input.ContainsKey($Key) | Should -BeTrue
        $script:Subnets.input[$Key] | Should -Match "parameters\('tierSubnets'\)\[copyIndex\('subnets'\)\]" -Because "the value must come from the tierSubnets entry"
    }

    It "requires delegation on every entry instead of defaulting it" {
        # tryGet would let a missing key fall back to no delegation, which
        # strips a live one on deploy.
        $script:Subnets.input.delegation | Should -Not -Match "tryGet"
    }

    It "hands modules/network the subnets, the hub VNet and the hub firewall" {
        $p = $script:Network.properties.parameters
        [string]$p.subnets.value | Should -Be "[variables('subnets')]"
        [string]$p.hubVnetResourceId.value | Should -Be "[parameters('hubVnetResourceId')]"
        [string]$p.hubFirewallPrivateIp.value | Should -Be "[parameters('hubFirewallPrivateIp')]"
        [string]$p.environment.value | Should -Be "[parameters('environment')]"
    }

    It "lets modules/network peer both halves to the hub" {
        # modules/network sets remotePeeringEnabled; this pins that the module
        # still deploys the template that does.
        ($script:Network.properties.template | ConvertTo-Json -Depth 100 -Compress) | Should -Match "'remotePeeringEnabled', true\(\)"
    }
}

Describe "rg-mdm-shared on modules/domain-network" {
    BeforeAll {
        $script:Unit = Get-Arm (Join-Path $script:RepoRoot "workloads/mdm/nonprod/rg-mdm-shared/main.bicep")
        $script:UnitAll = Get-Resources $script:Unit
        $script:Wrapper = @($script:UnitAll | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.name -eq "domain-network" })[0]
    }

    It "declares its network only through modules/domain-network" {
        $script:Wrapper | Should -Not -BeNullOrEmpty
        @($script:UnitAll | Where-Object { $_.type -like "Microsoft.Network/*" }).Count | Should -Be 0
        @($script:UnitAll | Where-Object { $_.type -eq "Microsoft.Resources/deployments" } | ForEach-Object { $_.name } | Sort-Object) |
            Should -Be @("domain-network", "domain-platform")
    }

    It "passes <Param> straight through from its own <From>" -ForEach @(
        @{ Param = "workloadName"; From = "workloadName" }
        @{ Param = "environment"; From = "networkEnvironment" }
        @{ Param = "addressPrefixes"; From = "addressPrefixes" }
        @{ Param = "tierSubnets"; From = "tierSubnets" }
        @{ Param = "logAnalyticsWorkspaceId"; From = "logAnalyticsWorkspaceId" }
        @{ Param = "hubVnetResourceId"; From = "hubVnetResourceId" }
        @{ Param = "hubFirewallPrivateIp"; From = "hubFirewallPrivateIp" }
        @{ Param = "privateDnsZoneIds"; From = "privateDnsZoneIds" }
        @{ Param = "privateDnsZoneLinkName"; From = "privateDnsZoneLinkName" }
        @{ Param = "costCenter"; From = "costCenter" }
        @{ Param = "owner"; From = "owner" }
        @{ Param = "applicationName"; From = "applicationName" }
    ) {
        [string]$script:Wrapper.properties.parameters[$Param].value | Should -Be "[parameters('$From')]"
    }

    It "deploys the module's own template, unmodified" {
        ($script:Wrapper.properties.template | ConvertTo-Json -Depth 100 -Compress) |
            Should -Be ($script:Arm | ConvertTo-Json -Depth 100 -Compress)
    }
}
