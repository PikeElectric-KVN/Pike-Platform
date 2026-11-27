#Requires -Modules Pester

<#
.SYNOPSIS
Static tests: modules/storage-account's network access, containers and
container-scoped access, and rg-mdm-dev's storage account. No Azure
access needed; runs in CI.

.DESCRIPTION
Added 2026-11-03 for full-export-job's export storage (CTE26-274): MDM
dev had no storage account, so the job failed nightly. The module gained
private endpoints, an explicit publicNetworkAccess and containers with
Blob Data Contributor scoped to the container. These pin the module's
behaviour, and rg-mdm-dev's wiring: no public access, Entra ID only, a
blob private endpoint in snet-pe-dev registered in the zone rg-mdm-shared
links, the job's identity on its one container, and the deploy identity
granted what that needs (the role, and join on the zone).

Blob audit logs (2026-11-03, SOC 1/2 evidence): the blob service always
sends StorageWrite and StorageDelete to the caller's workspace, and
StorageRead only when blobReadLogs is set.

containers.bicep (plan S-3): a request's containers and container-scoped
grants on an existing domain account, from the request's own unit. It never
deploys the account, and grants only the two blob data roles of
capabilities/storage, on a container.

Run: Invoke-Pester modules/storage-account/storage-account.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $script:BlobRole = "ba92f5b4-2d11-453d-a403-e96b0029c9fe"

    function Get-Params([string]$File) {
        $out = & az bicep build-params --file $File --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build-params failed for $File" }
        ((($out -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
    }

    function Get-Arm([string]$File) {
        $json = & az bicep build --file $File --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for $File" }
        ($json -join "`n") | ConvertFrom-Json -AsHashtable
    }

    function Get-Resources($Arm) {
        if ($Arm.resources -is [System.Collections.IDictionary]) { $Arm.resources.Values } else { $Arm.resources }
    }

    $script:Module = Get-Arm (Join-Path $PSScriptRoot "main.bicep")
    $script:Avm = @(Get-Resources $script:Module | Where-Object { $_.type -eq "Microsoft.Resources/deployments" })[0]
    $script:AvmParams = $script:Avm.properties.parameters

    $script:MdmDev = "workloads/mdm/nonprod/rg-mdm-dev"
    $script:DevArm = Get-Arm (Join-Path $script:RepoRoot "$script:MdmDev/main.bicep")
    # The storage account comes from modules/domain-platform tier-services.bicep
    # (new-domain plan A-3), deployed as 'domain-platform-services'.
    $script:DevServices = @(Get-Resources $script:DevArm | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.name -eq "domain-platform-services" })[0]
    $script:DevStorage = @(Get-Resources $script:DevServices.properties.template | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.name -eq "storage" })[0]
    $script:DevSource = Get-Content (Join-Path $script:RepoRoot "$script:MdmDev/main.bicep") -Raw
    $script:DevParams = Get-Params (Join-Path $script:RepoRoot "$script:MdmDev/main.bicepparam")
    $script:SharedParams = Get-Params (Join-Path $script:RepoRoot "workloads/mdm/nonprod/rg-mdm-shared/main.bicepparam")
    $script:GrantParams = Get-Params (Join-Path $script:RepoRoot "modules/iac-deploy-workloads-nonprod-rg-grant/instances/mdm-nonprod-rg-mdm-dev.bicepparam")
    $script:ZoneGrantParams = Get-Params (Join-Path $script:RepoRoot "modules/iac-deploy-workloads-nonprod-rg-grant/zone-instances/mdm-nonprod-rg-mdm-dev.bicepparam")
}

