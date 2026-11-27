#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for modules/iac-request-resolve-identity, the identity
workload-request-pr.yml's open-pr job signs in as for --resolve (G8).
Compiles the module and checks the generated template, so no Azure or Graph
access is needed.

Pins: exactly two Graph permissions (Group.Read.All and User.Read.All, both
read-only), no other Graph objects, no Azure RBAC, and OIDC trust bound to
the platform-requests environment alone.

Run: Invoke-Pester modules/iac-request-resolve-identity/iac-request-resolve-identity.tests.ps1 -Output Detailed
#>

BeforeDiscovery {
    $script:WorkflowPath = Join-Path $PSScriptRoot "../../.github/workflows/workload-request-pr.yml"
    $script:HasWorkflow = Test-Path $script:WorkflowPath
}

BeforeAll {
    $json = & az bicep build --file (Join-Path $PSScriptRoot "main.bicep") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build failed" }
    $script:Arm = ($json -join "`n") | ConvertFrom-Json -AsHashtable
    $script:Res = @($script:Arm.resources.Values)
    $script:WorkflowPath = Join-Path $PSScriptRoot "../../.github/workflows/workload-request-pr.yml"
}

Describe "modules/iac-request-resolve-identity" {
    It "assigns exactly Group.Read.All and User.Read.All on Microsoft Graph" {
        $a = @($script:Res | Where-Object { $_.type -like "Microsoft.Graph/appRoleAssignedTo@*" })
        $a.Count | Should -Be 2
        ($a | ForEach-Object { $_.properties.appRoleId } | Sort-Object) | Should -Be @(
            "[variables('groupReadAllRoleId')]"
            "[variables('userReadAllRoleId')]"
        )
        $script:Arm.variables.groupReadAllRoleId | Should -Be "5b567255-7703-4780-807c-7be8301ae99b"
        $script:Arm.variables.userReadAllRoleId | Should -Be "df021288-bdef-4463-88db-98f22de89214"
        $sp = @($script:Res | Where-Object { $_.type -like "Microsoft.Graph/servicePrincipals@*" })
        $sp.Count | Should -Be 1
        $sp[0].existing | Should -Be $true
        $script:Arm.variables.graphAppId | Should -Be "00000003-0000-0000-c000-000000000000"
    }

    It "creates no other Graph objects (no apps, groups or credentials)" {
        @($script:Res | Where-Object { $_.type -like "Microsoft.Graph/*" -and -not $_.existing }).Count | Should -Be 2
    }

    It "has no Azure role assignments" {
        @($script:Res | Where-Object { $_.type -eq "Microsoft.Authorization/roleAssignments" }).Count | Should -Be 0
        $avm = @($script:Res | Where-Object { $_.type -eq "Microsoft.Resources/deployments" })
        $avm.Count | Should -Be 1
        $avm[0].properties.parameters.Keys | Should -Not -Contain "roleAssignments"
    }

    It "trusts only the platform-requests environment, with immutable org and repo IDs" {
        $fic = @($script:Res | Where-Object { $_.type -eq "Microsoft.Resources/deployments" })[0].properties.parameters.federatedIdentityCredentials.value
        $fic.Count | Should -Be 1
        $fic[0].subject | Should -Match ":environment:platform-requests'"
        $fic[0].subject | Should -Match "parameters\('githubOrgId'\)"
        $fic[0].subject | Should -Match "parameters\('githubRepoId'\)"
        $fic[0].subject | Should -Not -Match "pull_request|refs/heads"
    }

    It "is named id-iac-request-resolve-dev-eastus2-001 by default" {
        $p = $script:Arm.parameters
        "id-$($p.workloadName.defaultValue)-$($p.environment.defaultValue)-$($p.regionCode.defaultValue)-$($p.instance.defaultValue)" |
            Should -Be "id-iac-request-resolve-dev-eastus2-001"
    }

    It "compiles its parameter file" {
        & az bicep build-params --file (Join-Path $PSScriptRoot "main.bicepparam") --stdout 2>$null | Out-Null
        $LASTEXITCODE | Should -Be 0
    }
}

Describe "workload-request-pr.yml uses this identity" -Skip:(-not $script:HasWorkflow) {
    BeforeAll { $script:Workflow = Get-Content $script:WorkflowPath -Raw }

    It "signs in with AZURE_REQUEST_RESOLVE_CLIENT_ID and no subscription, in platform-requests" {
        $script:Workflow | Should -Match "client-id: \$\{\{ vars\.AZURE_REQUEST_RESOLVE_CLIENT_ID \}\}"
        $script:Workflow | Should -Match "allow-no-subscriptions: true"
        $script:Workflow | Should -Match "(?m)^\s+environment: platform-requests\s*$"
    }
}
