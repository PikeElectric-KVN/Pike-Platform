#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for modules/network: every subnet setting a caller passes must
reach the subnet. No Azure access needed; runs in CI.

.DESCRIPTION
Found 2026-10-30: the module dropped each subnet's `delegation`, so every
deploy of rg-mdm-shared would have stripped the live Container Apps
delegations (and created snet-postgres-dev without its Postgres one), and a
what-if noise rule hid the removal. A setting the module silently drops is
removed from the live subnet on the next deploy, so these tests pin the
pass-through. 2026-11-01: the same for serviceEndpoints (Azure added
Microsoft.Storage to snet-postgres-dev when Postgres was created), including
rg-mdm-shared's own tierSubnets-to-subnets mapping.

2026-11-02: rg-mdm-shared's private endpoint subnet must sit in free space
inside the VNet and carry no delegation.

Run: Invoke-Pester modules/network/network.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $json = & az bicep build --file (Join-Path $PSScriptRoot "main.bicep") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for modules/network/main.bicep" }
    $arm = ($json -join "`n") | ConvertFrom-Json -AsHashtable
    # Resources compile to an array or, with symbolic names, an object.
    $all = if ($arm.resources -is [System.Collections.IDictionary]) { $arm.resources.Values } else { $arm.resources }
    $vnet = @($all | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.properties.parameters.ContainsKey("subnets") })[0]
    # The per-subnet object the module hands the AVM VNet module.
    $script:SubnetMapping = $vnet.properties.parameters.subnets.copy[0].input

    # Keys a subnet entry may set, read from what the module forwards.
    $script:Forwarded = @([regex]::Matches($script:SubnetMapping, "createObject\(|'([A-Za-z]+)', (?:tryGet\(parameters\('subnets'\)\[copyIndex\('value'\)\], '\1'\)|parameters\('subnets'\)\[copyIndex\('value'\)\]\.\1)") |
        Where-Object { $_.Groups[1].Success } | ForEach-Object { $_.Groups[1].Value })
}

Describe "modules/network subnet pass-through" {
    It "forwards <Key> from each subnet entry" -ForEach @(
        @{ Key = "name" }
        @{ Key = "addressPrefix" }
        @{ Key = "networkSecurityGroupResourceId" }
        @{ Key = "delegation" }
        @{ Key = "privateEndpointNetworkPolicies" }
        @{ Key = "serviceEndpoints" }
    ) {
        $script:Forwarded | Should -Contain $Key
    }

    It "forwards every key the real callers set on a subnet (<Unit>)" -ForEach @(
        @{ Unit = "workloads/mdm/nonprod/rg-mdm-shared"; Param = "tierSubnets" }
    ) {
        $out = & az bicep build-params --file (Join-Path $script:RepoRoot "$Unit/main.bicepparam") --stdout 2>$null
        $LASTEXITCODE | Should -Be 0
        $params = ((($out -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
        $keys = @($params[$Param].value | ForEach-Object { $_.Keys }) | Sort-Object -Unique
        $keys.Count | Should -BeGreaterThan 0
        foreach ($k in $keys) { $script:Forwarded | Should -Contain $k -Because "$Unit sets '$k' on a subnet" }
    }

    # rg-mdm-shared's tierSubnets reach this module through
    # modules/domain-network since new-domain plan A-2.
    It "modules/domain-network forwards <Key> from tierSubnets to the module" -ForEach @(
        @{ Key = "delegation" }
        @{ Key = "privateEndpointNetworkPolicies" }
        @{ Key = "serviceEndpoints" }
    ) {
        $json = & az bicep build --file (Join-Path $script:RepoRoot "modules/domain-network/main.bicep") --stdout 2>$null
        $LASTEXITCODE | Should -Be 0
        $arm = ($json -join "`n") | ConvertFrom-Json -AsHashtable
        $mapping = @($arm.variables.copy | Where-Object { $_.name -eq "subnets" })[0].input
        $mapping.ContainsKey($Key) | Should -BeTrue
        $mapping[$Key] | Should -Match "parameters\('tierSubnets'\)\[copyIndex\('subnets'\)\]" -Because "the value must come from the tierSubnets entry"
    }
}

Describe "modules/network hub peering" {
    # 2026-11-06: AVM defaults doNotVerifyRemoteGateways to true on both
    # halves; live and rg-hub-network's hub side have false.
    BeforeAll {
        $json = & az bicep build --file (Join-Path $PSScriptRoot "main.bicep") --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for modules/network/main.bicep" }
        $arm = ($json -join "`n") | ConvertFrom-Json -AsHashtable
        $all = if ($arm.resources -is [System.Collections.IDictionary]) { $arm.resources.Values } else { $arm.resources }
        $vnet = @($all | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.properties.parameters.ContainsKey("peerings") })[0]
        # The whole parameter compiles to one if(...) expression string.
        $script:Peerings = [string]$vnet.properties.parameters.peerings
    }

    It "sets <Key> to false on the peer-to-hub entry" -ForEach @(
        @{ Key = "doNotVerifyRemoteGateways" }
        @{ Key = "remotePeeringDoNotVerifyRemoteGateways" }
    ) {
        $script:Peerings | Should -Match "'$Key', false\(\)"
    }
}

Describe "rg-mdm-shared private endpoint subnet" {
    BeforeAll {
        $out = & az bicep build-params --file (Join-Path $script:RepoRoot "workloads/mdm/nonprod/rg-mdm-shared/main.bicepparam") --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build-params failed for rg-mdm-shared" }
        $script:MdmParams = ((($out -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters

        function ConvertTo-Range([string]$Cidr) {
            $ip, $bits = $Cidr.Split("/")
            $b = ([System.Net.IPAddress]::Parse($ip)).GetAddressBytes()
            [uint64]$start = ([uint64]$b[0] -shl 24) + ([uint64]$b[1] -shl 16) + ([uint64]$b[2] -shl 8) + [uint64]$b[3]
            @{ Start = $start; End = $start + [math]::Pow(2, 32 - [int]$bits) - 1 }
        }
    }

    It "has snet-pe-dev at 10.240.47.192/28 with no delegation" {
        $pe = @($script:MdmParams.tierSubnets.value | Where-Object { $_.name -eq "snet-pe-dev" })
        $pe.Count | Should -Be 1
        $pe[0].addressPrefix | Should -Be "10.240.47.192/28"
        $pe[0].ContainsKey("delegation") | Should -BeTrue -Because "every entry names its delegation, even when it has none"
        $pe[0].delegation | Should -BeNullOrEmpty
    }

    It "keeps every subnet inside the VNet and apart from the others" {
        $vnet = ConvertTo-Range $script:MdmParams.addressPrefixes.value[0]
        $ranges = @($script:MdmParams.tierSubnets.value | ForEach-Object { @{ Name = $_.name; R = (ConvertTo-Range $_.addressPrefix) } })
        foreach ($s in $ranges) {
            ($s.R.Start -ge $vnet.Start -and $s.R.End -le $vnet.End) | Should -BeTrue -Because "$($s.Name) must be inside the VNet"
        }
        for ($i = 0; $i -lt $ranges.Count; $i++) {
            for ($j = $i + 1; $j -lt $ranges.Count; $j++) {
                $a = $ranges[$i]; $b = $ranges[$j]
                ($a.R.End -lt $b.R.Start -or $b.R.End -lt $a.R.Start) | Should -BeTrue -Because "$($a.Name) and $($b.Name) must not overlap"
            }
        }
    }
}
