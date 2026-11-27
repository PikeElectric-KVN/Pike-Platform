#Requires -Modules Pester

<#
.SYNOPSIS
Tests for ci/b2-canary (check.sh, dev.yaml, the app) and its workflow and
unit wiring. No Azure access: az and curl are stubs on PATH that play the
Container Apps, Service Bus management and Service Bus REST APIs.

.DESCRIPTION
Joel, 2026-11-13: build-deploy's trigger-type Event (plan B2) is proven by a
platform-owned canary job in MDM dev, not by converting an MDM job. These pin
what makes the proof mean something and keep it safe:
- the workflow deploys at a released, dated build-deploy version (never
  @main or @v2), with trigger-type Event and platform bindings, from main
  only, through the b2-canary environment;
- the scale rule's queue is one the unit declares and grants the canary
  receive on, and the unit's identity trusts that same environment in
  pike-platform;
- check.sh refuses to start on a non-Event job or a non-empty queue, sends N
  recognisable messages, needs N succeeded executions and an empty queue,
  fails on any failed execution, and then checks nothing more starts.

Run: Invoke-Pester ci/b2-canary/b2-canary.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Here = $PSScriptRoot
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path

    function script:Read-Yaml {
        param([string]$Path)
        $json = & ruby -ryaml -rjson -e 'd = YAML.load_file(ARGV[0]); d["on"] = d.delete(true) if d.key?(true); puts JSON.dump(d)' $Path
        if ($LASTEXITCODE -ne 0) { throw "could not parse $Path" }
        return $json | ConvertFrom-Json -AsHashtable
    }

    $script:Workflow = Read-Yaml (Join-Path $script:RepoRoot ".github/workflows/b2-canary.yml")
    $script:Config = Read-Yaml (Join-Path $script:Here "dev.yaml")
    $script:Changelog = Get-Content -Raw (Join-Path $script:RepoRoot "golden-paths/build-deploy/CHANGELOG.md")

    $unitParams = Join-Path $script:RepoRoot "workloads/mdm/nonprod/rg-mdm-dev/main.bicepparam"
    $out = & az bicep build-params --file $unitParams --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build-params failed for rg-mdm-dev" }
    $script:UnitParams = (($out | Out-String | ConvertFrom-Json).parametersJson | ConvertFrom-Json -AsHashtable).parameters
    $script:Canary = @($script:UnitParams.components.value | Where-Object { $_.appName -eq "b2-canary" })[0]

    # Stubs. State lives in $env:FAKE_DIR; every call is appended to calls.log.
    $script:Bin = Join-Path $TestDrive "bin"
    New-Item -ItemType Directory -Force $script:Bin | Out-Null
    Set-Content -Path (Join-Path $script:Bin "az") -Value @'
#!/usr/bin/env bash
echo "az $*" >> "$FAKE_DIR/calls.log"
rg=/subscriptions/ad482d17-e1b7-496f-9d97-f56b905c6530/resourceGroups/rg-mdm-dev/providers
# Each sequence file holds one response per line; the last line repeats.
next() {
  local n; n=$(cat "$FAKE_DIR/$1.pos" 2>/dev/null || echo 0); n=$((n + 1)); echo "$n" > "$FAKE_DIR/$1.pos"
  local total; total=$(wc -l < "$FAKE_DIR/$1")
  [ "$n" -gt "$total" ] && n=$total
  sed -n "${n}p" "$FAKE_DIR/$1"
}
case "$*" in
  *get-access-token*) echo "fake-token" ;;
  *"$rg/Microsoft.App/jobs/b2-canary/executions?"*) next executions ;;
  *"$rg/Microsoft.App/jobs/b2-canary?"*) printf '{"properties":{"configuration":{"triggerType":"%s"}}}\n' "$(cat "$FAKE_DIR/trigger")" ;;
  *"$rg/Microsoft.ServiceBus/namespaces/sb-mdm-dev-eastus2-001/queues/b2-canary?"*)
    printf '{"properties":{"countDetails":{"activeMessageCount":%s}}}\n' "$(next active)" ;;
  *) echo "unexpected az call: $*" >&2; exit 1 ;;
esac
'@
    Set-Content -Path (Join-Path $script:Bin "curl") -Value @'
#!/usr/bin/env bash
method=GET; out=""; url=""; data=""; hdrs=()
while [ $# -gt 0 ]; do
  case "$1" in
    -X) method="$2"; shift 2 ;;
    -o) out="$2"; shift 2 ;;
    -w) shift 2 ;;
    -H) hdrs+=("$2"); shift 2 ;;
    --data) data="$2"; shift 2 ;;
    -sS) shift ;;
    *) url="$1"; shift ;;
  esac
