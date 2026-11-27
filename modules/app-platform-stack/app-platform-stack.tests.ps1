#Requires -Modules Pester

<#
.SYNOPSIS
Static tests: every component in a unit gets its own Key Vault. No Azure
access needed; runs in CI.

.DESCRIPTION
Found 2026-11-02 adding MDM's per-mode jobs: app-platform-stack names a vault
kv-<start of appName>-<tier>-<suffix>, and the suffix is unique per resource
group, not per app. Only 3 characters of the app name fit, so
hcm-extractor-full-reread would have got hcm-extractor's vault, and every
concur-* job concur-connector's, silently sharing one vault. keyVaultAppToken
overrides the app name for such components. These tests resolve each
component's vault name the way the module does and require them all to
differ.

Run: Invoke-Pester modules/app-platform-stack/app-platform-stack.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $json = & az bicep build --file (Join-Path $PSScriptRoot "main.bicep") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for modules/app-platform-stack/main.bicep" }
    $script:Arm = ($json -join "`n") | ConvertFrom-Json -AsHashtable

    # The module keeps 24 - len('kv-' + '-' + tier + '-' + 13-char suffix)
    # characters of the token (or app name) and drops a trailing hyphen.
    function Resolve-VaultToken([string]$AppName, [string]$Token, [string]$Tier) {
        $keep = [math]::Max(24 - (3 + 1 + $Tier.Length + 1 + 13), 1)
        $src = if ($Token) { $Token } else { $AppName }
        $t = $src.Substring(0, [math]::Min($keep, $src.Length))
        $t.TrimEnd('-')
    }
}

Describe "modules/app-platform-stack Key Vault naming" {
    It "uses keyVaultAppToken, when set, in place of the app name" {
        $script:Arm.variables.kvTruncatedAppNameRaw | Should -Match "if\(empty\(parameters\('keyVaultAppToken'\)\), parameters\('appName'\), parameters\('keyVaultAppToken'\)\)"
    }

    It "defaults keyVaultAppToken to empty, so existing vault names don't change" {
        $script:Arm.parameters.keyVaultAppToken.defaultValue | Should -Be ""
        $script:Arm.parameters.keyVaultAppToken.maxLength | Should -Be 3
    }
}

Describe "GitHub environment the deploy identity trusts" {
    It "defaults to the tier, so every app repo's federated credential is unchanged" {
        $script:Arm.parameters.githubEnvironment.defaultValue | Should -Be ""
        $fic = $script:Arm.resources.identity.properties.parameters.federatedIdentityCredentials.value[0]
        $fic.subject | Should -Match "environment:\{4\}', .*if\(empty\(parameters\('githubEnvironment'\)\), parameters\('tier'\), parameters\('githubEnvironment'\)\)"
        $fic.name | Should -Be "[format('github-oidc-{0}', parameters('tier'))]"
    }
}

