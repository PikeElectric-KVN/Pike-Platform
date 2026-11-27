#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for modules/entra-app-registration and its instances. No Azure
or Graph access needed; runs in CI.

.DESCRIPTION
2026-11-02 (CTE26-227): the module gained app roles, "assignment required"
and access groups for MDM admin-ui. These tests pin what keeps the app
Pike-only and the apps' role checks working:
- single-tenant, user-only app roles with ids derived from the value, so a
  redeploy never orphans an assignment;
- groups are security groups whose owners are appended and whose members
  the module never touches, so a deploy can't add or remove anyone;
- each group is assigned its role, or default access when it has none;
- admin-ui's instance: exact role strings, assignment required, Pike's
  GRP_SEC_ names, and a redirect URI that is NextAuth's azure-ad callback.

Also 2026-11-02: one shared registration for MDM's backend APIs ("MDM API
(dev)"), so admin-ui calls them as the signed-in user. Pinned: an
admin-consent scope whose id is derived (so admin-ui's pre-authorization and
permission survive redeploys), the same roles as admin-ui's in exact case,
and admin-ui's existing groups reused rather than duplicated.

Run: Invoke-Pester modules/entra-app-registration/entra-app-registration.tests.ps1 -Output Detailed
#>

BeforeAll {
    $json = & az bicep build --file (Join-Path $PSScriptRoot "main.bicep") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for modules/entra-app-registration/main.bicep" }
    $script:Arm = ($json -join "`n") | ConvertFrom-Json -AsHashtable
    $script:R = $script:Arm.resources

    $out = & az bicep build-params --file (Join-Path $PSScriptRoot "instances/mdm-admin-ui-dev.bicepparam") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build-params failed for instances/mdm-admin-ui-dev.bicepparam" }
    $script:Mdm = ((($out -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters

    $out = & az bicep build-params --file (Join-Path $PSScriptRoot "instances/mdm-api-dev.bicepparam") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build-params failed for instances/mdm-api-dev.bicepparam" }
    $script:Api = ((($out -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters

    function Get-InstanceParams {
        param([string]$Name)
        $out = & az bicep build-params --file (Join-Path $PSScriptRoot "instances/$Name.bicepparam") --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build-params failed for instances/$Name.bicepparam" }
        return ((($out -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
    }

    # Pole Audit (2026-11-04): one API and one iPad registration per tier.
    $script:PoleApi = @{}
    $script:PoleIpad = @{}
    foreach ($t in "dev", "qa", "uat", "prod") {
        $script:PoleApi[$t] = Get-InstanceParams "pole-audit-api-$t"
        $script:PoleIpad[$t] = Get-InstanceParams "pole-audit-ipad-$t"
    }
    # Pike Unit Track (2026-11-12): uat is the STAGING backend, prod PRODUCTION.
    $script:PutApi = @{}
    $script:PutIpad = @{}
    foreach ($t in "uat", "prod") {
        $script:PutApi[$t] = Get-InstanceParams "put-api-$t"
        $script:PutIpad[$t] = Get-InstanceParams "put-ipad-$t"
    }
    $script:TenantId = "9fbce44f-d64c-4f7e-bbe0-19479c36278b"
    $script:Guid = "^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$"
}

Describe "modules/entra-app-registration" {
    It "stays single-tenant" {
        $script:R.entraApp.properties.signInAudience | Should -Be "AzureADMyOrg"
    }

    It "declares app roles for users only, with ids derived from each role's value" {
        $roles = @($script:R.entraApp.properties.copy | Where-Object name -eq "appRoles")[0].input
        $roles.allowedMemberTypes | Should -Be @("User")
        $roles.id | Should -Be "[variables('roleIds')[parameters('appRoles')[copyIndex('appRoles')].value]]"
        $script:Arm.variables.roleIds | Should -Match "guid\(variables\('uniqueNameSeed'\), 'role'"
    }

    It "sets assignment required on the service principal from its parameter" {
        $script:R.servicePrincipal.properties.appRoleAssignmentRequired | Should -Be "[parameters('appRoleAssignmentRequired')]"
    }

    It "creates security groups, not Microsoft 365 or mail-enabled ones" {
        $g = $script:R.groups.properties
        $g.securityEnabled | Should -BeTrue
        $g.mailEnabled | Should -BeFalse
        $g.ContainsKey("groupTypes") | Should -BeFalse
    }

    It "never manages group membership, and appends owners rather than replacing them" {
        $g = $script:R.groups.properties
        $g.ContainsKey("members") | Should -BeFalse -Because "membership is managed by the owners in Entra, not by a deploy"
        $g.owners.relationshipSemantics | Should -Be "append"
    }

    It "assigns each group its role, or default access when it has none" {
        $a = $script:R.groupAssignments.properties
        $a.appRoleId | Should -Be "[if(empty(parameters('accessGroups')[copyIndex()].role), variables('defaultAccessRoleId'), variables('roleIds')[parameters('accessGroups')[copyIndex()].role])]"
        $script:Arm.variables.defaultAccessRoleId | Should -Be "00000000-0000-0000-0000-000000000000"
    }

    It "still deploys with only the original parameters (the existing pdf-extractor registrations)" {
        $required = @($script:Arm.parameters.Keys | Where-Object { -not $script:Arm.parameters[$_].ContainsKey("defaultValue") }) | Sort-Object
        $required | Should -Be @("appName", "displayName", "redirectUri", "tier")
    }
}

Describe "instance: MDM admin-ui (dev)" {
    It "has exactly the roles admin-ui and mdm-admin compare, plus DocsReader, in exact case" {
        @($script:Mdm.appRoles.value | ForEach-Object { $_.value }) | Should -BeExactly @("DataSteward", "Auditor", "DocsReader")
    }

    It "gives every group a role, because Entra refuses default access on an app that declares roles" {
        # Found on the first deploy, 2026-11-02: "Permission being assigned
        # was not found on application" for the no-role Docs Readers group.
        foreach ($g in $script:Mdm.accessGroups.value) { $g.role | Should -Not -BeNullOrEmpty -Because "$($g.displayName) needs a role" }
    }

    It "requires assignment, so only the MDM groups can sign in" {
        $script:Mdm.appRoleAssignmentRequired.value | Should -BeTrue
    }

    It "names every group with Pike's GRP_SEC_ prefix and a role it declares or none (<_>)" -ForEach @(
        "GRP_SEC_MDM Data Stewards", "GRP_SEC_MDM Auditors", "GRP_SEC_MDM Docs Readers"
    ) {
        $name = $_
        $g = @($script:Mdm.accessGroups.value | Where-Object { $_.displayName -eq $name })
        $g.Count | Should -Be 1
        $roles = @($script:Mdm.appRoles.value | ForEach-Object { $_.value }) + @("")
        $roles | Should -Contain $g[0].role
    }

    It "gives Docs Readers the DocsReader role and the others theirs" {
        $byName = @{}; foreach ($g in $script:Mdm.accessGroups.value) { $byName[$g.displayName] = $g.role }
        $byName["GRP_SEC_MDM Docs Readers"] | Should -BeExactly "DocsReader"
        $byName["GRP_SEC_MDM Data Stewards"] | Should -BeExactly "DataSteward"
        $byName["GRP_SEC_MDM Auditors"] | Should -BeExactly "Auditor"
    }

    It "has at least one group owner" {
        @($script:Mdm.groupOwnerIds.value).Count | Should -BeGreaterThan 0
    }

    It "uses NextAuth's azure-ad callback on admin-ui's own Container Apps address" {
        # Set by hand in Entra during sign-in setup (#413); an empty value here
        # would remove it on the next deploy and break sign-in.
        $script:Mdm.redirectUri.value | Should -Match "^https://admin-ui\.[a-z0-9-]+\.eastus2\.azurecontainerapps\.io/api/auth/callback/azure-ad$"
    }
}

Describe "modules/entra-app-registration: exposing an API" {
    It "exposes admin-consent scopes whose ids are derived from their value" {
        $api = $script:R.entraApp.properties.api
        $scopes = @($api.copy | Where-Object name -eq "oauth2PermissionScopes")[0].input
        $scopes.type | Should -Be "Admin"
        $scopes.id | Should -Match "variables\('scopeIds'\)"
        @($script:Arm.variables.copy | Where-Object name -eq "scopeIds")[0].input | Should -Match "guid\(variables\('uniqueNameSeed'\), 'scope'"
    }

    It "pre-authorizes each listed client for every exposed scope" {
        $pre = @($script:R.entraApp.properties.api.copy | Where-Object name -eq "preAuthorizedApplications")[0].input
        $pre.delegatedPermissionIds | Should -Be "[variables('scopeIds')]"
    }

    It "assigns existing groups to roles without creating them" {
        $a = $script:R.existingGroupRoleAssignments
        $a.type | Should -Be "Microsoft.Graph/appRoleAssignedTo@v1.0"
        $a.properties.principalId | Should -Be "[parameters('existingGroupAssignments')[copyIndex()].groupId]"
    }
}

Describe "instance: MDM API (dev)" {
    It "has exactly admin-ui's roles, in exact case, because mdm-admin reads roles from this registration's tokens" {
        @($script:Api.appRoles.value | ForEach-Object { $_.value }) | Should -BeExactly @($script:Mdm.appRoles.value | ForEach-Object { $_.value })
    }

    It "requires assignment" {
        $script:Api.appRoleAssignmentRequired.value | Should -BeTrue
    }

    It "uses a tenant-id App ID URI and exposes user_impersonation" {
        $script:Api.identifierUri.value | Should -Match "^api://[0-9a-f-]{36}/mdm-api-dev$"
        @($script:Api.exposedScopes.value | ForEach-Object { $_.value }) | Should -Be @("user_impersonation")
    }

    It "pre-authorizes admin-ui's registration" {
        $script:Api.preAuthorizedClientAppIds.value | Should -Contain "10cb5627-80e5-4757-b78d-5acd2939cc69"
    }

    It "reuses admin-ui's groups with the same roles, and creates none of its own" {
        $script:Api.ContainsKey("accessGroups") | Should -BeFalse
        $roles = @($script:Api.existingGroupAssignments.value | ForEach-Object { $_.role }) | Sort-Object
        $roles | Should -BeExactly (@($script:Mdm.accessGroups.value | ForEach-Object { $_.role }) | Sort-Object)
        foreach ($a in $script:Api.existingGroupAssignments.value) { $a.groupId | Should -Match "^[0-9a-f-]{36}$" }
    }

    It "has no redirect URI, because nobody signs in to an API directly" {
        $script:Api.redirectUri.value | Should -BeNullOrEmpty
    }
}

Describe "admin-ui and MDM API are paired" {
    It "admin-ui requests a permission on an API that pre-authorizes admin-ui" {
        $perm = @($script:Mdm.apiPermissions.value)
        $perm.Count | Should -Be 1
        $perm[0].resourceAppId | Should -Match "^[0-9a-f-]{36}$"
        @($perm[0].scopeIds).Count | Should -Be 1
        $script:Api.preAuthorizedClientAppIds.value | Should -Contain "10cb5627-80e5-4757-b78d-5acd2939cc69"
    }
}

Describe "modules/entra-app-registration: mobile apps and mapped claims" {
    # 2026-11-04, Pole Audit: an iPad app signing in with MSAL (public client,
    # no secret) calling its own API, which needs the employee id in its
    # access tokens.
    It "registers public-client redirect URIs from their own parameter, apart from the web callback" {
        $script:R.entraApp.properties.publicClient.redirectUris | Should -Be "[parameters('publicClientRedirectUris')]"
        $script:Arm.parameters.publicClientRedirectUris.defaultValue | Should -BeNullOrEmpty
    }

    It "accepts mapped claims only when asked, so existing registrations are unchanged" {
        $script:R.entraApp.properties.api.acceptMappedClaims | Should -Be "[parameters('acceptMappedClaims')]"
        $script:Arm.parameters.acceptMappedClaims.defaultValue | Should -BeFalse
    }
}

Describe "instance: Pole Audit API (<_>)" -ForEach @("dev", "qa", "uat", "prod") {
    BeforeAll {
        $script:T = $_
        $script:P = $script:PoleApi[$_]
    }

    It "uses a tenant-id App ID URI, with no tier suffix in prod" {
        $name = if ($script:T -eq "prod") { "pole-audit-api" } else { "pole-audit-api-$($script:T)" }
        $script:P.identifierUri.value | Should -BeExactly "api://$($script:TenantId)/$name"
    }

    It "exposes exactly access_as_user, the scope the iPad app requests" {
        @($script:P.exposedScopes.value | ForEach-Object { $_.value }) | Should -BeExactly @("access_as_user")
    }

    It "declares exactly the PoleAudit.User role the API checks, in exact case" {
        @($script:P.appRoles.value | ForEach-Object { $_.value }) | Should -BeExactly @("PoleAudit.User")
    }

    It "requires assignment, so only the Pole Audit group gets tokens" {
        $script:P.appRoleAssignmentRequired.value | Should -BeTrue
    }

    It "accepts mapped claims, which set-claims-mapping.ps1 needs for the employee id" {
        $script:P.acceptMappedClaims.value | Should -BeTrue
    }

    It "has no redirect URIs, because nobody signs in to an API directly" {
        $script:P.redirectUri.value | Should -BeNullOrEmpty
        $script:P.ContainsKey("publicClientRedirectUris") | Should -BeFalse
    }

    It "pre-authorizes only client ids, once filled in" {
        foreach ($id in @($script:P.preAuthorizedClientAppIds.value)) { $id | Should -Match $script:Guid }
    }

    It "gives every group it assigns the PoleAudit.User role" {
        foreach ($g in @($script:P.accessGroups.value) + @($script:P.existingGroupAssignments.value)) {
            if ($g) { $g.role | Should -BeExactly "PoleAudit.User" }
        }
    }
}

Describe "Pole Audit groups keep production and non-production apart" {
    It "dev creates the one non-prod group, owned by someone" {
        $g = @($script:PoleApi["dev"].accessGroups.value)
        $g.Count | Should -Be 1
        $g[0].displayName | Should -BeExactly "GRP_SEC_Pole Audit Users (Non-Prod)"
        @($script:PoleApi["dev"].groupOwnerIds.value).Count | Should -BeGreaterThan 0
    }

    It "qa and uat reuse the non-prod group instead of creating their own (<_>)" -ForEach @("qa", "uat") {
        $script:PoleApi[$_].ContainsKey("accessGroups") | Should -BeFalse
        foreach ($a in @($script:PoleApi[$_].existingGroupAssignments.value)) { $a.groupId | Should -Match $script:Guid }
    }

    It "prod creates its own all-users group, owned by someone" {
        $g = @($script:PoleApi["prod"].accessGroups.value)
        $g.Count | Should -Be 1
        $g[0].displayName | Should -BeExactly "GRP_SEC_Pole Audit Users"
        @($script:PoleApi["prod"].groupOwnerIds.value).Count | Should -BeGreaterThan 0
    }

    It "prod never assigns the non-prod group, once its id is filled in" {
        # qa assigns only the non-prod group, so its ids are exactly that group.
        $nonProd = @($script:PoleApi["qa"].existingGroupAssignments.value | ForEach-Object { $_.groupId })
        foreach ($a in @($script:PoleApi["prod"].existingGroupAssignments.value)) { $nonProd | Should -Not -Contain $a.groupId }
    }

    It "no environment assigns the same group twice (<_>)" -ForEach @("dev", "qa", "uat", "prod") {
        $ids = @($script:PoleApi[$_].existingGroupAssignments.value | Where-Object { $_ } | ForEach-Object { $_.groupId })
        $ids.Count | Should -Be (@($ids | Select-Object -Unique).Count)
    }
}

Describe "instance: Pole Audit iPad (<Tier>)" -ForEach @(
    @{ Tier = "dev"; Bundle = "com.pike.PikeEngPoleAuditDev" }
    @{ Tier = "qa"; Bundle = "com.pike.PikeEngPoleAuditQA" }
    # Intune's test build, despite the name; prod is com.pike.PikeEngPoleAudit.
    @{ Tier = "uat"; Bundle = "com.pike.PikeEngPoleAuditProd" }
    @{ Tier = "prod"; Bundle = "com.pike.PikeEngPoleAudit" }
) {
    BeforeAll {
        $script:P = $script:PoleIpad[$Tier]
    }

    It "registers MSAL's redirect for the tier's bundle id" {
        $script:P.publicClientRedirectUris.value | Should -Contain "msauth.$($Bundle)://auth"
    }

    It "has only MSAL's redirect in prod, and at most Postman's beside it elsewhere" {
        $others = @($script:P.publicClientRedirectUris.value | Where-Object { $_ -ne "msauth.$($Bundle)://auth" })
        if ($Tier -eq "prod") { $others.Count | Should -Be 0 -Because "the Postman test redirect must never reach prod" }
        elseif ($Tier -eq "dev") {
            # Temporary (2026-11-11): the iOS developers build with the prod bundle id
            # until the Dev bundle has an App ID and provisioning profile.
            $others | Should -BeIn @("https://oauth.pstmn.io/v1/callback", "msauth.com.pike.PikeEngPoleAudit://auth")
        }
        else { $others | Should -BeIn @("https://oauth.pstmn.io/v1/callback") }
    }

    It "is a public client: no web callback, no exposed API, no roles of its own" {
        $script:P.redirectUri.value | Should -BeNullOrEmpty
        foreach ($k in "identifierUri", "exposedScopes", "appRoles", "accessGroups", "acceptMappedClaims") {
            $script:P.ContainsKey($k) | Should -BeFalse -Because "$k belongs on the API registration"
        }
    }

    It "requests permissions only on a single API, once filled in" {
        $perm = @($script:P.apiPermissions.value)
        $perm.Count | Should -BeLessOrEqual 1
        foreach ($p in $perm) {
            $p.resourceAppId | Should -Match $script:Guid
            @($p.scopeIds).Count | Should -Be 1
        }
    }
}

Describe "Pole Audit iPad and API are paired per tier (<_>)" -ForEach @("dev", "qa", "uat", "prod") {
    It "every tier has both registrations, named for the same tier" {
        $script:PoleApi[$_].tier.value | Should -BeExactly $_
        $script:PoleIpad[$_].tier.value | Should -BeExactly $_
    }

    It "once both ids are filled in, the API pre-authorizes exactly one client" {
        @($script:PoleApi[$_].preAuthorizedClientAppIds.value).Count | Should -BeLessOrEqual 1
    }
}

Describe "instance: PUT API (<_>)" -ForEach @("uat", "prod") {
    BeforeAll {
        $script:T = $_
        $script:P = $script:PutApi[$_]
    }

    It "uses a tenant-id App ID URI, with no tier suffix in prod" {
        $name = if ($script:T -eq "prod") { "put-api" } else { "put-api-$($script:T)" }
        $script:P.identifierUri.value | Should -BeExactly "api://$($script:TenantId)/$name"
    }

    It "exposes exactly access_as_user, the scope the iPad app requests" {
        @($script:P.exposedScopes.value | ForEach-Object { $_.value }) | Should -BeExactly @("access_as_user")
    }

    It "declares exactly the PUT.User role the services check, in exact case" {
        @($script:P.appRoles.value | ForEach-Object { $_.value }) | Should -BeExactly @("PUT.User")
    }

    It "requires assignment and accepts mapped claims for the employee id" {
        $script:P.appRoleAssignmentRequired.value | Should -BeTrue
        $script:P.acceptMappedClaims.value | Should -BeTrue
    }

    It "has no redirect URIs, because nobody signs in to an API directly" {
        $script:P.redirectUri.value | Should -BeNullOrEmpty
        $script:P.ContainsKey("publicClientRedirectUris") | Should -BeFalse
    }

    It "pre-authorizes at most one client, by id" {
        @($script:P.preAuthorizedClientAppIds.value).Count | Should -BeLessOrEqual 1
        foreach ($id in @($script:P.preAuthorizedClientAppIds.value)) { $id | Should -Match $script:Guid }
    }

    It "creates one owned group and gives every group the PUT.User role" {
        @($script:P.accessGroups.value).Count | Should -Be 1
        @($script:P.groupOwnerIds.value).Count | Should -BeGreaterThan 0
        foreach ($g in @($script:P.accessGroups.value) + @($script:P.existingGroupAssignments.value)) {
            if ($g) { $g.role | Should -BeExactly "PUT.User" }
        }
    }
}

Describe "PUT groups keep production and non-production apart" {
    It "uat creates the non-prod group and prod the all-users group" {
        $script:PutApi["uat"].accessGroups.value[0].displayName | Should -BeExactly "GRP_SEC_PUT Users (Non-Prod)"
        $script:PutApi["prod"].accessGroups.value[0].displayName | Should -BeExactly "GRP_SEC_PUT Users"
    }

    It "no tier assigns the same existing group twice (<_>)" -ForEach @("uat", "prod") {
        $ids = @($script:PutApi[$_].existingGroupAssignments.value | Where-Object { $_ } | ForEach-Object { $_.groupId })
        $ids.Count | Should -Be (@($ids | Select-Object -Unique).Count)
    }
}

Describe "instance: PUT iPad (<_>)" -ForEach @("uat", "prod") {
    BeforeAll {
        $script:T = $_
        $script:P = $script:PutIpad[$_]
    }

    It "registers MSAL's redirect for the one PUT bundle id" {
        $script:P.publicClientRedirectUris.value | Should -Contain "msauth.com.pike.PikeUnitTrack://auth"
    }

    It "has only MSAL's redirect in prod, and at most Postman's beside it in uat" {
        $others = @($script:P.publicClientRedirectUris.value | Where-Object { $_ -ne "msauth.com.pike.PikeUnitTrack://auth" })
        if ($script:T -eq "prod") { $others.Count | Should -Be 0 -Because "the Postman test redirect must never reach prod" }
        else { $others | Should -BeIn @("https://oauth.pstmn.io/v1/callback") }
    }

    It "is a public client: no web callback, no exposed API, no roles of its own" {
        $script:P.redirectUri.value | Should -BeNullOrEmpty
        foreach ($k in "identifierUri", "exposedScopes", "appRoles", "accessGroups", "acceptMappedClaims") {
            $script:P.ContainsKey($k) | Should -BeFalse -Because "$k belongs on the API registration"
        }
    }

    It "requests permissions only on a single API, once filled in" {
        $perm = @($script:P.apiPermissions.value)
        $perm.Count | Should -BeLessOrEqual 1
        foreach ($p in $perm) {
            $p.resourceAppId | Should -Match $script:Guid
            @($p.scopeIds).Count | Should -Be 1
        }
    }

    It "is paired with the API of the same tier" {
        $script:P.tier.value | Should -BeExactly $script:T
        $script:PutApi[$script:T].tier.value | Should -BeExactly $script:T
    }
}
