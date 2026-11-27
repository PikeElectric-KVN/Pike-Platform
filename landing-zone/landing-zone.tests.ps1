#Requires -Modules Pester

<#
.SYNOPSIS
landing-zone/exports.bicep publishes platform/<band>.json to unit parameter
files (GAPS #130). These tests compile it and check that every exported ID is
built from the band file, that the units moved onto it import it, and that
no hand-written Field Services or MDM unit copies a landing-zone ID again.

Run: Invoke-Pester landing-zone/landing-zone.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Repo = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
    $script:Bicep = if (Get-Command bicep -ErrorAction SilentlyContinue) { "bicep" } else { $null }

    # Compile a throwaway .bicepparam that imports the exports and passes the
    # whole object through, to read what a unit would get.
    $dir = Join-Path $PSScriptRoot ".test-$([guid]::NewGuid())"
    New-Item -ItemType Directory -Path $dir | Out-Null
    try {
        Set-Content (Join-Path $dir "main.bicep") "param lz object`noutput lz object = lz"
        Set-Content (Join-Path $dir "main.bicepparam") "using './main.bicep'`nimport { landingZone } from '../exports.bicep'`nparam lz = landingZone"
        $json = if ($script:Bicep) { & bicep build-params (Join-Path $dir "main.bicepparam") --stdout 2>$null }
                else { & az bicep build-params --file (Join-Path $dir "main.bicepparam") --stdout 2>$null }
        $script:Exported = (($json -join "`n") | ConvertFrom-Json).parametersJson | ConvertFrom-Json -AsHashtable
        $script:Exported = $script:Exported.parameters.lz.value
    } finally { Remove-Item -Recurse -Force $dir }

    $script:Bands = @{}
    foreach ($b in "nonprod", "prod") {
        $script:Bands[$b] = Get-Content (Join-Path $script:Repo "platform/$b.json") -Raw | ConvertFrom-Json -AsHashtable
    }
}

Describe "landing-zone/exports.bicep" {
    It "compiles and exports both bands" {
        $script:Exported | Should -Not -BeNullOrEmpty
        @($script:Exported.Keys | Sort-Object) | Should -Be @("nonprod", "prod")
    }

    It "builds every ID from platform/<band>.json" {
        foreach ($b in "nonprod", "prod") {
            $band = $script:Bands[$b]; $lz = $script:Exported[$b]
            $hub = $band.hubVirtualNetwork
            $lz.hubVirtualNetworkId | Should -Be "/subscriptions/$($hub.subscriptionId)/resourceGroups/$($hub.resourceGroupName)/providers/Microsoft.Network/virtualNetworks/$($hub.name)"
            $lz.hubFirewallPrivateIp | Should -Be $band.hubFirewall.privateIpAddress
            $lz.logAnalyticsWorkspaceId | Should -BeLike "*/workspaces/$($band.logAnalyticsWorkspace.name)"
            foreach ($zone in $band.privateDnsZones.zones.Keys) {
                $z = $band.privateDnsZones.zones[$zone]
                $lz.privateDnsZoneIds[$zone] | Should -Be "/subscriptions/$($z.subscriptionId)/resourceGroups/$($z.resourceGroupName)/providers/Microsoft.Network/privateDnsZones/$zone"
            }
        }
    }
}

Describe "units on the landing zone" {
    BeforeAll {
        $script:Moved = @(
            "workloads/mdm/nonprod/rg-mdm-shared", "workloads/mdm/nonprod/rg-mdm-dev",
            "workloads/field-services/prod/rg-ops-request-assistant-prod", "workloads/field-services/prod/rg-pdf-extractor-prod"
        )
        # Every landing-zone ID and the firewall IP, as literals a unit could copy.
        $script:Literals = @($script:Exported.Values | ForEach-Object {
            $_.hubVirtualNetworkId; $_.hubFirewallId; "'$($_.hubFirewallPrivateIp)'"; $_.privateDnsZoneIds.Values
        }) | Sort-Object -Unique
    }

    It "the moved units import the exports" {
        foreach ($u in $script:Moved) {
            Get-Content (Join-Path $script:Repo "$u/main.bicepparam") -Raw |
                Should -Match "import \{ landingZone \} from '(\.\./)+landing-zone/exports\.bicep'" -Because $u
        }
    }

    It "no hand-written Field Services or MDM unit copies a landing-zone ID" {
        $files = Get-ChildItem -Path (Join-Path $script:Repo "workloads/field-services"), (Join-Path $script:Repo "workloads/mdm") -Recurse -Filter main.bicepparam |
            Where-Object { -not ((Get-Content $_.FullName -TotalCount 3) -match "GENERATED") }
        foreach ($f in $files) {
            $text = Get-Content $f.FullName -Raw
            foreach ($l in $script:Literals) {
                $text.Contains($l) | Should -BeFalse -Because "$($f.FullName.Substring($script:Repo.Length + 1)) copies $l; import it from landing-zone/exports.bicep"
            }
        }
    }
}