Describe "modules/storage-account" {
    It "never allows shared-key access or public blobs" {
        $script:AvmParams.allowSharedKeyAccess.value | Should -BeFalse
        $script:AvmParams.allowBlobPublicAccess.value | Should -BeFalse
    }

    It "keeps the original rule when publicNetworkAccess is empty: Disabled in prod, Enabled elsewhere" {
        $script:Module.parameters.publicNetworkAccess.defaultValue | Should -Be ""
        $script:Module.parameters.publicNetworkAccess.allowedValues | Should -Be @("", "Enabled", "Disabled")
        $script:Module.variables.effectivePublicNetworkAccess | Should -Be "[if(empty(parameters('publicNetworkAccess')), if(equals(parameters('environment'), 'prod'), 'Disabled', 'Enabled'), parameters('publicNetworkAccess'))]"
        $script:AvmParams.publicNetworkAccess.value | Should -Be "[variables('effectivePublicNetworkAccess')]"
    }

    It "creates a blob private endpoint only when privateEndpointSubnetId is set" {
        $pe = [string]$script:AvmParams.privateEndpoints
        $pe | Should -Match "^\[if\(empty\(parameters\('privateEndpointSubnetId'\)\), createObject\('value', createArray\(\)\)"
        $pe | Should -Match "'service', 'blob'"
        $pe | Should -Match "parameters\('privateDnsZoneId'\)"
    }

    It "creates private containers with Blob Data Contributor scoped to the container" {
        $c = @($script:AvmParams.blobServices.value.copy | Where-Object { $_.name -eq "containers" })[0]
        $c.count | Should -Be "[length(parameters('containers'))]"
        $c.input.publicAccess | Should -Be "None"
        $c.input.roleAssignments | Should -Match "variables\('storageBlobDataContributorRoleId'\)"
        $c.input.roleAssignments | Should -Match "'principalType', 'ServicePrincipal'"
        $script:Module.variables.storageBlobDataContributorRoleId | Should -Be $script:BlobRole
    }

    It "always logs blob writes and deletes, from the blob service to the caller's workspace" {
        $diag = @($script:AvmParams.blobServices.value.diagnosticSettings)
        $diag.Count | Should -Be 1
        $diag[0].workspaceResourceId | Should -Be "[parameters('logAnalyticsWorkspaceId')]"
        $logs = @($diag[0].logCategoriesAndGroups)
        foreach ($cat in "StorageWrite", "StorageDelete") {
            $entry = @($logs | Where-Object { $_.category -eq $cat })
            $entry.Count | Should -Be 1 -Because $cat
            # No enabled key means AVM's default, true; nothing can turn them off.
            $entry[0].ContainsKey("enabled") | Should -BeFalse -Because $cat
        }
    }

    It "logs blob reads only when blobReadLogs is set, off by default" {
        $script:Module.parameters.blobReadLogs.defaultValue | Should -BeFalse
        $read = @($script:AvmParams.blobServices.value.diagnosticSettings[0].logCategoriesAndGroups | Where-Object { $_.category -eq "StorageRead" })
        $read.Count | Should -Be 1
        $read[0].enabled | Should -Be "[parameters('blobReadLogs')]"
    }

    It "states exactly the three blob log categories and blob metrics as disabled (they stay on the account setting)" {
        $diag = $script:AvmParams.blobServices.value.diagnosticSettings[0]
        @($diag.logCategoriesAndGroups | ForEach-Object { $_.category }) | Should -Be @("StorageWrite", "StorageDelete", "StorageRead")
        @($diag.logCategoriesAndGroups | Where-Object { $_.ContainsKey("categoryGroup") }).Count | Should -Be 0
        $metrics = @($diag.metricCategories)
        @($metrics | ForEach-Object { $_.category }) | Should -Be @("Capacity", "Transaction")
        @($metrics | Where-Object { $_.enabled -ne $false }).Count | Should -Be 0
    }

    It "accepts qa and uat tiers" {
        $script:Module.parameters.environment.allowedValues | Should -Contain "qa"
        $script:Module.parameters.environment.allowedValues | Should -Contain "uat"
    }
}

