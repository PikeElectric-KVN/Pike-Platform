#Requires -Modules Pester

<#
.SYNOPSIS
Static tests: an app's NFS session share is private, mountable and only its
own (docs/plans/app-session-share.md SS-2, #349). No Azure access needed;
runs in CI.

.DESCRIPTION
Pins what the plan decided: a premium ZRS FileStorage account with public
access and shared key off, one NFS share with NoRootSquash, one file private
endpoint in the hub-resolved zone, and a registration on the environment
under the app's own <app>-<tier>-sessions name. Also checks every unit that
uses the module, and that app-platform-stack stays free of it.

Run: Invoke-Pester modules/app-session-share/app-session-share.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $json = & az bicep build --file (Join-Path $PSScriptRoot "main.bicep") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for modules/app-session-share/main.bicep" }
    $script:Arm = ($json -join "`n") | ConvertFrom-Json -AsHashtable
    $script:Account = @($script:Arm.resources | Where-Object { $_.name -match "^\[take\(format\('deploy-\{0\}'" })[0]
    $script:Registration = @($script:Arm.resources | Where-Object { $_.name -match "deploy-cae-storage-" })[0]
    $script:A = $script:Account.properties.parameters

    $script:FileZone = "/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/core-shared/providers/Microsoft.Network/privateDnsZones/privatelink.file.core.windows.net"

    # Every unit whose template deploys this module, with its parameters.
    $script:Units = @{}
    foreach ($f in Get-ChildItem (Join-Path $script:RepoRoot "workloads") -Recurse -Filter main.bicep) {
        if ((Get-Content $f.FullName -Raw) -notmatch "modules/app-session-share/main\.bicep") { continue }
        $bp = Join-Path $f.DirectoryName "main.bicepparam"
        $out = & az bicep build-params --file $bp --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build-params failed for $bp" }
        $rel = $f.DirectoryName.Substring($script:RepoRoot.Length + 1)
        $script:Units[$rel] = ((($out -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
    }
}

Describe "modules/app-session-share account" {
    It "is a premium ZRS file account (D5)" {
        $script:A.kind.value | Should -Be "FileStorage"
        $script:A.skuName.value | Should -Be "Premium_ZRS"
    }

    It "has public network access, shared key and public blobs off" {
        $script:A.publicNetworkAccess.value | Should -Be "Disabled"
        $script:A.allowSharedKeyAccess.value | Should -BeFalse
        $script:A.allowBlobPublicAccess.value | Should -BeFalse
        $script:A.networkAcls.value.defaultAction | Should -Be "Deny"
    }

    It "turns HTTPS-only off, which NFS needs, with TLS 1.2 for everything else" {
        $script:A.supportsHttpsTrafficOnly.value | Should -BeFalse
        $script:A.minimumTlsVersion.value | Should -Be "TLS1_2"
    }

    It "uses the same AVM storage module version as modules/storage-account" {
        $ours = Select-String -Path (Join-Path $PSScriptRoot "main.bicep") -Pattern "avm/res/storage/storage-account:([0-9.]+)" | ForEach-Object { $_.Matches[0].Groups[1].Value }
        $theirs = Select-String -Path (Join-Path $script:RepoRoot "modules/storage-account/main.bicep") -Pattern "avm/res/storage/storage-account:([0-9.]+)" | ForEach-Object { $_.Matches[0].Groups[1].Value }
        $ours | Should -Be $theirs
    }
}

Describe "modules/app-session-share share" {
    It "is one NFS share named sessions, 100 GiB, NoRootSquash (D4)" {
        $shares = @($script:A.fileServices.value.shares)
        $shares.Count | Should -Be 1
        $shares[0].name | Should -Be "[variables('shareName')]"
        $script:Arm.variables.shareName | Should -Be "sessions"
        $shares[0].enabledProtocols | Should -Be "NFS"
        $shares[0].rootSquash | Should -Be "NoRootSquash"
        $shares[0].shareQuota | Should -Be 100
    }

    It "keeps soft delete on for 7 days, as live on the non-prod accounts" {
        $script:A.fileServices.value.shareDeleteRetentionPolicy.enabled | Should -BeTrue
        $script:A.fileServices.value.shareDeleteRetentionPolicy.days | Should -Be 7
    }

    It "keeps SMB multichannel on as live (the premium default), so what-if sees no removal" {
        $script:A.fileServices.value.protocolSettings.smb.multichannel.enabled | Should -BeTrue
    }

    It "names the account st<app><tier>sess, as non-prod does" {
        $script:Arm.variables.storageAccountName | Should -Be "[toLower(take(format('st{0}{1}sess', replace(parameters('appName'), '-', ''), parameters('tier')), 24))]"
    }
}

Describe "modules/app-session-share private endpoint (D1)" {
    It "has exactly one file endpoint, on the given subnet and zone" {
        $pe = @($script:A.privateEndpoints.value)
        $pe.Count | Should -Be 1
        $pe[0].service | Should -Be "file"
        $pe[0].subnetResourceId | Should -Be "[parameters('privateEndpointSubnetId')]"
        $pe[0].privateDnsZoneGroup.privateDnsZoneGroupConfigs[0].privateDnsZoneResourceId | Should -Be "[parameters('privateDnsZoneId')]"
    }

    It "requires the subnet and zone, so it can't make a share nothing can mount" {
        $script:Arm.parameters.privateEndpointSubnetId.minLength | Should -Be 1
        $script:Arm.parameters.privateDnsZoneId.minLength | Should -Be 1
        $script:Arm.parameters.privateEndpointSubnetId.ContainsKey("defaultValue") | Should -BeFalse
        $script:Arm.parameters.privateDnsZoneId.ContainsKey("defaultValue") | Should -BeFalse
    }

    It "is prod only; non-prod has its own entry point (nonprod.bicep)" {
        @($script:Arm.parameters.tier.allowedValues) | Should -Be @("prod")
    }
}

Describe "modules/app-session-share environment registration" {
    It "deploys into the environment's resource group" {
        $script:Registration.resourceGroup | Should -Be "[parameters('containerAppsEnvironmentResourceGroupName')]"
        $script:Registration.ContainsKey("subscriptionId") | Should -BeFalse
    }

    It "writes only this app's own <app>-<tier>-sessions name (plan risk 3)" {
        $script:Registration.properties.parameters.storageName.value | Should -Be "[format('{0}-{1}-sessions', parameters('appName'), parameters('tier'))]"
    }

    It "waits for the account by taking its name from the module's output" {
        $script:Registration.properties.parameters.storageAccountName.value | Should -Match "reference\(.*\)\.outputs\.name\.value"
    }

    It "registers NFS with no account key" {
        $inner = ($script:Registration.properties.template | ConvertTo-Json -Depth 30)
        $inner | Should -Match "nfsAzureFile"
        $inner | Should -Match "ReadWrite"
        $inner | Should -Not -Match "accountKey"
        $inner | Should -Not -Match "listKeys"
    }
}

Describe "units with a session share" {
    It "includes pdf-extractor prod" {
        $script:Units.Keys | Should -Contain "workloads/field-services/prod/rg-pdf-extractor-prod"
    }

    It "every one registers its endpoint in core-shared's file zone (D1)" {
        foreach ($n in $script:Units.Keys) {
            $script:Units[$n].sessionSharePrivateDnsZoneId.value | Should -Be $script:FileZone -Because $n
        }
    }

    It "every one puts the endpoint in a snet-pe subnet" {
        foreach ($n in $script:Units.Keys) {
            $script:Units[$n].keyVaultPrivateEndpointSubnetId.value | Should -Match "/subnets/snet-pe$" -Because $n
        }
    }
}

Describe "modules/app-session-share/nonprod.bicep (SS-5, codified as live)" {
    BeforeAll {
        $json = & az bicep build --file (Join-Path $PSScriptRoot "nonprod.bicep") --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for modules/app-session-share/nonprod.bicep" }
        $script:NpArm = ($json -join "`n") | ConvertFrom-Json -AsHashtable
        $script:NpAccount = @($script:NpArm.resources | Where-Object { $_.name -match "^\[take\(format\('deploy-\{0\}'" })[0]
        $script:NpRegistration = @($script:NpArm.resources | Where-Object { $_.name -match "deploy-cae-storage-" })[0]
        $script:N = $script:NpAccount.properties.parameters

        $script:NpUnits = @{}
        foreach ($f in Get-ChildItem (Join-Path $script:RepoRoot "workloads") -Recurse -Filter main.bicep) {
            if ((Get-Content $f.FullName -Raw) -notmatch "modules/app-session-share/nonprod\.bicep") { continue }
            $out = & az bicep build-params --file (Join-Path $f.DirectoryName "main.bicepparam") --stdout 2>$null
            if ($LASTEXITCODE -ne 0) { throw "az bicep build-params failed for $($f.DirectoryName)" }
            $rel = $f.DirectoryName.Substring($script:RepoRoot.Length + 1)
            $script:NpUnits[$rel] = ((($out -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
        }
    }

    It "is for dev, qa and uat only" {
        @($script:NpArm.parameters.tier.allowedValues) | Should -Be @("dev", "qa", "uat")
    }

    It "is a premium LRS file account, as live" {
        $script:N.kind.value | Should -Be "FileStorage"
        $script:N.skuName.value | Should -Be "Premium_LRS"
    }

    It "keeps the live firewall: deny, no bypass, only the environment subnet by service endpoint" {
        $script:N.networkAcls.value.defaultAction | Should -Be "Deny"
        $script:N.networkAcls.value.bypass | Should -Be "None"
        $rules = @($script:N.networkAcls.value.virtualNetworkRules)
        $rules.Count | Should -Be 1
        $rules[0].id | Should -Be "[parameters('environmentSubnetId')]"
        $rules[0].action | Should -Be "Allow"
        $script:NpArm.parameters.environmentSubnetId.minLength | Should -Be 1
        $script:N.ContainsKey("privateEndpoints") | Should -BeFalse
        $script:N.ContainsKey("publicNetworkAccess") | Should -BeFalse
    }

    It "keeps infrastructure encryption off as live (the AVM default is on, and it's fixed at creation), with shared key off as prod" {
        $script:N.requireInfrastructureEncryption.value | Should -BeFalse
        $script:N.allowSharedKeyAccess.value | Should -BeFalse
        $script:N.allowBlobPublicAccess.value | Should -BeFalse
        $script:N.ContainsKey("diagnosticSettings") | Should -BeFalse
    }

    It "turns HTTPS-only off for NFS, with TLS 1.2 (the AVM minimum; live was TLS 1.0)" {
        $script:N.supportsHttpsTrafficOnly.value | Should -BeFalse
        $script:N.minimumTlsVersion.value | Should -Be "TLS1_2"
    }

    It "has the same share as prod: sessions, NFS, 100 GiB, NoRootSquash, soft delete 7 days" {
        $shares = @($script:N.fileServices.value.shares)
        $shares.Count | Should -Be 1
        $script:NpArm.variables.shareName | Should -Be "sessions"
        $shares[0].enabledProtocols | Should -Be "NFS"
        $shares[0].rootSquash | Should -Be "NoRootSquash"
        $shares[0].shareQuota | Should -Be 100
        $script:N.fileServices.value.shareDeleteRetentionPolicy.days | Should -Be 7
    }

    It "names the account and registration as prod does" {
        $script:NpArm.variables.storageAccountName | Should -Be $script:Arm.variables.storageAccountName
        $script:NpRegistration.properties.parameters.storageName.value | Should -Be "[format('{0}-{1}-sessions', parameters('appName'), parameters('tier'))]"
        $script:NpRegistration.resourceGroup | Should -Be "[parameters('containerAppsEnvironmentResourceGroupName')]"
    }

    It "uses the same AVM storage module version as main.bicep" {
        $np = Select-String -Path (Join-Path $PSScriptRoot "nonprod.bicep") -Pattern "avm/res/storage/storage-account:([0-9.]+)" | ForEach-Object { $_.Matches[0].Groups[1].Value }
        $p = Select-String -Path (Join-Path $PSScriptRoot "main.bicep") -Pattern "avm/res/storage/storage-account:([0-9.]+)" | ForEach-Object { $_.Matches[0].Groups[1].Value }
        $np | Should -Be $p
    }

    It "is used by pdf-extractor dev, qa and uat, each allowing its own tier's environment subnet" {
        ($script:NpUnits.Keys | Sort-Object) | Should -Be @(
            "workloads/field-services/nonprod/rg-pdf-extractor-dev",
            "workloads/field-services/nonprod/rg-pdf-extractor-qa",
            "workloads/field-services/nonprod/rg-pdf-extractor-uat"
        )
        foreach ($n in $script:NpUnits.Keys) {
            $tier = $script:NpUnits[$n].tier.value
            $script:NpUnits[$n].sessionShareSubnetId.value | Should -Match "/virtualNetworks/vnet-fieldservices-nonprod-eastus2-001/subnets/snet-cae-$tier$" -Because $n
            $script:NpUnits[$n].containerAppsEnvironmentName.value | Should -Be "cae-fieldservices-$tier-eastus2-001" -Because $n
        }
    }
}

Describe "app-platform-stack stays without it" {
    It "has no session share parameter or module (size guard, see the module header)" {
        $json = & az bicep build --file (Join-Path $script:RepoRoot "modules/app-platform-stack/main.bicep") --stdout 2>$null
        $LASTEXITCODE | Should -Be 0
        ($json -join "`n") | Should -Not -Match "app-session-share|nfsAzureFile|sessionShare"
    }
}
