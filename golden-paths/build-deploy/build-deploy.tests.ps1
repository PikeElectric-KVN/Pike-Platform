#Requires -Modules Pester

<#
.SYNOPSIS
Structural tests for the reusable build & deploy workflows (v2) and the
new-service templates that call them.

.DESCRIPTION
These workflows can only really run inside a caller's repo against
Azure, so each property the first real consumer found broken is pinned
here instead, statically:
- no job checks out another repository (the v1 `alerts` job did, and a
  caller's token can't read private pike-platform: GAPS.md #115);
- every job declares the GitHub environment (GAPS.md #114);
- deploy jobs queue per app and environment (concurrency);
- the Container Apps archetypes build, scan and push and apply runtime
  config through the shared composite actions in .github/actions, by
  full name, with inputs those actions declare (their behaviour is
  tested in deploy-core.tests.ps1);
- identity inputs are optional, read from environment-scoped variables;
- every input a new-service template passes exists on the workflow it
  calls, and every required input is passed (a template that wouldn't
  run is caught here, not by the first team that copies it);
- docs and templates point at the current major, not v1.

YAML is parsed with Ruby (preinstalled on GitHub runners), which reads
the `on:` key as boolean true.

Run: Invoke-Pester golden-paths/build-deploy/build-deploy.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Repo = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $script:Major = "v2"

    function Read-Yaml {
        param([string]$Path)
        $json = & ruby -ryaml -rjson -e 'd = YAML.load_file(ARGV[0]); d["on"] = d.delete(true) if d.key?(true); puts JSON.dump(d)' $Path
        if ($LASTEXITCODE -ne 0) { throw "could not parse $Path" }
        return $json | ConvertFrom-Json -AsHashtable
    }

    function Get-Inputs {
        param([hashtable]$Workflow)
        return $Workflow.on.workflow_call.inputs
    }

    $script:Archetypes = @("api-service", "worker", "container-apps-job", "static-frontend")
    $script:Workflows = @{}
    foreach ($a in $script:Archetypes) {
        $script:Workflows[$a] = Read-Yaml (Join-Path $script:Repo ".github/workflows/build-deploy-$a.yml")
    }
}

Describe "reusable build & deploy workflows" {
    It "<Name>: no job checks out another repository" -ForEach @(
        @{ Name = "api-service" }, @{ Name = "worker" }, @{ Name = "container-apps-job" }, @{ Name = "static-frontend" }
    ) {
        foreach ($job in $script:Workflows[$Name].jobs.Values) {
            foreach ($step in $job.steps) {
                if ($step.uses -like "actions/checkout*") {
                    $step.with.repository | Should -BeNullOrEmpty -Because "a caller's GITHUB_TOKEN can't read private pike-platform (GAPS.md #115)"
                }
            }
        }
    }

    It "<Name>: every job declares the caller's GitHub environment" -ForEach @(
        @{ Name = "api-service" }, @{ Name = "worker" }, @{ Name = "container-apps-job" }, @{ Name = "static-frontend" }
    ) {
        $script:Workflows[$Name].on.workflow_call.inputs.environment.required | Should -BeTrue
        foreach ($kv in $script:Workflows[$Name].jobs.GetEnumerator()) {
            $kv.Value.environment | Should -Be '${{ inputs.environment }}' -Because "job '$($kv.Key)' needs the environment-scoped OIDC subject (GAPS.md #114)"
        }
    }

    It "<Name>: the deploying job queues per repo, app and environment" -ForEach @(
        @{ Name = "api-service"; Job = "deploy" }, @{ Name = "worker"; Job = "deploy" },
        @{ Name = "container-apps-job"; Job = "deploy" }, @{ Name = "static-frontend"; Job = "build-deploy" }
    ) {
        $c = $script:Workflows[$Name].jobs[$Job].concurrency
        $c.group | Should -Match 'github\.repository'
        $c.group | Should -Match 'inputs\.app-name'
        $c.group | Should -Match 'inputs\.environment'
        $c['cancel-in-progress'] | Should -BeFalse -Because "a cancelled deploy can leave an app half-updated"
    }

    It "<Name>: has no alert-only inputs left over from v1" -ForEach @(
        @{ Name = "api-service" }, @{ Name = "worker" }
    ) {
        $inputs = Get-Inputs $script:Workflows[$Name]
        foreach ($gone in "log-analytics-workspace-id", "notification-emails", "platform-ref") {
            $inputs.Keys | Should -Not -Contain $gone
        }
        $script:Workflows[$Name].jobs.Keys | Should -Not -Contain "alerts"
    }

    It "<Name>: identity inputs are optional and fall back to environment-scoped variables" -ForEach @(
        @{ Name = "api-service" }, @{ Name = "worker" }, @{ Name = "container-apps-job" }, @{ Name = "static-frontend" }
    ) {
        $inputs = Get-Inputs $script:Workflows[$Name]
        $inputs.Keys | Should -Contain "vars-prefix"
        foreach ($i in "client-id", "tenant-id", "subscription-id", "deploy-identity-resource-id") {
            if ($inputs.ContainsKey($i)) { $inputs[$i].required | Should -BeFalse -Because "$i is read from vars when not passed" }
        }
        foreach ($job in $script:Workflows[$Name].jobs.Values) {
            $job.env.CLIENT_ID | Should -Match "vars\[format\('\{0\}AZURE_CLIENT_ID', inputs\.vars-prefix\)\]"
        }
    }

    It "<Name>: build-scan-push is the shared action, and the job's outputs come from it" -ForEach @(
        @{ Name = "api-service" }, @{ Name = "worker" }, @{ Name = "container-apps-job" }
    ) {
        # The Trivy gate, attestation and promotion mode live in the
        # action (deploy-core.tests.ps1); here, only that every archetype
        # uses it, with nothing else building or pushing beside it.
        $job = $script:Workflows[$Name].jobs['build-scan-push']
        $core = @($job.steps | Where-Object { $_.uses -like "PikeElectric/pike-platform/.github/actions/build-scan-push@*" })
        $core.Count | Should -Be 1
        $job.outputs.image | Should -Be "`${{ steps.$($core[0].id).outputs.image }}"
        $job.outputs.digest | Should -Be "`${{ steps.$($core[0].id).outputs.digest }}"
        $job.steps | Where-Object { $_.uses -match "^(docker/build-push-action|aquasecurity/trivy-action|actions/attest-build-provenance)" } | Should -BeNullOrEmpty
        $core[0].with['source-acr-login-server'] | Should -Be '${{ inputs.source-acr-login-server }}' -Because "promotion mode passes through unchanged"
    }

    It "<Name>: every pike-platform action it uses exists, by full name, gets only inputs it declares and every required one" -ForEach @(
        @{ Name = "api-service" }, @{ Name = "worker" }, @{ Name = "container-apps-job" }, @{ Name = "static-frontend" }
    ) {
        foreach ($job in $script:Workflows[$Name].jobs.Values) {
            foreach ($step in @($job.steps | Where-Object { $_.uses -like "PikeElectric/pike-platform/.github/actions/*" })) {
                $step.uses | Should -Match '^PikeElectric/pike-platform/\.github/actions/[a-z0-9-]+@[A-Za-z0-9._/-]+$' -Because "a literal ref the release can pin (experiment 0002)"
                $actionName = ($step.uses -replace '^PikeElectric/pike-platform/\.github/actions/([^@]+)@.*$', '$1')
                $file = Join-Path $script:Repo ".github/actions/$actionName/action.yml"
                Test-Path $file | Should -BeTrue -Because "$($step.uses) must exist in this repo"
                $declared = (Read-Yaml $file).inputs
                foreach ($k in $step.with.Keys) { $declared.Keys | Should -Contain $k -Because "$actionName is passed '$k'" }
                foreach ($kv in $declared.GetEnumerator()) {
                    if ($kv.Value.required) { $step.with.Keys | Should -Contain $kv.Key -Because "$actionName requires '$($kv.Key)'" }
                }
            }
        }
    }

    It "no released workflow or composite action uses a local ./ action" {
        # Inside a workflow an app repo calls, ./ resolves against the
        # app's workspace, so the step fails (experiment 0002). Use
        # PikeElectric/pike-platform/.github/actions/<name>@<ref>; the
        # release pins <ref> (release/release.sh).
        $files = @(Get-ChildItem (Join-Path $script:Repo ".github/workflows") -Filter "build-deploy-*.yml") +
                 @(Get-Item (Join-Path $script:Repo ".github/workflows/containerize-service-scan.yml"))
        $actions = Join-Path $script:Repo ".github/actions"
        if (Test-Path $actions) { $files += @(Get-ChildItem $actions -Recurse -Include "*.yml", "*.yaml") }
        $hits = $files | Select-String -Pattern '^\s*(-\s*)?uses:\s*["'']?\./' | ForEach-Object { "$($_.Filename):$($_.LineNumber)" }
        $hits | Should -BeNullOrEmpty
    }

    It "containerize-service-scan.yml pins Trivy to a commit too" {
        $wf = Read-Yaml (Join-Path $script:Repo ".github/workflows/containerize-service-scan.yml")
        $uses = $wf.jobs.Values | ForEach-Object { $_.steps } | Where-Object { $_.uses -like "aquasecurity/trivy-action*" } | ForEach-Object { $_.uses }
        $uses | Should -Match '@[0-9a-f]{40}$'
    }
}

Describe "runtime config (config-file)" {
    # The script's behaviour is tested in deploy-core.tests.ps1; here, how
    # each archetype wires the shared action in.
    It "<Name>: applies the file with the shared runtime-config action, for a <Kind>" -ForEach @(
        @{ Name = "api-service"; Kind = "containerapp"; If = "inputs.config-file != '' && inputs.bicep-template-path == ''" }
        @{ Name = "worker"; Kind = "containerapp"; If = "inputs.config-file != ''" }
        @{ Name = "container-apps-job"; Kind = "containerapp job"; If = "inputs.config-file != ''" }
    ) {
        $step = @($script:Workflows[$Name].jobs.deploy.steps | Where-Object { $_.name -eq "Apply runtime config (env vars and Key Vault references)" })
        $step.Count | Should -Be 1
        $step[0].uses | Should -BeLike "PikeElectric/pike-platform/.github/actions/runtime-config@*"
        $step[0].if | Should -Be $If
        $step[0].with['app-kind'] | Should -Be $Kind
        $step[0].with['config-file'] | Should -Be '${{ inputs.config-file }}'
        $step[0].with['key-vault-name'] | Should -Be '${{ env.KEY_VAULT_NAME }}' -Because "key-vault-name falls back to <vars-prefix>AZURE_KEY_VAULT_NAME in the job env"
        $step[0].with['deploy-identity-id'] | Should -Be '${{ env.DEPLOY_IDENTITY_ID }}'
        $script:Workflows[$Name].jobs.deploy.env.KEY_VAULT_NAME | Should -Match "vars\[format\('\{0\}AZURE_KEY_VAULT_NAME', inputs\.vars-prefix\)\]"
    }

    It "<Name>: config-file and key-vault-name are optional inputs, and the caller's repo is checked out to read the file" -ForEach @(
        @{ Name = "api-service" }, @{ Name = "worker" }, @{ Name = "container-apps-job" }
    ) {
        $inputs = Get-Inputs $script:Workflows[$Name]
        $inputs['config-file'].required | Should -BeFalse
        $inputs['key-vault-name'].required | Should -BeFalse
        $checkout = @($script:Workflows[$Name].jobs.deploy.steps | Where-Object { $_.uses -like "actions/checkout*" })
        $checkout.Count | Should -Be 1
        $checkout[0].if | Should -Match "inputs\.config-file != ''"
    }

    It "<Name>: platform-bindings is an optional boolean, off by default, passed to the runtime-config action" -ForEach @(
        @{ Name = "api-service" }, @{ Name = "worker" }, @{ Name = "container-apps-job" }
    ) {
        $inputs = Get-Inputs $script:Workflows[$Name]
        $inputs['platform-bindings'].type | Should -Be "boolean"
        $inputs['platform-bindings'].required | Should -BeFalse
        $inputs['platform-bindings'].default | Should -BeFalse
        $step = @($script:Workflows[$Name].jobs.deploy.steps | Where-Object { $_.name -eq "Apply runtime config (env vars and Key Vault references)" })
        $step[0].with['platform-bindings'] | Should -Be '${{ inputs.platform-bindings }}'
    }

    It "<Name>: refuses platform-bindings first in the deploy job when the runtime-config step wouldn't run" -ForEach @(
        @{ Name = "api-service"; If = "inputs.platform-bindings && (inputs.config-file == '' || inputs.bicep-template-path != '')" }
        @{ Name = "worker"; If = "inputs.platform-bindings && inputs.config-file == ''" }
        @{ Name = "container-apps-job"; If = "inputs.platform-bindings && inputs.config-file == ''" }
    ) {
        $steps = @($script:Workflows[$Name].jobs.deploy.steps)
        $steps[0].name | Should -Be "Reject platform-bindings without config-file" -Because "it must fail before anything is deployed"
        $steps[0].if | Should -Be $If
        $steps[0].run | Should -Match "exit 1"
    }

    It "<Name>: tells the runtime-config action whether an http scale rule is possible (plan B1)" -ForEach @(
        @{ Name = "api-service"; Ingress = "true" }, @{ Name = "worker"; Ingress = "false" }, @{ Name = "container-apps-job"; Ingress = $null }
    ) {
        $step = @($script:Workflows[$Name].jobs.deploy.steps | Where-Object { $_.name -eq "Apply runtime config (env vars and Key Vault references)" })
        $step[0].with['http-ingress'] | Should -Be $Ingress -Because "the archetype sets it, never the caller; a job refuses scale and leaves it at the default"
        (Get-Inputs $script:Workflows[$Name]).Keys | Should -Not -Contain "http-ingress"
    }

    It "<Name>: documents the scale section in config-file's description" -ForEach @(@{ Name = "api-service" }, @{ Name = "worker" }) {
        (Get-Inputs $script:Workflows[$Name])['config-file'].description | Should -Match "``scale``.*at most 30"
    }

    It "container-apps-job refuses env-vars combined with config-file" {
        $guard = @($script:Workflows["container-apps-job"].jobs.deploy.steps | Where-Object { $_.name -eq "Reject env-vars combined with config-file" })
        $guard.Count | Should -Be 1
        $guard[0].if | Should -Be "inputs.env-vars != '' && inputs.config-file != ''"
    }
}

Describe "container-apps-job run-after-deploy" {
    BeforeAll {
        $script:JobSteps = $script:Workflows["container-apps-job"].jobs.deploy.steps

        # Runs the step's script with az stubbed: `job start` returns an
        # execution name, `execution show` returns the given status.
        function Invoke-RunStep {
            param([string]$Status)
            $dir = Join-Path $TestDrive ([guid]::NewGuid().ToString())
            New-Item -ItemType Directory -Path (Join-Path $dir "bin") -Force | Out-Null
            @"
#!/usr/bin/env bash
case "`$*" in
  *"job start"*) echo db-migrate-abc123 ;;
  *"execution show"*) echo $Status ;;
esac
"@ | Set-Content (Join-Path $dir "bin/az")
            & chmod +x (Join-Path $dir "bin/az")
            $step = @($script:JobSteps | Where-Object { $_.name -like "Run once and wait*" })[0]
            $step.run | Set-Content (Join-Path $dir "step.sh")
            $envs = @{ APP = "db-migrate"; RG = "rg-mdm-dev"; TIMEOUT_MINUTES = "1"; GITHUB_STEP_SUMMARY = (Join-Path $dir "summary.md") }
            $old = @{}; foreach ($k in $envs.Keys) { $old[$k] = [Environment]::GetEnvironmentVariable($k); [Environment]::SetEnvironmentVariable($k, $envs[$k]) }
            $oldPath = $env:PATH; $env:PATH = "$(Join-Path $dir 'bin'):$oldPath"
            try { $out = & bash (Join-Path $dir "step.sh") 2>&1; $code = $LASTEXITCODE }
            finally { $env:PATH = $oldPath; foreach ($k in $old.Keys) { [Environment]::SetEnvironmentVariable($k, $old[$k]) } }
            return [PSCustomObject]@{ ExitCode = $code; Output = ($out -join "`n") }
        }
    }

    It "is an opt-in boolean, defaulting to off" {
        $inputs = Get-Inputs $script:Workflows["container-apps-job"]
        $inputs['run-after-deploy'].type | Should -Be "boolean"
        $inputs['run-after-deploy'].default | Should -BeFalse
    }

    It "runs last, after the image, identity and config are applied" {
        $names = @($script:JobSteps | ForEach-Object { $_.name })
        $names[-1] | Should -BeLike "Run once and wait*"
        [array]::IndexOf($names, "Apply runtime config (env vars and Key Vault references)") | Should -BeLessThan ($names.Count - 1)
    }

    It "succeeds when the execution succeeds" {
        $r = Invoke-RunStep -Status "Succeeded"
        $r.ExitCode | Should -Be 0
        $r.Output | Should -Match "db-migrate-abc123 succeeded"
    }

    It "fails the workflow when the execution fails, naming where its logs are" {
        $r = Invoke-RunStep -Status "Failed"
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "ended Failed"
        $r.Output | Should -Match "ContainerAppConsoleLogs_CL"
    }

    It "<Name> installs the containerapp CLI extension before using the runner's az" -ForEach @(
        @{ Name = "api-service" }, @{ Name = "worker" }, @{ Name = "container-apps-job" }
    ) {
        $names = @($script:Workflows[$Name].jobs.deploy.steps | ForEach-Object { $_.name })
        $ext = [array]::IndexOf($names, "Add the Container Apps CLI extension")
        $ext | Should -BeGreaterOrEqual 0
        $ext | Should -BeLessThan ([array]::IndexOf($names, "Apply runtime config (env vars and Key Vault references)"))
    }
}

