#Requires -Modules Pester

<#
.SYNOPSIS
Tests for golden-paths/ai-agent-tier1/detect-failure.sh (BACKLOG.md
S11.2) against the real, captured failures in
golden-paths/ai-agent-tier0/fixtures/ — no Azure access needed, these
are static JSON files checked into the repo.

.DESCRIPTION
Every fixture here is a real failure this platform actually hit or
deliberately reproduced (see each fixture's own _fixture_note) — not
synthetic error shapes invented to make the classifier look good.
Also tests the "unknown" refusal path with a genuinely unrecognized
input, since a wrong guess is worse than an honest "I don't know" for
something that's about to open a PR.

Run: Invoke-Pester golden-paths/ai-agent-tier1/detect-failure.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:ScriptPath = Join-Path $PSScriptRoot "detect-failure.sh"
    $script:FixturesDir = Join-Path (Split-Path -Parent $PSScriptRoot) "ai-agent-tier0/fixtures"

    function Invoke-Detect {
        param([string]$InputPath)
        $stdout = & bash $script:ScriptPath $InputPath 2>$null
        return [PSCustomObject]@{ ExitCode = $LASTEXITCODE; Result = ($stdout | ConvertFrom-Json) }
    }
}

Describe "golden-paths/ai-agent-tier1/detect-failure" {
    It "classifies the real missing-tag policy denial correctly" {
        $run = Invoke-Detect -InputPath (Join-Path $script:FixturesDir "policy-violation-missing-tag.json")
        $run.ExitCode | Should -Be 0
        $run.Result.failureClass | Should -Be "missing-tag"
        $run.Result.confidence | Should -Be "high"
        $run.Result.suggestedFix.action | Should -Be "add-tag"
        $run.Result.suggestedFix.tag | Should -Be "CostCenter"
    }

    It "classifies the real misconfigured-probe capture correctly" {
        $run = Invoke-Detect -InputPath (Join-Path $script:FixturesDir "misconfigured-readiness-probe.json")
        $run.ExitCode | Should -Be 0
        $run.Result.failureClass | Should -Be "misconfigured-probe"
        $run.Result.confidence | Should -Be "high"
        $run.Result.suggestedFix.action | Should -Be "review-probe-config"
    }

    It "classifies the real BCP139 scope-mismatch template error correctly" {
        $run = Invoke-Detect -InputPath (Join-Path $script:FixturesDir "failing-template-scope-mismatch.json")
        $run.ExitCode | Should -Be 0
        $run.Result.failureClass | Should -Be "failing-golden-path-template"
        $run.Result.confidence | Should -Be "high"
        $run.Result.suggestedFix.action | Should -Be "extract-nested-scoped-module"
    }

    It "classifies the real BCP033 type-mismatch template error correctly" {
        $run = Invoke-Detect -InputPath (Join-Path $script:FixturesDir "failing-template-type-mismatch.json")
        $run.ExitCode | Should -Be 0
        $run.Result.failureClass | Should -Be "failing-golden-path-template"
        $run.Result.confidence | Should -Be "high"
        $run.Result.suggestedFix.action | Should -Be "fix-parameter-type"
    }

    It "refuses to guess on a genuinely unrecognized failure shape" {
        $tempFile = Join-Path ([System.IO.Path]::GetTempPath()) "detect-failure-unknown-$PID.json"
        '{"error": {"code": "SomethingElseEntirely", "message": "unrelated failure"}}' | Set-Content -Path $tempFile
        try {
            $run = Invoke-Detect -InputPath $tempFile
            $run.ExitCode | Should -Be 0
            $run.Result.failureClass | Should -Be "unknown"
            $run.Result.confidence | Should -Be "none"
            $run.Result.suggestedFix | Should -BeNullOrEmpty
        }
        finally {
            Remove-Item -Path $tempFile -ErrorAction SilentlyContinue
        }
    }

    It "recognizes an unrecognized Azure Policy denial as low-confidence, not a wrong specific guess" {
        $tempFile = Join-Path ([System.IO.Path]::GetTempPath()) "detect-failure-otherpolicy-$PID.json"
        (@{
            error = @{
                code = "RequestDisallowedByPolicy"
                additionalInfo = @(
                    @{ info = @{ policyDefinitionId = "/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policyDefinitions/some-other-policy" } }
                )
            }
        } | ConvertTo-Json -Depth 10) | Set-Content -Path $tempFile
        try {
            $run = Invoke-Detect -InputPath $tempFile
            $run.ExitCode | Should -Be 0
            $run.Result.failureClass | Should -Be "policy-violation-other"
            $run.Result.confidence | Should -Be "low"
            $run.Result.suggestedFix | Should -BeNullOrEmpty
        }
        finally {
            Remove-Item -Path $tempFile -ErrorAction SilentlyContinue
        }
    }

    It "errors clearly (not a crash) on a missing input file" {
        & bash $script:ScriptPath "/tmp/does-not-exist-$PID.json" 2>$null
        $LASTEXITCODE | Should -Be 1
    }
}
