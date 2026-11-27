#Requires -Modules Pester

<#
.SYNOPSIS
Tests for .github/workflows/deploy-prod.yml and ci/units/prod-release.sh
(plan PS-3). No Azure or GitHub access needed; runs in CI.

.DESCRIPTION
Joel, 2026-11-11: prod deploys only through the pipeline, from a
`prod/YYYY.MM.DD-N` tag on a commit already on main, approved in the `prod`
environment, as id-iac-deploy-workloads-prod, granted units only. These pin
that shape in the workflow (trigger, guard, environment, identity, explicit
job results, the granted-list filter, no workflow_dispatch), and check the
script's tag guard, base-tag choice and filter against a throwaway git repo
and fixtures.

Run: Invoke-Pester ci/units/deploy-prod-workflow.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $script:Script = Join-Path $script:RepoRoot "ci/units/prod-release.sh"
    $script:Workflow = Get-Content -Raw (Join-Path $script:RepoRoot ".github/workflows/deploy-prod.yml")
    $script:UnitsWorkflow = Get-Content -Raw (Join-Path $script:RepoRoot ".github/workflows/deploy-units.yml")
    # The workflow without comment lines: the header explains why there's no
    # workflow_dispatch, and that mustn't count as having one.
    $script:Code = ($script:Workflow -split "`n" | Where-Object { $_ -notmatch '^\s*#' }) -join "`n"

    function Get-Job([string]$Name, [string]$Text = $script:Workflow) {
        # The job's block without comment lines (the next job's header
        # comment would otherwise count as part of this one).
        $block = [regex]::Match($Text, "(?ms)^  $([regex]::Escape($Name)):\r?\n.*?(?=^  [a-z][a-z-]*:\r?\n|\z)").Value
        ($block -split "`n" | Where-Object { $_ -notmatch '^\s*#' }) -join "`n"
    }
    function Get-If([string]$Job) {
        [regex]::Match($Job, "(?ms)^    if: >-\s*\n(.*?)\n    [a-z-]+:").Groups[1].Value
    }
    function Invoke-Release([string[]]$Arguments) {
        $out = & bash $script:Script @Arguments 2>$null
        [PSCustomObject]@{ ExitCode = $LASTEXITCODE; Out = ($out -join "`n") }
    }

    $script:Guard = Get-Job "guard"
    $script:Plan = Get-Job "plan"
    $script:Recheck = Get-Job "whatif-recheck"
    $script:Deploy = Get-Job "deploy"
    $script:Summary = Get-Job "summary"
}