Describe "rg-mdm-dev storage account" {
    # Since 2026-11-03 the unit asks modules/app-storage for containers
    # through each component's `storage` field; nobody hand-writes a
    # storage-account call. app-storage fixes public access Disabled and
    # Entra ID only (pinned in modules/app-storage/app-storage.tests.ps1).
    It "uses app-storage, with no hand-written storage-account call left in the unit" {
        $script:DevSource | Should -Match "module services '\.\./\.\./\.\./\.\./modules/domain-platform/tier-services\.bicep'"
        Get-Content (Join-Path $script:RepoRoot "modules/domain-platform/tier-services.bicep") -Raw | Should -Match "module storage '\.\./app-storage/main\.bicep'"
        $script:DevSource | Should -Not -Match "modules/storage-account/"
        $script:DevServices.properties.parameters.storageEnabled.value | Should -BeTrue
        @(Get-Resources $script:DevStorage.properties.template | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.name -match "app-storage-" }).Count | Should -Be 1
    }

    It "keeps the live account's name, stmdmdeveastus2001 (instance 001)" {
        $script:DevStorage.properties.parameters.ContainsKey("instance") | Should -BeFalse
        $script:DevStorage.properties.template.parameters.instance.defaultValue | Should -Be "001"
        $script:DevParams.workloadName.value | Should -Be "mdm"
        $script:DevParams.environment.value | Should -Be "dev"
    }

    It "puts its private endpoint in rg-mdm-shared's snet-pe-dev" {
        $script:DevStorage.properties.parameters.privateEndpointSubnetId.value | Should -Be "[parameters('privateEndpointSubnetId')]"
        $script:DevServices.properties.parameters.privateEndpointSubnetId.value | Should -Be "[parameters('privateEndpointSubnetId')]"
        $script:DevParams.privateEndpointSubnetId.value | Should -Match "/virtualNetworks/vnet-mdm-dev-eastus2-001/subnets/snet-pe-dev$"
    }

    It "registers in a blob zone rg-mdm-shared links to MDM's VNet" {
        $script:DevStorage.properties.parameters.privateDnsZoneId.value | Should -Be "[parameters('blobPrivateDnsZoneId')]"
        $script:DevServices.properties.parameters.blobPrivateDnsZoneId.value | Should -Be "[parameters('blobPrivateDnsZoneId')]"
        $zone = $script:DevParams.blobPrivateDnsZoneId.value
        $zone | Should -Match "/privateDnsZones/privatelink\.blob\.core\.windows\.net$"
        @($script:SharedParams.privateDnsZoneIds.value) | Should -Contain $zone
    }

    It "gives full-export-job readwrite on employee-exports through its storage field" {
        $job = @($script:DevParams.components.value | Where-Object { $_.appName -eq "full-export-job" })
        $job.Count | Should -Be 1
        @($job[0].storage).Count | Should -Be 1
        $job[0].storage[0].container | Should -Be "employee-exports"
        $job[0].storage[0].access | Should -Be "readwrite"
    }

    It "asks for employee-exports from no other component" {
        $others = @($script:DevParams.components.value | Where-Object { $_.appName -ne "full-export-job" -and $_.ContainsKey("storage") })
        $others.Count | Should -Be 0
    }

    It "grants each component with storage on its own deploy identity, with its containers as asked" {
        $script:DevArm.variables.storageComponents | Should -Be "[filter(parameters('components'), lambda('c', not(empty(coalesce(tryGet(lambdaVariables('c'), 'storage'), createArray())))))]"
        $script:DevStorage.properties.parameters.grants.value | Should -Be "[parameters('storageGrants')]"
        $g = @($script:DevServices.properties.parameters.storageGrants.copy)[0]
        $g.count | Should -Be "[length(variables('storageComponents'))]"
        $g.input | Should -Match "reference\(format\('componentBatches\[\{0\}\]', div\(indexOf\(map\(parameters\('components'\), lambda\('c', lambdaVariables\('c'\)\.appName\)\), variables\('storageComponents'\)\[copyIndex\('value'\)\]\.appName\), variables\('componentBatchSize'\)\)\)\)\.outputs\.stacks\.value\[mod\(indexOf\(map\(parameters\('components'\), lambda\('c', lambdaVariables\('c'\)\.appName\)\), variables\('storageComponents'\)\[copyIndex\('value'\)\]\.appName\), variables\('componentBatchSize'\)\)\]\.deployIdentityPrincipalId"
        $g.input | Should -Match "createObject\('name', lambdaVariables\('s'\)\.container, 'access', lambdaVariables\('s'\)\.access\)"
    }

    It "makes storage an optional field of a component: read or readwrite per container" {
        $t = $script:DevArm.definitions.componentType.properties.storage
        $t.nullable | Should -BeTrue
        $script:DevArm.definitions.storageRequestType.properties.access.allowedValues | Should -Be @("read", "readwrite")
    }

    It "outputs the blob endpoint full-export-job reads as EXPORT_BLOB_ACCOUNT_URL" {
        $script:DevArm.outputs.exportBlobAccountUrl.value | Should -Match "reference\('services'\)\.outputs\.storageBlobEndpoint\.value"
        $script:DevServices.properties.template.outputs.storageBlobEndpoint.value | Should -Match "outputs\.blobEndpoint\.value"
    }

    It "is deployable by the pipeline: the grant allows the role and joins the zone" {
        @($script:GrantParams.appGrantableRoleIds.value) | Should -Contain $script:BlobRole
        @($script:ZoneGrantParams.privateDnsZoneIds.value) | Should -Contain $script:DevParams.blobPrivateDnsZoneId.value
    }
}

