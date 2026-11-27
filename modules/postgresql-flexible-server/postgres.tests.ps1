#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for modules/postgresql-flexible-server's zone and high
availability settings, and the catalog size that uses them. No Azure access
needed; runs in CI.

.DESCRIPTION
rg-mdm-dev's Postgres creates failed with SkuNotAvailable. Throwaway servers
(2026-10-31) showed Azure won't place Burstable servers in that subscription
in East US 2, while General Purpose works. So the unit uses the catalog's
dev-general-purpose size (Standard_D2ds_v5, HA off) with no zone pin. These
pin the module parameters, their defaults, the resolver, and the unit.

Run: Invoke-Pester modules/postgresql-flexible-server/postgres.tests.ps1 -Output Detailed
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
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $script:Module = Get-Arm (Join-Path $PSScriptRoot "main.bicep")
    $script:Avm = @(Get-Resources $script:Module | Where-Object {
        $_.type -eq "Microsoft.Resources/deployments" -and $_.properties.parameters.ContainsKey("skuName")
    })[0]
}

Describe "modules/postgresql-flexible-server availability zone" {
    It "passes availabilityZone through to the server" {
        $script:Avm.properties.parameters.availabilityZone.value | Should -Be "[parameters('availabilityZone')]"
    }

    It "defaults to -1 (Azure chooses), so existing callers don't change" {
        $script:Module.parameters.availabilityZone.defaultValue | Should -Be -1
    }

    It "rg-mdm-dev uses General Purpose D2ds_v5 with HA off and no zone pin" {
        $unit = Get-Arm (Join-Path $script:RepoRoot "workloads/mdm/nonprod/rg-mdm-dev/main.bicep")
        $pg = @(Get-Resources $unit | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.name -eq "postgres" })[0]
        $pg.properties.parameters.skuName.value | Should -Be "Standard_D2ds_v5"
        $pg.properties.parameters.tier.value | Should -Be "GeneralPurpose"
        $pg.properties.parameters.highAvailability.value | Should -Be "Disabled"
        $pg.properties.parameters.ContainsKey("availabilityZone") | Should -Be $false
    }

    It "rg-mdm-dev names its server psql-mdm-dev-eastus2-002 (replaces the broken -001)" {
        $unitDir = Join-Path $script:RepoRoot "workloads/mdm/nonprod/rg-mdm-dev"
        $unit = Get-Arm (Join-Path $unitDir "main.bicep")
        $pg = @(Get-Resources $unit | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.name -eq "postgres" })[0]
        $pg.properties.parameters.instance.value | Should -Be "[parameters('postgresInstance')]"
        $unit.parameters.postgresInstance.defaultValue | Should -Be "001"

        $json = & az bicep build-params --file (Join-Path $unitDir "main.bicepparam") --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build-params failed for rg-mdm-dev" }
        $params = (($json -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable
        $params.parameters.postgresInstance.value | Should -Be "002"
    }
}

Describe "modules/postgresql-flexible-server high availability" {
    It "uses the caller's highAvailability, and forces Disabled for Burstable" {
        # Compiles to "[if(equals(tier,'Burstable'), {value:'Disabled'}, {value: coalesce(highAvailability,'ZoneRedundant')})]".
        $p = $script:Avm.properties.parameters.highAvailability
        $expr = if ($p -is [string]) { $p } else { $p.value }
        $expr | Should -Match "equals\(parameters\('tier'\), 'Burstable'\)"
        $expr | Should -Match "parameters\('highAvailability'\)"
        $expr | Should -Match "'ZoneRedundant'"
    }

    It "is optional with no default (tier-based behaviour), so existing callers don't change" {
        $script:Module.parameters.highAvailability.nullable | Should -Be $true
        $script:Module.parameters.highAvailability.ContainsKey("defaultValue") | Should -Be $false
    }
}

Describe "database-request catalog: dev-general-purpose" {
    It "resolves to Standard_D2ds_v5, GeneralPurpose, HA Disabled; dev-small sends no HA" {
        $resolver = Join-Path $script:RepoRoot "golden-paths/database-request/resolve-request.sh"
        $catalog = Join-Path $script:RepoRoot "golden-paths/database-request/catalog.json"
        foreach ($case in @(
            @{ Tier = "dev-general-purpose"; Sku = "Standard_D2ds_v5"; Ha = "Disabled" },
            @{ Tier = "dev-small"; Sku = "Standard_B2s"; Ha = $null }
        )) {
            $req = Join-Path $TestDrive "req-$($case.Tier).json"
            @{ engine = "postgresql-flexible-server"; tier = $case.Tier; workloadName = "t"; environment = "dev"
               applicationName = "a"; owner = "o"; costCenter = "c" } | ConvertTo-Json | Set-Content $req
            $out = & bash $resolver $req $catalog 2>$null
            $LASTEXITCODE | Should -Be 0
            $json = ($out | Where-Object { $_ -notmatch "^[A-Z_]+=" }) -join "`n" | ConvertFrom-Json -AsHashtable
            $json.parameters.skuName.value | Should -Be $case.Sku
            if ($case.Ha) { $json.parameters.highAvailability.value | Should -Be $case.Ha }
            else { $json.parameters.ContainsKey("highAvailability") | Should -Be $false }
        }
    }
}

