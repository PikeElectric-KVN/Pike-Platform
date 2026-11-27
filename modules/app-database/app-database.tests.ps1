#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for modules/app-database (plan P3-2): an app-tier's Postgres
server with a migrate identity as its Entra admin. No Azure access needed;
runs in CI.

.DESCRIPTION
These were app-platform-stack's database tests when the database was a
switch in that module (#387). Bicep inlines a module even when its condition
is false, so the switch doubled app-platform-stack's compiled size and
rg-mdm-dev (about 20 copies of the stack) hit ARM's DeploymentSizeExceeded
(2026-11-10). The database moved here; a request-generated unit with a
database deploys both modules from a generated main.bicep.

Run: Invoke-Pester modules/app-database/app-database.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $json = & az bicep build --file (Join-Path $PSScriptRoot "main.bicep") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for modules/app-database/main.bicep" }
    $script:Arm = ($json -join "`n") | ConvertFrom-Json -AsHashtable
    $script:Migrate = $script:Arm.resources.migrateIdentity
    $script:Postgres = $script:Arm.resources.postgres
    $script:PgParams = $script:Postgres.properties.parameters
    # The server itself, inside modules/postgresql-flexible-server's template.
    $script:Server = @($script:Postgres.properties.template.resources.Values | Where-Object {
        $_.type -eq "Microsoft.Resources/deployments" -and $_.properties.parameters.ContainsKey("skuName")
    })[0].properties.parameters
}

