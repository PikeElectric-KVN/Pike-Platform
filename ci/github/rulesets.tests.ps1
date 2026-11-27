#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for the repository rulesets (.github/rulesets/): main's, and
the release tags'. No GitHub access
needed; runs in CI.

.DESCRIPTION
Found 2026-11-02: main had no ruleset. Classic branch protection required
only checklist, lint and security-scan, zero approvals, and CODEOWNERS
resolved to a team with no access, so the what-if gate was advisory and a
vendor team with push could merge unreviewed (GAPS.md #62, #69).

These tests pin what the rulesets must keep true:
- every required check is a job that reports on EVERY pull request (a
  required check from a workflow that doesn't run would block every PR
  forever; one whose name matches nothing would never be satisfied);
- no two jobs share a required name, so a check can't be satisfied by the
  wrong workflow;
- nobody can bypass the checks, and only repo admins can bypass review,
  and only by merging a pull request (never a direct push);
- the review rule needs a code owner, so CODEOWNERS means something.

Run: Invoke-Pester ci/github/rulesets.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Repo = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $script:Checks = Get-Content -Raw (Join-Path $script:Repo ".github/rulesets/main-checks.json") | ConvertFrom-Json -AsHashtable
    $script:Review = Get-Content -Raw (Join-Path $script:Repo ".github/rulesets/main-review.json") | ConvertFrom-Json -AsHashtable

    function Read-Yaml([string]$Path) {
        # YAML 1.1 reads the bare key `on` as true; put it back under "on".
        $json = & ruby -ryaml -rjson -e 'd = YAML.load_file(ARGV[0]); d["on"] = d.delete(true) if d.key?(true); puts JSON.dump(d)' $Path
        if ($LASTEXITCODE -ne 0) { throw "could not parse $Path" }
        ($json -join "`n") | ConvertFrom-Json -AsHashtable
    }

    # Every job in a workflow that runs on every pull request, by the name
    # GitHub reports for it (its `name:`, else its id).
    $script:EveryPrJobs = @{}
    $script:AllJobNames = @()
    foreach ($f in Get-ChildItem (Join-Path $script:Repo ".github/workflows") -Filter *.yml) {
        $wf = Read-Yaml $f.FullName
        $names = @($wf.jobs.Keys | ForEach-Object { if ($wf.jobs[$_].name) { [string]$wf.jobs[$_].name } else { $_ } })
        $script:AllJobNames += $names
        $pr = if ($wf.on -is [System.Collections.IDictionary]) { $wf.on["pull_request"] } elseif (@($wf.on) -contains "pull_request") { @{} } else { $null }
        if ($null -eq $pr -and -not ($wf.on -is [System.Collections.IDictionary] -and $wf.on.ContainsKey("pull_request"))) { continue }
        $filtered = $pr -is [System.Collections.IDictionary] -and (@("paths", "paths-ignore", "branches", "branches-ignore") | Where-Object { $pr.ContainsKey($_) })
        if ($filtered) { continue }
        foreach ($n in $names) { $script:EveryPrJobs[$n] = $f.Name }
    }

    $script:Required = @(($script:Checks.rules | Where-Object { $_.type -eq "required_status_checks" }).parameters.required_status_checks)
    $script:PrRule = ($script:Review.rules | Where-Object { $_.type -eq "pull_request" }).parameters
}

Describe "main-checks ruleset" {
    It "targets the default branch and is active" {
        $script:Checks.conditions.ref_name.include | Should -Be @("~DEFAULT_BRANCH")
        $script:Checks.enforcement | Should -Be "active"
    }

    It "can't be bypassed by anyone" {
        @($script:Checks.bypass_actors).Count | Should -Be 0
    }

    It "blocks deleting and force-pushing main" {
        $types = @($script:Checks.rules | ForEach-Object { $_.type })
        $types | Should -Contain "deletion"
        $types | Should -Contain "non_fast_forward"
    }

    It "requires the what-if gate and the checks classic protection already required" {
        $contexts = @($script:Required | ForEach-Object { $_.context })
        foreach ($c in @("what-if", "checklist", "lint", "security-scan")) { $contexts | Should -Contain $c }
    }

    It "pins every check to GitHub Actions, so a posted commit status can't satisfy it" {
        foreach ($c in $script:Required) { $c.integration_id | Should -Be 15368 -Because "'$($c.context)' must come from an Actions job" }
    }

    It "only requires jobs that report on every pull request (<_>)" -ForEach @(
        (Get-Content -Raw (Join-Path $PSScriptRoot "../../.github/rulesets/main-checks.json") | ConvertFrom-Json -AsHashtable).rules |
            Where-Object { $_.type -eq "required_status_checks" } | ForEach-Object { $_.parameters.required_status_checks } | ForEach-Object { $_.context }
    ) {
        $script:EveryPrJobs.ContainsKey($_) | Should -BeTrue -Because "'$_' must be a job in a workflow with an unfiltered pull_request trigger"
    }

    It "requires names no two jobs share" {
        foreach ($c in $script:Required) {
            @($script:AllJobNames | Where-Object { $_ -eq $c.context }).Count | Should -Be 1 -Because "'$($c.context)' must name exactly one job"
        }
    }
}