Describe "modules/storage-account/containers.bicep (plan S-3)" {
    BeforeAll {
        $script:Children = Get-Arm (Join-Path $PSScriptRoot "containers.bicep")
        $script:ChildRes = @(Get-Resources $script:Children)
        $script:Catalog = Get-Content (Join-Path $script:RepoRoot "capabilities/storage/catalog.json") -Raw | ConvertFrom-Json
        $script:ChildParams = Get-Params (Join-Path $PSScriptRoot "containers.tests.bicepparam")
    }

    It "never deploys the account or its blob service, only references them" {
        foreach ($t in "Microsoft.Storage/storageAccounts", "Microsoft.Storage/storageAccounts/blobServices") {
            $r = @($script:ChildRes | Where-Object { $_.type -eq $t })
            $r.Count | Should -Be 1 -Because $t
            $r[0].existing | Should -BeTrue -Because $t
        }
    }

    It "creates each container private, the way main.bicep does" {
        $c = @($script:ChildRes | Where-Object { $_.type -eq "Microsoft.Storage/storageAccounts/blobServices/containers" -and -not $_.existing })
        $c.Count | Should -Be 1
        $c[0].copy.count | Should -Match "parameters\('containers'\)"
        $c[0].properties.publicAccess | Should -Be "None"
        @($c[0].properties.Keys) | Should -Be @("publicAccess")
    }

    It "grants on the container, never the account, with AVM's assignment name formula" {
        $a = @($script:ChildRes | Where-Object { $_.type -eq "Microsoft.Authorization/roleAssignments" })
        $a.Count | Should -Be 1
        $a[0].scope | Should -Match "blobServices/containers"
        $a[0].name | Should -Match "^\[guid\(resourceId\('Microsoft.Storage/storageAccounts/blobServices/containers'"
        $a[0].properties.principalType | Should -Be "ServicePrincipal"
    }

    It "takes the role IDs from capabilities/storage, read and readwrite only" {
        # loadJsonContent compiles the catalog into the template, so the IDs
        # can only be the catalog's.
        $text = $script:Children | ConvertTo-Json -Depth 50
        $text | Should -Match $script:Catalog.access.read.roleDefinitionId
        $text | Should -Match $script:Catalog.access.readwrite.roleDefinitionId
        $script:Children.variables.catalog | Should -Match "loadJsonContent|fxv"
        @($script:Catalog.access.PSObject.Properties.Name) | Should -Be @("read", "readwrite")
        $script:Children.definitions.grantType.properties.access.allowedValues | Should -Be @("read", "readwrite")
    }

    It "exports the grant type a unit's wrapper imports, without the principal" {
        $t = $script:Children.definitions.containerGrantType
        $t.metadata.'__bicep_export!' | Should -BeTrue
        @($t.properties.Keys | Sort-Object) | Should -Be @("access", "container")
    }

    It "builds the blob endpoint from the name, without reading the account" {
        $script:Children.outputs.blobEndpoint.value | Should -Match "environment\(\)\.suffixes\.storage"
        $script:Children.outputs.blobEndpoint.value | Should -Not -Match "reference\("
    }

    It "compiles its test parameters" {
        @($script:ChildParams.containers.value) | Should -Be @("crew-exports", "crew-imports")
        @($script:ChildParams.grants.value.access) | Should -Be @("readwrite", "read")
    }
}

