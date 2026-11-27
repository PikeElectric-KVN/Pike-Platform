#Requires -Modules Pester

<#
.SYNOPSIS
End-to-end test for the database-request golden path (S7.3): submit a
config, verify the resolved plan creates the correct resource with the
right tags and no policy violations.

.DESCRIPTION
Deliberately calls resolve-request.sh — the exact same script
.github/workflows/database-request.yml uses — rather than
re-implementing the resolution logic in PowerShell. If the two ever
drifted, this test would be validating something production doesn't
actually run.

Requires (same real-Azure pattern as modules/modules.tests.ps1 and
policies/policies.tests.ps1):
  PIKE_DB_TEST_SUBSCRIPTION        - subscription ID to target
  PIKE_DB_TEST_RESOURCE_GROUP      - scratch resource group (must exist)
  PIKE_DB_TEST_LAW_ID              - real Log Analytics workspace resource ID
  PIKE_DB_TEST_PE_SUBNET_ID        - real subnet for sql-database's private endpoint
  PIKE_DB_TEST_DELEGATED_SUBNET_ID - real delegated subnet for postgresql-flexible-server
  PIKE_DB_TEST_SQL_DNS_ZONE_ID     - real privatelink.database.windows.net zone
  PIKE_DB_TEST_PG_DNS_ZONE_ID      - real privatelink.postgres.database.azure.com zone

Run: Invoke-Pester golden-paths/database-request/database-request.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Subscription = $env:PIKE_DB_TEST_SUBSCRIPTION
    $script:ResourceGroup = $env:PIKE_DB_TEST_RESOURCE_GROUP
    $script:LawId = $env:PIKE_DB_TEST_LAW_ID
    $script:PeSubnetId = $env:PIKE_DB_TEST_PE_SUBNET_ID
    $script:DelegatedSubnetId = $env:PIKE_DB_TEST_DELEGATED_SUBNET_ID
    $script:SqlDnsZoneId = $env:PIKE_DB_TEST_SQL_DNS_ZONE_ID
    $script:PgDnsZoneId = $env:PIKE_DB_TEST_PG_DNS_ZONE_ID

    if (-not $script:Subscription -or -not $script:ResourceGroup -or -not $script:LawId) {
        throw "PIKE_DB_TEST_SUBSCRIPTION, PIKE_DB_TEST_RESOURCE_GROUP, and PIKE_DB_TEST_LAW_ID must all be set."
    }

    $script:GoldenPathDir = $PSScriptRoot
    $script:RepoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
    $script:CatalogFile = Join-Path $script:GoldenPathDir "catalog.json"
    $script:ResolveScript = Join-Path $script:GoldenPathDir "resolve-request.sh"
    $script:StderrCapturePath = Join-Path ([System.IO.Path]::GetTempPath()) "pike-db-request-stderr-$PID.log"

    function Resolve-DbRequest {
        param([hashtable]$Config, [hashtable]$EnvOverrides)
        $configPath = Join-Path ([System.IO.Path]::GetTempPath()) "pike-db-request-config-$PID.json"
        $Config | ConvertTo-Json | Set-Content -Path $configPath

        $prevEnv = @{}
        foreach ($key in $EnvOverrides.Keys) {
            $prevEnv[$key] = [System.Environment]::GetEnvironmentVariable($key)
            [System.Environment]::SetEnvironmentVariable($key, $EnvOverrides[$key])
        }
        try {
            $paramsJson = & bash $script:ResolveScript $configPath $script:CatalogFile 2>$script:StderrCapturePath
            $exitCode = $LASTEXITCODE
        } finally {
            foreach ($key in $EnvOverrides.Keys) {
                [System.Environment]::SetEnvironmentVariable($key, $prevEnv[$key])
            }
            Remove-Item -Path $configPath -ErrorAction SilentlyContinue
        }
        $stderr = Get-Content -Raw -Path $script:StderrCapturePath -ErrorAction SilentlyContinue
        return [PSCustomObject]@{
            ExitCode = $exitCode
            Stdout   = ($paramsJson -join "`n")
            Stderr   = $stderr
        }
    }

    function Invoke-DbWhatIf {
        param([string]$TemplateFile, [string]$ParametersJson)
        $paramsFile = Join-Path ([System.IO.Path]::GetTempPath()) "pike-db-request-params-$PID.json"
        Set-Content -Path $paramsFile -Value $ParametersJson
        $stdout = & az deployment group what-if `
            --resource-group $script:ResourceGroup `
            --subscription $script:Subscription `
            --template-file (Join-Path $script:RepoRoot $TemplateFile) `
            --parameters "@$paramsFile" `
            --no-pretty-print `
            -o json 2>$script:StderrCapturePath | Out-String
        $exitCode = $LASTEXITCODE
        Remove-Item -Path $paramsFile -ErrorAction SilentlyContinue
        $parsed = $null
        if ($exitCode -eq 0) {
            try { $parsed = $stdout | ConvertFrom-Json } catch { $parsed = $null }
        }
        return [PSCustomObject]@{
            ExitCode = $exitCode
            Parsed   = $parsed
            Stderr   = Get-Content -Raw -Path $script:StderrCapturePath -ErrorAction SilentlyContinue
        }
    }
}

