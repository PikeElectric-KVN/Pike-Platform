#Requires -Modules Pester

<#
.SYNOPSIS
Tests for ci/alert-fire-test (run.sh, scenarios.json) and its workflow. No
Azure access: az and curl are stubs on PATH that play the Alerts Management
API and the Service Bus REST API.

.DESCRIPTION
Joel, 2026-11-08: the alert fire test is codified and repeatable. These pin
what makes it safe to run against a live dev tier:
- dev only, from main only, through the alert-fire-test environment;
- one message, recognisably a test, that isn't JSON (so the consumer fails
  before calling anything downstream);
- proof is a NEW alert (fired after the send) and its ActionsTriggered event
  naming the action group, never an alert that was already firing;
- cleanup takes only the test message off the dead-letter queue and unlocks
  every other one, whether or not the alert was proven;
- every alert read is scoped to the scenario's resource group (the identity
  can read nothing wider), and a failed or malformed read stops the run with
  the API's error instead of reaching jq (first run, 2026-11-09).

Run: Invoke-Pester ci/alert-fire-test/alert-fire-test.tests.ps1 -Output Detailed
#>

BeforeDiscovery {
    $script:ScenarioCases = (Get-Content -Raw (Join-Path $PSScriptRoot "scenarios.json") | ConvertFrom-Json -AsHashtable).scenarios
}

BeforeAll {
    $script:Here = $PSScriptRoot
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $script:Scenarios = (Get-Content -Raw (Join-Path $PSScriptRoot "scenarios.json") | ConvertFrom-Json -AsHashtable).scenarios
    $script:Workflow = Get-Content -Raw (Join-Path $script:RepoRoot ".github/workflows/alert-fire-test.yml")

    # Stubs. State lives in $env:FAKE_DIR; every call is appended to calls.log.
    $script:Bin = Join-Path $TestDrive "bin"
    New-Item -ItemType Directory -Force $script:Bin | Out-Null
    Set-Content -Path (Join-Path $script:Bin "az") -Value @'
#!/usr/bin/env bash
echo "az $*" >> "$FAKE_DIR/calls.log"
# az-error: "<substring of the call>" on line 1, the error az prints on line 2.
if [ -f "$FAKE_DIR/az-error" ] && [[ "$*" == *"$(sed -n 1p "$FAKE_DIR/az-error")"* ]]; then
  echo "WARNING: noise" >&2; sed -n 2p "$FAKE_DIR/az-error" >&2; exit 1
fi
rg=/subscriptions/ad482d17-e1b7-496f-9d97-f56b905c6530/resourceGroups/rg-mdm-dev/providers
case "$*" in
  *get-access-token*) echo "fake-token" ;;
  *"$rg/Microsoft.Insights/metricAlerts/alert-"*) printf '{"properties":{"enabled":%s}}\n' "$(cat "$FAKE_DIR/enabled")" ;;
  *"--method post"*"$rg/Microsoft.App/jobs/job-fail-drill/start?"*) echo "job-fail-drill-abc12" ;;
  *"$rg/Microsoft.App/jobs/job-fail-drill/executions?"*) printf '{"value":[{"name":"job-fail-drill-old","properties":{"status":"Succeeded"}},{"name":"job-fail-drill-abc12","properties":{"status":"%s"}}]}\n' "$(cat "$FAKE_DIR/exec-status" 2>/dev/null || echo Failed)" ;;
  *"$rg/Microsoft.AlertsManagement/alerts/"*/history\?*) cat "$FAKE_DIR/history.json" ;;
  *"$rg/Microsoft.AlertsManagement/alerts?"*)
    n=$(cat "$FAKE_DIR/alerts-calls" 2>/dev/null || echo 0); n=$((n + 1)); echo "$n" > "$FAKE_DIR/alerts-calls"
    if [ -f "$FAKE_DIR/alerts-$n.json" ]; then cat "$FAKE_DIR/alerts-$n.json"; else cat "$FAKE_DIR/alerts.json"; fi ;;
  *) echo "unexpected az call: $*" >&2; exit 1 ;;