Describe "every component gets its own vault (<Unit>)" -ForEach @(
    @{ Unit = "workloads/mdm/nonprod/rg-mdm-dev" }
) {
    It "resolves a distinct vault name for each component" {
        $out = & az bicep build-params --file (Join-Path $script:RepoRoot "$Unit/main.bicepparam") --stdout 2>$null
        $LASTEXITCODE | Should -Be 0
        $p = ((($out -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
        $tier = $p.environment.value
        $tokens = @{}
        foreach ($c in $p.components.value) {
            $t = Resolve-VaultToken -AppName $c.appName -Token $c.keyVaultToken -Tier $tier
            if ($tokens.ContainsKey($t)) { throw "$($c.appName) and $($tokens[$t]) would share kv-$t-$tier-…; give one a keyVaultToken" }
            $tokens[$t] = $c.appName
        }
        $tokens.Count | Should -Be @($p.components.value).Count
    }
}

Describe "MDM dev Secrets Officers group" {
    BeforeAll {
        $out = & az bicep build-params --file (Join-Path $script:RepoRoot "workloads/mdm/nonprod/rg-mdm-dev/main.bicepparam") --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "build-params failed for rg-mdm-dev" }
        $script:Components = ((($out -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters.components.value
        # Vaults holding a value a person seeds (Concur, Oracle, admin-ui sign-in).
        $script:Seeded = @("hcm-extractor", "ppm-extractor", "concur-connector", "admin-ui",
            "hcm-extractor-full-reread", "ppm-extractor-reconcile-tasks", "ppm-extractor-full-reread")
    }

    It "grants one group, by GUID, on every vault a person seeds" {
        $ids = @($script:Components | Where-Object { $_.appName -in $script:Seeded } | ForEach-Object { $_.secretsOfficerPrincipalIds } | Sort-Object -Unique)
        $ids.Count | Should -Be 1
        $ids[0] | Should -Match "^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$"
        foreach ($c in $script:Components | Where-Object { $_.appName -in $script:Seeded }) {
            @($c.secretsOfficerPrincipalIds) | Should -Be @($ids[0]) -Because $c.appName
        }
    }

    It "gives no other component a Secrets Officer" {
        foreach ($c in $script:Components | Where-Object { $_.appName -notin $script:Seeded }) {
            @($c.secretsOfficerPrincipalIds).Count | Should -Be 0 -Because $c.appName
        }
    }
}

Describe "messaging (plan A4, G1)" {
    BeforeAll {
        $json = & az bicep build --file (Join-Path $PSScriptRoot "main.bicep") --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build failed" }
        $script:Arm = ($json -join "`n") | ConvertFrom-Json -AsHashtable
        $resources = if ($script:Arm.resources -is [System.Collections.IDictionary]) { $script:Arm.resources.Values } else { $script:Arm.resources }
        $script:Messaging = @($resources | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.name -match "deploy-messaging-" })[0]
    }

    It "is off unless a namespace is named, so existing units deploy nothing new" {
        $script:Arm.parameters.serviceBusNamespaceName.defaultValue | Should -Be ""
        $script:Messaging.condition | Should -Be "[not(empty(parameters('serviceBusNamespaceName')))]"
    }

    It "deploys into the namespace's resource group, not the app's" {
        $script:Messaging.resourceGroup | Should -Be "[parameters('serviceBusResourceGroupName')]"
        $script:Messaging.ContainsKey("subscriptionId") | Should -BeFalse
    }

    It "grants only this component's own identity" {
        $script:Messaging.properties.parameters.grants.copy.input | Should -Match "union\(.*createObject\('principalId', reference\('identity'\)\.outputs\.principalId\.value\)\)"
    }

    It "creates entities with modules/service-bus/entities.bicep" {
        $script:Messaging.properties.template.resources.Keys -join "," | Should -Match "queue"
    }
}

Describe "compiled size" {
    # rg-mdm-dev loops this module over about 20 components, and ARM expands
    # every copy into one deployment. P3-2 (#387) put a Postgres server in
    # here behind a switch; Bicep inlines a module's template even when its
    # condition is false, so the compiled module went from 245,612 to 461,437
    # bytes, rg-mdm-dev's template from 2.09 MB to 2.33 MB, and its deploy
    # failed DeploymentSizeExceeded (deploy-units run 42874220941, 2026-11-10).
    # The database moved to modules/app-database. Keep optional resources
    # that need a nested module out of this one too: put them in a module of
    # their own and deploy it beside the stack.
    It "stays under 300 KB" {
        $json = & az bicep build --file (Join-Path $PSScriptRoot "main.bicep") --stdout 2>$null
        $LASTEXITCODE | Should -Be 0
        [Text.Encoding]::UTF8.GetByteCount(($json -join "`n")) | Should -BeLessThan 300KB
    }

    It "has no database parameter or module (modules/app-database has them)" {
        @($script:Arm.parameters.Keys | Where-Object { $_ -like "postgres*" }).Count | Should -Be 0
        $script:Arm.resources.Keys | Should -Not -Contain "postgres"
        $script:Arm.resources.Keys | Should -Not -Contain "migrateIdentity"
    }
}

# docs/plans/prod-vault-private-endpoint.md PV-2, GAPS #194: prod vaults have
# public network access off, so the endpoint is their only way in. The first
# prod release (prod/2026.11.11-1) made pdf-extractor's vault with none.
Describe "prod vault private endpoint (PV-2)" {
    BeforeAll {
        $script:VaultParams = $script:Arm.resources.vault.properties.parameters
        $script:ProdParams = @{}
        foreach ($f in Get-ChildItem (Join-Path $script:RepoRoot "workloads") -Recurse -Filter *.bicepparam) {
            $text = Get-Content $f.FullName -Raw
            # Directly, or through the unit's own main.bicep that deploys the
            # stack beside another module (pdf-extractor prod's session share).
            $unitTemplate = Join-Path $f.DirectoryName "main.bicep"
            $wrapsStack = ($text -match "using '\./main\.bicep'") -and (Test-Path $unitTemplate) -and ((Get-Content $unitTemplate -Raw) -match "modules/app-platform-stack/main\.bicep")
            if ($text -notmatch "using '[^']*modules/app-platform-stack/main\.bicep'" -and -not $wrapsStack) { continue }
            $out = & az bicep build-params --file $f.FullName --stdout 2>$null
            if ($LASTEXITCODE -ne 0) { throw "az bicep build-params failed for $($f.FullName)" }
            $p = ((($out -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
            $rel = $f.FullName.Substring($script:RepoRoot.Length + 1)
            $script:ProdParams[$rel] = $p
        }
    }

    It "keeps public access off for prod and on for other tiers" {
        $script:VaultParams.publicNetworkAccess | Should -Match "equals\(parameters\('tier'\), 'prod'\), createObject\('value', 'Disabled'\), createObject\('value', 'Enabled'\)"
    }

    It "gives the vault one endpoint for prod and none for other tiers, from the AVM module's own parameter" {
        $pe = $script:VaultParams.privateEndpoints
        $pe | Should -Match "equals\(parameters\('tier'\), 'prod'\)"
        $pe | Should -Match "parameters\('keyVaultPrivateEndpointSubnetId'\)"
        $pe | Should -Match "parameters\('keyVaultPrivateDnsZoneId'\)"
        $pe | Should -Match "createObject\('value', createArray\(\)\)\)\]$"
        $script:Arm.resources.Keys | Should -Not -Contain "vaultPrivateEndpoint"
    }

    It "every prod unit sets the endpoint subnet and the hub-resolved vault zone" {
        $prod = @($script:ProdParams.Keys | Where-Object { $script:ProdParams[$_].tier.value -eq "prod" })
        $prod.Count | Should -BeGreaterThan 0
        foreach ($n in $prod) {
            $p = $script:ProdParams[$n]
            $p.keyVaultPrivateEndpointSubnetId.value | Should -Match "^/subscriptions/[0-9a-f-]{36}/resourceGroups/[^/]+/providers/Microsoft\.Network/virtualNetworks/[^/]+/subnets/[^/]+$" -Because $n
            $p.keyVaultPrivateDnsZoneId.value | Should -Be "/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/Microsoft.Network/privateDnsZones/privatelink.vaultcore.azure.net" -Because "${n}: the zone the hub resolves from (plan D1), not a domain's duplicate"
        }
    }

    It "no non-prod unit sets them (non-prod vaults stay public)" {
        foreach ($n in $script:ProdParams.Keys) {
            if ($script:ProdParams[$n].tier.value -eq "prod") { continue }
            $script:ProdParams[$n].ContainsKey("keyVaultPrivateEndpointSubnetId") | Should -BeFalse -Because $n
            $script:ProdParams[$n].ContainsKey("keyVaultPrivateDnsZoneId") | Should -BeFalse -Because $n
        }
    }
}
