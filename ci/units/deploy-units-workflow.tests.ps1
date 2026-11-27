#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for .github/workflows/deploy-units.yml's deploy timeouts. No
Azure access needed; runs in CI.

.DESCRIPTION
Found 2026-11-01: the deploy job had no timeout. A Postgres create that hung
for 3.5 hours (2026-10-30) held the deploy-units queue (cancel-in-progress:
false), so the run behind it took 6.6 hours. These pin the per-unit timeout,
the cancel of the Azure-side deployment when it fires, and the job backstop,
and check on the CI runner (Ubuntu; skipped where `timeout` is missing) that
the wrapper returns the exit codes the workflow branches on.

Run: Invoke-Pester ci/units/deploy-units-workflow.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $script:Workflow = Get-Content -Raw (Join-Path $script:RepoRoot ".github/workflows/deploy-units.yml")
    # The deploy job's block: from "  deploy:" to the next top-level job or EOF.
    $script:DeployJob = [regex]::Match($script:Workflow, "(?ms)^  deploy:\r?\n.*?(?=^  [a-z][a-z-]*:\r?\n|\z)").Value
}

Describe "deploy-units.yml deploy timeouts" {
    It "gives the deploy job a timeout-minutes backstop" {
        $script:DeployJob | Should -Match "(?m)^    timeout-minutes: \d+"
    }

    It "sets a per-unit timeout shorter than the job's" {
        $job = [int][regex]::Match($script:DeployJob, "(?m)^    timeout-minutes: (\d+)").Groups[1].Value
        $unit = [int][regex]::Match($script:DeployJob, "UNIT_TIMEOUT_MINUTES: (\d+)").Groups[1].Value
        $unit | Should -BeGreaterThan 0
        $unit | Should -BeLessThan $job
    }

    It "runs each unit's command under timeout" {
        $script:DeployJob | Should -Match 'timeout [^\n]*"\$\{UNIT_TIMEOUT_MINUTES\}m" bash -c "\$command"'
    }

    It "cancels the Azure deployment when a unit times out" {
        $script:DeployJob | Should -Match '(?s)-eq 124.*?clear_stuck_deployment "\$resourceGroup" "\$subscriptionId"'
    }
}

Describe "deploy-units.yml new-app onboarding (O5)" {
    BeforeAll {
        function Get-Job([string]$Name) {
            # The job's block without comment lines (the next job's header
            # comment would otherwise count as part of this one).
            $block = [regex]::Match($script:Workflow, "(?ms)^  $([regex]::Escape($Name)):\r?\n.*?(?=^  [a-z][a-z-]*:\r?\n|\z)").Value
            ($block -split "`n" | Where-Object { $_ -notmatch '^\s*#' }) -join "`n"
        }
        $script:Onboard = Get-Job "onboard"
        $script:Recheck = Get-Job "whatif-recheck"
        $script:Outputs = Get-Job "app-outputs"
    }

    It "the plan job lists the units to onboard and ships the list with the plan" {
        $plan = Get-Job "plan"
        $plan | Should -Match "onboard_count: \$\{\{ steps.onboard.outputs.onboard_count \}\}"
        $plan | Should -Match "onboard-units.sh --plan deploy-plan.json --changed changed-files.tsv --units all-units.json > onboard.json"
        $plan | Should -Match 'git diff --name-status --no-renames "\$BEFORE" HEAD > changed-files.tsv'
        $plan | Should -Match "validate-units.sh --json > all-units.json"
        $plan | Should -Match "onboard_new_count: \$\{\{ steps.onboard.outputs.onboard_new_count \}\}"
        $plan | Should -Match "(?m)^\s+onboard.json$"
    }

    It "onboards as id-iac-onboard-nonprod, in its main-only environment, only when there's something to onboard" {
        $script:Onboard | Should -Match "needs: plan"
        $script:Onboard | Should -Match "environment: nonprod-onboarding"
        $script:Onboard | Should -Match "client-id: \$\{\{ vars.AZURE_ONBOARD_CLIENT_ID \}\}"
        $script:Onboard | Should -Match "needs.plan.outputs.onboard_count != '0'"
        $script:Onboard | Should -Match "onboard-units.sh --apply onboard.json"
    }

    It "re-checks the what-if only after onboarding succeeded or wasn't needed" {
        $script:Recheck | Should -Match "needs: \[plan, onboard\]"
        $script:Recheck | Should -Match "needs.onboard.result == 'success' \|\| needs.onboard.result == 'skipped'"
        $script:Recheck | Should -Match "needs.plan.result == 'success'"
    }

    It "deploys only after the re-check, as before" {
        $script:DeployJob | Should -Match "needs: \[plan, whatif-recheck\]"
    }

    It "still deploys when onboard was skipped: no implicit success(), the re-check's own result instead (2026-11-10)" {
        # onboard is an ancestor through whatif-recheck and is skipped when
        # there's nothing to onboard; a skipped ancestor makes the implicit
        # success() false, which skipped every such deploy from O5 on.
        $if = [regex]::Match($script:DeployJob, "(?ms)^    if: >-\s*\n(.*?)\n    environment:").Groups[1].Value
        $if | Should -Match "!cancelled\(\)"
        $if | Should -Match "needs.whatif-recheck.result == 'success'"
        $if | Should -Match "needs.plan.result == 'success'"
        $if | Should -Match "needs.plan.outputs.deploy_count != '0'"
    }

    It "hands off only newly onboarded units, never a re-applied grant (O7), and only after a good deploy" {
        $script:Outputs | Should -Match "needs.plan.outputs.onboard_new_count != '0'"
        $script:Outputs | Should -Match "needs.deploy.result == 'success'"
        $script:Outputs | Should -Not -Match "needs.plan.outputs.onboard_count"
    }

    It "reads app outputs as the read-only plan identity, after the deploy" {
        $script:Outputs | Should -Match "needs: \[plan, deploy\]"
        $script:Outputs | Should -Match "environment: plan"
        $script:Outputs | Should -Match "AZURE_PLAN_CLIENT_ID"
        $script:Outputs | Should -Not -Match "AZURE_DEPLOY_CLIENT_ID|AZURE_ONBOARD_CLIENT_ID"
    }

    It "never writes to an app repo: no wire-app job, no repo App token (Joel, 2026-11-24)" {
        $script:Workflow | Should -Not -Match "(?m)^  wire-app:"
        $script:Workflow | Should -Not -Match "REPO_REQUEST_APP|create-github-app-token|--wire"
        $script:Outputs | Should -Match "onboard-units.sh --outputs onboard.json --tenant .+ --markdown .+GITHUB_STEP_SUMMARY"
    }

    It "never gives the onboarding identity's job the deploy identity" {
        $script:Onboard | Should -Not -Match "AZURE_DEPLOY_CLIENT_ID|AZURE_PLAN_CLIENT_ID"
    }
}