esac
'@
    Set-Content -Path (Join-Path $script:Bin "curl") -Value @'
#!/usr/bin/env bash
method=GET; headers=""; out=""; url=""; data=""; hdrs=()
while [ $# -gt 0 ]; do
  case "$1" in
    -X) method="$2"; shift 2 ;;
    -D) headers="$2"; shift 2 ;;
    -o) out="$2"; shift 2 ;;
    -w) shift 2 ;;
    -H) hdrs+=("$2"); shift 2 ;;
    --data) data="$2"; shift 2 ;;
    -sS) shift ;;
    *) url="$1"; shift ;;
  esac
done
printf '%s %s | %s | %s\n' "$method" "$url" "$(IFS='^'; echo "${hdrs[*]}")" "$data" >> "$FAKE_DIR/calls.log"
case "$method $url" in
  "POST "*'$DeadLetterQueue/messages/head'*)
    n=$(cat "$FAKE_DIR/dlq-pos" 2>/dev/null || echo 0); n=$((n + 1)); echo "$n" > "$FAKE_DIR/dlq-pos"
    id=$(sed -n "${n}p" "$FAKE_DIR/dlq" 2>/dev/null)
    if [ -z "$id" ]; then printf 204; exit 0; fi
    printf 'HTTP/1.1 201 Created\r\nBrokerProperties: {"MessageId":"%s","SequenceNumber":%s}\r\nLocation: https://sb.example/dlq/messages/%s/lock-%s\r\n' "$id" "$n" "$n" "$id" > "$headers"
    printf 201 ;;
  "POST "*/messages)
    [ -n "$out" ] && : > "$out"
    cat "$FAKE_DIR/send-code" 2>/dev/null || printf 201 ;;
  *) : ;;
esac
'@
    & chmod +x (Join-Path $script:Bin "az") (Join-Path $script:Bin "curl")

    function script:Invoke-Run {
        param(
            [string[]]$Arguments,
            [string]$Enabled = "true",
            [hashtable]$Alerts = @{},
            [string]$DefaultAlerts = '{"value":[]}',
            [string]$History = '{"properties":{"modifications":[]}}',
            [string[]]$DeadLetters = @(),
            [string[]]$AzError = @(),
            [string]$ScenariosFile = (Join-Path $script:Here "scenarios.json"),
            [string]$ExecStatus = "Failed"
        )
        $dir = Join-Path $TestDrive ([guid]::NewGuid())
        New-Item -ItemType Directory $dir | Out-Null
        Set-Content (Join-Path $dir "enabled") $Enabled
        Set-Content (Join-Path $dir "alerts.json") $DefaultAlerts
        foreach ($k in $Alerts.Keys) { Set-Content (Join-Path $dir "alerts-$k.json") $Alerts[$k] }
        Set-Content (Join-Path $dir "history.json") $History
        Set-Content (Join-Path $dir "dlq") ($DeadLetters -join "`n")
        if ($AzError) { Set-Content (Join-Path $dir "az-error") $AzError }
        Set-Content (Join-Path $dir "exec-status") $ExecStatus
        New-Item (Join-Path $dir "calls.log") | Out-Null
        $summary = Join-Path $dir "summary.md"
        $oldPath = $env:PATH
        try {
            $env:PATH = "$($script:Bin):$oldPath"
            $env:FAKE_DIR = $dir
            $env:POLL_SECONDS = "0"
            $output = & bash (Join-Path $script:Here "run.sh") --scenarios $ScenariosFile --summary $summary @Arguments 2>&1
            $code = $LASTEXITCODE
        } finally {
            $env:PATH = $oldPath
            Remove-Item Env:FAKE_DIR, Env:POLL_SECONDS -ErrorAction SilentlyContinue
        }
        [pscustomobject]@{
            Code    = $code
            Output  = ($output -join "`n")
            Summary = if (Test-Path $summary) { Get-Content -Raw $summary } else { "" }
            Calls   = @(Get-Content (Join-Path $dir "calls.log"))
        }
    }

    $rule = "/subscriptions/ad482d17-e1b7-496f-9d97-f56b905c6530/resourcegroups/rg-mdm-dev/providers/Microsoft.Insights/metricAlerts/alert-deadletter-mdm-dev-eastus2-001"
    $script:NewAlert = @{ value = @(@{
        id = "/subscriptions/ad482d17-e1b7-496f-9d97-f56b905c6530/resourcegroups/rg-mdm-dev/providers/microsoft.servicebus/namespaces/sb-mdm-dev-eastus2-001/providers/Microsoft.AlertsManagement/alerts/11111111-2222-3333-4444-555555555555"
        properties = @{ essentials = @{ alertRule = $rule; startDateTime = "2099-01-01T00:00:00.123Z"; monitorCondition = "Fired" } }
    }) } | ConvertTo-Json -Depth 10
    $script:OtherRuleFiring = @{ value = @(@{
        id = "/subscriptions/x/providers/Microsoft.AlertsManagement/alerts/other"
        properties = @{ essentials = @{ alertRule = ($rule -replace 'deadletter', 'backlog'); startDateTime = "2099-01-01T00:00:00Z"; monitorCondition = "Fired" } }
    }) } | ConvertTo-Json -Depth 10
    $script:Delivered = @{ properties = @{ modifications = @(
        @{ modificationEvent = "AlertCreated"; description = "Alert fired"; modifiedAt = "2099-01-01T00:00:00Z" }
        @{ modificationEvent = "ActionsTriggered"; description = "Action group ag-mdm-dev-eastus2-001 executed (Configured on alert rule)"; modifiedAt = "2099-01-01T00:00:01Z" }
    ) } } | ConvertTo-Json -Depth 10
}

