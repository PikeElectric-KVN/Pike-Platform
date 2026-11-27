#Requires -Modules Pester

<#
.SYNOPSIS
Tests for ci/units/run-job.sh and .github/workflows/run-job.yml (ADR-0013
Phase 2, the audited "run job"). No Azure access: az is a stub that records
every call.

.DESCRIPTION
Pins that only a job registered for the environment can be started, never an
event job or an ambiguous name; that the start sends no body (the start API's
template override would let a caller run anything as the job's identity);
that polling uses only the execution history D5's role allows; that who ran
what lands in the job summary; and that the workflow runs from main in its
reviewed environment with inputs reaching scripts only through env.

Run: Invoke-Pester ci/units/run-job.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Repo = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $script:Script = Join-Path $PSScriptRoot "run-job.sh"
    $script:Sub = "22222222-2222-2222-2222-222222222222"

    function New-Root {
        $root = Join-Path $TestDrive ([guid]::NewGuid().ToString())
        foreach ($u in @(
            @{ path = "workloads/mdm/nonprod/rg-mdm-dev"; rg = "rg-mdm-dev"; env = "dev" },
            @{ path = "workloads/mdm/nonprod/rg-mdm-qa"; rg = "rg-mdm-qa"; env = "qa" }
        )) {
            $dir = Join-Path $root $u.path
            New-Item -ItemType Directory -Path $dir -Force | Out-Null
            @{ name = "x"; resourceGroup = $u.rg; subscriptionId = $script:Sub } | ConvertTo-Json | Set-Content (Join-Path $dir "unit.json")
            @{ '$comment' = "GENERATED"; source = "x"; environment = $u.env; jobs = @(
                @{ name = "transaction-log-archive"; triggerType = "Schedule"; cronExpression = "30 0 * * *"; replicaTimeout = 3600; after = @() }
                @{ name = "resubmit"; triggerType = "Manual"; replicaTimeout = 600; after = @() }
                @{ name = "b2-canary"; triggerType = "Event"; replicaTimeout = 300; after = @() }
            ) } | ConvertTo-Json -Depth 5 | Set-Content (Join-Path $dir "jobs.json")
        }
        return $root
    }

    function Invoke-RunJob {
        param([string]$Root, [string[]]$Arguments, [string]$Status = "Succeeded")
        $bin = Join-Path $Root "bin"
        New-Item -ItemType Directory -Path $bin -Force | Out-Null
        @"
#!/usr/bin/env bash
echo "`$*" >> "$Root/az.log"
case "`$*" in
  *"--method post"*"/start?"*) echo "transaction-log-archive-abc12" ;;
  *"/executions?"*) echo '{"value":[{"name":"transaction-log-archive-abc12","properties":{"status":"$Status"}}]}' ;;
  *"--query properties.configuration.replicaTimeout"*) echo 60 ;;
  *) echo "unexpected: `$*" >&2; exit 9 ;;
esac
"@ | Set-Content (Join-Path $bin "az")
        & chmod +x (Join-Path $bin "az")
        $summary = Join-Path $Root "summary.md"
        $old = @{ PIKE_REPO_ROOT = $env:PIKE_REPO_ROOT; POLL_SECONDS = $env:POLL_SECONDS; PATH = $env:PATH }
        $env:PIKE_REPO_ROOT = $Root; $env:POLL_SECONDS = "0"; $env:PATH = "${bin}:$($env:PATH)"
        try { $out = & bash $script:Script @Arguments --summary $summary 2>&1; $code = $LASTEXITCODE }
        finally { foreach ($k in $old.Keys) { Set-Item "env:$k" $old[$k] } }
        return [PSCustomObject]@{
            ExitCode = $code; Output = ($out -join "`n")
            Calls = @(if (Test-Path "$Root/az.log") { Get-Content "$Root/az.log" })
            Summary = if (Test-Path $summary) { Get-Content -Raw $summary } else { "" }
        }
    }
    $script:Workflow = Get-Content -Raw (Join-Path $script:Repo ".github/workflows/run-job.yml")
}