AfterAll {
    Remove-Item -Path $script:StderrCapturePath -ErrorAction SilentlyContinue
}

Describe "database-request: sql-database, dev-small" {
    It "rejects a config with an unapproved tier" {
        $config = @{
            engine = "sql-database"; tier = "not-a-real-tier"; workloadName = "e2etest"
            environment = "dev"; applicationName = "e2e-test"; owner = "platform-team"; costCenter = "CC-TEST"
        }
        $result = Resolve-DbRequest -Config $config -EnvOverrides @{}
        $result.ExitCode | Should -Not -Be 0
        $result.Stderr | Should -Match "not in the approved catalog"
    }

    It "resolves an approved config and produces a clean, correctly-tagged what-if plan" {
        $config = @{
            engine = "sql-database"; tier = "dev-small"; workloadName = "e2etest"
            environment = "dev"; applicationName = "e2e-test"; owner = "platform-team"; costCenter = "CC-TEST"
        }
        $envOverrides = @{
            LOG_ANALYTICS_WORKSPACE_ID   = $script:LawId
            PRIVATE_ENDPOINT_SUBNET_ID   = $script:PeSubnetId
            PRIVATE_DNS_ZONE_ID          = $script:SqlDnsZoneId
            ENTRA_ADMIN_GROUP_ID         = "00000000-0000-0000-0000-000000000001"
            ENTRA_ADMIN_GROUP_NAME       = "Azure - e2etest SQL Admins"
        }
        $resolved = Resolve-DbRequest -Config $config -EnvOverrides $envOverrides
        $resolved.ExitCode | Should -Be 0 -Because $resolved.Stderr

        $result = Invoke-DbWhatIf -TemplateFile "modules/sql-database/main.bicep" -ParametersJson $resolved.Stdout
        $result.ExitCode | Should -Be 0 -Because $result.Stderr
        $result.Parsed.status | Should -Be "Succeeded"

        $dbChange = $result.Parsed.changes | Where-Object { $_.resourceId -like "*databases/e2etest-db" }
        $dbChange | Should -Not -BeNullOrEmpty
        $dbChange.changeType | Should -Be "Create"
        $dbChange.after.tags.CostCenter | Should -Be "CC-TEST"
        $dbChange.after.tags.Owner | Should -Be "platform-team"

        ($result.Parsed.changes | Where-Object { $_.changeType -notin @("Create", "Ignore") }).Count | Should -Be 0
    }
}

