#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for modules/app-storage and the storage catalog. No Azure
access needed; runs in CI.

.DESCRIPTION
app-storage is the self-service storage request (designed 2026-11-03,
after MDM dev's first storage account took five separate fixes). A
component asks for containers, each read or readwrite, and nothing else.
These pin that small interface, the settings no caller can change, and
that the tier settings come from capabilities/storage/catalog.json (the
file the pike-platform MCP also reads), so the two can't drift. The
shape every capability folder shares is checked by
platform-mcp/tests/test_capabilities.py.

How grants become containers and roles (several components on one
container, each with its own role) is ARM lambda logic that can't run
offline. It was checked with a what-if against MDM dev's live account
(PR description); the compiled expressions are pinned here.

Run: Invoke-Pester modules/app-storage/app-storage.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $script:Catalog = Get-Content (Join-Path $script:RepoRoot "capabilities/storage/catalog.json") -Raw | ConvertFrom-Json -AsHashtable

    function Get-Arm([string]$File) {
        $json = & az bicep build --file $File --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for $File" }
        ($json -join "`n") | ConvertFrom-Json -AsHashtable
    }

    function Get-Resources($Arm) {
        if ($Arm.resources -is [System.Collections.IDictionary]) { $Arm.resources.Values } else { $Arm.resources }
    }

    $script:Module = Get-Arm (Join-Path $PSScriptRoot "main.bicep")
    $script:Call = @(Get-Resources $script:Module | Where-Object { $_.type -eq "Microsoft.Resources/deployments" })[0]
    $script:CallParams = $script:Call.properties.parameters

    $script:Storage = Get-Arm (Join-Path $script:RepoRoot "modules/storage-account/main.bicep")
    $script:Avm = @(Get-Resources $script:Storage | Where-Object { $_.type -eq "Microsoft.Resources/deployments" })[0]
}