Describe "deploy-prod.yml shape" {
    It "runs only on a pushed prod/* tag" {
        $script:Workflow | Should -Match "(?m)^on:\s*\n  push:\s*\n    tags: \['prod/\*'\]\s*$"
        $script:Code | Should -Not -Match "(?m)^\s+branches:"
        $script:Code | Should -Not -Match "pull_request:"
    }

    It "has no workflow_dispatch: what deploys is a tagged commit, never hand-picked inputs" {
        $script:Code | Should -Not -Match "workflow_dispatch"
        $script:Code | Should -Not -Match "repository_dispatch|workflow_call|schedule:"
    }

    It "runs one prod deploy at a time and never cancels one in flight" {
        $script:Workflow | Should -Match "(?m)^  group: deploy-prod$"
        $script:Workflow | Should -Match "(?m)^  cancel-in-progress: false$"
    }

    It "guards the tag: fetches main and refuses a tag not on it or misnamed" {
        $script:Guard | Should -Match "git fetch --no-tags origin \+refs/heads/main:refs/remotes/origin/main"
        $script:Guard | Should -Match 'prod-release.sh --check-tag "\$TAG" --main origin/main'
        $script:Guard | Should -Match 'TAG: \$\{\{ github.ref_name \}\}'
        $script:Guard | Should -Not -Match "azure/login|id-token"
    }

    It "plans from the last deployed prod/ tag, prod wave only, filtered to granted-prod-units.txt" {
        $script:Plan | Should -Match "needs: guard"
        $script:Plan | Should -Match "deployments\?environment=prod"
        $script:Plan | Should -Match 'prod-release.sh --previous "\$TAG" --deployed deployed.txt'
        $script:Plan | Should -Match 'prod-release.sh --affected --base "refs/tags/\$PREVIOUS" --granted ci/units/granted-prod-units.txt --held ci/units/held-prod-units.txt'
        $script:Plan | Should -Match "deploy-plan.sh --units affected-units.json --units-out all-deploy-units.json"
        $script:Plan | Should -Match "prod-release.sh --filter full-plan.json --units all-deploy-units.json\s*\\\s*\n\s*--granted ci/units/granted-prod-units.txt --held ci/units/held-prod-units.txt"
        $script:Plan | Should -Not -Match "azure/login|id-token"
    }

    It "re-checks the what-if as the read-only plan identity, in the plan environment" {
        $script:Recheck | Should -Match "environment: plan"
        $script:Recheck | Should -Match "client-id: \$\{\{ vars.AZURE_PLAN_CLIENT_ID \}\}"
        $script:Recheck | Should -Match "run-gate.sh --units deploy-units.json"
        $script:Recheck | Should -Match "provider-preflight.sh --units deploy-units.json"
        $script:Recheck | Should -Not -Match "AZURE_DEPLOY_PROD_CLIENT_ID|AZURE_DEPLOY_CLIENT_ID"
    }

    It "deploys in the prod environment as the prod deploy identity, and only there" {
        $script:Deploy | Should -Match "(?m)^    environment: prod$"
        $script:Deploy | Should -Match "client-id: \$\{\{ vars.AZURE_DEPLOY_PROD_CLIENT_ID \}\}"
        $script:Deploy | Should -Match "tenant-id: \$\{\{ vars.AZURE_TENANT_ID \}\}"
        $script:Deploy | Should -Not -Match "AZURE_DEPLOY_CLIENT_ID|AZURE_PLAN_CLIENT_ID|AZURE_ONBOARD_CLIENT_ID"
        ([regex]::Matches($script:Workflow, "AZURE_DEPLOY_PROD_CLIENT_ID")).Count | Should -Be 1 -Because "only the deploy job may sign in as the prod identity"
        ([regex]::Matches($script:Workflow, "(?m)^    environment: prod$")).Count | Should -Be 1
    }

    It "deploys only the prod wave, and re-checks each unit against granted-prod-units.txt" {
        $script:Deploy | Should -Match 'ALLOWLIST="ci/units/granted-prod-units.txt"'
        $script:Deploy | Should -Match 'is_granted\(\) \{ grep -qxF "\$1" "\$ALLOWLIST"; \}'
        $script:Deploy | Should -Match 'if is_granted "\$name"( && ! is_held "\$name")?; then'
        $script:Deploy | Should -Match "select\(.stage == ""prod""\)"
        # A missing list is empty, not an error that a later edit could turn into "deploy everything".
        $script:Deploy | Should -Match 'ALLOWLIST=/dev/null'
    }

    It "refuses a held unit again at deploy time, whatever the plan says (Joel, 2026-11-20)" {
        $script:Deploy | Should -Match 'HOLDLIST="ci/units/held-prod-units.txt"'
        $script:Deploy | Should -Match 'if is_granted "\$name" && ! is_held "\$name"; then'
        $script:Deploy | Should -Match 'elif is_held "\$name"; then'
        # A missing hold list holds nothing; it never blocks a release.
        $script:Deploy | Should -Match '\[ -f "\$HOLDLIST" \] \|\| HOLDLIST=/dev/null'
    }

    It "keeps deploy-units' per-unit timeout and stale-deployment cleanup" {
        $job = [int][regex]::Match($script:Deploy, "(?m)^    timeout-minutes: (\d+)").Groups[1].Value
        $unit = [int][regex]::Match($script:Deploy, "UNIT_TIMEOUT_MINUTES: (\d+)").Groups[1].Value
        $unit | Should -BeGreaterThan 0
        $unit | Should -BeLessThan $job
        $script:Deploy | Should -Match 'timeout [^\n]*"\$\{UNIT_TIMEOUT_MINUTES\}m" bash -c "\$command"'
        $script:Deploy | Should -Match '(?s)-eq 124.*?clear_stuck_deployment "\$resourceGroup" "\$subscriptionId"'
    }

    It "uses explicit job results, never the implicit success() (#398)" {
        $recheckIf = Get-If $script:Recheck
        $recheckIf | Should -Match "!cancelled\(\)"
        $recheckIf | Should -Match "needs.guard.result == 'success'"
        $recheckIf | Should -Match "needs.plan.result == 'success'"
        $recheckIf | Should -Match "needs.plan.outputs.deploy_count != '0'"

        $deployIf = Get-If $script:Deploy
        $script:Deploy | Should -Match "needs: \[guard, plan, whatif-recheck\]"
        $deployIf | Should -Match "!cancelled\(\)"
        $deployIf | Should -Match "needs.guard.result == 'success'"
        $deployIf | Should -Match "needs.plan.result == 'success'"
        $deployIf | Should -Match "needs.whatif-recheck.result == 'success'"
        $deployIf | Should -Match "needs.plan.outputs.deploy_count != '0'"
        $deployIf | Should -Not -Match "always\(\)"
    }

    It "always writes a summary with the tag, its message, the commit, the units and the results" {
        $script:Summary | Should -Match "if: \$\{\{ always\(\) \}\}"
        $script:Summary | Should -Match "needs: \[guard, plan, whatif-recheck, deploy\]"
        $script:Summary | Should -Match "%\(contents\)"
        $script:Summary | Should -Match "deploy-results.tsv"
        $script:Summary | Should -Match "Commit:"
        $script:Summary | Should -Not -Match "azure/login|id-token"
    }
}

