#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for modules/sql-database's zone redundancy and backup settings,
and the catalog's prod-standard tier that sets them (G5). No Azure access
needed; runs in CI.

.DESCRIPTION
G5 (accepted 2026-11-05): new prod databases are zone-redundant, keep their
backups geo-redundant and keep 35 days of point-in-time restore. Left out,
AVM 0.22.1's database module already makes a database zone-redundant but
stores backups Locally, so geo-redundant backup is the real gap. Tiers that
don't set these must keep what they get today.

Run: Invoke-Pester modules/sql-database/sql-database.tests.ps1 -Output Detailed
#>

BeforeAll {
    function Get-Arm {
        param([string]$Path)
        $json = & az bicep build --file $Path --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for $Path" }
        return ($json -join "`n") | ConvertFrom-Json -AsHashtable
    }
    function Get-Resources {
        param($Arm)
        if ($Arm.resources -is [System.Collections.IDictionary]) { return $Arm.resources.Values } else { return $Arm.resources }
    }
    function Resolve-SqlTier {
        param([string]$Tier, [string]$Environment)
        $req = Join-Path $TestDrive "req-$Tier.json"
        @{ engine = "sql-database"; tier = $Tier; workloadName = "t"; environment = $Environment
           applicationName = "a"; owner = "o"; costCenter = "c" } | ConvertTo-Json | Set-Content $req
        $out = & bash $script:Resolver $req $script:Catalog 2>$null
        if ($LASTEXITCODE -ne 0) { throw "resolve-request.sh failed for $Tier" }
        return (($out | Where-Object { $_ -notmatch "^[A-Z_]+=" }) -join "`n" | ConvertFrom-Json -AsHashtable).parameters
    }
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $script:Resolver = Join-Path $script:RepoRoot "golden-paths/database-request/resolve-request.sh"
    $script:Catalog = Join-Path $script:RepoRoot "golden-paths/database-request/catalog.json"
    $script:Module = Get-Arm (Join-Path $PSScriptRoot "main.bicep")
    $script:Avm = @(Get-Resources $script:Module | Where-Object {
        $_.type -eq "Microsoft.Resources/deployments" -and $_.properties.parameters.ContainsKey("databases")
    })[0]
    $script:Database = $script:Avm.properties.parameters.databases.value[0]
    # AVM's own database module, nested in the compiled server module.
    $script:AvmDbParams = $script:Avm.properties.template.resources.server_databases.properties.template.parameters
}

Describe "database-request catalog: sql-database prod-standard (G5)" {
    It "resolves to zone-redundant, Geo backup storage and 35-day retention" {
        $p = Resolve-SqlTier -Tier "prod-standard" -Environment "prod"
        $p.skuName.value | Should -Be "GP_Gen5_4"
        $p.zoneRedundant.value | Should -Be $true
        $p.backupStorageRedundancy.value | Should -Be "Geo"
        $p.backupRetentionDays.value | Should -Be 35
    }

    It "dev-small sends none of them, so the module defaults apply" {
        $p = Resolve-SqlTier -Tier "dev-small" -Environment "dev"
        foreach ($k in @("zoneRedundant", "backupStorageRedundancy", "backupRetentionDays")) {
            $p.ContainsKey($k) | Should -Be $false -Because $k
        }
    }
}

Describe "modules/sql-database zone redundancy and backup" {
    It "passes zoneRedundant and backup storage redundancy through to the database" {
        # The database entry compiles to one expression: union(base, retention).
        $expr = $script:Database
        $expr | Should -Match "parameters\('zoneRedundant'\)"
        $expr | Should -Match "parameters\('backupStorageRedundancy'\)"
        $expr | Should -Match "requestedBackupStorageRedundancy"
    }

    It "sends a retention policy only when retention isn't Azure's default of 7" {
        $expr = $script:Database
        $expr | Should -Match "equals\(parameters\('backupRetentionDays'\), 7\)"
        $expr | Should -Match "backupShortTermRetentionPolicy"
    }

    It "defaults to what AVM's database module uses when they're left out, so existing callers don't change" {
        $script:Module.parameters.zoneRedundant.defaultValue | Should -Be $true
        $script:Module.parameters.zoneRedundant.defaultValue | Should -Be $script:AvmDbParams.zoneRedundant.defaultValue
        $script:Module.parameters.backupStorageRedundancy.defaultValue | Should -Be "Local"
        $script:Module.parameters.backupStorageRedundancy.defaultValue | Should -Be $script:AvmDbParams.requestedBackupStorageRedundancy.defaultValue
        $script:Module.parameters.backupRetentionDays.defaultValue | Should -Be 7
    }

    It "doesn't pin a zone, which zone redundancy needs" {
        $script:Database | Should -Match "'availabilityZone', -1,"
    }
}