Describe "modules/app-database" {
    It "creates both, unconditionally: a unit without a database doesn't deploy this module" {
        $script:Migrate.ContainsKey("condition") | Should -BeFalse
        $script:Postgres.ContainsKey("condition") | Should -BeFalse
        $script:Arm.parameters.postgresDelegatedSubnetId.ContainsKey("defaultValue") | Should -BeFalse
        $script:Arm.parameters.postgresPrivateDnsZoneId.ContainsKey("defaultValue") | Should -BeFalse
    }

    It "federates the migrate identity to the repo's migrate environment only, in the numeric subject format, and not at all in prod" {
        # tier == 'prod' ? [] : [the one credential]: Bicep compiles the
        # choice into one expression, so the test reads it as text.
        $creds = $script:Migrate.properties.parameters.federatedIdentityCredentials
        $creds | Should -BeOfType [string]
        $creds | Should -BeLike "``[if(equals(parameters('tier'), 'prod'), createObject('value', createArray()), createObject('value', createArray(createObject(*"
        ([regex]::Matches($creds, "createObject\('name'")).Count | Should -Be 1
        $creds | Should -Match ([regex]::Escape("'name', 'github-oidc-migrate', 'issuer', 'https://token.actions.githubusercontent.com', 'audiences', createArray('api://AzureADTokenExchange'), 'subject', format('repo:{0}@{1}/{2}@{3}:environment:migrate', parameters('githubOrg'), parameters('githubOrgId'), parameters('githubRepo'), parameters('githubRepoId'))"))
    }

    It "passes the profile's geo-redundant backup and retention to the server, with modules/postgresql-flexible-server's defaults" {
        $script:PgParams.geoRedundantBackup.value | Should -Be "[parameters('postgresGeoRedundantBackup')]"
        $script:PgParams.backupRetentionDays.value | Should -Be "[parameters('postgresBackupRetentionDays')]"
        $pg = (& az bicep build --file (Join-Path $script:RepoRoot "modules/postgresql-flexible-server/main.bicep") --stdout 2>$null | Out-String | ConvertFrom-Json -AsHashtable).parameters
        $script:Arm.parameters.postgresGeoRedundantBackup.defaultValue | Should -Be $pg.geoRedundantBackup.defaultValue
        $script:Arm.parameters.postgresBackupRetentionDays.defaultValue | Should -Be $pg.backupRetentionDays.defaultValue
    }

    It "names the migrate identity id-migrate-<app>-<tier>, as app-platform-stack did" {
        $script:Arm.variables.migrateIdentityName | Should -Be "[format('id-migrate-{0}-{1}', parameters('appName'), parameters('tier'))]"
        $script:Migrate.properties.parameters.name.value | Should -Be "[variables('migrateIdentityName')]"
        $script:Migrate.name | Should -Be "[take(format('deploy-{0}', variables('migrateIdentityName')), 64)]"
        $script:Postgres.name | Should -Be "[take(format('deploy-postgres-{0}-{1}', parameters('appName'), parameters('tier')), 64)]"
    }

    It "gives the migrate identity no role assignment" {
        @($script:Arm.resources.Values | Where-Object { $_.type -eq "Microsoft.Authorization/roleAssignments" }).Count | Should -Be 0
    }

    It "tags the identity with the mandatory set" {
        $script:Arm.variables.mandatoryTags.Keys | Sort-Object | Should -Be @("Application", "CostCenter", "Environment", "ManagedBy", "Owner")
    }

    It "makes the migrate identity the server's Entra admin as a ServicePrincipal" {
        $script:PgParams.entraAdminGroupId.value | Should -Be "[reference('migrateIdentity').outputs.principalId.value]"
        $script:PgParams.entraAdminGroupName.value | Should -Be "[variables('migrateIdentityName')]"
        $script:PgParams.entraAdminPrincipalType.value | Should -Be "ServicePrincipal"
    }

    It "turns password auth off" {
        $script:PgParams.passwordAuthEnabled.value | Should -BeFalse
        $script:Server.authConfig.value.passwordAuth | Should -Be "[if(parameters('passwordAuthEnabled'), 'Enabled', 'Disabled')]"
    }

    It "has no public network access, only the delegated subnet and the zone" {
        $script:Server.publicNetworkAccess.value | Should -Be "Disabled"
        $script:PgParams.delegatedSubnetId.value | Should -Be "[parameters('postgresDelegatedSubnetId')]"
        $script:PgParams.privateDnsZoneId.value | Should -Be "[parameters('postgresPrivateDnsZoneId')]"
    }

    It "passes the request's extensions to the server, none by default" {
        $script:PgParams.extensions.value | Should -Be "[parameters('postgresExtensions')]"
        $script:Arm.parameters.postgresExtensions.defaultValue.Count | Should -Be 0
    }

    It "defaults to the catalog's dev-small size" {
        $catalog = Get-Content (Join-Path $script:RepoRoot "capabilities/postgresql-flexible-server/catalog.json") -Raw | ConvertFrom-Json -AsHashtable
        $script:Arm.parameters.postgresSkuName.defaultValue | Should -Be $catalog.profiles["dev-small"].settings.skuName
        $script:Arm.parameters.postgresTier.defaultValue | Should -Be $catalog.profiles["dev-small"].settings.tier
    }

    It "lets Azure choose the zone unless the domain tier pins one, and passes it to the server" {
        $script:Arm.parameters.postgresAvailabilityZone.defaultValue | Should -Be -1
        ($script:Arm.parameters.postgresAvailabilityZone.allowedValues | Sort-Object) | Should -Be @(-1, 1, 2, 3)
        $script:PgParams.availabilityZone.value | Should -Be "[parameters('postgresAvailabilityZone')]"
    }

    It "names the server after the app and tier" {
        $script:PgParams.workloadName.value | Should -Be "[parameters('appName')]"
        $script:PgParams.environment.value | Should -Be "[parameters('tier')]"
        $script:PgParams.instance.value | Should -Be "[parameters('postgresInstance')]"
    }

    It "outputs what ci/units/onboard-units.sh --outputs reads (P3-4)" {
        foreach ($o in "postgresServerName", "postgresServerFqdn", "postgresDatabaseName", "migrateIdentityClientId", "migrateIdentityPrincipalId") {
            $script:Arm.outputs.ContainsKey($o) | Should -BeTrue -Because $o
        }
        $script:Arm.outputs.postgresServerFqdn.value | Should -Be "[format('{0}.postgres.database.azure.com', reference('postgres').outputs.serverName.value)]"
    }

    It "compiles its PSRule fixture" {
        $out = & az bicep build-params --file (Join-Path $PSScriptRoot "main.tests.bicepparam") --stdout 2>$null
        $LASTEXITCODE | Should -Be 0
        $p = ((($out -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
        $p.postgresDelegatedSubnetId.value | Should -Match "/subnets/snet-postgres-dev$"
        $p.postgresPrivateDnsZoneId.value | Should -Match "/privateDnsZones/privatelink\.postgres\.database\.azure\.com$"
    }
}