Describe "run-job.sh --resolve" {
    It "finds a registered job by its unit's environment, without calling Azure" {
        $root = New-Root
        $r = Invoke-RunJob $root @("--resolve", "--job", "transaction-log-archive", "--environment", "qa")
        $r.ExitCode | Should -Be 0 -Because $r.Output
        $r.Output | Should -Match "(?m)^resource-group=rg-mdm-qa$"
        $r.Output | Should -Match "(?m)^subscription=$($script:Sub)$"
        $r.Output | Should -Match "(?m)^unit=workloads/mdm/nonprod/rg-mdm-qa$"
        $r.Calls | Should -HaveCount 0
    }

    It "refuses a job that isn't registered, naming the startable ones" {
        $r = Invoke-RunJob (New-Root) @("--resolve", "--job", "hcm-extractor", "--environment", "dev")
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "isn't a registered job in dev"
        $r.Output | Should -Match "resubmit, transaction-log-archive"
        $r.Output | Should -Not -Match "b2-canary, " -Because "event jobs aren't startable"
    }

    It "refuses an event job: it runs per message" {
        $r = Invoke-RunJob (New-Root) @("--resolve", "--job", "b2-canary", "--environment", "dev")
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "event job"
    }

    It "refuses a name two units register in one environment" {
        $root = New-Root
        $dup = Join-Path $root "workloads/other/nonprod/rg-other-dev"
        New-Item -ItemType Directory -Path $dup -Force | Out-Null
        Copy-Item (Join-Path $root "workloads/mdm/nonprod/rg-mdm-dev/*") $dup
        $r = Invoke-RunJob $root @("--resolve", "--job", "resubmit", "--environment", "dev")
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "more than one dev unit"
    }

    It "refuses a name that isn't a job name before it reaches anything" -ForEach @(@{ Name = "../x" }, @{ Name = "a b" }, @{ Name = "X" }) {
        (Invoke-RunJob (New-Root) @("--resolve", "--job", $Name, "--environment", "dev")).ExitCode | Should -Be 2
    }
}

Describe "run-job.sh --start" {
    It "starts with no body, polls the execution history, and records who ran what" {
        $r = Invoke-RunJob (New-Root) @("--start", "--subscription", $script:Sub, "--resource-group", "rg-mdm-dev", "--job", "transaction-log-archive", "--actor", "jschrock")
        $r.ExitCode | Should -Be 0 -Because $r.Output
        $post = @($r.Calls | Where-Object { $_ -match "--method post" })
        $post | Should -HaveCount 1
        $post[0] | Should -Match "jobs/transaction-log-archive/start\?api-version="
        $post[0] | Should -Not -Match "--body" -Because "no template override, ever (D5)"
        $r.Calls | Where-Object { $_ -match "listSecrets|/execution/|--method (patch|put|delete)" } | Should -BeNullOrEmpty
        $r.Summary | Should -Match "Started by \| jschrock"
        $r.Summary | Should -Match "Execution \| ``transaction-log-archive-abc12``"
        $r.Summary | Should -Match "Result \| Succeeded"
    }

    It "fails, pointing at the logs, when the execution fails" {
        $r = Invoke-RunJob (New-Root) @("--start", "--subscription", $script:Sub, "--resource-group", "rg-mdm-dev", "--job", "transaction-log-archive") -Status "Failed"
        $r.ExitCode | Should -Be 1
        $r.Summary | Should -Match "ContainerAppConsoleLogs_CL"
    }

    It "doesn't wait with --no-wait" {
        $r = Invoke-RunJob (New-Root) @("--start", "--subscription", $script:Sub, "--resource-group", "rg-mdm-dev", "--job", "transaction-log-archive", "--no-wait")
        $r.ExitCode | Should -Be 0
        $r.Calls | Where-Object { $_ -match "/executions\?" } | Should -BeNullOrEmpty
    }
}

Describe "run-job.yml" {
    It "is manual only, and refuses any ref but main" {
        $script:Workflow | Should -Match '(?m)^on:\s*\n\s+workflow_dispatch:'
        $script:Workflow | Should -Not -Match '(?m)^\s+(schedule|push|pull_request):'
        $script:Workflow | Should -Match "if: github.ref != 'refs/heads/main'"
    }

    It "runs in the reviewed run-job-nonprod environment, the one the identity trusts" {
        $script:Workflow | Should -Match '(?m)^\s+environment: run-job-nonprod\s*$'
        $script:Workflow | Should -Match 'client-id: \$\{\{ vars.RUN_JOB_CLIENT_ID \}\}'
    }

    It "passes inputs to scripts through env only" {
        $runs = [regex]::Matches($script:Workflow, '(?ms)^\s+run: \|?\s*\n?(.*?)(?=^\s+- name:|\z)') | ForEach-Object { $_.Groups[1].Value }
        foreach ($r in $runs) { $r | Should -Not -Match '\$\{\{ inputs\.' }
    }

    It "never sends a start body" {
        $script:Workflow | Should -Not -Match '--body'
    }

    It "queues runs of one job and asks for nothing more than an OIDC token and contents" {
        $script:Workflow | Should -Match 'group: run-job-\$\{\{ inputs.environment \}\}-\$\{\{ inputs.job \}\}'
        $script:Workflow | Should -Match 'cancel-in-progress: false'
        $script:Workflow | Should -Match '(?m)^permissions:\s*\n\s+contents: read\s*\n\s+id-token: write\s*$'
    }
}
