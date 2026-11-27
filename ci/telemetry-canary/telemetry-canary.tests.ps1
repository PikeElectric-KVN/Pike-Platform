#Requires -Modules Pester

<#
.SYNOPSIS
Tests for ci/telemetry-canary (check.sh, dev.yaml) and its workflow and
unit wiring. No Azure access: az is a stub on PATH that plays the App
Insights query API.

.DESCRIPTION
Plan A8's acceptance test (GAPS #199): each template's hello world,
deployed with platform bindings, shows up by KQL in MDM dev's App Insights
under its own cloud_RoleName. These pin what makes the proof mean something:
- the workflow deploys every template that has a telemetry bootstrap, from
  its own folder on main, at a released build-deploy version, with platform
  bindings, through the telemetry-canary environment, from main only;
- each canary is a component of rg-mdm-dev's unit with platform bindings,
  whose identity trusts that same environment in pike-platform and nothing
  more than the usual grants;
- check.sh needs a record from every canary since the run started, fails
  with the missing names after its timeout, and fails on a query error.

Run: Invoke-Pester ci/telemetry-canary/telemetry-canary.tests.ps1 -Output Detailed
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

    $script:Workflow = Read-Yaml (Join-Path $script:RepoRoot ".github/workflows/telemetry-canary.yml")
    $script:Config = Read-Yaml (Join-Path $script:Here "dev.yaml")
    $script:Changelog = Get-Content -Raw (Join-Path $script:RepoRoot "golden-paths/build-deploy/CHANGELOG.md")

    $unitParams = Join-Path $script:RepoRoot "workloads/mdm/nonprod/rg-mdm-dev/main.bicepparam"
    $out = & az bicep build-params --file $unitParams --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build-params failed for rg-mdm-dev" }
    $script:UnitParams = (($out | Out-String | ConvertFrom-Json).parametersJson | ConvertFrom-Json -AsHashtable).parameters
    $script:Canaries = @($script:UnitParams.components.value | Where-Object { $_.appName -like "otel-canary-*" })

    # The http canaries, from the workflow's matrix, and the worker.
    $script:Http = @($script:Workflow.jobs.'deploy-http'.strategy.matrix.include)
    $script:Names = @($script:Http.app) + "otel-canary-worker"

    # az stub: answers the App Insights query from $FAKE_DIR/rows (one JSON
    # rows array per line, the last repeating), or fails when
    # $FAKE_DIR/fail exists. Logs every call and the posted query.
    $script:Bin = Join-Path $TestDrive "bin"
    New-Item -ItemType Directory -Force $script:Bin | Out-Null
    Set-Content -Path (Join-Path $script:Bin "az") -Value @'
#!/usr/bin/env bash
echo "az $*" >> "$FAKE_DIR/calls.log"
body=""
while [ $# -gt 0 ]; do
  case "$1" in --body) body="${2#@}"; shift 2 ;; *) shift ;; esac
