#Requires -Modules Pester

<#
.SYNOPSIS
Tests for golden-paths/ai-agent-tier1/propose-fix.sh (BACKLOG.md
S11.2's "propose" half) — real classification/refusal logic, run
entirely offline against the real fixtures already captured in
golden-paths/ai-agent-tier0/fixtures/ plus two small test-only bicep
files. No GitHub/network access needed or attempted here.

.DESCRIPTION
Every test that mutates a target file works on a fresh temp copy, not
the checked-in fixture — propose-fix.sh edits its target file in
place by design, so the fixtures themselves must stay untouched.

Run: Invoke-Pester golden-paths/ai-agent-tier1/propose-fix.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:DetectScript = Join-Path $PSScriptRoot "detect-failure.sh"
    $script:ProposeScript = Join-Path $PSScriptRoot "propose-fix.sh"
    $script:FixturesDir = Join-Path (Split-Path -Parent $PSScriptRoot) "ai-agent-tier0/fixtures"
    $script:TestFixturesDir = Join-Path $PSScriptRoot "test-fixtures"

    function Invoke-Detect {
        param([string]$InputPath)
        $stdout = & bash $script:DetectScript $InputPath 2>$null
        return ($stdout | ConvertFrom-Json)
    }

    function New-ClassificationFile {
        param([string]$FixtureName)
        $classification = Invoke-Detect -InputPath (Join-Path $script:FixturesDir $FixtureName)
        $path = Join-Path ([System.IO.Path]::GetTempPath()) "classification-$([guid]::NewGuid()).json"
        $classification | ConvertTo-Json -Depth 10 | Set-Content -Path $path
        return $path
    }

    function Invoke-Propose {
        param([string]$ClassificationPath, [string]$TargetPath, [switch]$DryRun)
        $args = @($ClassificationPath, $TargetPath)
        if ($DryRun) { $args += "--dry-run" }
        $stdout = & bash $script:ProposeScript @args 2>$null
        return [PSCustomObject]@{ ExitCode = $LASTEXITCODE; Result = ($stdout | ConvertFrom-Json) }
    }
}