done
printf '%s %s | %s | %s\n' "$method" "$url" "$(IFS='^'; echo "${hdrs[*]}")" "$data" >> "$FAKE_DIR/calls.log"
[ -n "$out" ] && : > "$out"
cat "$FAKE_DIR/send-code" 2>/dev/null || printf 201
'@
    & chmod +x (Join-Path $script:Bin "az") (Join-Path $script:Bin "curl")

    function script:Executions {
        param([string[]]$Statuses)
        $i = 0
        $value = @($Statuses | ForEach-Object { $i++; @{ name = "b2-canary-e$i"; properties = @{ status = $_; startTime = "2099-01-01T00:00:0$($i)Z" } } })
        return (@{ value = $value } | ConvertTo-Json -Depth 5 -Compress)
    }

    function script:Invoke-Check {
        param(
            [string]$Trigger = "Event",
            [string[]]$Active = @("0"),
            [string[]]$ExecutionPolls = @(),
            [string]$SendCode = "201",
            [string[]]$Extra = @()
        )
        $dir = Join-Path $TestDrive ([guid]::NewGuid())
        New-Item -ItemType Directory $dir | Out-Null
        Set-Content (Join-Path $dir "trigger") $Trigger
        Set-Content (Join-Path $dir "active") ($Active -join "`n")
        Set-Content (Join-Path $dir "executions") ($ExecutionPolls -join "`n")
        Set-Content (Join-Path $dir "send-code") $SendCode -NoNewline
        New-Item (Join-Path $dir "calls.log") | Out-Null
        $summary = Join-Path $dir "summary.md"
        $oldPath = $env:PATH
        try {
            $env:PATH = "$($script:Bin):$oldPath"
            $env:FAKE_DIR = $dir
            $env:POLL_SECONDS = "0"
            $env:SETTLE_SECONDS = "0"
            $arguments = @(
                "--subscription", "ad482d17-e1b7-496f-9d97-f56b905c6530", "--resource-group", "rg-mdm-dev",
                "--job", "b2-canary", "--namespace", "sb-mdm-dev-eastus2-001", "--queue", "b2-canary",
                "--run-id", "42-1", "--count", "3", "--summary", $summary
            ) + $Extra
            $output = & bash (Join-Path $script:Here "check.sh") @arguments 2>&1
            $code = $LASTEXITCODE
        } finally {
            $env:PATH = $oldPath
            Remove-Item Env:FAKE_DIR, Env:POLL_SECONDS, Env:SETTLE_SECONDS -ErrorAction SilentlyContinue
        }
        [pscustomobject]@{
            Code    = $code
            Output  = ($output -join "`n")
            Summary = if (Test-Path $summary) { Get-Content -Raw $summary } else { "" }
            Calls   = @(Get-Content (Join-Path $dir "calls.log"))
        }
    }
}

Describe "b2-canary.yml" {
    BeforeAll {
        $script:Deploy = $script:Workflow.jobs.deploy
        $script:Check = $script:Workflow.jobs.check
    }

    It "deploys with a released, dated build-deploy version, never @main or @v2" {
        $script:Deploy.uses | Should -Match '^PikeElectric/pike-platform/\.github/workflows/build-deploy-container-apps-job\.yml@v\d+\.\d+\.\d+$'
        $version = ($script:Deploy.uses -split '@')[-1]
        $script:Changelog | Should -Match ("(?m)^## " + [regex]::Escape($version) + " \(\d{4}-\d{2}-\d{2}\)")
    }

    It "deploys the canary as an Event job with platform bindings and its config file" {
        $with = $script:Deploy.with
        $with.'trigger-type' | Should -Be "Event"
        $with.'platform-bindings' | Should -BeTrue
        $with.'config-file' | Should -Be "ci/b2-canary/dev.yaml"
        $with.'app-name' | Should -Be "b2-canary"
        $with.Keys | Should -Not -Contain "cron-expression"
        $with.Keys | Should -Not -Contain "run-after-deploy"
    }

    It "uses the b2-canary environment and prefixed variables, so nothing falls back to the repo's AZURE_CLIENT_ID" {
        $script:Deploy.with.environment | Should -Be "b2-canary"
        $script:Deploy.with.'vars-prefix' | Should -Be "B2_CANARY_"
        $script:Check.environment | Should -Be "b2-canary"
        $login = @($script:Check.steps | Where-Object { $_.uses -like "azure/login@*" })[0]
        $login.with.'client-id' | Should -Be '${{ vars.B2_CANARY_AZURE_CLIENT_ID }}'
    }

    It "runs from main only" {
        $script:Workflow.on.push.branches | Should -Be @("main")
        $script:Deploy.needs | Should -Be "guard"
        $script:Workflow.jobs.guard.steps[0].if | Should -Be "github.ref != 'refs/heads/main'"
    }

    It "checks after the deploy, against the job and queue the unit declares" {
        $script:Check.needs | Should -Be "deploy"
        $run = @($script:Check.steps | Where-Object { $_.run })[0].run
        $run | Should -Match "check\.sh"
        $run | Should -Match "--job b2-canary"
        $run | Should -Match "--queue $($script:Config.scale.rules[0].queue)"
        $run | Should -Match "--resource-group $($script:Deploy.with.'resource-group')"
    }
}