done
[ -n "$body" ] && cat "$body" >> "$FAKE_DIR/queries.log"
if [ -e "$FAKE_DIR/fail" ]; then echo "ERROR: Forbidden" >&2; exit 1; fi
n=$(cat "$FAKE_DIR/pos" 2>/dev/null || echo 0); n=$((n + 1)); echo "$n" > "$FAKE_DIR/pos"
total=$(wc -l < "$FAKE_DIR/rows"); [ "$n" -gt "$total" ] && n=$total
rows=$(sed -n "${n}p" "$FAKE_DIR/rows")
printf '{"tables":[{"name":"PrimaryResult","columns":[{"name":"cloud_RoleName","type":"string"},{"name":"record","type":"string"},{"name":"n","type":"long"},{"name":"firstSeen","type":"datetime"}],"rows":%s}]}\n' "$rows"
'@
    & chmod +x (Join-Path $script:Bin "az")

    function script:Rows {
        param([string[]]$Apps)
        $r = @($Apps | ForEach-Object { , @($_, "startup log", 1, "2099-01-01T00:00:00Z") })
        return (ConvertTo-Json -InputObject $r -Depth 4 -Compress)
    }

    function script:Invoke-Check {
        param([string[]]$Polls, [switch]$Fail, [string[]]$Extra = @(), [string]$Since = "2026-11-16T22:00:00Z")
        $dir = Join-Path $TestDrive ([guid]::NewGuid())
        New-Item -ItemType Directory $dir | Out-Null
        Set-Content (Join-Path $dir "rows") ($Polls -join "`n")
        if ($Fail) { New-Item (Join-Path $dir "fail") | Out-Null }
        New-Item (Join-Path $dir "calls.log"), (Join-Path $dir "queries.log") | Out-Null
        $summary = Join-Path $dir "summary.md"
        $oldPath = $env:PATH
        try {
            $env:PATH = "$($script:Bin):$oldPath"
            $env:FAKE_DIR = $dir
            $env:POLL_SECONDS = "0"
            $arguments = @(
                "--subscription", "ad482d17-e1b7-496f-9d97-f56b905c6530", "--resource-group", "rg-mdm-dev",
                "--app-insights", "appi-mdm-dev-eastus2-001", "--since", $Since,
                "--http", "otel-canary-python,otel-canary-dotnet", "--worker", "otel-canary-worker",
                "--summary", $summary
            ) + $Extra
            $output = & bash (Join-Path $script:Here "check.sh") @arguments 2>&1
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
            Query   = Get-Content -Raw (Join-Path $dir "queries.log")
        }
    }
}

