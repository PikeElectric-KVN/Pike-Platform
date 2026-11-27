#Requires -Modules Pester

<#
.SYNOPSIS
Tests for check-expiring-secrets.sh (BACKLOG.md E9, launch readiness
for E8) — calls the exact same script the scheduled workflow uses,
against synthetic Microsoft Graph responses via GRAPH_RESPONSE_FILE,
so this can't drift from what production actually runs.

.DESCRIPTION
Pure logic test, no real Graph call: GRAPH_RESPONSE_FILE substitutes a
local fixture for the live /applications response. Confirms the
filter correctly (a) only considers passwordCredentials whose own
displayName starts with "exception:" — the marker app-identity-
request.yml's S8.2 exception path always sets, (b) computes days-
until-expiry correctly, and (c) respects the warn-days threshold.

Run: Invoke-Pester golden-paths/app-identity-request/check-expiring-secrets.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Script = Join-Path $PSScriptRoot "check-expiring-secrets.sh"

    function New-GraphFixture {
        param([array]$Applications)
        $path = Join-Path ([System.IO.Path]::GetTempPath()) "pike-graph-fixture-$PID-$(Get-Random).json"
        @{ value = $Applications } | ConvertTo-Json -Depth 10 | Set-Content -Path $path
        return $path
    }

    function Invoke-Check {
        param([string]$FixturePath, [int]$WarnDays = 30)
        $env:GRAPH_RESPONSE_FILE = $FixturePath
        try {
            $stdout = & bash $script:Script "fake-token" $WarnDays
            $exitCode = $LASTEXITCODE
        } finally {
            Remove-Item Env:\GRAPH_RESPONSE_FILE -ErrorAction SilentlyContinue
        }
        return [PSCustomObject]@{
            ExitCode = $exitCode
            Result   = ($stdout -join "`n" | ConvertFrom-Json)
        }
    }

    function ISO8601 {
        param([int]$DaysFromNow)
        return (Get-Date).ToUniversalTime().AddDays($DaysFromNow).ToString("yyyy-MM-ddTHH:mm:ssZ")
    }
}

Describe "golden-paths/app-identity-request/check-expiring-secrets" {
    It "flags a marked exception secret expiring within the warn window" {
        $fixture = New-GraphFixture -Applications @(
            @{ appId = "aaaaaaaa-0000-0000-0000-000000000001"; displayName = "test-app"
               passwordCredentials = @(@{ displayName = "exception: legacy tool needs a secret"; endDateTime = (ISO8601 10) }) }
        )
        try {
            $run = Invoke-Check -FixturePath $fixture -WarnDays 30
            $run.ExitCode | Should -Be 0
            $run.Result.Count | Should -Be 1
            $run.Result[0].appDisplayName | Should -Be "test-app"
            $run.Result[0].daysUntilExpiry | Should -BeLessOrEqual 10
        } finally {
            Remove-Item -Path $fixture -ErrorAction SilentlyContinue
        }
    }

    It "does not flag a marked exception secret expiring well outside the warn window" {
        $fixture = New-GraphFixture -Applications @(
            @{ appId = "aaaaaaaa-0000-0000-0000-000000000002"; displayName = "test-app-far"
               passwordCredentials = @(@{ displayName = "exception: another legacy tool"; endDateTime = (ISO8601 120) }) }
        )
        try {
            $run = Invoke-Check -FixturePath $fixture -WarnDays 30
            $run.Result.Count | Should -Be 0
        } finally {
            Remove-Item -Path $fixture -ErrorAction SilentlyContinue
        }
    }

    It "ignores a secret that isn't a Pike exception, even if it's expiring soon (no false positives on unrelated app secrets)" {
        $fixture = New-GraphFixture -Applications @(
            @{ appId = "aaaaaaaa-0000-0000-0000-000000000003"; displayName = "unrelated-app"
               passwordCredentials = @(@{ displayName = "some other secret, not ours"; endDateTime = (ISO8601 5) }) }
        )
        try {
            $run = Invoke-Check -FixturePath $fixture -WarnDays 30
            $run.Result.Count | Should -Be 0
        } finally {
            Remove-Item -Path $fixture -ErrorAction SilentlyContinue
        }
    }

    It "handles an app with no password credentials at all without erroring" {
        $fixture = New-GraphFixture -Applications @(
            @{ appId = "aaaaaaaa-0000-0000-0000-000000000004"; displayName = "no-secrets-app"; passwordCredentials = @() }
        )
        try {
            $run = Invoke-Check -FixturePath $fixture -WarnDays 30
            $run.ExitCode | Should -Be 0
            $run.Result.Count | Should -Be 0
        } finally {
            Remove-Item -Path $fixture -ErrorAction SilentlyContinue
        }
    }

    It "reports multiple expiring secrets across different apps in one pass" {
        $fixture = New-GraphFixture -Applications @(
            @{ appId = "aaaaaaaa-0000-0000-0000-000000000005"; displayName = "app-a"
               passwordCredentials = @(@{ displayName = "exception: reason a"; endDateTime = (ISO8601 3) }) }
            @{ appId = "aaaaaaaa-0000-0000-0000-000000000006"; displayName = "app-b"
               passwordCredentials = @(@{ displayName = "exception: reason b"; endDateTime = (ISO8601 15) }) }
        )
        try {
            $run = Invoke-Check -FixturePath $fixture -WarnDays 30
            $run.Result.Count | Should -Be 2
        } finally {
            Remove-Item -Path $fixture -ErrorAction SilentlyContinue
        }
    }
}