Describe "dev.yaml and rg-mdm-dev's unit" {
    It "has one azure-servicebus rule on a queue, within build-deploy's limits" {
        $script:Config.scale.minExecutions | Should -Be 0
        $script:Config.scale.maxExecutions | Should -BeLessOrEqual 30
        @($script:Config.scale.rules).Count | Should -Be 1
        $script:Config.scale.rules[0].type | Should -Be "azure-servicebus"
        $script:Config.scale.rules[0].queue | Should -Be "b2-canary"
        $script:Config.Keys | Should -Not -Contain "env"
    }

    It "declares the queue, with messages that expire instead of dead-lettering" {
        $q = @($script:UnitParams.serviceBusQueues.value | Where-Object { $_.name -eq $script:Config.scale.rules[0].queue })
        $q.Count | Should -Be 1
        $q[0].deadLetteringOnMessageExpiration | Should -BeFalse
        $q[0].defaultMessageTimeToLive | Should -Be "PT1H"
    }

    It "gives the canary receive (for KEDA and the job) and send (for the check) on that queue only" {
        $script:Canary | Should -Not -BeNullOrEmpty
        $script:Canary.platformBindings | Should -BeTrue
        $script:Canary.serviceBus | Should -Be "none"
        $grants = @($script:Canary.serviceBusQueues | ForEach-Object { "$($_.queue):$($_.access)" } | Sort-Object)
        $grants | Should -Be @("b2-canary:receive", "b2-canary:send")
        $script:Canary.secretsOfficerPrincipalIds | Should -BeNullOrEmpty
    }

    It "trusts pike-platform's b2-canary environment, the one the workflow uses" {
        $script:Canary.github.repo | Should -Be "pike-platform"
        $script:Canary.github.repoId | Should -Be "1383830109"
        $script:Canary.github.environment | Should -Be $script:Workflow.jobs.deploy.with.environment
    }

    It "has no job-failure alert (the workflow run is the signal)" {
        $script:Canary.alerts | Should -BeFalse
    }
}

Describe "app" {
    It "reads the queue, namespace and client ID from the platform bindings" {
        $main = Get-Content -Raw (Join-Path $script:Here "app/main.py")
        $main | Should -Match 'PLATFORM_SERVICEBUS_NAMESPACE'
        $main | Should -Match 'PLATFORM_SERVICEBUS_QUEUE_B2_CANARY'
        $main | Should -Match 'AZURE_CLIENT_ID'
        $main | Should -Not -Match 'servicebus\.windows\.net'
    }

    It "pins its dependencies exactly and builds from MDM's ACR as non-root" {
        Get-Content (Join-Path $script:Here "app/requirements.txt") | Where-Object { $_ -and $_ -notmatch '^#' } |
            ForEach-Object { $_ | Should -Match '^[a-z0-9-]+==\d+\.\d+\.\d+$' }
        $dockerfile = Get-Content -Raw (Join-Path $script:Here "app/Dockerfile")
        $dockerfile | Should -Match '(?m)^FROM crmdmnonprodeastus2001\.azurecr\.io/library/python:'
        $dockerfile | Should -Match '(?m)^USER 1000:1000$'
    }

    It "upgrades Debian packages and drops pip in the runtime image, so fixed findings don't fail the scan" {
        $final = (Get-Content -Raw (Join-Path $script:Here "app/Dockerfile")) -split '(?m)^FROM .* AS final$' | Select-Object -Last 1
        $final | Should -Match 'apt-get -y upgrade'
        $final | Should -Match 'pip uninstall -y [^\n]*pip'
    }
}