Describe "golden-paths/ai-agent-tier1/propose-fix" {
    Context "refuses every failure class except missing-tag" {
        It "refuses a misconfigured-probe classification" {
            $classificationPath = New-ClassificationFile -FixtureName "misconfigured-readiness-probe.json"
            try {
                $run = Invoke-Propose -ClassificationPath $classificationPath -TargetPath (Join-Path $script:TestFixturesDir "broken-missing-costcenter.bicep") -DryRun
                $run.ExitCode | Should -Be 0
                $run.Result.status | Should -Be "needs-human-input"
                $run.Result.reason | Should -Match "misconfigured-probe"
            }
            finally { Remove-Item -Path $classificationPath -ErrorAction SilentlyContinue }
        }

        It "refuses a failing-golden-path-template classification" {
            $classificationPath = New-ClassificationFile -FixtureName "failing-template-scope-mismatch.json"
            try {
                $run = Invoke-Propose -ClassificationPath $classificationPath -TargetPath (Join-Path $script:TestFixturesDir "broken-missing-costcenter.bicep") -DryRun
                $run.ExitCode | Should -Be 0
                $run.Result.status | Should -Be "needs-human-input"
                $run.Result.reason | Should -Match "failing-golden-path-template"
            }
            finally { Remove-Item -Path $classificationPath -ErrorAction SilentlyContinue }
        }
    }

    Context "missing-tag: refuses when it cannot safely fix" {
        It "refuses when no parameter in the target file matches the missing tag" {
            $classificationPath = New-ClassificationFile -FixtureName "policy-violation-missing-tag.json"
            try {
                $run = Invoke-Propose -ClassificationPath $classificationPath -TargetPath (Join-Path $script:TestFixturesDir "no-matching-param.bicep") -DryRun
                $run.ExitCode | Should -Be 0
                $run.Result.status | Should -Be "needs-human-input"
                $run.Result.reason | Should -Match "business input"
            }
            finally { Remove-Item -Path $classificationPath -ErrorAction SilentlyContinue }
        }

        It "refuses when the tag already appears wired (does not apply a no-op fix)" {
            $classificationPath = New-ClassificationFile -FixtureName "policy-violation-missing-tag.json"
            $realModuleCopy = Join-Path ([System.IO.Path]::GetTempPath()) "already-wired-$([guid]::NewGuid()).bicep"
            Copy-Item -Path (Join-Path (Split-Path -Parent $PSScriptRoot) "../modules/tier1-agent-identity/main.bicep") -Destination $realModuleCopy
            try {
                $run = Invoke-Propose -ClassificationPath $classificationPath -TargetPath $realModuleCopy -DryRun
                $run.ExitCode | Should -Be 0
                $run.Result.status | Should -Be "needs-human-input"
                $run.Result.reason | Should -Match "already appears wired"
            }
            finally {
                Remove-Item -Path $classificationPath -ErrorAction SilentlyContinue
                Remove-Item -Path $realModuleCopy -ErrorAction SilentlyContinue
            }
        }
    }

    Context "missing-tag: applies the one safe, mechanical fix" {
        It "wires the existing parameter into the tags block, in dry-run, without inventing a value" {
            $classificationPath = New-ClassificationFile -FixtureName "policy-violation-missing-tag.json"
            $targetCopy = Join-Path ([System.IO.Path]::GetTempPath()) "broken-$([guid]::NewGuid()).bicep"
            Copy-Item -Path (Join-Path $script:TestFixturesDir "broken-missing-costcenter.bicep") -Destination $targetCopy
            try {
                $run = Invoke-Propose -ClassificationPath $classificationPath -TargetPath $targetCopy -DryRun
                $run.ExitCode | Should -Be 0
                $run.Result.status | Should -Be "dry-run"

                $fixedContent = Get-Content -Path $targetCopy -Raw
                $fixedContent | Should -Match "CostCenter:\s*costCenter"
            }
            finally {
                Remove-Item -Path $classificationPath -ErrorAction SilentlyContinue
                Remove-Item -Path $targetCopy -ErrorAction SilentlyContinue
            }
        }

        It "produces bicep that still compiles after the fix is applied" {
            $classificationPath = New-ClassificationFile -FixtureName "policy-violation-missing-tag.json"
            $targetCopy = Join-Path ([System.IO.Path]::GetTempPath()) "broken-$([guid]::NewGuid()).bicep"
            Copy-Item -Path (Join-Path $script:TestFixturesDir "broken-missing-costcenter.bicep") -Destination $targetCopy
            try {
                Invoke-Propose -ClassificationPath $classificationPath -TargetPath $targetCopy -DryRun | Out-Null
                & az bicep build --file $targetCopy --stdout 2>$null | Out-Null
                $LASTEXITCODE | Should -Be 0
            }
            finally {
                Remove-Item -Path $classificationPath -ErrorAction SilentlyContinue
                Remove-Item -Path $targetCopy -ErrorAction SilentlyContinue
            }
        }
    }

    Context "usage errors" {
        It "errors clearly on a missing classification file" {
            & bash $script:ProposeScript "/tmp/does-not-exist-$PID.json" (Join-Path $script:TestFixturesDir "broken-missing-costcenter.bicep") --dry-run 2>$null
            $LASTEXITCODE | Should -Be 1
        }

        It "errors clearly when --repo is missing for a real (non-dry-run) run" {
            $classificationPath = New-ClassificationFile -FixtureName "policy-violation-missing-tag.json"
            $targetCopy = Join-Path ([System.IO.Path]::GetTempPath()) "broken-$([guid]::NewGuid()).bicep"
            Copy-Item -Path (Join-Path $script:TestFixturesDir "broken-missing-costcenter.bicep") -Destination $targetCopy
            try {
                & bash $script:ProposeScript $classificationPath $targetCopy 2>$null
                $LASTEXITCODE | Should -Be 1
            }
            finally {
                Remove-Item -Path $classificationPath -ErrorAction SilentlyContinue
                Remove-Item -Path $targetCopy -ErrorAction SilentlyContinue
            }
        }
    }
}
