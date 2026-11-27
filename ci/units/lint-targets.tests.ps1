#Requires -Modules Pester

<#
.SYNOPSIS
Tests for ci/units/lint-targets.sh: which affected units iac-ci's lint job
compiles. No Azure access needed; runs in CI.

.DESCRIPTION
Found 2026-11-01: a noise.json-only PR (#275) made every unit preview-only
affected, and lint rebuilt all 617 units' params (16 of its 19 minutes),
though nothing about how a unit compiles had changed. These pin that
preview-only and static-only units are skipped, that units the PR really
affects are kept, and that bicepconfig.json (which does change compilation)
keeps everything.

Run: Invoke-Pester ci/units/lint-targets.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Script = Join-Path $PSScriptRoot "lint-targets.sh"

    function Invoke-LintTargets {
        param([object[]]$Units, [string[]]$Changed)
        $dir = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid())
        New-Item -ItemType Directory -Path $dir | Out-Null
        try {
            $affected = Join-Path $dir "affected.json"
            $changedFile = Join-Path $dir "changed.txt"
            @{ units = $Units } | ConvertTo-Json -Depth 5 | Set-Content $affected
            $Changed -join "`n" | Set-Content $changedFile
            $out = & bash $script:Script --affected $affected --changed $changedFile 2>&1
            return [pscustomobject]@{ ExitCode = $LASTEXITCODE; Lines = @($out | Where-Object { $_ }) }
        } finally {
            Remove-Item -Recurse -Force $dir
        }
    }

    $script:Units = @(
        @{ name = "direct"; parameters = "workloads/a/nonprod/rg-a/main.bicepparam"; previewOnly = $false }
        @{ name = "global"; parameters = "workloads/b/nonprod/rg-b/main.bicepparam"; previewOnly = $true }
        @{ name = "static"; parameters = "workloads/c/nonprod/rg-c/main.bicepparam"; previewOnly = $true; staticOnly = $true }
    )
}

Describe "lint-targets.sh" {
    It "compiles units the PR affects and skips preview-only and static-only ones" {
        $run = Invoke-LintTargets -Units $script:Units -Changed @("ci/what-if-gate/noise.json", "workloads/a/nonprod/rg-a/main.bicepparam")
        $run.ExitCode | Should -Be 0
        $run.Lines | Should -Be @("workloads/a/nonprod/rg-a/main.bicepparam")
    }

    It "keeps preview-only units when bicepconfig.json changed" {
        $run = Invoke-LintTargets -Units $script:Units -Changed @("bicepconfig.json")
        $run.Lines | Should -Be @("workloads/a/nonprod/rg-a/main.bicepparam", "workloads/b/nonprod/rg-b/main.bicepparam")
    }

    It "still skips static-only units when bicepconfig.json changed" {
        $run = Invoke-LintTargets -Units $script:Units -Changed @("bicepconfig.json", "ps-rule.yaml")
        $run.Lines | Should -Not -Contain "workloads/c/nonprod/rg-c/main.bicepparam"
    }

    It "treats a unit without previewOnly as one the PR affects" {
        $run = Invoke-LintTargets -Units @(@{ name = "old"; parameters = "workloads/d/main.bicepparam" }) -Changed @("ci/units/affected-units.sh")
        $run.Lines | Should -Be @("workloads/d/main.bicepparam")
    }

    It "fails on missing arguments" {
        & bash $script:Script 2>$null
        $LASTEXITCODE | Should -Be 1
    }
}