Describe "deploy-units.yml leaves prod to deploy-prod.yml" {
    It "still deploys only the nonprod wave, and says prod deploys on the next prod/* tag" {
        $deploy = Get-Job "deploy" $script:UnitsWorkflow
        $deploy | Should -Match "environment: nonprod"
        $deploy | Should -Match "select\(.stage == ""nonprod""\)"
        $deploy | Should -Not -Match "AZURE_DEPLOY_PROD_CLIENT_ID|environment: prod"
        $deploy | Should -Match "prod units deploy on the next .{0,2}prod/\*.{0,2} tag via .{0,2}deploy-prod.yml"
    }
}

Describe "prod-release.sh" {
    BeforeAll {
        $script:Tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("prod-release-" + [guid]::NewGuid())
        New-Item -ItemType Directory $script:Tmp | Out-Null
    }
    AfterAll { Remove-Item -Recurse -Force $script:Tmp -ErrorAction SilentlyContinue }

    Context "--check-tag" {
        BeforeAll {
            $script:Git = Join-Path $script:Tmp "git"
            New-Item -ItemType Directory $script:Git | Out-Null
            $q = @("-C", $script:Git, "-c", "user.email=t@example.com", "-c", "user.name=t")
            & git init -q -b main $script:Git
            & git @q commit -q --allow-empty -m one
            & git @q tag -a prod/2026.11.12-1 -m "first"
            & git @q tag -a prod/latest -m "misnamed"
            & git @q checkout -q -b feature
            & git @q commit -q --allow-empty -m "not merged"
            & git @q tag -a prod/2026.11.12-2 -m "off main"
        }

        It "accepts a prod/YYYY.MM.DD-N tag on main and prints its commit" {
            $r = Invoke-Release @("--check-tag", "prod/2026.11.12-1", "--main", "main", "--root", $script:Git)
            $r.ExitCode | Should -Be 0
            $r.Out | Should -Be ((& git -C $script:Git rev-parse main) -join "")
        }

        It "refuses a tag whose commit isn't on main" {
            (Invoke-Release @("--check-tag", "prod/2026.11.12-2", "--main", "main", "--root", $script:Git)).ExitCode | Should -Be 1
        }

        It "refuses a misnamed tag: <_>" -ForEach @("prod/latest", "prod/2026.11.12", "prod/26.11.12-1", "prod/2026.11.12-1-hotfix", "v1.0.0") {
            (Invoke-Release @("--check-tag", $_, "--main", "main", "--root", $script:Git)).ExitCode | Should -Be 1
        }

        It "refuses when main hasn't been fetched" {
            (Invoke-Release @("--check-tag", "prod/2026.11.12-1", "--main", "origin/main", "--root", $script:Git)).ExitCode | Should -Be 1
        }
    }

    Context "--previous" {
        BeforeAll {
            $script:Deployed = Join-Path $script:Tmp "deployed.txt"
            Set-Content $script:Deployed @("prod/2026.11.12-1", "refs/tags/prod/2026.11.12-9", "prod/2026.11.13-1", "v2.2.0", "main")
        }

        It "picks the highest deployed tag below <tag> in version order: <expected>" -ForEach @(
            @{ tag = "prod/2026.11.12-10"; expected = "prod/2026.11.12-9" }
            @{ tag = "prod/2026.11.12-5"; expected = "prod/2026.11.12-1" }
            @{ tag = "prod/2026.11.14-1"; expected = "prod/2026.11.13-1" }
            @{ tag = "prod/2026.11.13-1"; expected = "prod/2026.11.12-9" }
        ) {
            (Invoke-Release @("--previous", $tag, "--deployed", $script:Deployed)).Out | Should -Be $expected
        }

        It "prints nothing when no earlier tag deployed (first-ever release)" {
            $r = Invoke-Release @("--previous", "prod/2026.11.12-1", "--deployed", $script:Deployed)
            $r.ExitCode | Should -Be 0
            $r.Out | Should -BeNullOrEmpty
        }

        It "skips tags that never deployed successfully" {
            $only = Join-Path $script:Tmp "only.txt"
            Set-Content $only @("prod/2026.11.10-1")
            (Invoke-Release @("--previous", "prod/2026.11.12-3", "--deployed", $only)).Out | Should -Be "prod/2026.11.10-1"
        }
    }

    Context "--filter" {
        BeforeAll {
            $script:PlanFile = Join-Path $script:Tmp "plan.json"
            @{
                mode = "dry-run"; deployCount = 3; errors = @(); skipped = @()
                waves = @(
                    @{ stage = "nonprod"; order = 1; requiresApproval = $false; units = @(@{ name = "a-dev"; path = "workloads/a/nonprod/rg-a-dev"; command = "az stack group create --name a-dev" }) }
                    @{ stage = "prod"; order = 2; requiresApproval = $true; units = @(
                        @{ name = "a-prod"; path = "workloads/a/prod/rg-a-prod"; command = "az stack group create --name a-prod" }
                        @{ name = "b-prod"; path = "workloads/b/prod/rg-b-prod"; command = "az stack group create --name b-prod" }) }
                )
            } | ConvertTo-Json -Depth 6 | Set-Content $script:PlanFile
            $script:UnitsFile = Join-Path $script:Tmp "units.json"
            @{ units = @(
                @{ name = "a-dev"; path = "workloads/a/nonprod/rg-a-dev" }
                @{ name = "a-prod"; path = "workloads/a/prod/rg-a-prod" }
                @{ name = "b-prod"; path = "workloads/b/prod/rg-b-prod" }) } | ConvertTo-Json -Depth 4 | Set-Content $script:UnitsFile

            function Invoke-Filter([string]$Granted, [string]$Held = "") {
                $po = Join-Path $script:Tmp "po.json"; $uo = Join-Path $script:Tmp "uo.json"
                $a = @("--filter", $script:PlanFile, "--units", $script:UnitsFile, "--granted", $Granted, "--plan-out", $po, "--units-out", $uo)
                if ($Held) { $a += @("--held", $Held) }
                $r = Invoke-Release $a
                [PSCustomObject]@{ ExitCode = $r.ExitCode; Plan = (Get-Content -Raw $po | ConvertFrom-Json); Units = (Get-Content -Raw $uo | ConvertFrom-Json) }
            }
        }

        It "keeps only the prod wave's granted units, for the plan and the re-check" {
            $granted = Join-Path $script:Tmp "granted.txt"
            Set-Content $granted @("# comment", "", "a-prod   # granted 2026-11-12", "a-dev")
            $r = Invoke-Filter $granted
            $r.ExitCode | Should -Be 0
            $r.Plan.deployCount | Should -Be 1
            @($r.Plan.waves).Count | Should -Be 1
            $r.Plan.waves[0].stage | Should -Be "prod"
            @($r.Plan.waves[0].units.name) | Should -Be @("a-prod")
            @($r.Units.units.name) | Should -Be @("a-prod")
            ($r.Plan.skipped | Where-Object name -eq "b-prod").reason | Should -Match "granted-prod-units.txt"
            ($r.Plan.skipped | Where-Object name -eq "a-dev").reason | Should -Match "deploy-units.yml"
        }

        It "skips a held unit even though it's granted, and says it's held" {
            $granted = Join-Path $script:Tmp "granted-both.txt"
            Set-Content $granted @("a-prod", "b-prod")
            $held = Join-Path $script:Tmp "held.txt"
            Set-Content $held @("# not prod-ready (Joel)", "b-prod   # held 2026-11-20")
            $r = Invoke-Filter $granted $held
            $r.ExitCode | Should -Be 0
            $r.Plan.deployCount | Should -Be 1
            @($r.Plan.waves[0].units.name) | Should -Be @("a-prod")
            @($r.Units.units.name) | Should -Be @("a-prod")
            ($r.Plan.skipped | Where-Object name -eq "b-prod").reason | Should -Match "held-prod-units.txt"
        }

        It "holds nothing when the hold list is missing" {
            $granted = Join-Path $script:Tmp "granted-both2.txt"
            Set-Content $granted @("a-prod", "b-prod")
            $r = Invoke-Filter $granted (Join-Path $script:Tmp "no-held.txt")
            $r.Plan.deployCount | Should -Be 2
        }

        It "treats a missing granted list as empty: nothing deploys" {
            $r = Invoke-Filter (Join-Path $script:Tmp "does-not-exist.txt")
            $r.ExitCode | Should -Be 0
            $r.Plan.deployCount | Should -Be 0
            @($r.Plan.waves).Count | Should -Be 0
            @($r.Units.units).Count | Should -Be 0
        }
    }

    Context "--affected (first-ever release)" {
        It "plans every granted unit, found by name" {
            $granted = Join-Path $script:Tmp "fixture-granted.txt"
            Set-Content $granted @("demo-nonprod-rg-demo-dev")
            $r = Invoke-Release @("--affected", "--granted", $granted, "--root", (Join-Path $PSScriptRoot "fixtures/repo"))
            $r.ExitCode | Should -Be 0
            $units = ($r.Out | ConvertFrom-Json).units
            @($units.name) | Should -Contain "demo-nonprod-rg-demo-dev"
            @($units | Where-Object name -eq "demo-nonprod-rg-demo-dev").reasons -join " " | Should -Match "changed"
        }
    }

    Context "--affected (a unit released from the hold)" {
        BeforeAll {
            # A git copy of the fixture repo whose base tag held the demo unit
            # and whose HEAD doesn't: nothing else in the unit changed.
            $script:HoldRepo = Join-Path $script:Tmp "hold-repo"
            Copy-Item -Recurse (Join-Path $PSScriptRoot "fixtures/repo") $script:HoldRepo
            $q = @("-C", $script:HoldRepo, "-c", "user.email=t@example.com", "-c", "user.name=t")
            New-Item -ItemType Directory -Force (Join-Path $script:HoldRepo "ci/units") | Out-Null
            $script:HoldFile = Join-Path $script:HoldRepo "ci/units/held-prod-units.txt"
            Set-Content $script:HoldFile @("# held for the test", "demo-nonprod-rg-demo-dev")
            & git init -q -b main $script:HoldRepo
            & git @q add -A
            & git @q commit -q -m base
            & git @q tag -a prod/2026.11.20-1 -m "base"
            Set-Content $script:HoldFile @("# released")
            & git @q commit -q -am "release the demo unit"
        }

        It "deploys a unit taken off the hold list, though nothing else in it changed" {
            $r = Invoke-Release @("--affected", "--base", "prod/2026.11.20-1", "--granted", $script:HoldFile, "--held", $script:HoldFile, "--root", $script:HoldRepo)
            $r.ExitCode | Should -Be 0
            @(($r.Out | ConvertFrom-Json).units.name) | Should -Contain "demo-nonprod-rg-demo-dev"
        }

        It "doesn't when the unit is still held" {
            $q = @("-C", $script:HoldRepo, "-c", "user.email=t@example.com", "-c", "user.name=t")
            Set-Content $script:HoldFile @("# held for the test", "demo-nonprod-rg-demo-dev")
            & git @q commit -q -am "hold it again"
            $r = Invoke-Release @("--affected", "--base", "prod/2026.11.20-1", "--granted", $script:HoldFile, "--held", $script:HoldFile, "--root", $script:HoldRepo)
            $r.ExitCode | Should -Be 0
            @(($r.Out | ConvertFrom-Json).units.name) | Should -Not -Contain "demo-nonprod-rg-demo-dev"
        }
    }
}
