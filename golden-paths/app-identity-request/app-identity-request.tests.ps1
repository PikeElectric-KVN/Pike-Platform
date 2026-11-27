#Requires -Modules Pester

<#
.SYNOPSIS
Tests for the app-identity-request golden path's catalog enforcement
(S8.1/S8.3): calls resolve-request.sh directly — the exact same script
.github/workflows/app-identity-request.yml uses — so this test can't
drift from what production actually runs.

.DESCRIPTION
Pure logic test, no Azure/Graph calls: resolve-request.sh only
validates a request against docs/entra-permission-catalog.json and
prints a resolved plan — it doesn't call Microsoft Graph itself (the
workflow does that afterward, using this script's output). So this
runs fully locally, fast, no scratch tenant resources needed.

Run: Invoke-Pester golden-paths/app-identity-request/app-identity-request.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:RepoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
    $script:ResolveScript = Join-Path $PSScriptRoot "resolve-request.sh"
    $script:CatalogFile = Join-Path $script:RepoRoot "docs/entra-permission-catalog.json"

    function Resolve-AppIdentityRequest {
        param([hashtable]$Config)
        $configPath = Join-Path ([System.IO.Path]::GetTempPath()) "pike-app-identity-config-$PID.json"
        $Config | ConvertTo-Json | Set-Content -Path $configPath
        $stderrPath = Join-Path ([System.IO.Path]::GetTempPath()) "pike-app-identity-stderr-$PID.log"
        try {
            $stdout = & bash $script:ResolveScript $configPath $script:CatalogFile 2>$stderrPath
            $exitCode = $LASTEXITCODE
        } finally {
            Remove-Item -Path $configPath -ErrorAction SilentlyContinue
        }
        return [PSCustomObject]@{
            ExitCode = $exitCode
            Stdout   = ($stdout -join "`n")
            Stderr   = Get-Content -Raw -Path $stderrPath -ErrorAction SilentlyContinue
        }
    }
}

Describe "app-identity-request: catalog enforcement" {
    It "resolves a Tier 1/2 request (Azure RBAC only, no Graph permissions requested)" {
        $config = @{
            appName = "checkout-service"; requestingTeam = "checkout-team"
            githubOrg = "pike-org"; githubRepo = "checkout-service"; githubRef = "refs/heads/main"
            delegatedPermissions = @(); applicationPermissions = @()
        }
        $result = Resolve-AppIdentityRequest -Config $config
        $result.ExitCode | Should -Be 0 -Because $result.Stderr
        $resolved = $result.Stdout | ConvertFrom-Json
        $resolved.federatedCredentialSubject | Should -Be "repo:pike-org/checkout-service:ref:refs/heads/main"
        $resolved.needsLongLivedSecret | Should -Be $false
    }

    It "resolves a Tier 2 request with an approved delegated permission" {
        $config = @{
            appName = "profile-viewer"; requestingTeam = "checkout-team"
            githubOrg = "pike-org"; githubRepo = "profile-viewer"; githubRef = "refs/heads/main"
            delegatedPermissions = @("User.Read"); applicationPermissions = @()
        }
        $result = Resolve-AppIdentityRequest -Config $config
        $result.ExitCode | Should -Be 0 -Because $result.Stderr
        $resolved = $result.Stdout | ConvertFrom-Json
        $resolved.delegatedPermissions | Should -Contain "User.Read"
    }

    It "rejects a delegated permission not in the Tier 2 allowlist" {
        $config = @{
            appName = "mail-reader"; requestingTeam = "checkout-team"
            githubOrg = "pike-org"; githubRepo = "mail-reader"; githubRef = "refs/heads/main"
            delegatedPermissions = @("Mail.Read"); applicationPermissions = @()
        }
        $result = Resolve-AppIdentityRequest -Config $config
        $result.ExitCode | Should -Not -Be 0
        $result.Stderr | Should -Match "not in the approved catalog"
    }

    It "gates any request for an Application permission (Tier 3 not self-service yet)" {
        $config = @{
            appName = "reporting-tool"; requestingTeam = "data-team"
            githubOrg = "pike-org"; githubRepo = "reporting-tool"; githubRef = "refs/heads/main"
            delegatedPermissions = @(); applicationPermissions = @("User.Read.All")
        }
        $result = Resolve-AppIdentityRequest -Config $config
        $result.ExitCode | Should -Not -Be 0
        $result.Stderr | Should -Match "not self-service yet"
        $result.Stderr | Should -Match "capability-intake"
    }

    It "accepts a long-lived-secret exception with a reason recorded" {
        $config = @{
            appName = "legacy-tool"; requestingTeam = "legacy-team"
            githubOrg = "pike-org"; githubRepo = "legacy-tool"; githubRef = "refs/heads/main"
            delegatedPermissions = @(); applicationPermissions = @()
            longLivedSecretReason = "Vendor tool cannot authenticate via OIDC federation, confirmed with vendor support 2026-09-17"
        }
        $result = Resolve-AppIdentityRequest -Config $config
        $result.ExitCode | Should -Be 0 -Because $result.Stderr
        $resolved = $result.Stdout | ConvertFrom-Json
        $resolved.needsLongLivedSecret | Should -Be $true
        $resolved.longLivedSecretReason | Should -Match "cannot authenticate via OIDC"
    }
}
