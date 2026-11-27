#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for .github/CODEOWNERS. No GitHub access needed; runs in CI.

.DESCRIPTION
main-review requires a code owner's approval on every pull request
(rulesets.tests.ps1), so CODEOWNERS decides who can approve. Until
2026-11-10 one person merged almost every PR by the admin bypass; this file
is what lets the cloud team approve instead. These tests pin what it must
keep true:
- there is exactly one CODEOWNERS, in .github/ (GitHub reads only the first
  of .github/, the root and docs/, so a second file would be ignored or
  would silently replace this one);
- every owner is a PikeElectric team, never a person or an email, so
  nobody leaving locks a path;
- every rule line names an owner (a bare path line removes ownership from
  that path);
- the default and each high-risk path resolve to a team;
- the team the merge policy names as onboardingApprovers owns the files
  an onboarding request PR changes, so its approval satisfies main-review.

Run: Invoke-Pester ci/github/codeowners.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Repo = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $script:Path = Join-Path $script:Repo ".github/CODEOWNERS"

    # Rule lines in order: @{ Pattern; Owners; Line }.
    $script:Rules = @()
    $n = 0
    foreach ($line in Get-Content $script:Path) {
        $n++
        $text = ($line -replace '\s+#.*$', '').Trim()
        if (-not $text -or $text.StartsWith("#")) { continue }
        $parts = @($text -split '\s+')
        $script:Rules += @{ Pattern = $parts[0]; Owners = @($parts | Select-Object -Skip 1); Line = $n }
    }

    # The owners GitHub applies to a file: the last matching rule wins.
    # Handles the pattern shapes this file uses (`*`, `/dir/`, `/file`);
    # any other shape fails the "uses only patterns these tests understand"
    # test rather than being guessed at.
    function Get-Owners([string]$File) {
        $match = $null
        foreach ($r in $script:Rules) {
            $p = $r.Pattern
            $hit = if ($p -eq "*") { $true }
                elseif ($p.EndsWith("/")) { ("/" + $File).StartsWith($p) }
                else { ("/" + $File) -eq $p }
            if ($hit) { $match = $r }
        }
        if ($match) { $match.Owners } else { @() }
    }

    $script:Approvers = (Get-Content -Raw (Join-Path $script:Repo "ci/merge-policy/domains.json") | ConvertFrom-Json).onboardingApprovers
}

Describe "CODEOWNERS" {
    It "is the only CODEOWNERS, in .github/" {
        Test-Path $script:Path | Should -BeTrue
        Test-Path (Join-Path $script:Repo "CODEOWNERS") | Should -BeFalse -Because "GitHub would read .github/CODEOWNERS and ignore this one"
        Test-Path (Join-Path $script:Repo "docs/CODEOWNERS") | Should -BeFalse
    }

    It "uses only patterns these tests understand" {
        foreach ($r in $script:Rules) {
            $r.Pattern | Should -Match '^(\*|/[^*?\[\]!]+)$' -Because "line $($r.Line): Get-Owners only resolves '*', '/dir/' and '/file'"
        }
    }

    It "names an owner on every rule line" {
        foreach ($r in $script:Rules) {
            $r.Owners.Count | Should -BeGreaterThan 0 -Because "line $($r.Line) ('$($r.Pattern)') would leave that path with no owner"
        }
    }

    It "names only PikeElectric teams, never a person or an email" {
        $owners = @($script:Rules | ForEach-Object { $_.Owners })
        $owners.Count | Should -BeGreaterThan 0
        foreach ($o in $owners) { $o | Should -Match '^@PikeElectric/[A-Za-z0-9._-]+$' }
    }

    It "has a default rule" {
        @($script:Rules | Where-Object { $_.Pattern -eq "*" }).Count | Should -Be 1
    }

    It "gives <_> its own rule, owned by a team" -ForEach @(
        "landing-zone/", "subscription-vending/", "policies/", "modules/", "ci/", ".github/",
        "domains/", "platform/", "workloads/", "workload-requests/", "capabilities/"
    ) {
        $dir = $_
        $rule = @($script:Rules | Where-Object { $_.Pattern -eq "/$dir" })
        $rule.Count | Should -Be 1 -Because "a high-risk path gets its own line, so a leads team can take it over in one edit"
        Get-Owners "$($dir)probe.txt" | Should -Not -BeNullOrEmpty
    }

    It "lets the onboarding approvers approve every file an onboarding request PR changes" -ForEach @(
        "workload-requests/field-services/unittrack.json",
        "workloads/field-services/nonprod/rg-unittrack-dev/main.bicepparam",
        "workloads/field-services/nonprod/rg-unittrack-dev/unit.json",
        "modules/iac-deploy-workloads-nonprod-rg-grant/instances/field-services-nonprod-rg-unittrack-dev.bicepparam",
        "ci/units/granted-nonprod-units.txt"
    ) {
        # The files of #389 (unittrack), the first request PR with onboarding.
        Get-Owners $_ | Should -Contain "@PikeElectric/$($script:Approvers)"
    }
}
