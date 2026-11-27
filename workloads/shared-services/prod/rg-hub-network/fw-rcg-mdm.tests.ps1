#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for MDM's rule collection group on the hub firewall
(fw-rcg-mdm.bicep). No Azure access needed; runs in CI.

.DESCRIPTION
2026-11-04: fw-hub denied MDM's Service Bus AMQP (TCP 5671) because no rule
covered it. These tests pin the rule to what was approved, so it can't
quietly widen on a shared prod firewall:
- allow only, TCP 5671 only, to MDM dev's namespace FQDN only;
- from snet-cae-dev only;
- a priority no other group on the policy uses;
- included by the hub unit, after every other group (a policy takes one
  rule collection group write at a time).

Run: Invoke-Pester workloads/shared-services/prod/rg-hub-network/fw-rcg-mdm.tests.ps1 -Output Detailed
#>

BeforeAll {
    $json = & az bicep build --file (Join-Path $PSScriptRoot "fw-rcg-mdm.bicep") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for fw-rcg-mdm.bicep" }
    $script:Group = @((($json -join "`n") | ConvertFrom-Json -AsHashtable).resources |
        Where-Object { $_.type -eq "Microsoft.Network/firewallPolicies/ruleCollectionGroups" })[0]
    $script:Rules = @($script:Group.properties.ruleCollections | ForEach-Object { $_.rules })

    $json = & az bicep build --file (Join-Path $PSScriptRoot "main.bicep") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for rg-hub-network/main.bicep" }
    $hub = ($json -join "`n") | ConvertFrom-Json -AsHashtable
    $script:HubGroups = @($hub.resources | Where-Object { $_.type -eq "Microsoft.Network/firewallPolicies/ruleCollectionGroups" })
    $script:MdmModule = @($hub.resources | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.name -eq "fw-rcg-mdm" })[0]
}

Describe "hub firewall: MDM rule collection group" {
    It "allows, never denies" {
        foreach ($rc in $script:Group.properties.ruleCollections) { $rc.action.type | Should -Be "Allow" }
    }

    It "has exactly one rule: snet-cae-dev to MDM dev's namespace on TCP 5671" {
        $script:Rules.Count | Should -Be 1
        $r = $script:Rules[0]
        $r.ruleType | Should -Be "NetworkRule"
        $r.ipProtocols | Should -Be @("TCP")
        $r.sourceAddresses | Should -Be @("10.240.44.0/24")
        $r.destinationFqdns | Should -Be @("sb-mdm-dev-eastus2-001.servicebus.windows.net")
        $r.destinationPorts | Should -Be @("5671")
        $r.ContainsKey("destinationAddresses") | Should -BeFalse
    }

    It "uses a priority no other group on the policy uses" {
        $others = @($script:HubGroups | ForEach-Object { $_.properties.priority })
        $others.Count | Should -BeGreaterThan 0
        $others | Should -Not -Contain $script:Group.properties.priority
    }

    It "is included by the hub unit after every other rule collection group" {
        $script:MdmModule | Should -Not -BeNullOrEmpty
        $script:HubGroups.Count | Should -BeGreaterThan 0
        foreach ($g in $script:HubGroups) {
            $leaf = [regex]::Match($g.name, "'([^']+)'\)\]$").Groups[1].Value
            @($script:MdmModule.dependsOn | Where-Object { $_ -match "ruleCollectionGroups', 'pol-fw-hub', '$leaf'\)\]$" }).Count | Should -Be 1 -Because $leaf
        }
    }
}