Describe "telemetry-canary.yml" {
    It "deploys every template with a telemetry bootstrap, from its own folder" {
        $paths = @($script:Http.path) + $script:Workflow.jobs.'deploy-worker'.with.'context-path'
        $paths | Should -Be @(
            "golden-paths/containerize-service/python",
            "golden-paths/containerize-service/dotnet",
            "golden-paths/containerize-service/node",
            "golden-paths/new-service/templates/api-service",
            "golden-paths/new-service/templates/worker")
        foreach ($p in $paths) { Test-Path (Join-Path $script:RepoRoot "$p/Dockerfile") | Should -BeTrue }
        $script:Workflow.jobs.'deploy-http'.with.'dockerfile-path' | Should -Be '${{ matrix.path }}/Dockerfile'
        $script:Workflow.jobs.'deploy-http'.with.'context-path' | Should -Be '${{ matrix.path }}'
    }

    It "deploys with a released, dated build-deploy version, never @main or @v2" {
        foreach ($job in "deploy-http", "deploy-worker") {
            $uses = $script:Workflow.jobs[$job].uses
            $uses | Should -Match '^PikeElectric/pike-platform/\.github/workflows/build-deploy-(api-service|worker)\.yml@v\d+\.\d+\.\d+$'
            $script:Changelog | Should -Match ("(?m)^## " + [regex]::Escape(($uses -split '@')[-1]) + " \(\d{4}-\d{2}-\d{2}\)")
        }
    }

    It "takes the api-service template through a canary rollout (plan B4), the others single" {
        $with = $script:Workflow.jobs.'deploy-http'.with
        $with.rollout | Should -Be '${{ matrix.rollout }}'
        foreach ($entry in $script:Http) {
            $expected = if ($entry.app -eq "otel-canary-api-service") { "canary" } else { "single" }
            $entry.rollout | Should -Be $expected -Because "$($entry.app): the new-service prod template deploys api-service with rollout: canary"
        }
        $with.'canary-steps' | Should -Be "50,100"
        $with.'canary-bake-minutes' | Should -BeLessOrEqual 5 -Because "a release's canary should take minutes"
        $with.ContainsKey('smoke-test-command') | Should -BeFalse -Because "the runner can't reach the label URL with public access off"
    }

    It "deploys each canary with platform bindings, its own prefixed variables and its own identity" {
        foreach ($job in "deploy-http", "deploy-worker") {
            $with = $script:Workflow.jobs[$job].with
            $with.'platform-bindings' | Should -BeTrue
            $with.'config-file' | Should -Be "ci/telemetry-canary/dev.yaml"
            $with.environment | Should -Be "telemetry-canary"
            $with.'min-replicas' | Should -Be 1 -Because "a revision must start without traffic"
        }
        foreach ($m in $script:Http) {
            $m.prefix | Should -Be (($m.app -replace '^otel-canary-', 'OTEL_CANARY_' -replace '-', '_').ToUpper() + "_")
        }
        $script:Workflow.jobs.'deploy-http'.with.'vars-prefix' | Should -Be '${{ matrix.prefix }}'
        $script:Workflow.jobs.'deploy-http'.with.'deploy-identity-resource-id' | Should -Match '/userAssignedIdentities/id-deploy-\$\{\{ matrix\.app \}\}-dev$'
        $script:Workflow.jobs.'deploy-worker'.with.'vars-prefix' | Should -Be "OTEL_CANARY_WORKER_"
        $script:Workflow.jobs.'deploy-worker'.with.'deploy-identity-resource-id' | Should -Match '/userAssignedIdentities/id-deploy-otel-canary-worker-dev$'
    }

    It "runs from main only" {
        $script:Workflow.on.push.branches | Should -Be @("main")
        $script:Workflow.jobs.guard.steps[0].if | Should -Be "github.ref != 'refs/heads/main'"
        $script:Workflow.jobs.'deploy-http'.needs | Should -Be "guard"
        $script:Workflow.jobs.'deploy-worker'.needs | Should -Be "guard"
    }

    It "runs when a template's bootstrap changes" {
        $paths = $script:Workflow.on.push.paths
        foreach ($p in "golden-paths/containerize-service/dotnet/**", "golden-paths/containerize-service/node/**", "golden-paths/containerize-service/python/**",
            "golden-paths/new-service/templates/api-service/src/**", "golden-paths/new-service/templates/worker/src/**") {
            $paths | Should -Contain $p
        }
    }

    It "checks every canary after the deploys, from the run's start, as a canary identity" {
        $check = $script:Workflow.jobs.check
        $check.needs | Should -Be @("guard", "deploy-http", "deploy-worker")
        $check.environment | Should -Be "telemetry-canary"
        $login = @($check.steps | Where-Object { $_.uses -like "azure/login@*" })[0]
        $login.with.'client-id' | Should -Be '${{ vars.OTEL_CANARY_PYTHON_AZURE_CLIENT_ID }}'
        $run = @($check.steps | Where-Object { $_.run -match 'check\.sh' })[0].run
        $run | Should -Match '--since "\$\{\{ needs\.guard\.outputs\.since \}\}"'
        $run | Should -Match "--http $((@($script:Http.app)) -join ',')(\s|$)"
        $run | Should -Match "--worker otel-canary-worker(\s|$)"
        $run | Should -Match "--app-insights appi-mdm-dev-eastus2-001"
        $run | Should -Match "--resource-group $($script:Workflow.jobs.'deploy-http'.with.'resource-group')"
    }
}

