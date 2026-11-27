#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for modules/private-dns-zone-vnet-link. No Azure access needed;
runs in CI.

.DESCRIPTION
Found 2026-11-01: Azure reports resolutionPolicy 'Default' on every link,
and the module didn't set it, so what-if flagged it as a property removal
on rg-mdm-shared's link to privatelink.postgres.database.azure.com. These
pin the pass-through and the default.

Run: Invoke-Pester modules/private-dns-zone-vnet-link/dns-link.tests.ps1 -Output Detailed
#>

BeforeAll {
    $json = & az bicep build --file (Join-Path $PSScriptRoot "main.bicep") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for modules/private-dns-zone-vnet-link/main.bicep" }
    $script:Arm = ($json -join "`n") | ConvertFrom-Json -AsHashtable
    $all = if ($script:Arm.resources -is [System.Collections.IDictionary]) { $script:Arm.resources.Values } else { $script:Arm.resources }
    $script:Link = @($all | Where-Object { $_.type -eq "Microsoft.Network/privateDnsZones/virtualNetworkLinks" })[0]
}

Describe "modules/private-dns-zone-vnet-link resolutionPolicy" {
    It "sets resolutionPolicy on the link" {
        $script:Link.properties.resolutionPolicy | Should -Be "[parameters('resolutionPolicy')]"
    }

    It "defaults to Default, the value Azure reports when unset" {
        $script:Arm.parameters.resolutionPolicy.defaultValue | Should -Be "Default"
    }
}

Describe "rg-mdm-shared zone links" {
    BeforeAll {
        $root = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
        $out = & az bicep build-params --file (Join-Path $root "workloads/mdm/nonprod/rg-mdm-shared/main.bicepparam") --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build-params failed for rg-mdm-shared" }
        $params = ((($out -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
        $script:ZoneIds = @($params.privateDnsZoneIds.value)
    }

    # 2026-11-03: Pike's only blob zone the hub VNet is linked to is in
    # Pike-Network-Group, not the hub's rg-dns-privatelink. A blob zone
    # made in the hub couldn't be linked to the hub VNet (one zone per
    # name per VNet), so MDM must register in and link to this one.
    It "links the blob zone the hub uses, in Pike-Network-Group" {
        $blob = @($script:ZoneIds | Where-Object { $_ -like "*/privateDnsZones/privatelink.blob.core.windows.net" })
        $blob.Count | Should -Be 1
        $blob[0] | Should -Be "/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-network-group/providers/Microsoft.Network/privateDnsZones/privatelink.blob.core.windows.net"
    }

    It "still links the hub's Postgres zone" {
        $script:ZoneIds | Should -Contain "/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-dns-privatelink/providers/Microsoft.Network/privateDnsZones/privatelink.postgres.database.azure.com"
    }

    It "links each zone name once" {
        $names = @($script:ZoneIds | ForEach-Object { ($_ -split '/')[-1] })
        ($names | Select-Object -Unique).Count | Should -Be $names.Count
    }
}

Describe "adopting an untagged link (P3-1, 2026-11-10)" {
    It "defaults to the platform's tags" {
        $script:Arm.parameters.adoptUntagged.defaultValue | Should -BeFalse
        $script:Link.tags | Should -Match "^\[if\(parameters\('adoptUntagged'\), null\(\), createObject\('CostCenter'"
    }

    It "declares Field Services' hand-made Postgres link as live: untagged, its live name" {
        $root = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
        $json = & az bicep build --file (Join-Path $root "workloads/field-services/nonprod/rg-fieldservices-shared/main.bicep") --stdout 2>$null
        $LASTEXITCODE | Should -Be 0
        $arm = ($json -join "`n") | ConvertFrom-Json -AsHashtable
        $all = if ($arm.resources -is [System.Collections.IDictionary]) { $arm.resources.Values } else { $arm.resources }
        # rg-fieldservices-shared also links the blob zone since S-1 (2026-11-11).
        $mod = @($all | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.properties.parameters.zoneName.value -eq "privatelink.postgres.database.azure.com" })[0]
        $mod.properties.parameters.linkName.value | Should -Be "link-vnet-fieldservices-nonprod"
        $mod.properties.parameters.zoneName.value | Should -Be "privatelink.postgres.database.azure.com"
        $mod.properties.parameters.adoptUntagged.value | Should -BeTrue
        $mod.resourceGroup | Should -Be "rg-dns-privatelink"
        $mod.subscriptionId | Should -Be "dd3b0df5-64b5-4957-91d9-460799751de0"
    }
}

Describe "Field Services prod's Postgres link (F4, 2026-11-16)" {
    It "links the hub Postgres zone to the prod apps' VNet, tagged, where domains/field-services.json puts prod servers" {
        $root = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
        $json = & az bicep build --file (Join-Path $root "workloads/field-services/prod/rg-fieldservices-prod/main.bicep") --stdout 2>$null
        $LASTEXITCODE | Should -Be 0
        $arm = ($json -join "`n") | ConvertFrom-Json -AsHashtable
        $all = if ($arm.resources -is [System.Collections.IDictionary]) { $arm.resources.Values } else { $arm.resources }
        $mods = @($all | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.properties.parameters.zoneName.value -eq "privatelink.postgres.database.azure.com" })
        $mods.Count | Should -Be 1
        $p = $mods[0].properties.parameters
        $p.linkName.value | Should -Be "link-vnet-fieldservices-prod"
        $p.virtualNetworkId.value | Should -Match "vnet-fieldservices-prod-eastus2-001"
        $p.environment.value | Should -Be "prod"
        $p.ContainsKey("adoptUntagged") | Should -BeFalse -Because "it's new, so it gets the platform's tags"
        $mods[0].resourceGroup | Should -Be "rg-dns-privatelink"
        $mods[0].subscriptionId | Should -Be "dd3b0df5-64b5-4957-91d9-460799751de0"
        $domain = Get-Content (Join-Path $root "domains/field-services.json") -Raw | ConvertFrom-Json -AsHashtable
        $pg = $domain.tiers.prod.postgres
        $pg.privateDnsZoneId | Should -Be "/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-dns-privatelink/providers/Microsoft.Network/privateDnsZones/privatelink.postgres.database.azure.com"
        $pg.delegatedSubnetId | Should -Match "/virtualNetworks/vnet-fieldservices-prod-eastus2-001/subnets/"
    }
}
