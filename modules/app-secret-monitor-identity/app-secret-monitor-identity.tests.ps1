#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for modules/app-secret-monitor-identity, the identity
check-expiring-app-secrets.yml signs in as. Compiles the module and checks
the generated template, so no Azure or Graph access is needed.

Pins: one Graph permission (Application.Read.All, read-only), no Azure RBAC,
OIDC trust bound to the plan environment, and the workflow wired to it.

Run: Invoke-Pester modules/app-secret-monitor-identity/app-secret-monitor-identity.tests.ps1 -Output Detailed
#>

BeforeAll {
    $json = & az bicep build --file (Join-Path $PSScriptRoot "main.bicep") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build failed" }
    $script:Arm = ($json -join "`n") | ConvertFrom-Json -AsHashtable
    $script:Res = @($script:Arm.resources.Values)
    $script:Workflow = Get-Content (Join-Path $PSScriptRoot "../../.github/workflows/check-expiring-app-secrets.yml") -Raw
}

Describe "modules/app-secret-monitor-identity" {
    It "assigns exactly one Graph app role, Application.Read.All on Microsoft Graph" {
        $a = @($script:Res | Where-Object { $_.type -like "Microsoft.Graph/appRoleAssignedTo@*" })
        $a.Count | Should -Be 1
        $a[0].properties.appRoleId | Should -Be "[variables('applicationReadAllRoleId')]"
        $script:Arm.variables.applicationReadAllRoleId | Should -Be "9a5d68dd-52b0-4cc2-bd40-abcf44ac3a30"
        $sp = @($script:Res | Where-Object { $_.type -like "Microsoft.Graph/servicePrincipals@*" })
        $sp.Count | Should -Be 1
        $sp[0].existing | Should -Be $true
        $script:Arm.variables.graphAppId | Should -Be "00000003-0000-0000-c000-000000000000"
    }

    It "creates no other Graph objects (no apps, groups or credentials)" {
        $graph = @($script:Res | Where-Object { $_.type -like "Microsoft.Graph/*" -and -not $_.existing })
        $graph.Count | Should -Be 1
    }

    It "has no Azure role assignments" {
        @($script:Res | Where-Object { $_.type -eq "Microsoft.Authorization/roleAssignments" }).Count | Should -Be 0
        $avm = @($script:Res | Where-Object { $_.type -eq "Microsoft.Resources/deployments" })
        $avm.Count | Should -Be 1
        $avm[0].properties.parameters.Keys | Should -Not -Contain "roleAssignments"
    }

    It "trusts only the plan environment, with immutable org and repo IDs" {
        $fic = @($script:Res | Where-Object { $_.type -eq "Microsoft.Resources/deployments" })[0].properties.parameters.federatedIdentityCredentials.value
        $fic.Count | Should -Be 1
        $fic[0].subject | Should -Match ":environment:plan'"
        $fic[0].subject | Should -Match "parameters\('githubOrgId'\)"
        $fic[0].subject | Should -Match "parameters\('githubRepoId'\)"
        $fic[0].subject | Should -Not -Match "pull_request|refs/heads"
    }

    It "compiles its parameter file" {
        & az bicep build-params --file (Join-Path $PSScriptRoot "main.bicepparam") --stdout 2>$null | Out-Null
        $LASTEXITCODE | Should -Be 0
    }
}

Describe "check-expiring-app-secrets.yml uses this identity" {
    It "signs in with APP_SECRET_MONITOR_CLIENT_ID and no subscription" {
        $script:Workflow | Should -Match "client-id: \$\{\{ vars\.APP_SECRET_MONITOR_CLIENT_ID \}\}"
        $script:Workflow | Should -Match "allow-no-subscriptions: true"
    }

    It "runs in the plan environment, so the federated credential matches" {
        $script:Workflow | Should -Match "(?m)^\s+environment: plan\s*$"
    }
}
