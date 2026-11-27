#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for modules/key-vault-secret-reader and its use in MDM dev.
No Azure access needed; runs in CI.

.DESCRIPTION
CTE26-276 (2026-11-03): MDM's Concur jobs (and, from CTE26-256, its synthetic
monitor) read concur-mdm-access-token
from concur-connector's vault, and must not read anything else there (the
refresh token, the Concur company credentials). These pin that the grant
is Key Vault Secrets User on the one secret, never the vault, and that
only concur-connector writes its own vault.

Run: Invoke-Pester modules/key-vault-secret-reader/key-vault-secret-reader.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path

    function Get-Arm([string]$File) {
        $json = & az bicep build --file $File --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for $File" }
        ($json -join "`n") | ConvertFrom-Json -AsHashtable
    }

    function Get-Resources($Arm) {
        if ($Arm.resources -is [System.Collections.IDictionary]) { $Arm.resources.Values } else { $Arm.resources }
    }

    $script:Module = Get-Arm (Join-Path $PSScriptRoot "main.bicep")
    $script:Assignment = @(Get-Resources $script:Module | Where-Object { $_.type -eq "Microsoft.Authorization/roleAssignments" })[0]

    $script:Stack = Get-Arm (Join-Path $script:RepoRoot "modules/app-platform-stack/main.bicep")

    $out = & az bicep build-params --file (Join-Path $script:RepoRoot "workloads/mdm/nonprod/rg-mdm-dev/main.bicepparam") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build-params failed for rg-mdm-dev" }
    $script:Params = ((($out -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
}

Describe "modules/key-vault-secret-reader" {
    It "assigns Key Vault Secrets User and nothing else" {
        $script:Module.variables.kvSecretsUserRoleId | Should -Be "4633458b-17de-408a-b874-0445c86b69e6"
        @(Get-Resources $script:Module | Where-Object { $_.type -eq "Microsoft.Authorization/roleAssignments" }).Count | Should -Be 1
        $script:Assignment.properties.roleDefinitionId | Should -Match "variables\('kvSecretsUserRoleId'\)"
    }

    It "scopes the assignment to the secret, not the vault" {
        $script:Assignment.scope | Should -Match "Microsoft.KeyVault/vaults/secrets"
    }

    It "references an existing secret and never creates or sets one" {
        $secret = @(Get-Resources $script:Module | Where-Object { $_.type -eq "Microsoft.KeyVault/vaults/secrets" })
        $secret.Count | Should -Be 1
        $secret[0].existing | Should -BeTrue
    }

    It "needs at least one reader" {
        $script:Module.parameters.principalIds.minLength | Should -Be 1
    }
}

Describe "modules/app-platform-stack identityWritesSecrets" {
    It "is off by default, so existing identities keep read-only access" {
        $script:Stack.parameters.identityWritesSecrets.defaultValue | Should -BeFalse
    }

    It "adds Secrets Officer beside Secrets User, never in place of it" {
        # Both lists reference the identity's output, so Bicep inlines them.
        $vault = @(Get-Resources $script:Stack | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.name -match "kvName" })[0]
        $ra = $vault.properties.parameters.roleAssignments.value
        $ra | Should -Match "variables\('kvSecretsUserRoleId'\)\)\), if\(parameters\('identityWritesSecrets'\), createArray\(.*variables\('kvSecretsOfficerRoleId'\)\)\), createArray\(\)\)"
    }
}

Describe "rg-mdm-dev Concur token access (CTE26-276)" {
    It "lets only concur-connector write its own vault" {
        $writers = @($script:Params.components.value | Where-Object { $_.writesOwnSecrets } | ForEach-Object { $_.appName })
        $writers | Should -Be @("concur-connector")
    }

    It "grants the Concur jobs, the synthetic monitor and the dead-letter resubmit concur-mdm-access-token from concur-connector's vault, and nothing else" {
        $shared = @($script:Params.sharedSecrets.value)
        $shared.Count | Should -Be 1
        $shared[0].fromComponent | Should -Be "concur-connector"
        $shared[0].secretName | Should -Be "concur-mdm-access-token"
        @($shared[0].readers | Sort-Object) | Should -Be @("concur-dead-letter-resubmit", "concur-leaver-deactivation", "concur-project-task-sync", "concur-reconcile", "concur-starter-activation", "concur-synthetic-monitor")
    }

    It "names only real components" {
        $names = @($script:Params.components.value | ForEach-Object { $_.appName })
        foreach ($s in $script:Params.sharedSecrets.value) {
            $names | Should -Contain $s.fromComponent
            foreach ($r in $s.readers) { $names | Should -Contain $r }
        }
    }

    It "never shares the refresh token or the seeded Concur credentials" {
        $secrets = @($script:Params.sharedSecrets.value | ForEach-Object { $_.secretName })
        foreach ($s in "concur-mdm-refresh-token", "concur-mdm-company-uuid", "concur-mdm-company-request-token") {
            $secrets | Should -Not -Contain $s
        }
    }
}
