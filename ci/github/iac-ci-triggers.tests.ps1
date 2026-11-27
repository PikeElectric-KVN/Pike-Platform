#Requires -Modules Pester

<#
.SYNOPSIS
Pins iac-ci's trigger and concurrency shape, so one push never cancels its
own required checks.

.DESCRIPTION
Found 2026-11-10 (PRs #358-#392): a force-push in the stacked-PR merge flow
makes GitHub deliver the same `pull_request` event twice for one head SHA.
With a per-PR concurrency group and cancel-in-progress, iac-ci's duplicate
run cancelled its twin and left required checks "cancelled", stalling the
merge. These tests keep the fix in place: a per-commit group that queues,
plus a separate job that cancels only runs for older commits.

Run: Invoke-Pester ci/github/iac-ci-triggers.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Workflow = Join-Path $PSScriptRoot "../../.github/workflows/iac-ci.yml"
    $script:Yaml = Get-Content $script:Workflow -Raw

    # The text of one top-level block (`on:`, `concurrency:`, ...) up to the
    # next top-level key.
    function Get-TopLevelBlock {
        param([string]$Key)
        $m = [regex]::Match($script:Yaml, "(?ms)^$([regex]::Escape($Key)):\s*\n(.*?)(?=^\S)")
        if (-not $m.Success) { throw "no top-level '${Key}:' block in iac-ci.yml" }
        return $m.Groups[1].Value
    }

    # The text of one job under `jobs:`, up to the next job.
    function Get-JobBlock {
        param([string]$Job)
        $m = [regex]::Match($script:Yaml, "(?ms)^  $([regex]::Escape($Job)):\s*\n(.*?)(?=^  [A-Za-z0-9_-]+:\s*$|\z)")
        if (-not $m.Success) { throw "no job '${Job}' in iac-ci.yml" }
        return $m.Groups[1].Value
    }
}

Describe "iac-ci triggers" {
    It "triggers only on pull_request, so nothing else starts a second run per push" {
        $on = Get-TopLevelBlock "on"
        $events = [regex]::Matches($on, "(?m)^  ([a-z_]+):") | ForEach-Object { $_.Groups[1].Value }
        $events | Should -Be @("pull_request")
    }

    It "keeps the event types required checks and what-if override labels need" {
        $on = Get-TopLevelBlock "on"
        $on | Should -Match "(?m)^\s+types: \[opened, synchronize, reopened, labeled, unlabeled\]\s*$"
    }

    It "is never reached through workflow_call, workflow_run or pull_request_target" {
        $script:Yaml | Should -Not -Match "(?m)^\s+(workflow_call|workflow_run|pull_request_target|push):"
    }
}

Describe "iac-ci concurrency" {
    BeforeAll {
        $script:Concurrency = Get-TopLevelBlock "concurrency"
    }

    It "groups per PR head commit, so a duplicate delivery for the same commit shares a group" {
        $script:Concurrency | Should -Match '(?m)^\s+group: iac-ci-\$\{\{ github\.event\.pull_request\.number \}\}-\$\{\{ github\.event\.pull_request\.head\.sha \}\}\s*$'
    }

    It "queues rather than cancels, so a run never cancels the checks of its own commit" {
        $script:Concurrency | Should -Match "(?m)^\s+cancel-in-progress: false\s*$"
    }
}

Describe "iac-ci supersede job" {
    BeforeAll {
        $script:Supersede = Get-JobBlock "supersede"
    }

    It "cancels only runs whose head SHA differs from this run's" {
        $script:Supersede | Should -Match 'HEAD_SHA: \$\{\{ github\.event\.pull_request\.head\.sha \}\}'
        $script:Supersede | Should -Match 'select\(\.headSha != \\"\$HEAD_SHA\\" and \.status != \\"completed\\"\)'
    }

    It "can't block the PR: continue-on-error and nothing needs it" {
        $script:Supersede | Should -Match "(?m)^    continue-on-error: true\s*$"
        $script:Yaml | Should -Not -Match "needs:.*\bsupersede\b"
    }

    It "gets actions: write on the job only, not the whole workflow" {
        $script:Supersede | Should -Match "(?m)^      actions: write"
        (Get-TopLevelBlock "permissions") | Should -Match "(?m)^  actions: read"
    }
}