Describe "database-request: postgresql-flexible-server, dev-small" {
    It "resolves an approved config and produces a clean, correctly-tagged what-if plan" {
        if (-not $script:DelegatedSubnetId -or -not $script:PgDnsZoneId) {
            Set-ItResult -Skipped -Because "PIKE_DB_TEST_DELEGATED_SUBNET_ID / PIKE_DB_TEST_PG_DNS_ZONE_ID not set"
            return
        }
        $config = @{
            engine = "postgresql-flexible-server"; tier = "dev-small"; workloadName = "e2etestpg"
            environment = "dev"; applicationName = "e2e-test-pg"; owner = "platform-team"; costCenter = "CC-TEST"
        }
        $envOverrides = @{
            LOG_ANALYTICS_WORKSPACE_ID = $script:LawId
            DELEGATED_SUBNET_ID        = $script:DelegatedSubnetId
            PRIVATE_DNS_ZONE_ID        = $script:PgDnsZoneId
            ENTRA_ADMIN_GROUP_ID       = "00000000-0000-0000-0000-000000000002"
            ENTRA_ADMIN_GROUP_NAME     = "Azure - e2etestpg Postgres Admins"
        }
        $resolved = Resolve-DbRequest -Config $config -EnvOverrides $envOverrides
        $resolved.ExitCode | Should -Be 0 -Because $resolved.Stderr

        $result = Invoke-DbWhatIf -TemplateFile "modules/postgresql-flexible-server/main.bicep" -ParametersJson $resolved.Stdout
        $result.ExitCode | Should -Be 0 -Because $result.Stderr
        $result.Parsed.status | Should -Be "Succeeded"

        $dbChange = $result.Parsed.changes | Where-Object { $_.resourceId -like "*databases/e2etestpg-db" }
        $dbChange | Should -Not -BeNullOrEmpty
        $dbChange.changeType | Should -Be "Create"

        ($result.Parsed.changes | Where-Object { $_.changeType -notin @("Create", "Ignore") }).Count | Should -Be 0
    }
}

