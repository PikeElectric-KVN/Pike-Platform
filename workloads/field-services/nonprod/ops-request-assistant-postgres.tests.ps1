#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for ops-request-assistant's adopted Postgres servers, declared in
rg-ops-request-assistant-{dev,qa,uat}/main.bicep. No Azure access needed; runs
in CI.

.DESCRIPTION
2026-11-10 (Joel's D4, docs/plans/p3-databases-in-requests.md): the three live
servers were codified exactly as they run, not as P3 would build them. These
tests pin the as-live values a well-meant cleanup could flip, each a real
change to a running app:
- password auth stays Enabled (the app signs in with a native role,
  GAPS.md #81), and no administratorLoginPassword is ever sent (it would reset
  the native admin's password);
- the Entra admin stays the 'Azure - ops-request-assistant DB Admins' group;
- the server stays in its tier's delegated subnet and the hub's private zone;
- sku, version, storage and tags stay as live (no tag remediation here).
And that the units still deploy app-platform-stack unchanged: same compiled
module, same params, same outputs.

Run: Invoke-Pester workloads/field-services/nonprod/ops-request-assistant-postgres.tests.ps1 -Output Detailed
#>

BeforeDiscovery {
    $script:Tiers = @(
        @{ Tier = "dev"; Zone = "1"; Login = "pgadminbfmduvmyyiv4k" }
        @{ Tier = "qa"; Zone = "2"; Login = "pgadminmrobj5yow6gt4" }
        @{ Tier = "uat"; Zone = "1"; Login = "pgadminembx4mirrp4gg" }
    )
}

BeforeAll {
    function Build-Json([string]$Command, [string]$File) {
        $json = & az bicep $Command --file $File --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep $Command failed for $File" }
        ($json -join "`n") | ConvertFrom-Json -AsHashtable
    }
    $script:StackTemplate = Build-Json "build" (Join-Path $PSScriptRoot "../../../modules/app-platform-stack/main.bicep")
    $script:Units = @{}
    foreach ($t in "dev", "qa", "uat") {
        $dir = Join-Path $PSScriptRoot "rg-ops-request-assistant-$t"
        $template = Build-Json "build" (Join-Path $dir "main.bicep")
        $params = (Build-Json "build-params" (Join-Path $dir "main.bicepparam")).parametersJson | ConvertFrom-Json -AsHashtable
        $script:Units[$t] = @{
            Dir       = $dir
            Template  = $template
            Params    = $params.parameters
            Resources = @($template.resources)
        }
    }
    function Get-Resource([string]$Tier, [string]$Type) {
        # The comma keeps a one-resource result an array (a lone hashtable's .Count is its key count).
        ,@($script:Units[$Tier].Resources | Where-Object { $_.type -eq $Type })
    }
}

Describe "ops-request-assistant <Tier>: adopted Postgres server" -ForEach $script:Tiers {
    BeforeAll {
        $script:Server = (Get-Resource $Tier "Microsoft.DBforPostgreSQL/flexibleServers")[0]
    }

    It "declares exactly one server, named as live" {
        (Get-Resource $Tier "Microsoft.DBforPostgreSQL/flexibleServers").Count | Should -Be 1
        $script:Server.name | Should -Be "psql-ops-request-assistant-$Tier-eastus2-001"
    }

    It "keeps password auth Enabled alongside Entra" {
        $script:Server.properties.authConfig.passwordAuth | Should -Be "Enabled"
        $script:Server.properties.authConfig.activeDirectoryAuth | Should -Be "Enabled"
        $script:Server.properties.authConfig.tenantId | Should -Be "9fbce44f-d64c-4f7e-bbe0-19479c36278b"
    }

    It "never sends administratorLoginPassword (it would reset the native admin's password)" {
        $script:Server.properties.ContainsKey("administratorLoginPassword") | Should -BeFalse
        $script:Units[$Tier].Template.parameters.Values | ForEach-Object { $_.type } | Should -Not -Contain "securestring"
        # Immutable live; set by the unit's parameters file.
        $script:Server.properties.administratorLogin | Should -Be "[parameters('adoptedServerAdminLogin')]"
        $script:Units[$Tier].Params.adoptedServerAdminLogin.value | Should -Be $Login
    }

    It "pins the Entra admin to the 'Azure - ops-request-assistant DB Admins' group, and only that" {
        $admins = Get-Resource $Tier "Microsoft.DBforPostgreSQL/flexibleServers/administrators"
        $admins.Count | Should -Be 1
        $admins[0].name | Should -Match "'cb0042e5-02b3-46c8-a949-bb15aad54b73'\)]$"
        $admins[0].properties.principalName | Should -Be "Azure - ops-request-assistant DB Admins"
        $admins[0].properties.principalType | Should -Be "Group"
    }

    It "stays in snet-postgres-<Tier> and the hub's privatelink.postgres zone, with no public access" {
        $net = $script:Server.properties.network
        $net.delegatedSubnetResourceId | Should -Be "/subscriptions/03614ca2-2e7d-4eb7-b2ec-293e243f9dc3/resourceGroups/rg-fieldservices-shared/providers/Microsoft.Network/virtualNetworks/vnet-fieldservices-nonprod-eastus2-001/subnets/snet-postgres-$Tier"
        $net.privateDnsZoneArmResourceId | Should -Be "/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-dns-privatelink/providers/Microsoft.Network/privateDnsZones/privatelink.postgres.database.azure.com"
        $net.publicNetworkAccess | Should -Be "Disabled"
        (Get-Resource $Tier "Microsoft.DBforPostgreSQL/flexibleServers/firewallRules").Count | Should -Be 0
    }

    It "keeps sku, version, zone, storage, backup and HA as live" {
        $script:Server.sku.name | Should -Be "Standard_B2s"
        $script:Server.sku.tier | Should -Be "Burstable"
        $script:Server.properties.version | Should -Be "18"
        $script:Server.properties.availabilityZone | Should -Be $Zone
        $script:Server.properties.storage.storageSizeGB | Should -Be 32
        $script:Server.properties.storage.tier | Should -Be "P4"
        $script:Server.properties.storage.iops | Should -Be 120
        $script:Server.properties.storage.autoGrow | Should -Be "Disabled"
        $script:Server.properties.backup.backupRetentionDays | Should -Be 7
        $script:Server.properties.backup.geoRedundantBackup | Should -Be "Enabled"
        $script:Server.properties.highAvailability.mode | Should -Be "Disabled"
    }

    It "keeps its tags exactly as live" {
        $tags = $script:Server.tags
        $tags.Keys | Sort-Object | Should -Be @("Application", "CostCenter", "Environment", "ManagedBy", "Owner")
        $tags.Application | Should -Be "Ops Request Assistant"
        $tags.CostCenter | Should -Be "CC-FIELDSERVICES"
        $tags.Environment | Should -Be $Tier
        $tags.ManagedBy | Should -Be "pike-platform"
        $tags.Owner | Should -Be "field-services-team"
    }

    It "declares the app database, threat protection and diagnostics as live, and no server parameters" {
        $db = Get-Resource $Tier "Microsoft.DBforPostgreSQL/flexibleServers/databases"
        $db.Count | Should -Be 1
        $db[0].properties.charset | Should -Be "UTF8"
        $db[0].properties.collation | Should -Be "en_US.utf8"
        (Get-Resource $Tier "Microsoft.DBforPostgreSQL/flexibleServers/advancedThreatProtectionSettings")[0].properties.state | Should -Be "Enabled"
        (Get-Resource $Tier "Microsoft.DBforPostgreSQL/flexibleServers/configurations").Count | Should -Be 0
        $diag = Get-Resource $Tier "Microsoft.Insights/diagnosticSettings"
        $diag.Count | Should -Be 1
        # All three tiers send to the dev workspace live (qa/uat included); kept as live.
        $diag[0].properties.workspaceId | Should -Match "/workspaces/log-fieldservices-dev-eastus2-001$"
    }

    # deploy-units run 42860749422 (2026-11-10): written in parallel, the Entra
    # admin hit the server mid-update and failed on every tier. AVM's order,
    # one at a time: database, then admin, then threat protection.
    It "writes the server's children one at a time: database, Entra admin, threat protection" {
        $db = (Get-Resource $Tier "Microsoft.DBforPostgreSQL/flexibleServers/databases")[0]
        $admin = (Get-Resource $Tier "Microsoft.DBforPostgreSQL/flexibleServers/administrators")[0]
        $atp = (Get-Resource $Tier "Microsoft.DBforPostgreSQL/flexibleServers/advancedThreatProtectionSettings")[0]
        @($db.dependsOn | Where-Object { $_ -match "flexibleServers/(administrators|advancedThreatProtectionSettings)" }).Count | Should -Be 0
        @($admin.dependsOn | Where-Object { $_ -match "flexibleServers/databases'" }).Count | Should -Be 1
        @($atp.dependsOn | Where-Object { $_ -match "flexibleServers/administrators'" }).Count | Should -Be 1
    }
}

Describe "ops-request-assistant <Tier>: app-platform-stack unchanged" -ForEach $script:Tiers {
    BeforeAll {
        $script:Unit = $script:Units[$Tier]
        $script:Stack = @($script:Unit.Resources | Where-Object { $_.type -eq "Microsoft.Resources/deployments" })
    }

    It "the unit's parameters file targets the unit's own main.bicep" {
        (Get-Content (Join-Path $script:Unit.Dir "main.bicepparam") | Where-Object { $_ -match "^using " }) | Should -Be "using './main.bicep'"
    }

    It "deploys the compiled modules/app-platform-stack, unmodified" {
        $script:Stack.Count | Should -Be 1
        ($script:Stack[0].properties.template | ConvertTo-Json -Depth 100 -Compress) |
            Should -Be ($script:StackTemplate | ConvertTo-Json -Depth 100 -Compress)
    }

    It "passes every unit parameter straight through to the module" {
        $passed = $script:Stack[0].properties.parameters
        # All but the adopted server's login, which the server itself uses.
        $script:Unit.Params.Keys | Where-Object { $_ -ne "adoptedServerAdminLogin" } | Sort-Object | Should -Be ($passed.Keys | Sort-Object)
        foreach ($k in $passed.Keys) { $passed[$k].value | Should -Be "[parameters('$k')]" }
    }

    It "re-exports every app-platform-stack output, and no new ones" {
        $script:Unit.Template.outputs.Keys | Sort-Object | Should -Be ($script:StackTemplate.outputs.Keys | Sort-Object)
    }
}