Describe "check.sh" {
    It "passes when every message gets a succeeded execution and nothing more starts" {
        $r = Invoke-Check -Active @("0", "3", "1", "0") -ExecutionPolls @(
            (Executions @()),
            (Executions @("Running", "Running")),
            (Executions @("Succeeded", "Succeeded", "Running")),
            (Executions @("Succeeded", "Succeeded", "Succeeded"))
        )
        $r.Code | Should -Be 0 -Because $r.Output
        $r.Summary | Should -Match "\*\*Proven:\*\*"
        $sends = @($r.Calls | Where-Object { $_ -like "POST https://sb-mdm-dev-eastus2-001.servicebus.windows.net/b2-canary/messages*" })
        $sends.Count | Should -Be 3
        $sends[0] | Should -Match '"MessageId":"b2-canary-42-1-1"'
        $sends[2] | Should -Match '"MessageId":"b2-canary-42-1-3"'
        $sends[0] | Should -Match '"TimeToLive":3600'
    }

    It "counts only executions that started after the send" {
        $old = @{ name = "old-1"; properties = @{ status = "Failed" } }
        $before = @{ value = @($old) } | ConvertTo-Json -Depth 5 -Compress
        $done = @{ value = @($old) + @(1..3 | ForEach-Object { @{ name = "new-$_"; properties = @{ status = "Succeeded" } } }) } | ConvertTo-Json -Depth 5 -Compress
        $r = Invoke-Check -Active @("0") -ExecutionPolls @($before, $done)
        $r.Code | Should -Be 0 -Because $r.Output
    }

    It "accepts an extra execution that found no message" {
        $r = Invoke-Check -Active @("0") -ExecutionPolls @(
            (Executions @()),
            (Executions @("Succeeded", "Succeeded", "Succeeded", "Succeeded"))
        )
        $r.Code | Should -Be 0 -Because $r.Output
    }

    It "refuses a job whose trigger isn't Event, before sending anything" {
        $r = Invoke-Check -Trigger "Schedule" -ExecutionPolls @((Executions @()))
        $r.Code | Should -Be 1
        $r.Output | Should -Match "trigger is Schedule, not Event"
        @($r.Calls | Where-Object { $_ -like "POST *" }).Count | Should -Be 0
    }

    It "refuses a queue that already has messages, before sending anything" {
        $r = Invoke-Check -Active @("2") -ExecutionPolls @((Executions @()))
        $r.Code | Should -Be 1
        $r.Output | Should -Match "2 message\(s\) already wait on b2-canary"
        @($r.Calls | Where-Object { $_ -like "POST *" }).Count | Should -Be 0
    }

    It "fails when a send is refused" {
        $r = Invoke-Check -SendCode "401" -ExecutionPolls @((Executions @()))
        $r.Code | Should -Be 1
        $r.Output | Should -Match "returned HTTP 401"
    }

    It "fails on any failed execution, naming it" {
        $r = Invoke-Check -Active @("0", "3", "0") -ExecutionPolls @(
            (Executions @()),
            (Executions @("Succeeded", "Failed", "Succeeded"))
        )
        $r.Code | Should -Be 1
        $r.Output | Should -Match "execution\(s\) failed: b2-canary-e2"
    }

    It "points at KEDA's scaler logs and GAPS #197 when no execution ever starts" {
        $r = Invoke-Check -Active @("0", "3") -ExecutionPolls @((Executions @())) -Extra @("--timeout-minutes", "0")
        $r.Code | Should -Be 1
        $r.Output | Should -Match "KEDA didn't scale the job"
        $r.Output | Should -Match "GAPS #197"
    }

    It "times out when executions start but the messages aren't all handled" {
        $r = Invoke-Check -Active @("0", "1") -ExecutionPolls @(
            (Executions @()),
            (Executions @("Succeeded", "Succeeded"))
        ) -Extra @("--timeout-minutes", "0")
        $r.Code | Should -Be 1
        $r.Output | Should -Match "timed out after 0 minutes: 2 of 3"
    }

    It "fails when an execution starts after the queue is empty" {
        $r = Invoke-Check -Active @("0") -ExecutionPolls @(
            (Executions @()),
            (Executions @("Succeeded", "Succeeded", "Succeeded")),
            (Executions @("Succeeded", "Succeeded", "Succeeded", "Running"))
        )
        $r.Code | Should -Be 1
        $r.Output | Should -Match "didn't stay at zero"
    }

    It "stops with the API's error when a read fails" {
        $r = Invoke-Check -Active @("0") -ExecutionPolls @('not json')
        $r.Code | Should -Be 1
        $r.Output | Should -Match "can't list b2-canary's executions"
    }
}
