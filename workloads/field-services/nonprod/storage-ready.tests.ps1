#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for Field Services' non-prod storage readiness (plan S-1,
docs/plans/storage-in-requests.md), declared in rg-fieldservices-shared. No
Azure access needed; runs in CI.

.DESCRIPTION
2026-11-11, Joel's D2-D4:
- D2: one /28 snet-pe-nonprod inside the VNet's last free block,
  10.240.43.192/26, shared by the three tiers, with private-endpoint network
  policies Disabled and its own NSG (modules/domain-network's shape);
- D3: the VNet linked to the blob zone in Pike-Network-Group (the zone the
  hub uses, as rg-mdm-shared links MDM's VNet), as a new, tagged link;
- D4: one account per tier through modules/app-storage, with its private
  endpoint in snet-pe-nonprod and no containers (requests add theirs). All
  three live in rg-fieldservices-shared (Joel, 2026-11-11): the adopted tier
  units pin piketrack-api's exported image (GAPS #68) and stay untouched.
These units are in adoption mode: the new resources carry the platform's
tags, and nothing adopted changes. domains/field-services.json's storage
blocks must name the accounts these units create; platform-mcp's topology
test checks that from the other side.

Run: Invoke-Pester workloads/field-services/nonprod/storage-ready.tests.ps1 -Output Detailed
#>

BeforeDiscovery {
    $script:Tiers = @(
        @{ Tier = "dev" }
        @{ Tier = "qa" }
        @{ Tier = "uat" }
    )
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../../..")).Path
    $script:BlobZone = "/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-network-group/providers/Microsoft.Network/privateDnsZones/privatelink.blob.core.windows.net"

    function Build-Arm([string]$File) {
        $json = & az bicep build --file $File --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for $File" }
        ($json -join "`n") | ConvertFrom-Json -AsHashtable
    }
    function Get-Resources($Arm) {
        if ($Arm.resources -is [System.Collections.IDictionary]) { @($Arm.resources.Values) } else { @($Arm.resources) }
    }

    # IPv4 CIDR helpers: [first, last] as unsigned integers.
    function Get-Range([string]$Cidr) {
        $ip, $bits = $Cidr -split "/"
        $b = ([System.Net.IPAddress]::Parse($ip)).GetAddressBytes()
        [uint64]$n = ([uint64]$b[0] -shl 24) + ([uint64]$b[1] -shl 16) + ([uint64]$b[2] -shl 8) + [uint64]$b[3]
        [uint64]$size = [math]::Pow(2, 32 - [int]$bits)
        @($n, ($n + $size - 1))
    }
    function Test-Inside([string]$Inner, [string]$Outer) {
        $i = Get-Range $Inner; $o = Get-Range $Outer
        $i[0] -ge $o[0] -and $i[1] -le $o[1]
    }
    # PowerShell names are case-insensitive: the ranges can't reuse the params' names.
    function Test-Overlap([string]$First, [string]$Second) {
        $x = Get-Range $First; $y = Get-Range $Second
        $x[0] -le $y[1] -and $y[0] -le $x[1]
    }

    $script:Shared = Get-Resources (Build-Arm (Join-Path $PSScriptRoot "rg-fieldservices-shared/main.bicep"))
    $script:Vnet = @($script:Shared | Where-Object { $_.type -eq "Microsoft.Network/virtualNetworks" })[0]
    $script:Subnets = @($script:Vnet.properties.subnets)
    $script:Pe = @($script:Subnets | Where-Object { $_.name -eq "snet-pe-nonprod" })[0]
    $script:Domain = Get-Content (Join-Path $script:RepoRoot "domains/field-services.json") -Raw | ConvertFrom-Json -AsHashtable
}

Describe "rg-fieldservices-shared: snet-pe-nonprod (D2)" {
    It "is one /28 inside the last free block, 10.240.43.192/26" {
        @($script:Subnets | Where-Object { $_.name -eq "snet-pe-nonprod" }).Count | Should -Be 1
        $script:Pe.properties.addressPrefix | Should -Match "/28$"
        Test-Inside $script:Pe.properties.addressPrefix "10.240.43.192/26" | Should -BeTrue
    }

    It "is inside the VNet's address space" {
        Test-Inside $script:Pe.properties.addressPrefix $script:Vnet.properties.addressSpace.addressPrefixes[0] | Should -BeTrue
    }

    It "overlaps no other subnet on the VNet" {
        foreach ($s in $script:Subnets | Where-Object { $_.name -ne "snet-pe-nonprod" }) {
            Test-Overlap $script:Pe.properties.addressPrefix $s.properties.addressPrefix | Should -BeFalse -Because $s.name
        }
    }

    It "keeps the six adopted subnets at their live ranges" {
        $live = @{
            "snet-cae-dev" = "10.240.40.0/24"; "snet-cae-qa" = "10.240.41.0/24"; "snet-cae-uat" = "10.240.42.0/24"
            "snet-postgres-dev" = "10.240.43.0/26"; "snet-postgres-qa" = "10.240.43.64/26"; "snet-postgres-uat" = "10.240.43.128/26"
        }
        $script:Subnets.Count | Should -Be 7
        foreach ($name in $live.Keys) {
            @($script:Subnets | Where-Object { $_.name -eq $name })[0].properties.addressPrefix | Should -Be $live[$name]
        }
    }

    It "has private-endpoint network policies Disabled, and no delegation or service endpoints" {
        $script:Pe.properties.privateEndpointNetworkPolicies | Should -Be "Disabled"
        $script:Pe.properties.ContainsKey("delegations") | Should -BeFalse
        $script:Pe.properties.ContainsKey("serviceEndpoints") | Should -BeFalse
    }

    It "has no default outbound access (Azure.VNET.PrivateSubnet)" {
        $script:Pe.properties.defaultOutboundAccess | Should -BeFalse
    }

    It "uses the VNet's route table to the hub firewall" {
        $script:Pe.properties.routeTable.id | Should -Match "rt-vnet-fieldservices-nonprod-eastus2-001"
    }

    It "has its own NSG, denying outbound management protocols, with the platform's tags" {
        $script:Pe.properties.networkSecurityGroup.id | Should -Match "nsg-fieldservices-snet-pe-nonprod"
        $nsg = @($script:Shared | Where-Object { $_.type -eq "Microsoft.Network/networkSecurityGroups" })
        $nsg.Count | Should -Be 1
        $nsg[0].name | Should -Be "nsg-fieldservices-snet-pe-nonprod"
        $rule = $nsg[0].properties.securityRules[0]
        $rule.properties.direction | Should -Be "Outbound"
        $rule.properties.access | Should -Be "Deny"
        @($rule.properties.destinationPortRanges | Sort-Object) | Should -Be @("22", "3389", "5985", "5986")
        $nsg[0].tags | Should -Be "[variables('platformTags')]"
    }

    It "is covered by Field Services' block in platform/ipam/ipam.json" {
        $ipam = Get-Content (Join-Path $script:RepoRoot "platform/ipam/ipam.json") -Raw | ConvertFrom-Json -AsHashtable
        $block = @($ipam.blocks | Where-Object { $_.unit -eq "workloads/field-services/nonprod/rg-fieldservices-shared" })
        $block.Count | Should -Be 1
        $block[0].owner | Should -Be "field-services"
        Test-Inside $script:Pe.properties.addressPrefix $block[0].cidr | Should -BeTrue
    }
}

Describe "rg-fieldservices-shared: blob zone link (D3)" {
    BeforeAll {
        $script:Link = @($script:Shared | Where-Object {
                $_.type -eq "Microsoft.Resources/deployments" -and $_.properties.parameters.zoneName.value -eq "privatelink.blob.core.windows.net"
            })
    }

    It "links the VNet to the blob zone in Pike-Network-Group, the one MDM's VNet and the hub use" {
        $script:Link.Count | Should -Be 1
        $script:Link[0].subscriptionId | Should -Be "b0581a21-6e46-4017-b0f1-3530d11b35b3"
        $script:Link[0].resourceGroup | Should -Be "pike-network-group"
        $script:Link[0].properties.parameters.linkName.value | Should -Be "link-vnet-fieldservices-nonprod"
        $script:Link[0].properties.parameters.virtualNetworkId.value | Should -Match "vnet-fieldservices-nonprod-eastus2-001"
    }

    It "is a new link, so it carries the platform's tags (not adoptUntagged)" {
        $script:Link[0].properties.parameters.ContainsKey("adoptUntagged") | Should -BeFalse
        $p = $script:Link[0].properties.parameters
        $p.costCenter.value | Should -Be "[variables('platformTags').CostCenter]"
        $p.owner.value | Should -Be "[variables('platformTags').Owner]"
    }

    It "doesn't auto-register VMs (privatelink zones hold only service records)" {
        $script:Link[0].properties.parameters.ContainsKey("registrationEnabled") | Should -BeFalse
    }
}

Describe "rg-fieldservices-shared: <Tier>'s storage account (D4)" -ForEach $script:Tiers {
    BeforeAll {
        $script:Call = @($script:Shared | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.name -eq "storage-$Tier" })
        $script:P = $script:Call[0].properties.parameters
    }

    It "is one modules/app-storage call in rg-fieldservices-shared itself" {
        $script:Call.Count | Should -Be 1
        $script:Call[0].ContainsKey("resourceGroup") | Should -BeFalse
        $script:Call[0].properties.template.parameters.ContainsKey("grants") | Should -BeTrue
    }

    It "keeps the tier in the account name, through a short slug that keeps region and instance" {
        $script:P.workloadName.value | Should -Be "fieldsvc"
        $script:P.environment.value | Should -Be $Tier
        $name = "stfieldsvc$($Tier)eastus2001"
        $name.Length | Should -BeLessOrEqual 24
        $script:Domain.tiers[$Tier].storage.accountName | Should -Be $name
        $script:Domain.tiers[$Tier].storage.resourceGroupName | Should -Be "rg-fieldservices-shared"
    }

    It "puts the private endpoint in snet-pe-nonprod, registered in the Pike-Network-Group blob zone" {
        $script:P.privateEndpointSubnetId.value | Should -Be "[variables('peSubnetId')]"
        $script:P.privateDnsZoneId.value | Should -Be "[variables('blobZoneId')]"
    }

    It "sends diagnostics to the tier's own workspace" {
        $script:P.logAnalyticsWorkspaceId.value | Should -Be "/subscriptions/03614ca2-2e7d-4eb7-b2ec-293e243f9dc3/resourceGroups/rg-fieldservices-$Tier/providers/Microsoft.OperationalInsights/workspaces/log-fieldservices-$Tier-eastus2-001"
    }

    It "creates no containers (requests add theirs)" {
        $script:P.ContainsKey("grants") | Should -BeFalse
        @($script:Call[0].properties.template.parameters.grants.defaultValue).Count | Should -Be 0
    }

    It "tags the account with the platform's tags (it is new)" {
        $script:P.costCenter.value | Should -Be "[variables('platformTags').CostCenter]"
        $script:P.owner.value | Should -Be "[variables('platformTags').Owner]"
    }

    It "deploys after the VNet, which declares snet-pe-nonprod" {
        @($script:Call[0].dependsOn) -join " " | Should -Match "vnet-fieldservices-nonprod-eastus2-001"
    }
}

Describe "rg-fieldservices-shared: the subnet and zone the accounts use" {
    It "builds the endpoint subnet ID from the VNet that declares snet-pe-nonprod" {
        $arm = Build-Arm (Join-Path $PSScriptRoot "rg-fieldservices-shared/main.bicep")
        $arm.variables.peSubnetId | Should -Be "[format('{0}/subnets/snet-pe-nonprod', resourceId('Microsoft.Network/virtualNetworks', 'vnet-fieldservices-nonprod-eastus2-001'))]"
        $arm.variables.blobZoneId | Should -Be $script:BlobZone
    }
}

Describe "domains/field-services.json storage onboarding" {
    It "names the two storage roles the onboarding grant allows (PR #411)" {
        $script:Domain.onboarding.deploymentRecordsRoleGuid | Should -Be "8d34d6d8-46d2-5144-b576-37e7194756e3"
        $script:Domain.onboarding.blobContainersRoleGuid | Should -Be "cbc35794-581f-5391-9f5d-7a1341b5c1e8"
    }
}