Describe "dev.yaml and rg-mdm-dev's unit" {
    It "sets no connection string or client ID: those come from the platform bindings" {
        $script:Config.Keys | Should -Be @("env")
        $script:Config.env.Keys | Should -Not -Contain "APPLICATIONINSIGHTS_CONNECTION_STRING"
        $script:Config.env.Keys | Should -Not -Contain "AZURE_CLIENT_ID"
    }

    It "declares one component per canary the workflow deploys" {
        @($script:Canaries.appName | Sort-Object) | Should -Be @($script:Names | Sort-Object)
    }

    It "<_> has platform bindings, an identity trusting only pike-platform's telemetry-canary environment, and nothing extra" -ForEach @(
        "otel-canary-python", "otel-canary-dotnet", "otel-canary-node", "otel-canary-api-service", "otel-canary-worker"
    ) {
        $c = @($script:Canaries | Where-Object appName -EQ $_)[0]
        $c.kind | Should -Be "app"
        $c.platformBindings | Should -BeTrue
        $c.github.repo | Should -Be "pike-platform"
        $c.github.environment | Should -Be "telemetry-canary"
        $c.serviceBus | Should -Be "none"
        $c.Keys | Should -Not -Contain "serviceBusQueues"
        $c.Keys | Should -Not -Contain "storage"
        $c.Keys | Should -Not -Contain "writesOwnSecrets"
        @($c.secretsOfficerPrincipalIds).Count | Should -Be 0
        $c.maxReplicas | Should -Be 1
    }

    It "gives every canary its own Key Vault token" {
        $tokens = @($script:UnitParams.components.value | ForEach-Object { $_.keyVaultToken ?? $_.appName.Substring(0, 3) })
        foreach ($c in $script:Canaries) { @($tokens | Where-Object { $_ -eq $c.keyVaultToken }).Count | Should -Be 1 -Because "$($c.appName)'s vault is its own" }
    }
}

Describe "check.sh" {
    It "passes once every canary has a record, and summarises them" {
        $r = Invoke-Check -Polls @(
            (Rows @("otel-canary-python")),
            (Rows @("otel-canary-python", "otel-canary-dotnet", "otel-canary-worker")))
        $r.Code | Should -Be 0 -Because $r.Output
        $r.Output | Should -Match "Waiting for otel-canary-dotnet otel-canary-worker"
        $r.Summary | Should -Match "Telemetry canary: proven"
        $r.Summary | Should -Match "\| otel-canary-worker \| startup log \| 1 \|"
        @($r.Calls).Count | Should -Be 2
    }

    It "queries the component through Azure Resource Manager, for this run's records only" {
        $r = Invoke-Check -Polls @((Rows @("otel-canary-python", "otel-canary-dotnet", "otel-canary-worker")))
        $r.Calls[0] | Should -Match "rest --method post --url https://management\.azure\.com/subscriptions/ad482d17-e1b7-496f-9d97-f56b905c6530/resourceGroups/rg-mdm-dev/providers/Microsoft\.Insights/components/appi-mdm-dev-eastus2-001/query\?api-version="
        $q = ($r.Query | ConvertFrom-Json).query
        $q | Should -Match "let since = datetime\(2026-11-16T22:00:00Z\);"
        $q | Should -Match "traces \| where timestamp > since and cloud_RoleName in \('otel-canary-python','otel-canary-dotnet'\) and message == strcat\('Telemetry on: sending to Application Insights as ', cloud_RoleName\)"
        $q | Should -Match "requests \| where timestamp > since and cloud_RoleName in \('otel-canary-worker'\) and name == 'heartbeat'"
    }

    It "fails after its timeout, naming the canaries that never reported" {
        $r = Invoke-Check -Polls @((Rows @("otel-canary-python"))) -Extra @("--timeout-minutes", "0")
        $r.Code | Should -Be 1
        $r.Output | Should -Match "no telemetry from otel-canary-dotnet otel-canary-worker"
        $r.Summary | Should -Match "not proven"
        $r.Summary | Should -Match "telemetry is off"
    }

    It "fails when the query fails, with the API's error" {
        $r = Invoke-Check -Polls @("[]") -Fail
        $r.Code | Should -Be 1
        $r.Output | Should -Match "App Insights query failed: ERROR: Forbidden"
    }

    It "refuses <Why>" -ForEach @(
        @{ Why = "a --since that isn't UTC"; Extra = @(); Since = "2026-11-16 22:00" }
        @{ Why = "a name that isn't an app name"; Extra = @("--worker", "x'); drop"); Since = "2026-11-16T22:00:00Z" }
    ) {
        $r = Invoke-Check -Polls @("[]") -Extra $Extra -Since $Since
        $r.Code | Should -Be 2
        @($r.Calls).Count | Should -Be 0
    }
}