Describe "deploy-units.yml diffs from the last successful deploy (2026-11-13)" {
    BeforeAll {
        $script:PlanJob = [regex]::Match($script:Workflow, "(?ms)^  plan:\r?\n.*?(?=^  [a-z][a-z-]*:\r?\n|\z)").Value
        $script:RecheckJob = [regex]::Match($script:Workflow, "(?ms)^  whatif-recheck:\r?\n.*?(?=^  [a-z][a-z-]*:\r?\n|\z)").Value
    }

    It "takes the plan's base from deploy-base.sh, never github.event.before alone" {
        $script:PlanJob | Should -Match 'BEFORE=\$\(bash ci/units/deploy-base.sh --repo'
        $script:PlanJob | Should -Match '--run-id "\$\{\{ github.run_id \}\}"'
        $script:PlanJob | Should -Match 'affected-units.sh --base "\$BEFORE"'
        $script:PlanJob | Should -Match 'git diff --name-status --no-renames "\$BEFORE" HEAD'
        $script:PlanJob | Should -Not -Match '(?m)^\s+BEFORE: \$\{\{ github.event.before \}\}'
    }

    It "gives the plan job read access to runs, and nothing it didn't have" {
        $script:PlanJob | Should -Match "(?m)^      actions: read"
        $script:PlanJob | Should -Match "(?m)^      contents: read"
        $script:PlanJob | Should -Not -Match "(?m)^      [a-z-]+: write"
    }

    It "publishes the base, and the re-check carries forward the overrides of every PR from it" {
        $script:PlanJob | Should -Match 'base: \$\{\{ steps.affected.outputs.base \}\}'
        $script:RecheckJob | Should -Match 'BASE: \$\{\{ needs.plan.outputs.base \}\}'
        $script:RecheckJob | Should -Match 'compare/\$\{BASE\}\.\.\.\$\{\{ github.sha \}\}'
        $script:RecheckJob | Should -Match 'for sha in \$COMMITS'
    }
}

Describe "deploy-base.sh" {
    BeforeAll {
        $script:Script = Join-Path $script:RepoRoot "ci/units/deploy-base.sh"
        # A repo with five commits on main: c1..c5, HEAD at c5.
        $script:Git = Join-Path $TestDrive "repo"
        New-Item -ItemType Directory -Path $script:Git | Out-Null
        Push-Location $script:Git
        & git init -q -b main
        & git config user.email t@example.com; & git config user.name t
        $script:C = @{}
        foreach ($i in 1..5) {
            Set-Content -Path "f$i" -Value $i
            & git add . ; & git commit -q -m "c$i"
            $script:C[$i] = (& git rev-parse HEAD).Trim()
        }
        # A commit off main, as after a force-push.
        & git checkout -q -b side $script:C[2]; Set-Content x 1; & git add . ; & git commit -q -m side
        $script:Side = (& git rev-parse HEAD).Trim()
        & git checkout -q main
        Pop-Location

        # Fake gh: prints $FAKE_GH_SHA for the runs query (as --jq would), or fails.
        $script:FakeGh = Join-Path $TestDrive "gh"
        Set-Content -Path $script:FakeGh -Value @'
#!/usr/bin/env bash
echo "$*" >> "$FAKE_GH_LOG"
[ "${FAKE_GH_FAIL:-}" = "1" ] && exit 1
case "$*" in
  *"actions/workflows/deploy-units.yml/runs"*"--jq"*) echo "${FAKE_GH_SHA:-}" ;;
  *) exit 1 ;;