Describe "main-review ruleset" {
    It "targets the default branch and is active" {
        $script:Review.conditions.ref_name.include | Should -Be @("~DEFAULT_BRANCH")
        $script:Review.enforcement | Should -Be "active"
    }

    It "needs one approval from a code owner, after the last push" {
        $script:PrRule.required_approving_review_count | Should -BeGreaterOrEqual 1
        $script:PrRule.require_code_owner_review | Should -BeTrue
        $script:PrRule.require_last_push_approval | Should -BeTrue
        $script:PrRule.dismiss_stale_reviews_on_push | Should -BeTrue
    }

    It "lets only repo admins bypass review, and only by merging a pull request" {
        $actors = @($script:Review.bypass_actors)
        $actors.Count | Should -Be 1
        $actors[0].actor_type | Should -Be "RepositoryRole"
        $actors[0].actor_id | Should -Be 5 -Because "5 is the repository admin role"
        $actors[0].bypass_mode | Should -Be "pull_request"
    }
}

Describe "release tag rulesets (plan PS-4, D4, Joel 2026-11-11)" {
    BeforeAll {
        $script:TagCreate = Get-Content -Raw (Join-Path $script:Repo ".github/rulesets/tags-release-create.json") | ConvertFrom-Json -AsHashtable
        $script:TagImmutable = Get-Content -Raw (Join-Path $script:Repo ".github/rulesets/tags-release-immutable.json") | ConvertFrom-Json -AsHashtable
    }

    It "both target tags and are active" {
        foreach ($r in @($script:TagCreate, $script:TagImmutable)) {
            $r.target | Should -Be "tag"
            $r.enforcement | Should -Be "active"
        }
    }

    It "only cloud-engineers and repo admins can create, move or delete prod/* and v* tags" {
        $script:TagCreate.conditions.ref_name.include | Should -Be @("refs/tags/prod/*", "refs/tags/v*")
        @($script:TagCreate.rules | ForEach-Object { $_.type }) | Should -Be @("creation", "update", "deletion")
        $actors = @($script:TagCreate.bypass_actors)
        $actors.Count | Should -Be 2
        $team = $actors | Where-Object actor_type -eq "Team"
        $team.actor_id | Should -Be 8760463 -Because "8760463 is PikeElectric/cloud-engineers"
        $admin = $actors | Where-Object actor_type -eq "RepositoryRole"
        $admin.actor_id | Should -Be 5 -Because "5 is the repository admin role"
        foreach ($a in $actors) { $a.bypass_mode | Should -Be "always" }
    }

    It "nobody, admins included, can move or delete a prod/* or semver v*.*.* tag" {
        $script:TagImmutable.conditions.ref_name.include | Should -Be @("refs/tags/prod/*", "refs/tags/v*.*.*")
        @($script:TagImmutable.rules | ForEach-Object { $_.type }) | Should -Be @("update", "deletion")
        @($script:TagImmutable.bypass_actors).Count | Should -Be 0
    }

    It "leaves the floating major tags (v1, v2) movable by the cloud team" {
        # app repos call the reusable workflows @v2, and v2 moves to each
        # new minor release; refs/tags/v*.*.* doesn't match refs/tags/v2.
        "refs/tags/v2" | Should -BeLike "refs/tags/v*"
        "refs/tags/v2" | Should -Not -BeLike "refs/tags/v*.*.*"
        "refs/tags/v2.2.0" | Should -BeLike "refs/tags/v*.*.*"
    }
}