Describe "run.sh servicebus-deadletter" {
    It "sends one non-JSON test message, proves the new alert and its action group, and purges only that message" {
        $r = Invoke-Run -Arguments @("--scenario", "mdm-dev-deadletter", "--run-id", "42") `
            -Alerts @{ "1" = $script:OtherRuleFiring } -DefaultAlerts $script:NewAlert -History $script:Delivered `
            -DeadLetters @("someone-elses-message", "alert-fire-test-42")
        $r.Code | Should -Be 0 -Because $r.Output

        $sends = @($r.Calls | Where-Object { $_ -match '^POST https://sb-mdm-dev-eastus2-001\.servicebus\.windows\.net/employee-changes/messages' })
        $sends.Count | Should -Be 1
        $sends[0] | Should -Match '"MessageId":"alert-fire-test-42"'
        $sends[0] | Should -Match '"TimeToLive":3600'
        $sends[0] | Should -Match 'Content-Type: text/plain'
        $sends[0] | Should -Match '\| alert-fire-test 42: deliberately not JSON$'

        @($r.Calls | Where-Object { $_ -match '^DELETE ' }) | Should -Be @('DELETE https://sb.example/dlq/messages/2/lock-alert-fire-test-42 | Authorization: Bearer fake-token | ')
        @($r.Calls | Where-Object { $_ -match '^PUT ' }).Count | Should -Be 1
        @($r.Calls | Where-Object { $_ -match '^PUT ' })[0] | Should -Match 'lock-someone-elses-message'

        $r.Summary | Should -Match '11111111-2222-3333-4444-555555555555'
        $r.Summary | Should -Match 'fired at 2099-01-01T00:00:00\.123Z'
        $r.Summary | Should -Match 'Action group ag-mdm-dev-eastus2-001 executed'
        $r.Summary | Should -Match 'dead-lettered message purged'
        $r.Summary | Should -Match 'transaction_log'
        $r.Summary | Should -Match '\*\*Passed\.\*\*'
    }

    It "reads alerts, alert history and the rule at resource-group scope only" {
        $r = Invoke-Run -Arguments @("--scenario", "mdm-dev-deadletter", "--run-id", "42") `
            -Alerts @{ "1" = '{"value":[]}' } -DefaultAlerts $script:NewAlert -History $script:Delivered -DeadLetters @("alert-fire-test-42")
        $r.Code | Should -Be 0 -Because $r.Output
        $arm = @($r.Calls | Where-Object { $_ -match '^az rest' })
        @($arm | Where-Object { $_ -match 'AlertsManagement/alerts\?' }).Count | Should -BeGreaterThan 0
        @($arm | Where-Object { $_ -match '/alerts/11111111-2222-3333-4444-555555555555/history\?' }).Count | Should -Be 1
        foreach ($c in $arm) {
            $c | Should -Match '--url https://management\.azure\.com/subscriptions/ad482d17-e1b7-496f-9d97-f56b905c6530/resourceGroups/rg-mdm-dev/providers/'
            $c | Should -Not -Match 'targetResourceGroup'
        }
    }

    It "stops before sending, with the API's error, when listing alerts is refused" {
        $r = Invoke-Run -Arguments @("--scenario", "mdm-dev-deadletter", "--run-id", "42") `
            -AzError @("Microsoft.AlertsManagement/alerts?", 'ERROR: Forbidden({"error":{"code":"AuthorizationFailed","message":"no read"}})')
        $r.Code | Should -Be 1
        $r.Summary | Should -Match "can't list alerts in rg-mdm-dev: GET https://management\.azure\.com/.+/alerts failed: ERROR: Forbidden.+AuthorizationFailed"
        $r.Summary | Should -Not -Match 'WARNING'
        $r.Output | Should -Not -Match 'Cannot iterate'
        @($r.Calls | Where-Object { $_ -match '^POST ' }).Count | Should -Be 0
    }

    It "stops before sending when the alerts list isn't the expected shape" {
        $r = Invoke-Run -Arguments @("--scenario", "mdm-dev-deadletter", "--run-id", "42") -DefaultAlerts '{"value":null}'
        $r.Code | Should -Be 1
        $r.Summary | Should -Match 'unexpected body \(wanted \.value \| type == "array"\): \{"value":null\}'
        $r.Output | Should -Not -Match 'Cannot iterate'
        @($r.Calls | Where-Object { $_ -match '^POST ' }).Count | Should -Be 0
    }

    It "stops before sending when the rule can't be read" {
        $r = Invoke-Run -Arguments @("--scenario", "mdm-dev-deadletter", "--run-id", "42") `
            -AzError @("metricAlerts/", 'ERROR: (ResourceNotFound) gone')
        $r.Code | Should -Be 1
        $r.Summary | Should -Match "can't read alert rule alert-deadletter-mdm-dev-eastus2-001: .+ResourceNotFound"
        @($r.Calls | Where-Object { $_ -match '^POST ' }).Count | Should -Be 0
    }

    It "still cleans up, then fails with the API's error, when the alert history can't be read" {
        $r = Invoke-Run -Arguments @("--scenario", "mdm-dev-deadletter", "--run-id", "42") `
            -Alerts @{ "1" = '{"value":[]}' } -DefaultAlerts $script:NewAlert -DeadLetters @("alert-fire-test-42") `
            -AzError @("/history?", 'ERROR: Forbidden({"error":{"code":"AuthorizationFailed"}})')
        $r.Code | Should -Be 1
        $r.Summary | Should -Match "can't read the history of alert .+11111111-2222-3333-4444-555555555555: .+AuthorizationFailed"
        @($r.Calls | Where-Object { $_ -match '/history\?' }).Count | Should -Be 1
        @($r.Calls | Where-Object { $_ -match '^DELETE ' }).Count | Should -Be 1
        $r.Summary | Should -Not -Match 'Passed'
    }

    It "still cleans up, then fails, when listing alerts breaks after the send" {
        $r = Invoke-Run -Arguments @("--scenario", "mdm-dev-deadletter", "--run-id", "42") `
            -Alerts @{ "1" = '{"value":[]}'; "2" = '<html>gateway timeout</html>' } -DeadLetters @("alert-fire-test-42")
        $r.Code | Should -Be 1
        $r.Summary | Should -Match "can't list alerts in rg-mdm-dev: .+unexpected body"
        @($r.Calls | Where-Object { $_ -match '^POST .+/messages \|' }).Count | Should -Be 1
        @($r.Calls | Where-Object { $_ -match '^DELETE ' }).Count | Should -Be 1
    }

    It "only uses the dead-letter queue of the scenario's subscription" {
        $r = Invoke-Run -Arguments @("--scenario", "mdm-dev-deadletter", "--run-id", "42") `
            -Alerts @{ "1" = '{"value":[]}' } -DefaultAlerts $script:NewAlert -History $script:Delivered -DeadLetters @("alert-fire-test-42")
        $dlqCalls = @($r.Calls | Where-Object { $_ -match 'DeadLetterQueue' })
        $dlqCalls.Count | Should -BeGreaterThan 0
        foreach ($c in $dlqCalls) { $c | Should -Match '/employee-changes/subscriptions/concur-connector/\$DeadLetterQueue/messages/head' }
    }

    It "refuses to start while the rule is already firing (an old alert is no proof)" {
        $r = Invoke-Run -Arguments @("--scenario", "mdm-dev-deadletter", "--run-id", "42") -DefaultAlerts $script:NewAlert
        $r.Code | Should -Be 1
        $r.Summary | Should -Match "already firing"
        @($r.Calls | Where-Object { $_ -match '^POST ' }).Count | Should -Be 0
    }

    It "refuses a disabled rule before sending anything" {
        $r = Invoke-Run -Arguments @("--scenario", "mdm-dev-deadletter", "--run-id", "42") -Enabled "false"
        $r.Code | Should -Be 1
        @($r.Calls | Where-Object { $_ -match '^POST ' }).Count | Should -Be 0
    }

    It "fails when the alert fired but never reached the action group, and still cleans up" {
        $r = Invoke-Run -Arguments @("--scenario", "mdm-dev-deadletter", "--run-id", "42") `
            -Alerts @{ "1" = '{"value":[]}' } -DefaultAlerts $script:NewAlert -DeadLetters @("alert-fire-test-42")
        $r.Code | Should -Be 1
        $r.Summary | Should -Match "no ActionsTriggered event for ag-mdm-dev-eastus2-001"
        @($r.Calls | Where-Object { $_ -match '^DELETE ' }).Count | Should -Be 1
    }

    It "fails when no new alert comes in time, and still tries to clean up" {
        $file = Join-Path $TestDrive "fast.json"
        $s = Get-Content -Raw (Join-Path $script:Here "scenarios.json") | ConvertFrom-Json -AsHashtable
        $s.scenarios[0].timeoutMinutes = 0
        $s | ConvertTo-Json -Depth 10 | Set-Content $file
        $r = Invoke-Run -Arguments @("--scenario", "mdm-dev-deadletter", "--run-id", "42") -ScenariosFile $file -DeadLetters @()
        $r.Code | Should -Be 1
        $r.Summary | Should -Match "rerun with cleanup-message-id ``alert-fire-test-42``"
        @($r.Calls | Where-Object { $_ -match 'DeadLetterQueue' }).Count | Should -BeGreaterThan 0
    }

    It "never runs a scenario that isn't dev" {
        $file = Join-Path $TestDrive "qa.json"
        $s = Get-Content -Raw (Join-Path $script:Here "scenarios.json") | ConvertFrom-Json -AsHashtable
        $s.scenarios[0].tier = "qa"
        $s | ConvertTo-Json -Depth 10 | Set-Content $file
        $r = Invoke-Run -Arguments @("--scenario", "mdm-dev-deadletter", "--run-id", "42") -ScenariosFile $file
        $r.Code | Should -Be 1
        $r.Calls.Count | Should -Be 0
    }

    It "--cleanup-only purges that message and sends nothing" {
        $r = Invoke-Run -Arguments @("--scenario", "mdm-dev-deadletter", "--cleanup-only", "alert-fire-test-7") -DeadLetters @("x", "alert-fire-test-7")
        $r.Code | Should -Be 0 -Because $r.Output
        @($r.Calls | Where-Object { $_ -match '/messages$' -or $_ -match 'messages \|' } | Where-Object { $_ -notmatch 'DeadLetterQueue' }).Count | Should -Be 0
        @($r.Calls | Where-Object { $_ -match '^DELETE ' })[0] | Should -Match 'lock-alert-fire-test-7'
        @($r.Calls | Where-Object { $_ -match '^PUT ' })[0] | Should -Match 'lock-x'
    }
}