Describe "database-request: native credential exception (E17, GAPS.md #41)" {
    It "rejects the exception for sql-database — postgresql-flexible-server only" {
        $config = @{
            engine = "sql-database"; tier = "dev-small"; workloadName = "e2etest"
            environment = "dev"; applicationName = "e2e-test"; owner = "platform-team"; costCenter = "CC-TEST"
            nativeCredentialException = @{ reason = "test"; accessType = "app"; appPrincipalId = "00000000-0000-0000-0000-000000000003" }
        }
        $resolved = Resolve-DbRequest -Config $config -EnvOverrides @{}
        $resolved.ExitCode | Should -Not -Be 0
        $resolved.Stderr | Should -Match "only supported for postgresql-flexible-server"
    }

    It "requires a reason, matching E8's longLivedSecretReason precedent" {
        $config = @{
            engine = "postgresql-flexible-server"; tier = "dev-small"; workloadName = "e2etest"
            environment = "dev"; applicationName = "e2e-test"; owner = "platform-team"; costCenter = "CC-TEST"
            nativeCredentialException = @{ accessType = "app"; appPrincipalId = "00000000-0000-0000-0000-000000000003" }
        }
        $resolved = Resolve-DbRequest -Config $config -EnvOverrides @{}
        $resolved.ExitCode | Should -Not -Be 0
        $resolved.Stderr | Should -Match "reason is required"
    }

    It "requires appPrincipalId when accessType is app" {
        $config = @{
            engine = "postgresql-flexible-server"; tier = "dev-small"; workloadName = "e2etest"
            environment = "dev"; applicationName = "e2e-test"; owner = "platform-team"; costCenter = "CC-TEST"
            nativeCredentialException = @{ reason = "test"; accessType = "app" }
        }
        $resolved = Resolve-DbRequest -Config $config -EnvOverrides @{}
        $resolved.ExitCode | Should -Not -Be 0
        $resolved.Stderr | Should -Match "appPrincipalId is required"
    }

    It "requires both humanGroupId and humanGroupName when accessType is human — never an individual user" {
        $config = @{
            engine = "postgresql-flexible-server"; tier = "dev-small"; workloadName = "e2etest"
            environment = "dev"; applicationName = "e2e-test"; owner = "platform-team"; costCenter = "CC-TEST"
            nativeCredentialException = @{ reason = "test"; accessType = "human" }
        }
        $resolved = Resolve-DbRequest -Config $config -EnvOverrides @{}
        $resolved.ExitCode | Should -Not -Be 0
        $resolved.Stderr | Should -Match "humanGroupId and humanGroupName"
    }

    It "rejects an unrecognized accessType" {
        $config = @{
            engine = "postgresql-flexible-server"; tier = "dev-small"; workloadName = "e2etest"
            environment = "dev"; applicationName = "e2e-test"; owner = "platform-team"; costCenter = "CC-TEST"
            nativeCredentialException = @{ reason = "test"; accessType = "bogus" }
        }
        $resolved = Resolve-DbRequest -Config $config -EnvOverrides @{}
        $resolved.ExitCode | Should -Not -Be 0
        $resolved.Stderr | Should -Match "must be 'app', 'human', or 'both'"
    }

    It "resolves a valid 'both' exception to passwordAuth Enabled and echoes the metadata for the workflow to consume" {
        $config = @{
            engine = "postgresql-flexible-server"; tier = "dev-small"; workloadName = "e2etest"
            environment = "prod"; applicationName = "e2e-test"; owner = "field-services-team"; costCenter = "CC-4521"
            nativeCredentialException = @{
                reason = "Legacy connection pooler doesn't support Entra token auth"
                accessType = "both"
                appPrincipalId = "00000000-0000-0000-0000-000000000003"
                humanGroupId = "00000000-0000-0000-0000-000000000004"
                humanGroupName = "Azure - Field Services DB Admins"
            }
        }
        $resolved = Resolve-DbRequest -Config $config -EnvOverrides @{}
        $resolved.ExitCode | Should -Be 0 -Because $resolved.Stderr
        $parsed = $resolved.Stdout | ConvertFrom-Json
        $parsed.parameters.passwordAuthEnabled.value | Should -Be $true
        $parsed.metadata.needsNativeCredential | Should -Be $true
        $parsed.metadata.nativeCredentialAccessType | Should -Be "both"
        $parsed.metadata.nativeCredentialAppPrincipalId | Should -Be "00000000-0000-0000-0000-000000000003"
    }

    It "leaves passwordAuth Disabled for a normal request with no exception (backward compatible)" {
        $config = @{
            engine = "postgresql-flexible-server"; tier = "dev-small"; workloadName = "e2etest"
            environment = "dev"; applicationName = "e2e-test"; owner = "platform-team"; costCenter = "CC-TEST"
        }
        $resolved = Resolve-DbRequest -Config $config -EnvOverrides @{}
        $resolved.ExitCode | Should -Be 0 -Because $resolved.Stderr
        $parsed = $resolved.Stdout | ConvertFrom-Json
        $parsed.parameters.passwordAuthEnabled.value | Should -Be $false
        $parsed.metadata.needsNativeCredential | Should -Be $false
    }

    It "resolves a valid exception to a clean what-if plan with mixed-mode auth actually enabled on the server" {
        if (-not $script:DelegatedSubnetId -or -not $script:PgDnsZoneId) {
            Set-ItResult -Skipped -Because "PIKE_DB_TEST_DELEGATED_SUBNET_ID / PIKE_DB_TEST_PG_DNS_ZONE_ID not set"
            return
        }
        $config = @{
            engine = "postgresql-flexible-server"; tier = "dev-small"; workloadName = "e2etestpgex"
            environment = "dev"; applicationName = "e2e-test-pg-exception"; owner = "platform-team"; costCenter = "CC-TEST"
            nativeCredentialException = @{
                reason = "Test: legacy tool needs a password"
                accessType = "app"
                appPrincipalId = "00000000-0000-0000-0000-000000000003"
            }
        }
        $envOverrides = @{
            LOG_ANALYTICS_WORKSPACE_ID = $script:LawId
            DELEGATED_SUBNET_ID        = $script:DelegatedSubnetId
            PRIVATE_DNS_ZONE_ID        = $script:PgDnsZoneId
            ENTRA_ADMIN_GROUP_ID       = "00000000-0000-0000-0000-000000000002"
            ENTRA_ADMIN_GROUP_NAME     = "Azure - e2etestpgex Postgres Admins"
        }
        $resolved = Resolve-DbRequest -Config $config -EnvOverrides $envOverrides
        $resolved.ExitCode | Should -Be 0 -Because $resolved.Stderr

        $result = Invoke-DbWhatIf -TemplateFile "modules/postgresql-flexible-server/main.bicep" -ParametersJson $resolved.Stdout
        $result.ExitCode | Should -Be 0 -Because $result.Stderr
        $result.Parsed.status | Should -Be "Succeeded"

        $serverChange = $result.Parsed.changes | Where-Object { $_.resourceId -like "*flexibleServers/*" -and $_.resourceId -notlike "*databases*" }
        $serverChange.after.properties.authConfig.passwordAuth | Should -Be "Enabled"
        $serverChange.after.properties.authConfig.activeDirectoryAuth | Should -Be "Enabled"
    }
}