Describe "capabilities/storage/catalog.json" {
    It "gives dev, qa and uat one non-prod profile and prod one prod profile" {
        $script:Catalog.profiles[$script:Catalog.nonprod.default].stage | Should -Be "nonprod"
        $script:Catalog.profiles[$script:Catalog.prod.default].stage | Should -Be "prod"
    }

    It "never offers LRS (PSRule's Azure.Storage.UseReplication fails it for data)" {
        foreach ($p in $script:Catalog.profiles.Keys) {
            $script:Catalog.profiles[$p].settings.skuName | Should -Not -Be "Standard_LRS" -Because $p
        }
    }

    It "keeps prod versioned, with at least 30 days of soft delete" {
        $prod = $script:Catalog.profiles[$script:Catalog.prod.default].settings
        $prod.versioning | Should -BeTrue
        $prod.blobSoftDeleteRetentionDays | Should -BeGreaterOrEqual 30
        $prod.containerSoftDeleteRetentionDays | Should -BeGreaterOrEqual 30
    }

    It "maps read and readwrite to the built-in Blob Data roles" {
        $script:Catalog.access.read.roleDefinitionId | Should -Be "2a2b9908-6ea1-4ae2-8e65-a410df84e7d1"
        $script:Catalog.access.readwrite.roleDefinitionId | Should -Be "ba92f5b4-2d11-453d-a403-e96b0029c9fe"
        @($script:Catalog.access.Keys | Sort-Object) | Should -Be @("read", "readwrite")
    }

    It "sets blobReadLogs on every profile, on in prod" {
        foreach ($p in $script:Catalog.profiles.Keys) {
            $script:Catalog.profiles[$p].settings.ContainsKey("blobReadLogs") | Should -BeTrue -Because $p
            $script:Catalog.profiles[$p].settings.blobReadLogs | Should -BeOfType [bool] -Because $p
        }
        $script:Catalog.profiles[$script:Catalog.prod.default].settings.blobReadLogs | Should -BeTrue
    }

    # The settings each tier had in golden-paths/storage-request/catalog.json
    # before the move to capabilities/ (F4). The move changed the file's shape,
    # not what any tier gets.
    It "gives <Tier> the settings it had before the move" -ForEach @(
        @{ Tier = "dev"; Sku = "Standard_ZRS"; Days = 7; Versioning = $false; ReadLogs = $false }
        @{ Tier = "qa"; Sku = "Standard_ZRS"; Days = 7; Versioning = $false; ReadLogs = $false }
        @{ Tier = "uat"; Sku = "Standard_ZRS"; Days = 7; Versioning = $false; ReadLogs = $false }
        @{ Tier = "prod"; Sku = "Standard_GZRS"; Days = 30; Versioning = $true; ReadLogs = $true }
    ) {
        # Same choice as the module's tierSettings variable, pinned below.
        $profile = if ($Tier -eq "prod") { $script:Catalog.prod.default } else { $script:Catalog.nonprod.default }
        $s = $script:Catalog.profiles[$profile].settings
        $s.skuName | Should -Be $Sku
        $s.blobSoftDeleteRetentionDays | Should -Be $Days
        $s.containerSoftDeleteRetentionDays | Should -Be $Days
        $s.versioning | Should -Be $Versioning
        $s.blobReadLogs | Should -Be $ReadLogs
    }

    It "compares every field the module reads from a tier's settings" {
        # If the module starts reading another field, the table above and
        # compare-tier-settings.ps1 no longer cover what deploys: extend them.
        $text = $script:Module | ConvertTo-Json -Depth 100
        $read = @([regex]::Matches($text, "variables\('tierSettings'\)\.([A-Za-z0-9_]+)") | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
        $read | Should -Be @("blobReadLogs", "blobSoftDeleteRetentionDays", "containerSoftDeleteRetentionDays", "skuName", "versioning")
    }
}

Describe "compare-tier-settings.ps1" {
    BeforeAll {
        # The pre-F4 catalog (tiers.<env>), as pinned in the table above.
        $script:Before = Join-Path $TestDrive "before.json"
        function Write-Before([hashtable]$ProdOverride = @{}) {
            $nonprod = @{ skuName = "Standard_ZRS"; blobSoftDeleteRetentionDays = 7; containerSoftDeleteRetentionDays = 7; versioning = $false; blobReadLogs = $false }
            $prod = @{ skuName = "Standard_GZRS"; blobSoftDeleteRetentionDays = 30; containerSoftDeleteRetentionDays = 30; versioning = $true; blobReadLogs = $true }
            foreach ($k in $ProdOverride.Keys) { $prod[$k] = $ProdOverride[$k] }
            @{ tiers = @{ dev = $nonprod; qa = $nonprod; uat = $nonprod; prod = $prod } } | ConvertTo-Json -Depth 5 | Set-Content $script:Before
        }
        $script:Compare = Join-Path $PSScriptRoot "compare-tier-settings.ps1"
    }

    It "finds every tier unchanged against the pre-F4 settings" {
        Write-Before
        & pwsh -NoProfile -File $script:Compare -BeforeCatalog $script:Before *> $null
        $LASTEXITCODE | Should -Be 0
    }

    It "fails when a tier resolves differently" {
        Write-Before @{ skuName = "Standard_ZRS" }
        $out = & pwsh -NoProfile -File $script:Compare -BeforeCatalog $script:Before *>&1
        $LASTEXITCODE | Should -Be 1
        ($out -join "`n") | Should -Match "prod\.skuName: Standard_ZRS before, Standard_GZRS after"
    }

    It "fails when the before side lacks a field the module reads" {
        Write-Before
        $c = Get-Content $script:Before -Raw | ConvertFrom-Json -AsHashtable
        $c.tiers.dev.Remove("blobReadLogs")
        $c | ConvertTo-Json -Depth 5 | Set-Content $script:Before
        $out = & pwsh -NoProfile -File $script:Compare -BeforeCatalog $script:Before *>&1
        $LASTEXITCODE | Should -Be 1
        ($out -join "`n") | Should -Match "dev\.blobReadLogs: missing before"
    }
}

Describe "modules/app-storage interface" {
    It "takes only these parameters: no SKU, network, key or principal-scope knobs" {
        @($script:Module.parameters.Keys | Sort-Object) | Should -Be @(
            "applicationName", "costCenter", "environment", "grants", "instance",
            "logAnalyticsWorkspaceId", "owner", "privateDnsZoneId", "privateEndpointSubnetId", "retention", "workloadName"
        )
    }

    It "defaults to no grants, for a domain tier's account that requests add containers to (S-1)" {
        $script:Module.parameters.grants.ContainsKey("minLength") | Should -BeFalse
        @($script:Module.parameters.grants.defaultValue).Count | Should -Be 0
    }

    It "offers only read and readwrite access" {
        $access = $script:Module.definitions.containerRequestType.properties.access
        @($access.allowedValues | Sort-Object) | Should -Be @("read", "readwrite")
    }

    It "accepts only the four tiers" {
        @($script:Module.parameters.environment.allowedValues | Sort-Object) | Should -Be @("dev", "prod", "qa", "uat")
    }
}

Describe "modules/app-storage fixed settings" {
    It "always disables public network access" {
        $script:CallParams.publicNetworkAccess.value | Should -Be "Disabled"
    }

    It "always creates the private endpoint, in the caller's subnet and zone" {
        $script:CallParams.privateEndpointSubnetId.value | Should -Be "[parameters('privateEndpointSubnetId')]"
        $script:CallParams.privateDnsZoneId.value | Should -Be "[parameters('privateDnsZoneId')]"
    }

    It "takes SKU, soft delete, versioning and blob read logging from the tier's profile in the catalog, nowhere else" {
        $script:Module.variables.tierSettings | Should -Be "[variables('catalog').profiles[if(equals(parameters('environment'), 'prod'), variables('catalog').prod.default, variables('catalog').nonprod.default)].settings]"
        $script:CallParams.skuName.value | Should -Be "[variables('tierSettings').skuName]"
        $script:CallParams.blobSoftDeleteRetentionDays.value | Should -Be "[variables('tierSettings').blobSoftDeleteRetentionDays]"
        $script:CallParams.containerSoftDeleteRetentionDays.value | Should -Be "[variables('tierSettings').containerSoftDeleteRetentionDays]"
        $script:CallParams.blobVersioning.value | Should -Be "[variables('tierSettings').versioning]"
        $script:CallParams.blobReadLogs.value | Should -Be "[variables('tierSettings').blobReadLogs]"
    }

    It "compiles the catalog in, unchanged" {
        # loadJsonContent compiles to a $fxv#N variable holding the file.
        $script:Module.variables.catalog | Should -Match "^\[variables\('\`$fxv#\d+'\)\]$"
        $fxv = ($script:Module.variables.catalog -replace "^\[variables\('(.+)'\)\]$", '$1')
        ($script:Module.variables[$fxv] | ConvertTo-Json -Depth 10 -Compress) | Should -Be ($script:Catalog | ConvertTo-Json -Depth 10 -Compress)
    }

    It "turns grants into one container per name, readers and writers split by access" {
        $script:Module.variables.containerNames | Should -Match "union\("
        $c = [string]$script:Module.variables.containers
        $c | Should -Match "'readwrite'"
        $c | Should -Match "'read'"
        $c | Should -Match "blobDataContributorPrincipalIds"
        $c | Should -Match "blobDataReaderPrincipalIds"
    }
}

Describe "modules/app-storage retention (plan C1)" {
    It "offers exactly the catalog's retention profiles, and none by default" {
        $script:Module.parameters.retention.defaultValue | Should -Be ""
        @($script:Module.parameters.retention.allowedValues | Where-Object { $_ } | Sort-Object) | Should -Be @($script:Catalog.retention.profiles.Keys | Sort-Object)
    }

    It "has no immutability (WORM) profile or parameter until D-RET is decided" {
        @($script:Catalog.retention.profiles.Keys | Sort-Object) | Should -Be @("short", "standard")
        @($script:Module.parameters.Keys | Where-Object { $_ -match "immutab" }).Count | Should -Be 0
        @($script:Storage.parameters.Keys | Where-Object { $_ -match "immutab" }).Count | Should -Be 0
        # Nothing sets AVM's immutableStorageWithVersioning or a container immutability policy.
        @($script:Avm.properties.parameters.Keys | Where-Object { $_ -match "immutab" }).Count | Should -Be 0
        ($script:Avm.properties.parameters.blobServices | ConvertTo-Json -Depth 100) | Should -Not -Match "immutab"
    }

    It "forces dev and qa to short, from the catalog" {
        $script:Catalog.retention.forced.dev | Should -Be "short"
        $script:Catalog.retention.forced.qa | Should -Be "short"
        $script:Catalog.retention.forced.ContainsKey("uat") | Should -BeFalse
        $script:Catalog.retention.forced.ContainsKey("prod") | Should -BeFalse
        $script:Module.variables.retentionName | Should -Be "[if(empty(parameters('retention')), '', coalesce(tryGet(variables('catalog').retention.forced, parameters('environment')), parameters('retention')))]"
    }

    It "deploys no lifecycle policy without retention, so existing accounts are unchanged" {
        # storage-account passes the rules to AVM, which deploys the account's
        # policy only when there are some (pinned in storage-account.tests.ps1).
        [string]$script:Module.variables.managementPolicyRules | Should -Match "^\[if\(empty\(variables\('retentionName'\)\), createArray\(\), "
        $script:CallParams.managementPolicyRules.value | Should -Be "[variables('managementPolicyRules')]"
    }

    It "builds the rules with lifecycle.bicep from the named profile in the catalog" {
        [string]$script:Module.variables.managementPolicyRules | Should -Match "__bicep\.lifecycleRules\(variables\('retentionName'\), variables\('catalog'\)\.retention\.profiles\[variables\('retentionName'\)\]\)"
    }

    It "outputs the retention it applied" {
        $script:Module.outputs.retention.value | Should -Be "[variables('retentionName')]"
    }
}

Describe "modules/app-storage PSRule fixture" {
    It "names a retention, so PSRule sees an account with a lifecycle policy" {
        (Get-Content (Join-Path $PSScriptRoot "main.tests.bicepparam") -Raw) | Should -Match "(?m)^param retention = 'standard'$"
    }
}

Describe "modules/storage-account additions used by app-storage" {
    It "grants Storage Blob Data Reader as well as Contributor, both on the container" {
        $script:Storage.variables.storageBlobDataReaderRoleId | Should -Be "2a2b9908-6ea1-4ae2-8e65-a410df84e7d1"
        $copy = @($script:Avm.properties.parameters.blobServices.value.copy | Where-Object { $_.name -eq "containers" })[0]
        $copy.input.roleAssignments | Should -Match "variables\('storageBlobDataReaderRoleId'\)"
        $copy.input.roleAssignments | Should -Match "variables\('storageBlobDataContributorRoleId'\)"
    }

    It "passes blob versioning through, off by default" {
        $script:Storage.parameters.blobVersioning.defaultValue | Should -BeFalse
        $script:Avm.properties.parameters.blobServices.value.isVersioningEnabled | Should -Be "[parameters('blobVersioning')]"
    }

    It "always logs blob writes and deletes; reads follow blobReadLogs" {
        $logs = @($script:Avm.properties.parameters.blobServices.value.diagnosticSettings[0].logCategoriesAndGroups)
        @($logs | Where-Object { $_.category -in "StorageWrite", "StorageDelete" -and -not $_.ContainsKey("enabled") }).Count | Should -Be 2
        @($logs | Where-Object { $_.category -eq "StorageRead" })[0].enabled | Should -Be "[parameters('blobReadLogs')]"
    }

    It "names the Capacity and Transaction metric categories, which is how Azure stores AllMetrics for storage" {
        $diag = $script:Avm.properties.parameters.diagnosticSettings.value
        @($diag[0].metricCategories | ForEach-Object { $_.category }) | Should -Be @("Capacity", "Transaction")
    }

    It "never states a container's encryption scope: Storage needs it with denyEncryptionScopeOverride, which AVM drops when false" {
        $copy = @($script:Avm.properties.parameters.blobServices.value.copy | Where-Object { $_.name -eq "containers" })[0]
        $copy.input.ContainsKey("defaultEncryptionScope") | Should -BeFalse
        $copy.input.ContainsKey("denyEncryptionScopeOverride") | Should -BeFalse
    }

    It "allows the GZRS SKU prod uses" {
        $script:Storage.parameters.skuName.allowedValues | Should -Contain "Standard_GZRS"
    }
}