Describe "api-service tcp-probes" {
    BeforeAll {
        $script:ApiSteps = $script:Workflows["api-service"].jobs.deploy.steps

        # Runs the step's script with az stubbed: GET returns the given
        # template, PATCH records its body, provisioningState returns $State.
        function Invoke-ProbeStep {
            param([string]$Template, [string]$State = "Succeeded")
            $dir = Join-Path $TestDrive ([guid]::NewGuid().ToString())
            New-Item -ItemType Directory -Path (Join-Path $dir "bin") -Force | Out-Null
            $Template | Set-Content (Join-Path $dir "template.json")
            @"
#!/usr/bin/env bash
case "`$*" in
  *"account show"*) echo sub-1 ;;
  *"--method patch"*) echo "`$*" >> "$dir/calls.log"; while [ `$# -gt 0 ]; do [ "`$1" = --body ] && printf '%s' "`$2" > "$dir/body.json"; shift; done ;;
  *"properties.template"*) echo "`$*" >> "$dir/calls.log"; cat "$dir/template.json" ;;
  *"provisioningState"*) echo $State ;;
esac
"@ | Set-Content (Join-Path $dir "bin/az")
            & chmod +x (Join-Path $dir "bin/az")
            $step = @($script:ApiSteps | Where-Object { $_.name -like "Set TCP health probes*" })[0]
            $step.run | Set-Content (Join-Path $dir "step.sh")
            $envs = @{ APP = "query-api"; RG = "rg-mdm-dev"; PORT = "8000"; GITHUB_STEP_SUMMARY = "" }
            $old = @{}; foreach ($k in $envs.Keys) { $old[$k] = [Environment]::GetEnvironmentVariable($k); [Environment]::SetEnvironmentVariable($k, $envs[$k]) }
            $oldPath = $env:PATH; $env:PATH = "$(Join-Path $dir 'bin'):$oldPath"
            try { $out = & bash (Join-Path $dir "step.sh") 2>&1; $code = $LASTEXITCODE }
            finally { $env:PATH = $oldPath; foreach ($k in $old.Keys) { [Environment]::SetEnvironmentVariable($k, $old[$k]) } }
            $bodyFile = Join-Path $dir "body.json"
            return [PSCustomObject]@{
                ExitCode = $code; Output = ($out -join "`n")
                Calls = @(if (Test-Path (Join-Path $dir "calls.log")) { Get-Content (Join-Path $dir "calls.log") })
                Body = $(if (Test-Path $bodyFile) { Get-Content $bodyFile -Raw | ConvertFrom-Json -AsHashtable })
            }
        }

        $script:Bare = '{"revisionSuffix":"abc","volumes":null,"containers":[{"name":"query-api","image":"cr/query-api:1","env":[{"name":"DATABASE_URL","secretRef":"database-url"}],"probes":[]}],"scale":{"minReplicas":0,"maxReplicas":3}}'
    }

    It "is an opt-in boolean, defaulting to off, for the generic path only" {
        $inputs = Get-Inputs $script:Workflows["api-service"]
        $inputs['tcp-probes'].type | Should -Be "boolean"
        $inputs['tcp-probes'].default | Should -BeFalse
        $step = @($script:ApiSteps | Where-Object { $_.name -like "Set TCP health probes*" })[0]
        $step.if | Should -Be "inputs.tcp-probes && inputs.bicep-template-path == ''"
    }

    It "runs after the image, identity and runtime config are applied, and before a canary rollout" {
        $names = @($script:ApiSteps | ForEach-Object { $_.name })
        $probes = [array]::IndexOf($names, "Set TCP health probes (generic path)")
        $probes | Should -BeGreaterThan ([array]::IndexOf($names, "Apply runtime config (env vars and Key Vault references)"))
        $names[$probes + 1] | Should -Be "Canary rollout (plan B4)" -Because "the canary is the deploy's final revision, probes included"
        $names[-1] | Should -Be "Canary rollout (plan B4)"
    }

    It "patches startup, readiness and liveness TCP probes on target-port, keeping the rest of the container" {
        $r = Invoke-ProbeStep $script:Bare
        $r.ExitCode | Should -Be 0
        $r.Calls[0] | Should -Match "/subscriptions/sub-1/resourceGroups/rg-mdm-dev/providers/Microsoft\.App/containerApps/query-api\?api-version="
        $r.Calls[1] | Should -Match "^rest --method patch "
        $t = $r.Body.properties.template
        $t.ContainsKey("revisionSuffix") | Should -BeFalse -Because "reusing a revision suffix makes the patch fail"
        $c = $t.containers[0]
        $c.image | Should -Be "cr/query-api:1"
        $c.env[0].secretRef | Should -Be "database-url"
        @($c.probes | ForEach-Object { $_.type }) | Should -Be @("Startup", "Readiness", "Liveness")
        foreach ($p in $c.probes) {
            $p.tcpSocket.port | Should -Be 8000
            $p.failureThreshold | Should -BeLessOrEqual 10 -Because "Container Apps rejects more than 10"
            $p.ContainsKey("httpGet") | Should -BeFalse
        }
        $t.scale.maxReplicas | Should -Be 3
        $t.ContainsKey("volumes") | Should -BeFalse -Because "a null in a merge patch deletes the field"
    }

    It "doesn't patch (no extra revision) when the probes already match" {
        $first = Invoke-ProbeStep $script:Bare
        $current = $first.Body.properties.template
        # Azure returns the probes in its own order, with extra nulls.
        $current.containers[0].probes = @($current.containers[0].probes[2], $current.containers[0].probes[0], $current.containers[0].probes[1])
        foreach ($p in $current.containers[0].probes) { $p.httpGet = $null }
        $r = Invoke-ProbeStep ($current | ConvertTo-Json -Depth 20)
        $r.ExitCode | Should -Be 0
        $r.Output | Should -Match "already set"
        @($r.Calls | Where-Object { $_ -match "--method patch" }).Count | Should -Be 0
    }

    It "fails the workflow when Azure rejects the change" {
        $r = Invoke-ProbeStep $script:Bare -State "Failed"
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "left query-api Failed"
    }
}