Describe "modules/storage-account lifecycle (plan C1)" {
    BeforeAll {
        $script:Catalog = Get-Content (Join-Path $script:RepoRoot "capabilities/storage/catalog.json") -Raw | ConvertFrom-Json -AsHashtable

        # Evaluates lifecycle.bicep's lifecycleRules for each retention profile
        # offline: a bicepparam that imports the function is compiled with
        # its values resolved. Bicep wants relative paths, so the function and
        # the catalog are copied next to it.
        $dir = Join-Path $TestDrive "lifecycle"
        New-Item -ItemType Directory -Path $dir | Out-Null
        Copy-Item (Join-Path $PSScriptRoot "lifecycle.bicep") $dir
        Copy-Item (Join-Path $script:RepoRoot "capabilities/storage/catalog.json") $dir
        $lines = @(
            "using none"
            "import { lifecycleRules } from 'lifecycle.bicep'"
            "var catalog = loadJsonContent('catalog.json')"
        ) + @($script:Catalog.retention.profiles.Keys | ForEach-Object { "param $_ = lifecycleRules('$_', catalog.retention.profiles.$_)" })
        $file = Join-Path $dir "rules.bicepparam"
        $lines | Set-Content $file
        $script:Rules = Get-Params $file
    }

    It "has no policy by default, and passes the rules to AVM as they are" {
        @($script:Module.parameters.managementPolicyRules.defaultValue).Count | Should -Be 0
        $script:AvmParams.managementPolicyRules.value | Should -Be "[parameters('managementPolicyRules')]"
    }

    It "relies on AVM 0.14.3 deploying the policy only when there are rules" {
        $inner = Get-Resources $script:Avm.properties.template
        $policy = @($inner | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.name -match "ManagementPolicies" })
        $policy.Count | Should -Be 1
        $policy[0].condition | Should -Be "[not(empty(coalesce(parameters('managementPolicyRules'), createArray())))]"
    }

    It "gives <Name> one account-wide rule over block blobs" -ForEach @(
        @{ Name = "short" }
        @{ Name = "standard" }
    ) {
        $rules = @($script:Rules[$Name].value)
        $rules.Count | Should -Be 1
        $rules[0].name | Should -Be "retention-$Name"
        $rules[0].enabled | Should -BeTrue
        $rules[0].type | Should -Be "Lifecycle"
        $rules[0].definition.filters.Keys | Should -Be @("blobTypes")
        @($rules[0].definition.filters.blobTypes) | Should -Be @("blockBlob")
    }

    It "tiers and deletes <Name> by the catalog's days, versions and snapshots with it" -ForEach @(
        @{ Name = "short"; Cool = 7; Cold = $null; Delete = 30 }
        @{ Name = "standard"; Cool = 7; Cold = 90; Delete = 365 }
    ) {
        $a = $script:Rules[$Name].value[0].definition.actions
        $a.baseBlob.tierToCool.daysAfterModificationGreaterThan | Should -Be $Cool
        $a.baseBlob.delete.daysAfterModificationGreaterThan | Should -Be $Delete
        if ($null -eq $Cold) {
            $a.baseBlob.ContainsKey("tierToCold") | Should -BeFalse
        } else {
            $a.baseBlob.tierToCold.daysAfterModificationGreaterThan | Should -Be $Cold
        }
        # Never archive: ZRS and GZRS accounts don't offer it.
        $a.baseBlob.ContainsKey("tierToArchive") | Should -BeFalse
        $a.version.delete.daysAfterCreationGreaterThan | Should -Be $Delete
        $a.snapshot.delete.daysAfterCreationGreaterThan | Should -Be $Delete
    }

    It "covers every retention profile in the catalog" {
        @($script:Rules.Keys | Sort-Object) | Should -Be @("short", "standard")
    }
}