Describe "run.sh job-failed-execution (ADR-0013 Phase 2)" {
    BeforeAll {
        $jobRule = "/subscriptions/ad482d17-e1b7-496f-9d97-f56b905c6530/resourcegroups/rg-mdm-dev/providers/Microsoft.Insights/metricAlerts/alert-jobfail-job-fail-drill-dev-eastus2-001"
        $script:JobAlert = @{ value = @(@{
            id = "/subscriptions/ad482d17-e1b7-496f-9d97-f56b905c6530/resourcegroups/rg-mdm-dev/providers/microsoft.app/jobs/job-fail-drill/providers/Microsoft.AlertsManagement/alerts/66666666-2222-3333-4444-555555555555"
            properties = @{ essentials = @{ alertRule = $jobRule; startDateTime = "2099-01-01T00:00:00Z"; monitorCondition = "Fired" } }
        }) } | ConvertTo-Json -Depth 10
        $script:JobAlertOld = $script:JobAlert -replace '2099-01-01T00:00:00Z', '2001-01-01T00:00:00Z'
    }

    It "starts the drill with no body, sees it fail, and proves the new alert and its action group" {
        $r = Invoke-Run -Arguments @("--scenario", "mdm-dev-job-failure", "--run-id", "7") `
            -Alerts @{ "1" = '{"value":[]}' } -DefaultAlerts $script:JobAlert -History $script:Delivered
        $r.Code | Should -Be 0 -Because $r.Output
        $starts = @($r.Calls | Where-Object { $_ -match '--method post' })
        $starts.Count | Should -Be 1
        $starts[0] | Should -Match 'Microsoft.App/jobs/job-fail-drill/start\?api-version='
        $starts[0] | Should -Not -Match '--body' -Because "no template override, ever (D5)"
        $r.Calls | Where-Object { $_ -match 'listSecrets|/execution/|executions/job-fail' } | Should -BeNullOrEmpty -Because "polling uses the execution history, the only read the role has"
        @($r.Calls | Where-Object { $_ -match '^(POST|PUT|DELETE) ' }) | Should -BeNullOrEmpty -Because "no Service Bus in this kind"
        $r.Summary | Should -Match 'Execution result \| Failed'
        $r.Summary | Should -Match 'Action group ag-mdm-dev-eastus2-001 executed'
        $r.Summary | Should -Match '\*\*Passed\.\*\*'
    }

    It "fails when the drill execution didn't fail: it proves nothing" {
        $r = Invoke-Run -Arguments @("--scenario", "mdm-dev-job-failure", "--run-id", "7") -ExecStatus "Succeeded" -DefaultAlerts '{"value":[]}'
        $r.Code | Should -Be 1
        $r.Output | Should -Match 'ended Succeeded, not Failed'
    }

    It "refuses to start while the rule is already firing" {
        $r = Invoke-Run -Arguments @("--scenario", "mdm-dev-job-failure", "--run-id", "7") -DefaultAlerts $script:JobAlertOld
        $r.Code | Should -Be 1
        $r.Output | Should -Match 'already firing'
        $r.Calls | Where-Object { $_ -match '--method post' } | Should -BeNullOrEmpty
    }

    It "fails when only an alert from before the start exists" {
        $resolved = $script:JobAlertOld -replace '"Fired"', '"Resolved"'
        $quick = Join-Path $TestDrive "quick-scenarios.json"
        $doc = Get-Content -Raw (Join-Path $script:Here "scenarios.json") | ConvertFrom-Json -AsHashtable
        foreach ($sc in $doc.scenarios) { $sc.timeoutMinutes = 0 }
        $doc | ConvertTo-Json -Depth 10 | Set-Content $quick
        $r = Invoke-Run -Arguments @("--scenario", "mdm-dev-job-failure", "--run-id", "7") -DefaultAlerts $resolved -History $script:Delivered -ScenariosFile $quick
        $r.Code | Should -Be 1
        $r.Output | Should -Match 'did not fire'
    }
}

Describe "scenarios.json" {
    It "has at least one scenario, with unique names" {
        $script:Scenarios.Count | Should -BeGreaterThan 0
        @($script:Scenarios.name | Sort-Object -Unique).Count | Should -Be $script:Scenarios.Count
    }

    It "<name>: dev only, a known kind, Pike resource names" -ForEach $script:ScenarioCases {
        $tier | Should -Be "dev"
        $kind | Should -BeIn @("servicebus-deadletter", "job-failed-execution")
        $alertRule | Should -Match '^alert-[a-z0-9-]+-dev-[a-z0-9]+-\d{3}$'
        $actionGroup | Should -Match '^ag-[a-z0-9-]+-dev-[a-z0-9]+-\d{3}$'
        $resourceGroup | Should -Match '^rg-'
        $clientIdVariable | Should -Match '^[A-Z0-9_]+_ALERT_FIRE_TEST_CLIENT_ID$'
        $leftovers | Should -Not -BeNullOrEmpty
        if ($kind -eq "servicebus-deadletter") {
            $serviceBus.namespace | Should -Match '^sb-[a-z0-9-]+-dev-'
            $serviceBus.topic | Should -Not -BeNullOrEmpty
            $serviceBus.subscription | Should -Not -BeNullOrEmpty
        }
        if ($kind -eq "job-failed-execution") {
            $job | Should -Match '^[a-z][a-z0-9-]+$'
            $alertRule | Should -Be "alert-jobfail-$job-dev-eastus2-001" -Because "modules/alerts-container-apps-job names the job's rule"
        }
    }

    It "lists every scenario, and only those, as a workflow choice" {
        $options = [regex]::Match($script:Workflow, '(?s)options:\s*\n((?:\s+- [^\n]+\n)+)').Groups[1].Value -split "`n" |
            ForEach-Object { $_.Trim() -replace '^- ', '' } | Where-Object { $_ }
        @($options | Sort-Object) | Should -Be @($script:Scenarios.name | Sort-Object)
    }
}

Describe "alert-fire-test.yml" {
    It "is manual only" {
        $script:Workflow | Should -Match '(?m)^on:\s*\n\s+workflow_dispatch:'
        $script:Workflow | Should -Not -Match '(?m)^\s+(schedule|push|pull_request):'
    }

    It "refuses any ref but main" {
        $script:Workflow | Should -Match "if: github.ref != 'refs/heads/main'"
    }

    It "runs the fault in the alert-fire-test environment, the one the identity trusts" {
        $script:Workflow | Should -Match '(?m)^\s+environment: alert-fire-test\s*$'
    }

    It "asks for an OIDC token in the fire job only" {
        ([regex]::Matches($script:Workflow, 'id-token: write')).Count | Should -Be 1
        $script:Workflow | Should -Match '(?m)^permissions:\s*\n\s+contents: read\s*$'
    }

    It "never runs two tests of one scenario at once" {
        $script:Workflow | Should -Match 'group: alert-fire-test-\$\{\{ inputs.scenario \}\}'
        $script:Workflow | Should -Match 'cancel-in-progress: false'
    }
}