esac
'@
        & chmod +x $script:FakeGh

        function Invoke-Base {
            param([string]$Sha = "", [string]$Before = "", [switch]$Fail)
            $env:DEPLOY_BASE_GH = $script:FakeGh
            $env:FAKE_GH_SHA = $Sha
            $env:FAKE_GH_FAIL = if ($Fail) { "1" } else { "" }
            $env:FAKE_GH_LOG = Join-Path $TestDrive "gh-$([guid]::NewGuid()).log"
            $err = Join-Path $TestDrive "err-$([guid]::NewGuid())"
            Push-Location $script:Git
            try {
                $out = & bash $script:Script --repo PikeElectric/pike-platform --run-id 42 --before $Before 2> $err
                $code = $LASTEXITCODE
            } finally {
                Pop-Location
                Remove-Item Env:DEPLOY_BASE_GH, Env:FAKE_GH_SHA, Env:FAKE_GH_FAIL -ErrorAction SilentlyContinue
            }
            [pscustomobject]@{
                Out = ($out -join "`n").Trim(); Code = $code
                Err = (Get-Content $err -Raw -ErrorAction SilentlyContinue)
                Gh = (Get-Content $env:FAKE_GH_LOG -Raw -ErrorAction SilentlyContinue)
            }
        }
    }

    It "uses the last successful run's commit, so a cancelled merge's units are in this diff" {
        # c4's run was cancelled while waiting; c3's succeeded; this run is c5.
        $r = Invoke-Base -Sha $script:C[3] -Before $script:C[4]
        $r.Code | Should -Be 0
        $r.Out | Should -Be $script:C[3]
        $r.Err | Should -Match "2 commit\(s\) up to this merge"
    }

    It "asks only for successful push runs on main, leaving out this run" {
        $r = Invoke-Base -Sha $script:C[3] -Before $script:C[4]
        $r.Gh | Should -Match "repos/PikeElectric/pike-platform/actions/workflows/deploy-units.yml/runs\?branch=main&event=push&status=success"
        $r.Gh | Should -Match 'select\(.id != 42 and .conclusion == "success"\)'
    }

    It "is the previous tip when the last run succeeded (one merge, as before)" {
        $r = Invoke-Base -Sha $script:C[4] -Before $script:C[4]
        $r.Out | Should -Be $script:C[4]
        $r.Err | Should -Not -Match "::warning::"
    }

    It "falls back to --before with a warning when <Case>" -ForEach @(
        @{ Case = "no successful run is found"; Sha = ""; Fail = $false; Warn = "no successful deploy-units run" }
        @{ Case = "the API call fails"; Sha = ""; Fail = $true; Warn = "couldn't list deploy-units runs" }
        @{ Case = "the commit isn't in the clone"; Sha = "0123456789abcdef0123456789abcdef01234567"; Fail = $false; Warn = "isn't in this clone" }
    ) {
        $r = Invoke-Base -Sha $Sha -Before $script:C[4] -Fail:$Fail
        $r.Code | Should -Be 0
        $r.Out | Should -Be $script:C[4]
        $r.Err | Should -Match "::warning::deploy-units: .*$([regex]::Escape($Warn))"
    }

    It "falls back when the last successful commit isn't an ancestor of HEAD (main rewritten)" {
        $r = Invoke-Base -Sha $script:Side -Before $script:C[4]
        $r.Out | Should -Be $script:C[4]
        $r.Err | Should -Match "isn't an ancestor of HEAD"
    }

    It "falls back to HEAD~1 when --before is <Case>" -ForEach @(
        @{ Case = "empty"; Before = "" }
        @{ Case = "all zeros"; Before = "0000000000000000000000000000000000000000" }
    ) {
        $r = Invoke-Base -Sha "" -Before $Before
        $r.Out | Should -Be "HEAD~1"
    }

    It "requires --repo and --run-id" {
        Push-Location $script:Git
        try { & bash $script:Script --before x 2>$null; $LASTEXITCODE | Should -Be 2 } finally { Pop-Location }
    }
}

Describe "the timeout wrapper's exit codes" -Skip:(-not (Get-Command timeout -ErrorAction SilentlyContinue)) {
    It "returns 124 for a command that outruns it" {
        & timeout --signal=TERM --kill-after=5 1s bash -c "sleep 5"
        $LASTEXITCODE | Should -Be 124
    }

    It "passes a failing command's own exit code through" {
        & timeout --signal=TERM --kill-after=5 10s bash -c "exit 3"
        $LASTEXITCODE | Should -Be 3
    }
}