Describe "modules/postgresql-flexible-server extensions allow-list" {
    # Azure lets a database user CREATE EXTENSION only for what the server's
    # azure.extensions lists, which starts empty (UnitTrack's citext
    # migration, 2026-11-16).
    It "sets azure.extensions to the requested extensions, comma-separated, as a user override" {
        $c = $script:Avm.properties.parameters.configurations
        $c | Should -Match "if\(empty\(parameters\('extensions'\)\), createObject\('value', createArray\(\)\), createObject\('value', createArray\(createObject\('name', 'azure.extensions', 'value', join\(parameters\('extensions'\), ','\), 'source', 'user-override'\)\)\)\)"
    }

    It "defaults to none, which sends no configuration, so servers that don't ask keep what they have" {
        $script:Module.parameters.extensions.defaultValue.Count | Should -Be 0
    }
}

Describe "modules/postgresql-flexible-server sets what Azure would fill in" {
    # Found 2026-10-31: once psql-mdm-dev-eastus2-001 existed, every
    # rg-mdm-dev what-if reported these as removals and the gate blocked the
    # PR (#273). Set explicitly to Azure's own values so what-if matches.
    It "sets storage type, auto-grow, tier and IOPS" {
        $p = $script:Avm.properties.parameters
        $p.storageType.value | Should -Be "Premium_LRS"
        $p.autoGrow.value | Should -Be "Disabled"
        $p.storageTier.value | Should -Match "storageDefaults"
        $p.storageIops.value | Should -Match "storageDefaults"
    }

    It "maps 32 GiB to Azure's default P4 and 120 IOPS (live on psql-mdm-dev-eastus2-001)" {
        $d = $script:Module.variables.storageDefaults
        $d."32".tier | Should -Be "P4"
        $d."32".iops | Should -Be 120
    }

    It "has a storage default for every allowed size" {
        foreach ($size in $script:Module.parameters.storageSizeGB.allowedValues) {
            $script:Module.variables.storageDefaults.ContainsKey("$size") | Should -BeTrue -Because "size $size needs a tier and IOPS"
        }
    }

    It "sets authConfig.tenantId" {
        $script:Avm.properties.parameters.authConfig.value.tenantId | Should -Be "[parameters('entraTenantId')]"
    }

    It "creates the database with Azure's default charset and collation" {
        $db = $script:Avm.properties.parameters.databases.value[0]
        $db.charset | Should -Be "UTF8"
        $db.collation | Should -Be "en_US.utf8"
    }
}

Describe "G5: prod-standard backup and HA, new servers only" {
    # Accepted 2026-11-05: geo-redundant backup (creation-only), 35-day
    # retention and zone-redundant HA for new prod servers. Nothing else may
    # change: rg-mdm-dev and the non-prod tiers keep what they get today.
    BeforeAll {
        $script:Resolver = Join-Path $script:RepoRoot "golden-paths/database-request/resolve-request.sh"
        $script:Catalog = Join-Path $script:RepoRoot "golden-paths/database-request/catalog.json"
        function Resolve-PgTier {
            param([string]$Tier, [string]$Environment)
            $req = Join-Path $TestDrive "req-g5-$Tier.json"
            @{ engine = "postgresql-flexible-server"; tier = $Tier; workloadName = "t"; environment = $Environment
               applicationName = "a"; owner = "o"; costCenter = "c" } | ConvertTo-Json | Set-Content $req
            $out = & bash $script:Resolver $req $script:Catalog 2>$null
            if ($LASTEXITCODE -ne 0) { throw "resolve-request.sh failed for $Tier" }
            return (($out | Where-Object { $_ -notmatch "^[A-Z_]+=" }) -join "`n" | ConvertFrom-Json -AsHashtable).parameters
        }
    }

    It "prod-standard resolves to geo-redundant backup, 35-day retention and zone-redundant HA" {
        $p = Resolve-PgTier -Tier "prod-standard" -Environment "prod"
        $p.geoRedundantBackup.value | Should -Be "Enabled"
        $p.backupRetentionDays.value | Should -Be 35
        $p.highAvailability.value | Should -Be "ZoneRedundant"
    }

    It "non-prod tiers send no backup settings, so the module defaults apply" {
        foreach ($tier in @("dev-small", "dev-general-purpose")) {
            $p = Resolve-PgTier -Tier $tier -Environment "dev"
            $p.ContainsKey("geoRedundantBackup") | Should -Be $false -Because $tier
            $p.ContainsKey("backupRetentionDays") | Should -Be $false -Because $tier
        }
    }

    It "passes both settings through to the server" {
        $script:Avm.properties.parameters.geoRedundantBackup.value | Should -Be "[parameters('geoRedundantBackup')]"
        $script:Avm.properties.parameters.backupRetentionDays.value | Should -Be "[parameters('backupRetentionDays')]"
    }

    It "defaults to what AVM sends when they're left out, so existing servers don't change" {
        # The compiled module carries AVM's own template; if an AVM bump
        # changes its defaults, this says the module's defaults need a look.
        $avmParams = $script:Avm.properties.template.parameters
        $script:Module.parameters.geoRedundantBackup.defaultValue | Should -Be "Enabled"
        $script:Module.parameters.geoRedundantBackup.defaultValue | Should -Be $avmParams.geoRedundantBackup.defaultValue
        $script:Module.parameters.backupRetentionDays.defaultValue | Should -Be 7
        $script:Module.parameters.backupRetentionDays.defaultValue | Should -Be $avmParams.backupRetentionDays.defaultValue
    }

    It "rg-mdm-dev doesn't set them (live psql-mdm-dev-eastus2-002: geo Enabled, 7 days)" {
        $unit = Get-Arm (Join-Path $script:RepoRoot "workloads/mdm/nonprod/rg-mdm-dev/main.bicep")
        $pg = @(Get-Resources $unit | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.name -eq "postgres" })[0]
        $pg.properties.parameters.ContainsKey("geoRedundantBackup") | Should -Be $false
        $pg.properties.parameters.ContainsKey("backupRetentionDays") | Should -Be $false
    }
}