Describe "api-service ingress (plan B3)" {
    # The runtime-config action applies `ingress` on every deploy (tested in
    # deploy-core.tests.ps1); here, that a new app is created with it.
    BeforeAll {
        $script:ApiSteps = $script:Workflows["api-service"].jobs.deploy.steps
        $script:IngressStep = @($script:ApiSteps | Where-Object { $_.name -eq "Read ingress from config-file (plan B3)" })

        function Invoke-IngressStep {
            param([string]$Yaml)
            $dir = Join-Path $TestDrive ([guid]::NewGuid().ToString())
            New-Item -ItemType Directory -Path $dir -Force | Out-Null
            $Yaml | Set-Content (Join-Path $dir "dev.yaml")
            $script:IngressStep[0].run | Set-Content (Join-Path $dir "step.sh")
            $out = Join-Path $dir "github_output"; New-Item -ItemType File -Path $out | Out-Null
            $envs = @{ CONFIG_FILE = (Join-Path $dir "dev.yaml"); GITHUB_OUTPUT = $out }
            $old = @{}; foreach ($k in $envs.Keys) { $old[$k] = [Environment]::GetEnvironmentVariable($k); [Environment]::SetEnvironmentVariable($k, $envs[$k]) }
            try { $o = & bash (Join-Path $dir "step.sh") 2>&1; $code = $LASTEXITCODE }
            finally { foreach ($k in $old.Keys) { [Environment]::SetEnvironmentVariable($k, $old[$k]) } }
            return [PSCustomObject]@{ ExitCode = $code; Output = ($o -join "`n"); Written = (Get-Content -Raw $out) }
        }
    }

    It "reads the file's ingress after checkout and before logging in, on the generic path only" {
        $script:IngressStep.Count | Should -Be 1
        $script:IngressStep[0].id | Should -Be "ingress"
        $script:IngressStep[0].if | Should -Be "inputs.config-file != '' && inputs.bicep-template-path == ''"
        $script:IngressStep[0].env.CONFIG_FILE | Should -Be '${{ inputs.config-file }}' -Because "the path reaches the script through env, never interpolated"
        $names = @($script:ApiSteps | ForEach-Object { $_.name })
        $i = [array]::IndexOf($names, "Read ingress from config-file (plan B3)")
        $i | Should -BeGreaterThan ([array]::IndexOf(@($script:ApiSteps | ForEach-Object { $_.uses }), "actions/checkout@v7"))
        $i | Should -BeLessThan ([array]::IndexOf($names, "Azure login (OIDC)"))
    }

    It "creates a new app with the file's ingress, external when the file has none" {
        $run = @($script:ApiSteps | Where-Object { $_.name -like "Deploy to Container Apps (create or update*" })[0].with.inlineScript
        $run | Should -Match ([regex]::Escape(@'
--ingress "${{ steps.ingress.outputs.type || 'external' }}"
'@.Trim()))
        $run | Should -Not -Match "--ingress external"
    }

    It "outputs <Want> for <Why>" -ForEach @(
        @{ Why = "ingress: internal"; Yaml = "ingress: internal"; Want = "internal" }
        @{ Why = "ingress: external"; Yaml = "env:`n  A: b`ningress: external"; Want = "external" }
        @{ Why = "a file without ingress"; Yaml = "env:`n  A: b"; Want = "external" }
        @{ Why = "an empty file"; Yaml = ""; Want = "external" }
    ) {
        $r = Invoke-IngressStep $Yaml
        $r.ExitCode | Should -Be 0 -Because $r.Output
        $r.Written | Should -Be "type=$Want`n"
    }

    It "fails before anything is deployed on any other value" {
        $r = Invoke-IngressStep "ingress: vnet"
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "ingress: must be internal or external, not 'vnet'"
        $r.Written | Should -BeNullOrEmpty
    }

    It "<Name> has no ingress step (no HTTP ingress; runtime-config refuses the key)" -ForEach @(@{ Name = "worker" }, @{ Name = "container-apps-job" }) {
        @($script:Workflows[$Name].jobs.deploy.steps | Where-Object { $_.id -eq "ingress" }).Count | Should -Be 0
    }

    It "documents ingress in config-file's description" {
        (Get-Inputs $script:Workflows["api-service"])['config-file'].description | Should -Match "``ingress: internal``"
    }
}

Describe "replica inputs held to the scale ceiling (GAPS #197)" {
    BeforeAll {
        function Invoke-ReplicaCheck([string]$Name, [string]$Min, [string]$Max) {
            $step = @($script:Workflows[$Name].jobs.deploy.steps | Where-Object { $_.name -eq "Check replica inputs" })[0]
            $old = @{ MIN = $env:MIN; MAX = $env:MAX }; $env:MIN = $Min; $env:MAX = $Max
            try { $o = $step.run | & bash 2>&1; $code = $LASTEXITCODE } finally { $env:MIN = $old.MIN; $env:MAX = $old.MAX }
            [PSCustomObject]@{ ExitCode = $code; Output = ($o -join "`n") }
        }
    }

    It "<Name> checks min/max-replicas before logging in, through env" -ForEach @(@{ Name = "api-service" }, @{ Name = "worker" }) {
        $steps = @($script:Workflows[$Name].jobs.deploy.steps)
        $names = @($steps | ForEach-Object { $_.name })
        $i = [array]::IndexOf($names, "Check replica inputs")
        $i | Should -BeGreaterOrEqual 0
        $i | Should -BeLessThan ([array]::IndexOf($names, "Azure login (OIDC)"))
        $steps[$i].env.MAX | Should -Be '${{ inputs.max-replicas }}'
        $steps[$i].run | Should -Not -Match '\$\{\{'
    }

    It "uses the same ceiling as config-file's scale" {
        $script = Get-Content -Raw (Join-Path $script:Repo ".github/actions/runtime-config/apply-runtime-config.sh")
        $ceiling = [regex]::Match($script, '(?m)^SCALE_MAX_REPLICAS_CEILING=(\d+)$').Groups[1].Value
        foreach ($n in "api-service", "worker") {
            @($script:Workflows[$n].jobs.deploy.steps | Where-Object { $_.name -eq "Check replica inputs" })[0].run | Should -Match "ceiling=$ceiling\b"
        }
    }

    It "<Name> accepts <Min>..<Max>" -ForEach @(
        @{ Name = "api-service"; Min = "0"; Max = "3" }, @{ Name = "worker"; Min = "1"; Max = "30" }, @{ Name = "api-service"; Min = "30"; Max = "30" }
    ) {
        (Invoke-ReplicaCheck $Name $Min $Max).ExitCode | Should -Be 0
    }

    It "<Name> refuses <Min>..<Max>" -ForEach @(
        @{ Name = "api-service"; Min = "0"; Max = "31" }, @{ Name = "worker"; Min = "0"; Max = "50" },
        @{ Name = "api-service"; Min = "5"; Max = "3" }, @{ Name = "worker"; Min = "0"; Max = "0" }, @{ Name = "api-service"; Min = "-1"; Max = "3" }
    ) {
        $r = Invoke-ReplicaCheck $Name $Min $Max
        $r.ExitCode | Should -Not -Be 0
        $r.Output | Should -Match "1 <= max <= 30"
    }
}

Describe "api-service build-args and commit (COMMIT / BUILD_TIME for /version)" {
    # build-args.sh and image-ref.sh are tested in deploy-core.tests.ps1;
    # here, that the workflow passes build-args in and the commit out.
    It "build-args is an optional string, empty by default, that warns against secrets" {
        $in = (Get-Inputs $script:Workflows["api-service"])['build-args']
        $in.required | Should -BeFalse
        $in.type | Should -Be "string"
        $in.default | Should -Be ""
        $in.description | Should -Match "NOT FOR SECRETS"
        $in.description | Should -Match "COMMIT"
        $in.description | Should -Match "BUILD_TIME"
    }

    It "passes build-args to the shared build action" {
        $core = $script:Workflows["api-service"].jobs['build-scan-push'].steps | Where-Object id -eq "core"
        $core.with['build-args'] | Should -Be '${{ inputs.build-args }}'
    }

    It "outputs the deployed image's commit, from the build job's action, for a caller's smoke test" {
        $wf = $script:Workflows["api-service"]
        $wf.jobs['build-scan-push'].outputs.commit | Should -Be '${{ steps.core.outputs.commit }}'
        $wf.on.workflow_call.outputs.commit.value | Should -Be '${{ jobs.build-scan-push.outputs.commit }}'
    }
}

Describe "api-service canary rollout (plan B4)" {
    # canary.sh's behaviour is tested in deploy-core.tests.ps1; here, how
    # the workflow wires it in.
    BeforeAll {
        $script:ApiSteps = $script:Workflows["api-service"].jobs.deploy.steps
        $script:Names = @($script:ApiSteps | ForEach-Object { $_.name })
        function Step([string]$Name) { @($script:ApiSteps | Where-Object { $_.name -eq $Name })[0] }
        function At([string]$Name) { [array]::IndexOf($script:Names, $Name) }
    }

    It "defaults to single, so every caller that doesn't ask keeps today's behaviour" {
        $in = Get-Inputs $script:Workflows["api-service"]
        $in.rollout.default | Should -Be "single"
        $in['canary-steps'].default | Should -Be "10,50,100"
        $in['canary-max-restarts'].default | Should -Be 0
    }

    It "refuses an unknown rollout, and canary with bicep-template-path, before logging in" {
        $check = Step "Check rollout (plan B4)"
        $check.env.ROLLOUT | Should -Be '${{ inputs.rollout }}'
        $check.run | Should -Match "rollout must be single or canary"
        $check.run | Should -Match "canary needs the generic deploy path"
        (At "Check rollout (plan B4)") | Should -BeLessThan (At "Azure login (OIDC)")
    }

    It "sets the revision mode after login and before anything is deployed" {
        $prep = Step "Revision mode (plan B4)"
        $prep.uses | Should -Be "PikeElectric/pike-platform/.github/actions/canary@main"
        $prep.with.mode | Should -Be "`${{ inputs.rollout == 'canary' && 'prepare' || 'single' }}"
        $prep.if | Should -Be "inputs.bicep-template-path == ''"
        (At "Revision mode (plan B4)") | Should -BeGreaterThan (At "Add the Container Apps CLI extension")
        (At "Revision mode (plan B4)") | Should -BeLessThan (At "Deploy to Container Apps (create or update, generic path)")
    }

    It "installs the CLI extension for every generic deploy, before the first step that needs it" {
        (Step "Add the Container Apps CLI extension").if | Should -Be "inputs.bicep-template-path == ''"
        (At "Add the Container Apps CLI extension") | Should -BeGreaterThan (At "Azure login (OIDC)")
    }

    It "rolls out last, after runtime config and probes, so the canary is the deploy's final revision" {
        $roll = Step "Canary rollout (plan B4)"
        $roll.uses | Should -Be "PikeElectric/pike-platform/.github/actions/canary@main"
        $roll.with.mode | Should -Be "rollout"
        $roll.with.stable | Should -Be '${{ steps.canary-prepare.outputs.stable }}'
        $roll.if | Should -Be "inputs.rollout == 'canary' && inputs.bicep-template-path == ''"
        (At "Canary rollout (plan B4)") | Should -Be ($script:Names.Count - 1)
        (Step "Revision mode (plan B4)").id | Should -Be "canary-prepare"
    }

    It "passes every canary input through" {
        $with = (Step "Canary rollout (plan B4)").with
        foreach ($k in @{ steps = "canary-steps"; "bake-minutes" = "canary-bake-minutes"; "max-error-percent" = "canary-max-error-percent"
                         "max-restarts" = "canary-max-restarts"; "min-requests" = "canary-min-requests"; "smoke-test-command" = "smoke-test-command" }.GetEnumerator()) {
            $with[$k.Key] | Should -Be "`${{ inputs.$($k.Value) }}"
        }
    }

    It "gives the smoke test the commit the canary should report" {
        (Step "Canary rollout (plan B4)").env.EXPECTED_COMMIT | Should -Be '${{ needs.build-scan-push.outputs.commit }}'
    }

    It "<Name> has no canary (no traffic to split)" -ForEach @(@{ Name = "worker" }, @{ Name = "container-apps-job" }) {
        @($script:Workflows[$Name].jobs.deploy.steps | Where-Object { $_.uses -like "*actions/canary@*" }).Count | Should -Be 0
    }
}

Describe "new-service templates" {
    It "<Template>'s deploy.yml passes only inputs the workflow has, and every required one" -ForEach @(
        @{ Template = "api-service"; Archetype = "api-service" }, @{ Template = "worker"; Archetype = "worker" }
        @{ Template = "static-frontend"; Archetype = "static-frontend" }
        @{ Template = "api-service-python"; Archetype = "api-service" }, @{ Template = "worker-python"; Archetype = "worker" }
    ) {
        $caller = Read-Yaml (Join-Path $script:Repo "golden-paths/new-service/templates/$Template/.github/workflows/deploy.yml")
        $job = $caller.jobs.deploy
        $job.uses | Should -Be "PikeElectric/pike-platform/.github/workflows/build-deploy-$Archetype.yml@$script:Major"
        $inputs = Get-Inputs $script:Workflows[$Archetype]
        foreach ($k in $job.with.Keys) { $inputs.Keys | Should -Contain $k -Because "the template passes '$k'" }
        foreach ($kv in $inputs.GetEnumerator()) {
            if ($kv.Value.required) { $job.with.Keys | Should -Contain $kv.Key -Because "'$($kv.Key)' is required" }
        }
    }

    It "<Template>'s caller grants the permissions the workflow asks for" -ForEach @(
        @{ Template = "api-service"; Archetype = "api-service" }, @{ Template = "worker"; Archetype = "worker" }
        @{ Template = "static-frontend"; Archetype = "static-frontend" }
        @{ Template = "api-service-python"; Archetype = "api-service" }, @{ Template = "worker-python"; Archetype = "worker" }
    ) {
        $caller = Read-Yaml (Join-Path $script:Repo "golden-paths/new-service/templates/$Template/.github/workflows/deploy.yml")
        foreach ($kv in $script:Workflows[$Archetype].permissions.GetEnumerator()) {
            $caller.permissions[$kv.Key] | Should -Be $kv.Value -Because "a called workflow can't have more than its caller grants ($($kv.Key))"
        }
    }
}

Describe "new-service templates: prod release (plan B5)" {
    BeforeAll {
        function Read-Prod([string]$Template) { Read-Yaml (Join-Path $script:Repo "golden-paths/new-service/templates/$Template/.github/workflows/promote-prod.yml") }
    }

    It "<Template> runs only on v* tags" -ForEach @(
        @{ Template = "api-service"; Archetype = "api-service" }, @{ Template = "worker"; Archetype = "worker" }
        @{ Template = "api-service-python"; Archetype = "api-service" }, @{ Template = "worker-python"; Archetype = "worker" }
    ) {
        $wf = Read-Prod $Template
        $wf.on.Keys | Should -Be @("push")
        $wf.on.push.tags | Should -Be @("v*")
        $wf.on.push.ContainsKey("branches") | Should -BeFalse
    }

    It "<Template> checks the tag and that uat runs this commit's image before anything else" -ForEach @(
        @{ Template = "api-service"; Archetype = "api-service" }, @{ Template = "worker"; Archetype = "worker" }
        @{ Template = "api-service-python"; Archetype = "api-service" }, @{ Template = "worker-python"; Archetype = "worker" }
    ) {
        $wf = Read-Prod $Template
        $check = $wf.jobs.check
        $check.environment | Should -Be "uat"
        $run = ($check.steps | Where-Object { $_.run }).run -join "`n"
        $run | Should -Match ([regex]::Escape('^v[0-9]+\.[0-9]+\.[0-9]+$'))
        $run | Should -Match ([regex]::Escape('"${image##*:}" != "$GITHUB_SHA"'))
        $wf.jobs."db-check".needs | Should -Be "check"
        $wf.jobs.release.needs | Should -Be "check"
    }

    It "<Template> promotes the tagged commit's images to prod instead of rebuilding them (ADR-0004)" -ForEach @(
        @{ Template = "api-service"; Archetype = "api-service" }, @{ Template = "worker"; Archetype = "worker" }
        @{ Template = "api-service-python"; Archetype = "api-service" }, @{ Template = "worker-python"; Archetype = "worker" }
    ) {
        $wf = Read-Prod $Template
        foreach ($j in "migrate-image", "deploy") {
            $with = $wf.jobs.$j.with
            $with.environment | Should -Be "prod"
            $with."source-acr-login-server" | Should -Be "__ACR_LOGIN_SERVER__" -Because "$j promotes from the non-prod registry"
            $with."source-image-tag" | Should -Be '${{ github.sha }}'
            $with."promotion-client-id" | Should -Be '${{ vars.ACR_PROMOTION_CLIENT_ID }}'
            $with."acr-login-server" | Should -Be "__PROD_ACR_LOGIN_SERVER__"
            $with."resource-group" | Should -Be "__PROD_RESOURCE_GROUP__"
        }
    }

    It "<Template> passes only inputs the workflows have, and every required one" -ForEach @(
        @{ Template = "api-service"; Archetype = "api-service" }, @{ Template = "worker"; Archetype = "worker" }
        @{ Template = "api-service-python"; Archetype = "api-service" }, @{ Template = "worker-python"; Archetype = "worker" }
    ) {
        $wf = Read-Prod $Template
        foreach ($pair in @(@("deploy", $Archetype), @("migrate-image", "container-apps-job"))) {
            $job = $wf.jobs[$pair[0]]
            $inputs = Get-Inputs $script:Workflows[$pair[1]]
            foreach ($k in $job.with.Keys) { $inputs.Keys | Should -Contain $k -Because "$($pair[0]) passes '$k'" }
            foreach ($kv in $inputs.GetEnumerator()) { if ($kv.Value.required) { $job.with.Keys | Should -Contain $kv.Key } }
        }
    }

    It "<Template> sizes prod to the Tier 1 standard, larger than non-prod's defaults" -ForEach @(
        @{ Template = "api-service"; Archetype = "api-service"; Cpu = "1.0"; Memory = "2Gi"; Min = 2; Max = 10 },
        @{ Template = "worker"; Archetype = "worker"; Cpu = "0.5"; Memory = "1Gi"; Min = 1; Max = 10 },
        @{ Template = "api-service-python"; Archetype = "api-service"; Cpu = "1.0"; Memory = "2Gi"; Min = 2; Max = 10 },
        @{ Template = "worker-python"; Archetype = "worker"; Cpu = "0.5"; Memory = "1Gi"; Min = 1; Max = 10 }
    ) {
        $with = (Read-Prod $Template).jobs.deploy.with
        $with.cpu | Should -Be $Cpu
        $with.memory | Should -Be $Memory
        $with."min-replicas" | Should -Be $Min -Because "prod keeps replicas running so one can fail without an outage"
        $with."max-replicas" | Should -Be $Max
        # Container Apps consumption sizes: memory is twice the vCPU.
        [double]($Memory -replace "Gi", "") | Should -Be ([double]$Cpu * 2)
        $Max | Should -BeLessOrEqual 30 -Because "build-deploy refuses more than its 30-replica ceiling"
        # Non-prod keeps the workflow defaults (scale to zero).
        $dev = (Read-Yaml (Join-Path $script:Repo "golden-paths/new-service/templates/$Template/.github/workflows/deploy.yml")).jobs.deploy.with
        foreach ($k in "cpu", "memory", "min-replicas", "max-replicas") { $dev.ContainsKey($k) | Should -BeFalse -Because "non-prod uses the workflow default for $k" }
    }

    It "<_> turns TCP probes on in every environment (Tier 1 standard)" -ForEach @("api-service", "api-service-python") {
        (Read-Prod $_).jobs.deploy.with."tcp-probes" | Should -BeTrue
        $dev = Read-Yaml (Join-Path $script:Repo "golden-paths/new-service/templates/$_/.github/workflows/deploy.yml")
        $dev.jobs.deploy.with."tcp-probes" | Should -BeTrue
        $dev.jobs.deploy.with."target-port" | Should -Be 8080
    }

    It "<Api> rolls out with canary in prod (D-CAN), <Worker> has none" -ForEach @(
        @{ Api = "api-service"; Worker = "worker" }, @{ Api = "api-service-python"; Worker = "worker-python" }
    ) {
        (Read-Prod $Api).jobs.deploy.with.rollout | Should -Be "canary"
        (Read-Prod $Worker).jobs.deploy.with.ContainsKey("rollout") | Should -BeFalse
    }

    It "<Template> publishes a GitHub release with generated notes, the only job that can write" -ForEach @(
        @{ Template = "api-service"; Archetype = "api-service" }, @{ Template = "worker"; Archetype = "worker" }
        @{ Template = "api-service-python"; Archetype = "api-service" }, @{ Template = "worker-python"; Archetype = "worker" }
    ) {
        $wf = Read-Prod $Template
        $wf.jobs.release.permissions.contents | Should -Be "write"
        ($wf.jobs.release.steps.run -join "`n") | Should -Match "gh release create `"\`$TAG`" .*--verify-tag --generate-notes"
        $wf.permissions.contents | Should -Be "read"
    }

    It "<Template> keeps the same migrations as deploy.yml" -ForEach @(
        @{ Template = "api-service"; Archetype = "api-service" }, @{ Template = "worker"; Archetype = "worker" }
        @{ Template = "api-service-python"; Archetype = "api-service" }, @{ Template = "worker-python"; Archetype = "worker" }
    ) {
        $dev = Read-Yaml (Join-Path $script:Repo "golden-paths/new-service/templates/$Template/.github/workflows/deploy.yml")
        $prod = Read-Prod $Template
        ($prod.jobs.migrate.steps | Where-Object { $_.run }).run | Should -Be (($dev.jobs.migrate.steps | Where-Object { $_.run }).run)
    }
}

Describe "new-service templates: Python matches Node.js" {
    # The Python templates deploy exactly as their Node.js counterparts do:
    # same jobs, inputs, permissions and triggers, only the comments differ.
    # A change to one that isn't made to the other fails here.
    It "<Python>'s <File> is <Node>'s, job for job" -ForEach @(
        @{ Python = "api-service-python"; Node = "api-service"; File = "deploy.yml" }
        @{ Python = "api-service-python"; Node = "api-service"; File = "promote-prod.yml" }
        @{ Python = "worker-python"; Node = "worker"; File = "deploy.yml" }
        @{ Python = "worker-python"; Node = "worker"; File = "promote-prod.yml" }
    ) {
        $py = Read-Yaml (Join-Path $script:Repo "golden-paths/new-service/templates/$Python/.github/workflows/$File")
        $js = Read-Yaml (Join-Path $script:Repo "golden-paths/new-service/templates/$Node/.github/workflows/$File")
        ($py | ConvertTo-Json -Depth 32 -Compress) | Should -Be ($js | ConvertTo-Json -Depth 32 -Compress)
    }
}

Describe "new-service templates: database migrations (plan P3-4)" {
    It "<Template> deploys db/Dockerfile as a Manual container-apps-job with inputs the workflow has" -ForEach @(
        @{ Template = "api-service"; Archetype = "api-service" }, @{ Template = "worker"; Archetype = "worker" }
        @{ Template = "api-service-python"; Archetype = "api-service" }, @{ Template = "worker-python"; Archetype = "worker" }
    ) {
        $caller = Read-Yaml (Join-Path $script:Repo "golden-paths/new-service/templates/$Template/.github/workflows/deploy.yml")
        $job = $caller.jobs."migrate-image"
        $job.uses | Should -Be "PikeElectric/pike-platform/.github/workflows/build-deploy-container-apps-job.yml@$script:Major"
        $job.needs | Should -Be "db-check"
        $job.if | Should -Be "needs.db-check.outputs.enabled == 'true'"
        $job.with."dockerfile-path" | Should -Be "db/Dockerfile"
        $job.with."app-name" | Should -Be "__APP_NAME__-migrate"
        $job.with."trigger-type" | Should -Be "Manual"
        # The migrate job attaches the migrate identity first, then runs it.
        $job.with.Keys | Should -Not -Contain "run-after-deploy"
        $inputs = Get-Inputs $script:Workflows["container-apps-job"]
        foreach ($k in $job.with.Keys) { $inputs.Keys | Should -Contain $k -Because "the template passes '$k'" }
        foreach ($kv in $inputs.GetEnumerator()) {
            if ($kv.Value.required) { $job.with.Keys | Should -Contain $kv.Key -Because "'$($kv.Key)' is required" }
        }
        foreach ($k in "environment", "acr-login-server", "container-apps-environment-name", "resource-group", "cost-center", "owner") {
            $job.with[$k] | Should -Be $caller.jobs.deploy.with[$k] -Because "the migrations job lands where the app does ($k)"
        }
        foreach ($kv in $script:Workflows["container-apps-job"].permissions.GetEnumerator()) {
            $caller.permissions[$kv.Key] | Should -Be $kv.Value -Because "a called workflow can't have more than its caller grants ($($kv.Key))"
        }
    }

    It "<Template> gates the migrations on db/migrations/*.sql and the database variables, in the app's environment" -ForEach @(
        @{ Template = "api-service"; Archetype = "api-service" }, @{ Template = "worker"; Archetype = "worker" }
        @{ Template = "api-service-python"; Archetype = "api-service" }, @{ Template = "worker-python"; Archetype = "worker" }
    ) {
        $caller = Read-Yaml (Join-Path $script:Repo "golden-paths/new-service/templates/$Template/.github/workflows/deploy.yml")
        $check = $caller.jobs."db-check"
        $check.environment | Should -Be "__ENVIRONMENT__"
        $run = ($check.steps | Where-Object { $_.id -eq "check" }).run
        $run | Should -Match "db/migrations/\*\.sql"
        foreach ($v in "AZURE_MIGRATE_CLIENT_ID", "POSTGRES_SERVER_FQDN", "POSTGRES_DATABASE_NAME") {
            ($check.steps | Where-Object { $_.id -eq "check" }).env.Values -join " " | Should -Match "vars\.$v"
        }
    }

    It "<Template> runs the job as the migrate identity, signed in as the deploy identity, and waits for it" -ForEach @(
        @{ Template = "api-service"; Archetype = "api-service" }, @{ Template = "worker"; Archetype = "worker" }
        @{ Template = "api-service-python"; Archetype = "api-service" }, @{ Template = "worker-python"; Archetype = "worker" }
    ) {
        $caller = Read-Yaml (Join-Path $script:Repo "golden-paths/new-service/templates/$Template/.github/workflows/deploy.yml")
        $job = $caller.jobs.migrate
        $job.needs | Should -Be "migrate-image"
        $job.environment | Should -Be "__ENVIRONMENT__"
        $job.concurrency."cancel-in-progress" | Should -BeFalse
        $login = $job.steps | Where-Object { $_.uses -like "azure/login@*" }
        $login.with."client-id" | Should -Be '${{ vars.AZURE_CLIENT_ID }}'
        $job.env.MIGRATE_CLIENT_ID | Should -Be '${{ vars.AZURE_MIGRATE_CLIENT_ID }}'
        $script = ($job.steps | Where-Object { $_.run }).run -join "`n"
        $script | Should -Match 'az containerapp job identity assign .*--user-assigned "\$identity_id"'
        $script | Should -Match '"PGUSER=\$identity_name"'
        $script | Should -Match '"AZURE_CLIENT_ID=\$MIGRATE_CLIENT_ID"'
        $script | Should -Match 'az containerapp job start'
        $script | Should -Match 'Failed\|Stopped\|Degraded\)'
    }

    It "<Template> deploys the app after the migrations, or without them when they're skipped" -ForEach @(
        @{ Template = "api-service"; Archetype = "api-service" }, @{ Template = "worker"; Archetype = "worker" }
        @{ Template = "api-service-python"; Archetype = "api-service" }, @{ Template = "worker-python"; Archetype = "worker" }
    ) {
        $caller = Read-Yaml (Join-Path $script:Repo "golden-paths/new-service/templates/$Template/.github/workflows/deploy.yml")
        $caller.jobs.deploy.needs | Should -Be "migrate"
        $caller.jobs.deploy.if | Should -Be '${{ !failure() && !cancelled() }}'
    }

    It "static-frontend has no migration jobs" {
        $caller = Read-Yaml (Join-Path $script:Repo "golden-paths/new-service/templates/static-frontend/.github/workflows/deploy.yml")
        @($caller.jobs.Keys) | Should -Be @("deploy")
    }
}

Describe "docs" {
    It "no README or template points callers at @v1" {
        $hits = & git -C $script:Repo grep -nE 'build-deploy-[a-z-]+\.yml@v1' -- 'golden-paths' '.github/workflows' ':!golden-paths/build-deploy/CHANGELOG.md'
        $hits | Should -BeNullOrEmpty
    }

    It "the changelog has an entry for the current major, unreleased or dated" {
        $headings = Get-Content (Join-Path $script:Repo "golden-paths/build-deploy/CHANGELOG.md") | Where-Object { $_ -like "## $($script:Major).0.0*" }
        $headings | Should -Match "^## $($script:Major)\.0\.0 \((unreleased|\d{4}-\d{2}-\d{2})\)$"
    }

    It "release.sh accepts the changelog heading for the version being released" {
        # Same heading release.sh looks for.
        $heading = Get-Content (Join-Path $script:Repo "golden-paths/build-deploy/CHANGELOG.md") | Where-Object { $_ -match "^## v2\.0\.0( |$)" }
        $heading | Should -Not -BeNullOrEmpty
    }
}

Describe "container-apps-job trigger-type" {
    BeforeAll {
        $script:JobSteps = $script:Workflows["container-apps-job"].jobs.deploy.steps
        $script:JobInputs = Get-Inputs $script:Workflows["container-apps-job"]
        $script:DeployRun = @($script:JobSteps | Where-Object { $_.name -eq "Deploy to Container Apps Jobs (create or update)" })[0].with.inlineScript

        # Runs a step's script as the workflow has it. az is stubbed: it
        # records its arguments, and `resource show` prints $Show (the
        # Job's id and trigger type, or nothing for a Job that doesn't
        # exist yet).
        function Invoke-JobStep {
            param([string]$Step, [string]$TriggerType, [string]$Cron = "", [string]$Show = "",
                  [string]$ConfigFile = "", [string]$Bindings = "false", [string]$RunAfter = "false")
            $dir = Join-Path $TestDrive ([guid]::NewGuid().ToString())
            New-Item -ItemType Directory -Path (Join-Path $dir "bin") -Force | Out-Null
            $Show | Set-Content -NoNewline (Join-Path $dir "show.txt")
            @'
#!/usr/bin/env bash
echo "$*" >> "$AZ_LOG"
case "$*" in
  "resource show"*) cat "$SHOW_FILE" ;;
esac
'@ | Set-Content (Join-Path $dir "bin/az")
            & chmod +x (Join-Path $dir "bin/az")
            (@($script:JobSteps | Where-Object { $_.name -eq $Step })[0]).run | Set-Content (Join-Path $dir "step.sh")
            $log = Join-Path $dir "az.log"
            $envs = @{ AZ_LOG = $log; SHOW_FILE = (Join-Path $dir "show.txt"); APP = "full-export-job"; RG = "rg-mdm-dev"; TRIGGER_TYPE = $TriggerType; CRON = $Cron
                      CONFIG_FILE = $ConfigFile; PLATFORM_BINDINGS = $Bindings; RUN_AFTER_DEPLOY = $RunAfter }
            $old = @{}; foreach ($k in $envs.Keys) { $old[$k] = [Environment]::GetEnvironmentVariable($k); [Environment]::SetEnvironmentVariable($k, $envs[$k]) }
            $oldPath = $env:PATH; $env:PATH = "$(Join-Path $dir 'bin'):$oldPath"
            try { $out = & bash (Join-Path $dir "step.sh") 2>&1; $code = $LASTEXITCODE }
            finally { $env:PATH = $oldPath; foreach ($k in $old.Keys) { [Environment]::SetEnvironmentVariable($k, $old[$k]) } }
            return [PSCustomObject]@{ ExitCode = $code; Output = ($out -join "`n"); Calls = @(if (Test-Path $log) { Get-Content $log }) }
        }
        $script:JobId = "/subscriptions/s/resourceGroups/rg-mdm-dev/providers/Microsoft.App/jobs/full-export-job"
    }

    It "defaults to Schedule, and cron-expression is no longer required" {
        $script:JobInputs['trigger-type'].default | Should -Be "Schedule"
        $script:JobInputs['trigger-type'].required | Should -BeFalse
        $script:JobInputs['cron-expression'].required | Should -BeFalse
    }

    It "checks the inputs before logging in to Azure" {
        $names = @($script:JobSteps | ForEach-Object { $_.name })
        [array]::IndexOf($names, "Check trigger-type and cron-expression") | Should -BeLessThan ([array]::IndexOf($names, "Azure login (OIDC)"))
    }

    It "accepts <Type> with cron '<Cron>'" -ForEach @(
        @{ Type = "Schedule"; Cron = "0 2 * * *" }, @{ Type = "Manual"; Cron = "" }
    ) {
        (Invoke-JobStep -Step "Check trigger-type and cron-expression" -TriggerType $Type -Cron $Cron).ExitCode | Should -Be 0
    }

    It "accepts Event with a config-file and platform bindings (plan B2)" {
        $r = Invoke-JobStep -Step "Check trigger-type and cron-expression" -TriggerType "Event" -ConfigFile "services/change-applier/deploy/dev.yaml" -Bindings "true"
        $r.ExitCode | Should -Be 0 -Because $r.Output
    }

    It "rejects Event <Why>" -ForEach @(
        @{ Why = "with a cron"; Cron = "0 2 * * *"; File = "dev.yaml"; Bindings = "true"; RunAfter = "false"; Msg = "Event takes no cron-expression" }
        @{ Why = "without config-file"; Cron = ""; File = ""; Bindings = "true"; RunAfter = "false"; Msg = "Event needs config-file .* and platform-bindings: true" }
        @{ Why = "without platform bindings"; Cron = ""; File = "dev.yaml"; Bindings = "false"; RunAfter = "false"; Msg = "Event needs config-file .* and platform-bindings: true" }
        @{ Why = "with run-after-deploy"; Cron = ""; File = "dev.yaml"; Bindings = "true"; RunAfter = "true"; Msg = "Event can't use run-after-deploy" }
    ) {
        $r = Invoke-JobStep -Step "Check trigger-type and cron-expression" -TriggerType "Event" -Cron $Cron -ConfigFile $File -Bindings $Bindings -RunAfter $RunAfter
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match $Msg
    }

    It "passes config-file, platform-bindings and run-after-deploy to the check through env" {
        $check = @($script:JobSteps | Where-Object { $_.name -eq "Check trigger-type and cron-expression" })[0]
        $check.env.CONFIG_FILE | Should -Be '${{ inputs.config-file }}'
        $check.env.PLATFORM_BINDINGS | Should -Be '${{ inputs.platform-bindings }}'
        $check.env.RUN_AFTER_DEPLOY | Should -Be '${{ inputs.run-after-deploy }}'
        $check.run | Should -Not -Match '\$\{\{'
    }

    It "rejects <Why>" -ForEach @(
        @{ Why = "Schedule without a cron"; Type = "Schedule"; Cron = ""; Msg = "needs cron-expression" }
        @{ Why = "Manual with a cron"; Type = "Manual"; Cron = "0 2 * * *"; Msg = "takes no cron-expression" }
        @{ Why = "any other type"; Type = "Webhook"; Cron = ""; Msg = "must be Schedule, Manual, Event or Registry" }
    ) {
        $r = Invoke-JobStep -Step "Check trigger-type and cron-expression" -TriggerType $Type -Cron $Cron
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match $Msg
    }

    It "switches the type before the create-or-update step, so update never sends a cron to a Manual Job" {
        $names = @($script:JobSteps | ForEach-Object { $_.name })
        [array]::IndexOf($names, "Switch an existing Job's trigger type") | Should -BeLessThan ([array]::IndexOf($names, "Deploy to Container Apps Jobs (create or update)"))
    }

    It "leaves a Job that doesn't exist yet to create" {
        $r = Invoke-JobStep -Step "Switch an existing Job's trigger type" -TriggerType "Manual"
        $r.ExitCode | Should -Be 0
        $r.Calls | Where-Object { $_ -like "rest*" } | Should -BeNullOrEmpty
    }

    It "leaves a Job already on the requested type alone" {
        $r = Invoke-JobStep -Step "Switch an existing Job's trigger type" -TriggerType "Schedule" -Cron "0 2 * * *" -Show "$($script:JobId)`nSchedule"
        $r.ExitCode | Should -Be 0
        $r.Calls | Where-Object { $_ -like "rest*" } | Should -BeNullOrEmpty
    }

    It "patches a Schedule Job to Manual, clearing the schedule" {
        $r = Invoke-JobStep -Step "Switch an existing Job's trigger type" -TriggerType "Manual" -Show "$($script:JobId)`nSchedule"
        $r.ExitCode | Should -Be 0
        $patch = @($r.Calls | Where-Object { $_ -like "rest*" })
        $patch.Count | Should -Be 1
        $patch[0] | Should -Match ([regex]::Escape("--method patch --url https://management.azure.com$($script:JobId)?api-version="))
        $body = ($patch[0] -replace '^.*--body (\{.*\}) --output none$', '$1') | ConvertFrom-Json -AsHashtable
        $body.properties.configuration.triggerType | Should -Be "Manual"
        $body.properties.configuration.manualTriggerConfig.parallelism | Should -Be 1
        $body.properties.configuration.ContainsKey("scheduleTriggerConfig") | Should -BeTrue
        $body.properties.configuration.scheduleTriggerConfig | Should -BeNullOrEmpty
    }

    It "patches an Event Job to <Type>, clearing the event trigger (the B2 rollback)" -ForEach @(@{ Type = "Manual"; Cron = "" }, @{ Type = "Schedule"; Cron = "0 2 * * *" }) {
        $r = Invoke-JobStep -Step "Switch an existing Job's trigger type" -TriggerType $Type -Cron $Cron -Show "$($script:JobId)`nEvent"
        $r.ExitCode | Should -Be 0
        $patch = @($r.Calls | Where-Object { $_ -like "rest*" })
        $patch.Count | Should -Be 1
        $body = ($patch[0] -replace '^.*--body (\{.*\}) --output none$', '$1') | ConvertFrom-Json -AsHashtable
        $body.properties.configuration.triggerType | Should -Be $Type
        $body.properties.configuration.ContainsKey("eventTriggerConfig") | Should -BeTrue
        $body.properties.configuration.eventTriggerConfig | Should -BeNullOrEmpty
    }

    It "leaves a <Type> Job moving to Event to the runtime-config step, which sets it with its rules" -ForEach @(@{ Type = "Schedule" }, @{ Type = "Manual" }) {
        $r = Invoke-JobStep -Step "Switch an existing Job's trigger type" -TriggerType "Event" -Show "$($script:JobId)`n$Type"
        $r.ExitCode | Should -Be 0
        $r.Calls | Where-Object { $_ -like "rest*" } | Should -BeNullOrEmpty
        $r.Output | Should -Match "runtime-config step switches it to Event"
    }

    It "patches a Manual Job to Schedule with the cron, clearing the manual config" {
        $r = Invoke-JobStep -Step "Switch an existing Job's trigger type" -TriggerType "Schedule" -Cron "30 1 * * 1-5" -Show "$($script:JobId)`nManual"
        $r.ExitCode | Should -Be 0
        $patch = @($r.Calls | Where-Object { $_ -like "rest*" })
        $body = ($patch[0] -replace '^.*--body (\{.*\}) --output none$', '$1') | ConvertFrom-Json -AsHashtable
        $body.properties.configuration.triggerType | Should -Be "Schedule"
        $body.properties.configuration.scheduleTriggerConfig.cronExpression | Should -Be "30 1 * * 1-5"
        $body.properties.configuration.manualTriggerConfig | Should -BeNullOrEmpty
    }

    It "create passes the trigger type, and both create and update send a cron only for Schedule" {
        $script:DeployRun | Should -Match ([regex]::Escape('TRIGGER="${{ inputs.trigger-type }}"'))
        $script:DeployRun | Should -Match ([regex]::Escape('--trigger-type "$TRIGGER"'))
        $script:DeployRun | Should -Not -Match "--trigger-type Schedule"
        ([regex]::Matches($script:DeployRun, [regex]::Escape('if [ "${{ inputs.trigger-type }}" = "Schedule" ]; then'))).Count | Should -Be 2
        ([regex]::Matches($script:DeployRun, '--cron-expression')).Count | Should -Be 2
        ([regex]::Matches($script:DeployRun, [regex]::Escape('ARGS+=(--cron-expression "${{ inputs.cron-expression }}")'))).Count | Should -Be 2
    }

    It "creates an Event Job as Manual, so it can't fire before runtime-config sets its rules (plan B2)" {
        $script:DeployRun | Should -Match 'if \[ "\$TRIGGER" = "Event" \]; then\s+TRIGGER=Manual\s+fi'
    }

    It "passes trigger-type to the runtime-config action, which sets the Event trigger" {
        $step = @($script:JobSteps | Where-Object { $_.name -eq "Apply runtime config (env vars and Key Vault references)" })[0]
        $step.with['trigger-type'] | Should -Be '${{ inputs.trigger-type == ''Registry'' && ''Manual'' || inputs.trigger-type }}' -Because "runtime-config knows Schedule, Manual and Event; a Registry job is never Event there (ADR-0013)"
        $names = @($script:JobSteps | ForEach-Object { $_.name })
        [array]::IndexOf($names, "Apply runtime config (env vars and Key Vault references)") | Should -BeGreaterThan ([array]::IndexOf($names, "Attach deploy identity and configure registry auth (create and update)")) -Because "KEDA reads the queue as the Job's identity, which must be attached first"
    }

    It "documents Event in the trigger-type and config-file descriptions" {
        $script:JobInputs['trigger-type'].description | Should -Match "Event \(v2\.4\.0"
        $script:JobInputs['config-file'].description | Should -Match "trigger-type Event"
    }

    It "<Name> doesn't pass trigger-type to runtime-config (a Container App has no trigger)" -ForEach @(@{ Name = "api-service" }, @{ Name = "worker" }) {
        $step = @($script:Workflows[$Name].jobs.deploy.steps | Where-Object { $_.name -eq "Apply runtime config (env vars and Key Vault references)" })[0]
        $step.with.Keys | Should -Not -Contain "trigger-type"
    }
}

Describe "container-apps-job trigger-type Registry (v2.6.0, ADR-0013)" {
    BeforeAll {
        $script:JobSteps = $script:Workflows["container-apps-job"].jobs.deploy.steps
        $script:JobInputs = Get-Inputs $script:Workflows["container-apps-job"]

        # Runs a step's run script with env, az stubbed: it records its
        # arguments and fails `containerapp job show` unless $Exists.
        function Invoke-RegistryStep {
            param([string]$Step, [hashtable]$Env, [switch]$Exists, [string]$Script = "")
            $dir = Join-Path $TestDrive ([guid]::NewGuid().ToString())
            New-Item -ItemType Directory -Path (Join-Path $dir "bin") -Force | Out-Null
            $show = if ($Exists) { "exit 0" } else { "exit 3" }
            @"
#!/usr/bin/env bash
echo "`$*" >> "`$AZ_LOG"
case "`$*" in
  "containerapp job show"*) $show ;;
  "resource show"*) printf '/subscriptions/s/resourceGroups/rg-mdm-dev/providers/Microsoft.App/jobs/hcm-extractor\nSchedule\n' ;;
esac
"@ | Set-Content (Join-Path $dir "bin/az")
            & chmod +x (Join-Path $dir "bin/az")
            $text = if ($Script) { $Script } else { (@($script:JobSteps | Where-Object { $_.name -eq $Step })[0]).run }
            $text | Set-Content (Join-Path $dir "step.sh")
            $log = Join-Path $dir "az.log"
            $all = @{ AZ_LOG = $log } + $Env
            $old = @{}; foreach ($k in $all.Keys) { $old[$k] = [Environment]::GetEnvironmentVariable($k); [Environment]::SetEnvironmentVariable($k, $all[$k]) }
            $oldPath = $env:PATH; $env:PATH = "$(Join-Path $dir 'bin'):$oldPath"
            try { $out = & bash (Join-Path $dir "step.sh") 2>&1; $code = $LASTEXITCODE }
            finally { $env:PATH = $oldPath; foreach ($k in $old.Keys) { [Environment]::SetEnvironmentVariable($k, $old[$k]) } }
            return [PSCustomObject]@{ ExitCode = $code; Output = ($out -join "`n"); Calls = @(if (Test-Path $log) { Get-Content $log }) }
        }

        # The create-or-update script with the workflow's expressions filled
        # in, as GitHub would for a Registry caller.
        function Get-DeployScript {
            param([string]$Trigger = "Registry", [string]$Cron = "")
            $text = @($script:JobSteps | Where-Object { $_.name -eq "Deploy to Container Apps Jobs (create or update)" })[0].with.inlineScript
            $values = @{
                'inputs.trigger-type' = $Trigger; 'inputs.cron-expression' = $Cron; 'inputs.app-name' = "hcm-extractor"
                'inputs.resource-group' = "rg-mdm-dev"; 'inputs.environment' = "dev"; 'inputs.cost-center' = "CC-MDM"; 'inputs.owner' = "team"
                'inputs.replica-timeout' = "1800"; 'inputs.replica-retry-limit' = "1"; 'inputs.cpu' = "0.5"; 'inputs.memory' = "1Gi"
                'inputs.env-vars' = ""; 'inputs.container-apps-environment-name' = "cae-mdm-dev"; 'inputs.acr-login-server' = "cr.azurecr.io"
                'needs.build-scan-push.outputs.image' = "cr.azurecr.io/hcm-extractor@sha256:abc"; 'env.DEPLOY_IDENTITY_ID' = "/subscriptions/s/uami"
            }
            foreach ($k in $values.Keys) { $text = $text.Replace('${{ ' + $k + ' }}', $values[$k]) }
            $text | Should -Not -Match '\$\{\{' -Because "every expression in the script is filled in"
            return $text
        }
    }

    It "documents Registry in the trigger-type and replica-timeout descriptions" {
        $script:JobInputs['trigger-type'].description | Should -Match "Registry \(v2\.6\.0, ADR-0013"
        $script:JobInputs['replica-timeout'].description | Should -Match "trigger-type Registry"
    }

    It "accepts Registry without a cron, alone or with run-after-deploy" -ForEach @(@{ RunAfter = "false" }, @{ RunAfter = "true" }) {
        $r = Invoke-RegistryStep -Step "Check trigger-type and cron-expression" -Env @{ TRIGGER_TYPE = "Registry"; CRON = ""; CONFIG_FILE = ""; PLATFORM_BINDINGS = "false"; RUN_AFTER_DEPLOY = $RunAfter }
        $r.ExitCode | Should -Be 0 -Because $r.Output
    }

    It "rejects Registry with a cron: the unit owns the schedule" {
        $r = Invoke-RegistryStep -Step "Check trigger-type and cron-expression" -Env @{ TRIGGER_TYPE = "Registry"; CRON = "0 2 * * *"; CONFIG_FILE = ""; PLATFORM_BINDINGS = "false"; RUN_AFTER_DEPLOY = "false" }
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "Registry takes no cron-expression: the Job's pike-platform unit owns its schedule"
    }

    It "never switches or even reads an existing Job's trigger" {
        $r = Invoke-RegistryStep -Step "Switch an existing Job's trigger type" -Env @{ APP = "hcm-extractor"; RG = "rg-mdm-dev"; TRIGGER_TYPE = "Registry"; CRON = "" }
        $r.ExitCode | Should -Be 0
        $r.Calls | Should -HaveCount 0
        $r.Output | Should -Match "pike-platform unit's \(ADR-0013\); this deploy leaves it alone"
    }

    It "updates an existing Job's image without its cron or timeout" {
        $r = Invoke-RegistryStep -Script (Get-DeployScript) -Env @{} -Exists
        $r.ExitCode | Should -Be 0 -Because $r.Output
        $update = @($r.Calls | Where-Object { $_ -like "containerapp job update*" })
        $update | Should -HaveCount 1
        $update[0] | Should -Match "--image cr.azurecr.io/hcm-extractor@sha256:abc"
        $update[0] | Should -Not -Match "--cron-expression"
        $update[0] | Should -Not -Match "--replica-timeout"
        $update[0] | Should -Not -Match "--trigger-type"
    }

    It "still updates a <Trigger> Job's timeout, as before" -ForEach @(@{ Trigger = "Schedule"; Cron = "0 2 * * *" }, @{ Trigger = "Manual"; Cron = "" }) {
        $r = Invoke-RegistryStep -Script (Get-DeployScript -Trigger $Trigger -Cron $Cron) -Env @{} -Exists
        @($r.Calls | Where-Object { $_ -like "containerapp job update*" })[0] | Should -Match "--replica-timeout 1800"
    }

    It "creates a new Job Manual with the input timeout, so it can't fire before its unit applies the registered trigger" {
        $r = Invoke-RegistryStep -Script (Get-DeployScript) -Env @{}
        $r.ExitCode | Should -Be 0 -Because $r.Output
        $create = @($r.Calls | Where-Object { $_ -like "containerapp job create*" })
        $create | Should -HaveCount 1
        $create[0] | Should -Match "--trigger-type Manual"
        $create[0] | Should -Match "--replica-timeout 1800"
        $create[0] | Should -Not -Match "--cron-expression"
    }
}
