#Requires -Modules Pester

<#
.SYNOPSIS
Behaviour tests for the build-deploy core: the composite actions under
.github/actions that the Container Apps archetypes share (plan item B0c).

.DESCRIPTION
The actions' logic is in scripts beside each action.yml. These tests run
those scripts with a fake `az` first on PATH that records its arguments
(and prints canned answers), so they check what would be sent to Azure
without touching it. They also check each action.yml's shape: composite,
inputs reach the scripts through env (never ${{ }} inside a script), and
the Trivy gate is pinned and blocking.

How each archetype wires the actions in is tested in
build-deploy.tests.ps1; release pinning of the actions' refs in
release/release.tests.ps1.

Run: Invoke-Pester golden-paths/build-deploy/deploy-core.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Repo = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $script:Actions = Join-Path $script:Repo ".github/actions"

    function Read-Yaml {
        param([string]$Path)
        $json = & ruby -ryaml -rjson -e 'puts JSON.dump(YAML.load_file(ARGV[0]))' $Path
        if ($LASTEXITCODE -ne 0) { throw "could not parse $Path" }
        return $json | ConvertFrom-Json -AsHashtable
    }

    # Runs one of the actions' scripts with $Env set and a fake az on
    # PATH. The fake appends its arguments to az.log, then runs $AzBody
    # (bash) to print an answer or fail.
    function Invoke-Script {
        param([string]$Script, [hashtable]$Env, [string]$AzBody = "")
        $dir = Join-Path $TestDrive ([guid]::NewGuid().ToString())
        New-Item -ItemType Directory -Path (Join-Path $dir "bin") -Force | Out-Null
        "#!/usr/bin/env bash`necho ""`$*"" >> ""$dir/az.log""`n$AzBody" | Set-Content (Join-Path $dir "bin/az")
        & chmod +x (Join-Path $dir "bin/az")
        $out = Join-Path $dir "github_output"
        New-Item -ItemType File -Path $out | Out-Null
        $all = @{ GITHUB_OUTPUT = $out; GITHUB_STEP_SUMMARY = "" }; foreach ($k in $Env.Keys) { $all[$k] = $Env[$k] }
        $old = @{}; foreach ($k in $all.Keys) { $old[$k] = [Environment]::GetEnvironmentVariable($k); [Environment]::SetEnvironmentVariable($k, $all[$k]) }
        $oldPath = $env:PATH; $env:PATH = "$(Join-Path $dir 'bin'):$oldPath"
        try { $o = & bash (Join-Path $script:Actions $Script) 2>&1; $code = $LASTEXITCODE }
        finally { $env:PATH = $oldPath; foreach ($k in $old.Keys) { [Environment]::SetEnvironmentVariable($k, $old[$k]) } }
        $outputs = @{}
        foreach ($line in Get-Content $out) { $k, $v = $line -split "=", 2; $outputs[$k] = $v }
        return [PSCustomObject]@{
            ExitCode = $code; Output = ($o -join "`n"); Outputs = $outputs
            Calls = @(if (Test-Path "$dir/az.log") { Get-Content "$dir/az.log" })
        }
    }
}

Describe "the composite actions" {
    It "<Name> is a composite action whose scripts exist and get their inputs through env" -ForEach @(
        @{ Name = "build-scan-push" }, @{ Name = "runtime-config" }, @{ Name = "canary" }
    ) {
        $action = Read-Yaml (Join-Path $script:Actions "$Name/action.yml")
        $action.runs.using | Should -Be "composite"
        foreach ($step in @($action.runs.steps | Where-Object { $_.run })) {
            $step.shell | Should -Be "bash"
            $step.run | Should -Not -Match '\$\{\{' -Because "an input interpolated into a script can inject shell; pass it through env"
            foreach ($m in [regex]::Matches($step.run, '\$GITHUB_ACTION_PATH/([A-Za-z0-9._-]+)')) {
                Test-Path (Join-Path $script:Actions "$Name/$($m.Groups[1].Value)") | Should -BeTrue
            }
        }
        foreach ($step in @($action.runs.steps | Where-Object { $_.uses })) {
            $step.uses | Should -Not -Match '^\./' -Because "./ resolves against the app's workspace (experiment 0002)"
        }
    }

    It "every script is shellcheck-clean" {
        if (-not (Get-Command shellcheck -ErrorAction SilentlyContinue)) { Set-ItResult -Skipped -Because "shellcheck isn't installed"; return }
        $scripts = Get-ChildItem $script:Actions -Recurse -Filter "*.sh" | ForEach-Object FullName
        $out = & shellcheck @scripts 2>&1
        $LASTEXITCODE | Should -Be 0 -Because ($out -join "`n")
    }
}

Describe "build-scan-push" {
    BeforeAll {
        $script:Bsp = Read-Yaml (Join-Path $script:Actions "build-scan-push/action.yml")
        $script:Sha = "0123456789abcdef0123456789abcdef01234567"
    }

    It "Trivy is pinned to a commit and exactly one step fails the build on fixable CRITICAL/HIGH" {
        $trivy = @($script:Bsp.runs.steps | Where-Object { $_.uses -like "aquasecurity/trivy-action*" })
        $trivy.Count | Should -Be 2
        foreach ($t in $trivy) { $t.uses | Should -Match '@[0-9a-f]{40}$' }
        $gate = @($trivy | Where-Object { $_.with['exit-code'] -eq "1" })
        $gate.Count | Should -Be 1
        $gate[0].with['ignore-unfixed'] | Should -BeTrue
        $gate[0].with.severity | Should -Be "CRITICAL,HIGH"
    }

    It "scans before pushing, uploads the SARIF even when the gate fails, and attests the pushed digest" {
        $names = @($script:Bsp.runs.steps | ForEach-Object { $_.name })
        [array]::IndexOf($names, "Trivy vulnerability scan (gate)") | Should -BeLessThan ([array]::IndexOf($names, "Push image"))
        ($script:Bsp.runs.steps | Where-Object name -eq "Upload Trivy SARIF").if | Should -BeLike "always() && *"
        ($script:Bsp.runs.steps | Where-Object name -eq "Attest build provenance").with['subject-digest'] | Should -Be '${{ steps.push.outputs.digest }}'
    }

    It "every step but naming the image belongs to exactly one of build or promote" {
        foreach ($step in @($script:Bsp.runs.steps | Where-Object { $_.id -ne "vars" })) {
            $step.if | Should -Match "inputs\.source-acr-login-server (==|!=) ''" -Because "'$($step.name)' must not run in both modes"
        }
        @($script:Bsp.runs.steps | Where-Object { $_.uses -like "azure/login*" -and $_.if -match "!= ''" }).with['client-id'] |
            Should -Be '${{ inputs.promotion-client-id }}' -Because "promotion logs in as the distinct, cross-registry identity (ADR-0004)"
    }

    It "outputs the image, and the digest from whichever path ran" {
        $script:Bsp.outputs.image.value | Should -Be '${{ steps.vars.outputs.image }}'
        $script:Bsp.outputs.digest.value | Should -Be '${{ steps.push.outputs.digest || steps.import.outputs.digest }}'
        $script:Bsp.outputs.commit.value | Should -Be '${{ steps.vars.outputs.commit }}'
    }

    It "builds and pushes with the same build-args, worked out once, so the pushed image is the scanned one" {
        $ba = $script:Bsp.runs.steps | Where-Object id -eq "build-args"
        $ba.if | Should -Be "inputs.source-acr-login-server == ''"
        $ba.env.EXTRA_BUILD_ARGS | Should -Be '${{ inputs.build-args }}'
        $script:Bsp.inputs['build-args'].required | Should -BeFalse
        $script:Bsp.inputs['build-args'].default | Should -Be ""
        $script:Bsp.inputs['build-args'].description | Should -Match "Not for secrets"
        $builds = @($script:Bsp.runs.steps | Where-Object { $_.uses -like "docker/build-push-action*" })
        $builds.Count | Should -Be 2
        foreach ($b in $builds) { $b.with['build-args'] | Should -Be '${{ steps.build-args.outputs.args }}' -Because "'$($b.name)' must build what was scanned" }
        $names = @($script:Bsp.runs.steps | ForEach-Object { $_.name })
        [array]::IndexOf($names, $ba.name) | Should -BeLessThan ([array]::IndexOf($names, "Build image (local, not pushed yet)"))
    }

    Context "image-ref.sh" {
        It "tags the image with the commit SHA by default, and names the registry" {
            $r = Invoke-Script "build-scan-push/image-ref.sh" @{ ACR_LOGIN_SERVER = "crmdmnonprod.azurecr.io"; APP_NAME = "hcm-extractor"; SOURCE_IMAGE_TAG = ""; GITHUB_SHA = $script:Sha }
            $r.ExitCode | Should -Be 0
            $r.Outputs.image | Should -Be "crmdmnonprod.azurecr.io/hcm-extractor:$($script:Sha)"
            $r.Outputs.tag | Should -Be $script:Sha
            $r.Outputs.registry | Should -Be "crmdmnonprod"
            $r.Calls.Count | Should -Be 0
        }

        It "uses source-image-tag when one is given" {
            $r = Invoke-Script "build-scan-push/image-ref.sh" @{ ACR_LOGIN_SERVER = "crmdmprod.azurecr.io"; APP_NAME = "hcm-extractor"; SOURCE_IMAGE_TAG = "abc1234"; GITHUB_SHA = $script:Sha }
            $r.Outputs.image | Should -Be "crmdmprod.azurecr.io/hcm-extractor:abc1234"
            $r.Outputs.tag | Should -Be "abc1234"
        }

        It "a build's commit is this run's SHA (what COMMIT bakes in), whatever the tag" {
            $r = Invoke-Script "build-scan-push/image-ref.sh" @{ ACR_LOGIN_SERVER = "crmdmnonprod.azurecr.io"; APP_NAME = "hcm-extractor"; SOURCE_IMAGE_TAG = "abc1234"; SOURCE_ACR_LOGIN_SERVER = ""; GITHUB_SHA = $script:Sha }
            $r.Outputs.commit | Should -Be $script:Sha
        }

        It "a promotion's commit is the promoted tag: the image keeps the commit it was built with" {
            $r = Invoke-Script "build-scan-push/image-ref.sh" @{ ACR_LOGIN_SERVER = "crmdmprod.azurecr.io"; APP_NAME = "hcm-extractor"; SOURCE_IMAGE_TAG = "abc1234"; SOURCE_ACR_LOGIN_SERVER = "crmdmnonprod.azurecr.io"; GITHUB_SHA = $script:Sha }
            $r.Outputs.commit | Should -Be "abc1234"
        }

        It "fails, naming the variable, when the registry is missing" {
            $r = Invoke-Script "build-scan-push/image-ref.sh" @{ ACR_LOGIN_SERVER = ""; APP_NAME = "hcm-extractor"; SOURCE_IMAGE_TAG = ""; GITHUB_SHA = $script:Sha }
            $r.ExitCode | Should -Not -Be 0
            $r.Output | Should -Match "ACR_LOGIN_SERVER"
        }
    }

    Context "build-args.sh" {
        BeforeAll {
            # Multiline outputs are written as name<<DELIM ... DELIM.
            function Get-Args([string]$Output) {
                $lines = @(Get-Content $Output)
                $start = [array]::FindIndex($lines, [Predicate[string]] { param($l) $l -like "args<<*" })
                $delim = $lines[$start].Substring(6)
                $end = [array]::IndexOf($lines, $delim, $start + 1)
                return @($lines[($start + 1)..($end - 1)])
            }
            function Invoke-BuildArgs([string]$Extra, [string]$BuildTime = "2026-11-17T14:03:00Z") {
                $dir = Join-Path $TestDrive ([guid]::NewGuid().ToString()); New-Item -ItemType Directory -Path $dir | Out-Null
                $out = Join-Path $dir "github_output"; New-Item -ItemType File -Path $out | Out-Null
                $vars = @{ GITHUB_SHA = $script:Sha; GITHUB_OUTPUT = $out; EXTRA_BUILD_ARGS = $Extra; BUILD_TIME = $BuildTime }
                $old = @{}; foreach ($k in $vars.Keys) { $old[$k] = [Environment]::GetEnvironmentVariable($k); [Environment]::SetEnvironmentVariable($k, $vars[$k]) }
                try { $o = & bash (Join-Path $script:Actions "build-scan-push/build-args.sh") 2>&1; $code = $LASTEXITCODE }
                finally { foreach ($k in $old.Keys) { [Environment]::SetEnvironmentVariable($k, $old[$k]) } }
                return [PSCustomObject]@{ ExitCode = $code; Output = ($o -join "`n"); File = $out }
            }
        }

        It "always passes COMMIT (this run's SHA) and BUILD_TIME, with no build-args given" {
            $r = Invoke-BuildArgs ""
            $r.ExitCode | Should -Be 0
            Get-Args $r.File | Should -Be @("COMMIT=$($script:Sha)", "BUILD_TIME=2026-11-17T14:03:00Z")
        }

        It "stamps BUILD_TIME as UTC ISO-8601 when the run doesn't fix it" {
            $r = Invoke-BuildArgs "" -BuildTime ""
            $r.ExitCode | Should -Be 0
            (Get-Args $r.File)[1] | Should -Match '^BUILD_TIME=\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$'
        }

        It "adds the caller's build-args after them, skipping blank lines and comments, values kept whole" {
            $r = Invoke-BuildArgs "  # pinned`nNODE_VERSION=22`n`nAPP_FLAVOR=a=b c`r`n"
            $r.ExitCode | Should -Be 0
            Get-Args $r.File | Should -Be @("COMMIT=$($script:Sha)", "BUILD_TIME=2026-11-17T14:03:00Z", "NODE_VERSION=22", "APP_FLAVOR=a=b c")
        }

        It "refuses <Line> (<Why>), and writes no args" -ForEach @(
            @{ Line = "COMMIT=deadbeef"; Why = "the workflow sets it"; Want = "set by the workflow" }
            @{ Line = "build_time=now"; Why = "the workflow sets it"; Want = "set by the workflow" }
            @{ Line = "NPM_TOKEN=x"; Why = "a secret's name"; Want = "looks like a secret" }
            @{ Line = "DB_PASSWORD=x"; Why = "a secret's name"; Want = "looks like a secret" }
            @{ Line = "STORAGE_KEY=x"; Why = "a secret's name"; Want = "looks like a secret" }
            @{ Line = "SQL_CONNECTION_STRING=x"; Why = "a secret's name"; Want = "looks like a secret" }
            @{ Line = "client_secret=x"; Why = "a secret's name"; Want = "looks like a secret" }
            @{ Line = "NOEQUALS"; Why = "not KEY=VALUE"; Want = "not KEY=VALUE" }
            @{ Line = "1BAD=x"; Why = "an invalid name"; Want = "not a valid build-arg name" }
            @{ Line = "A=1`nA=2"; Why = "given twice"; Want = "more than once" }
        ) {
            $r = Invoke-BuildArgs $Line
            $r.ExitCode | Should -Not -Be 0
            $r.Output | Should -Match ([regex]::Escape($Want))
            (Get-Content $r.File) | Should -BeNullOrEmpty
        }

        It "allows names that only contain a secret word inside another (PATH, MONKEY)" {
            $r = Invoke-BuildArgs "NODE_PATH=/x`nMONKEY=1"
            $r.ExitCode | Should -Be 0
        }

        It "reports every problem at once" {
            $r = Invoke-BuildArgs "NPM_TOKEN=x`nNOEQUALS"
            $r.ExitCode | Should -Not -Be 0
            $r.Output | Should -Match "NPM_TOKEN"
            $r.Output | Should -Match "NOEQUALS"
        }
    }

    Context "promote-image.sh" {
        BeforeAll {
            $script:PromoteEnv = @{ REGISTRY = "crmdmprod"; SOURCE_ACR_LOGIN_SERVER = "crmdmnonprod.azurecr.io"; APP_NAME = "hcm-extractor"; TAG = "abc1234" }
        }

        It "imports the tag from the source registry (no rebuild) and outputs the copy's digest" {
            $r = Invoke-Script "build-scan-push/promote-image.sh" $script:PromoteEnv -AzBody 'case "$*" in "acr repository show"*) echo sha256:feed ;; esac'
            $r.ExitCode | Should -Be 0
            $r.Calls[0] | Should -Be "acr import --name crmdmprod --source crmdmnonprod.azurecr.io/hcm-extractor:abc1234 --image hcm-extractor:abc1234 --force"
            $r.Calls[1] | Should -Be "acr repository show --name crmdmprod --image hcm-extractor:abc1234 --query digest -o tsv"
            $r.Outputs.digest | Should -Be "sha256:feed"
        }

        It "fails, with no digest, when the import fails" {
            $r = Invoke-Script "build-scan-push/promote-image.sh" $script:PromoteEnv -AzBody 'case "$*" in "acr import"*) echo "ERROR: manifest unknown" >&2; exit 1 ;; esac'
            $r.ExitCode | Should -Not -Be 0
            $r.Output | Should -Match "manifest unknown"
            $r.Calls.Count | Should -Be 1
            $r.Outputs.ContainsKey("digest") | Should -BeFalse
        }
    }
}

Describe "runtime-config (apply-runtime-config.sh)" {
    BeforeAll {
        function Invoke-Config {
            param([string]$Yaml, [string]$KeyVault = "kv-hcm", [string]$Kind = "containerapp job")
            $file = Join-Path $TestDrive "$([guid]::NewGuid()).yaml"
            $Yaml | Set-Content $file
            Invoke-Script "runtime-config/apply-runtime-config.sh" @{
                CONFIG_FILE = $file; APP_KIND = $Kind; APP = "hcm-extractor"; RG = "rg-mdm-dev"
                KEY_VAULT_NAME = $KeyVault; DEPLOY_IDENTITY_ID = "/subscriptions/s/uami"; VARS_PREFIX = "HCM_"; ENVIRONMENT = "dev"
            }
        }
    }

    It "sets Key Vault references through the deploy identity and replaces env vars with the file's" {
        $r = Invoke-Config @"
env:
  LOG_LEVEL: info
  WORKERS: 4
secrets:
  DATABASE_URL: database-url
  CONCUR_CLIENT_SECRET: concur-client-secret-for-production
"@
        $r.ExitCode | Should -Be 0
        $r.Calls.Count | Should -Be 2
        $r.Calls[0] | Should -Match "^containerapp job secret set --name hcm-extractor --resource-group rg-mdm-dev --secrets database-url=keyvaultref:https://kv-hcm\.vault\.azure\.net/secrets/database-url,identityref:/subscriptions/s/uami "
        $r.Calls[0] | Should -Match "concur-client-[0-9a-f]{6}=keyvaultref:" -Because "secret names over 20 characters are shortened deterministically"
        $r.Calls[1] | Should -Match "^containerapp job update --name hcm-extractor --resource-group rg-mdm-dev --replace-env-vars LOG_LEVEL=info WORKERS=4 DATABASE_URL=secretref:database-url CONCUR_CLIENT_SECRET=secretref:concur-client-[0-9a-f]{6} "
    }

    It "targets a Container App when app-kind is containerapp" {
        $r = Invoke-Config "env:`n  LOG_LEVEL: info" -Kind "containerapp"
        $r.ExitCode | Should -Be 0
        $r.Calls | Should -Be @("containerapp update --name hcm-extractor --resource-group rg-mdm-dev --replace-env-vars LOG_LEVEL=info --output none")
    }

    It "refuses any other app-kind before calling az" {
        $r = Invoke-Config "env:`n  LOG_LEVEL: info" -Kind "webapp"
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "must be 'containerapp' or 'containerapp job'"
        $r.Calls.Count | Should -Be 0
    }

    It "an empty file removes every env var (the file is the whole set)" {
        $r = Invoke-Config "{}"
        $r.ExitCode | Should -Be 0
        $r.Calls | Should -Be @("containerapp job update --name hcm-extractor --resource-group rg-mdm-dev --remove-all-env-vars --output none")
    }

    It "reports every problem in a bad file and calls nothing" {
        $r = Invoke-Config @"
env:
  bad-name: 1
  LIST: [1]
secrets:
  LIST: x
  DB: "not a secret name"
extra: 1
"@
        $r.ExitCode | Should -Be 1
        $r.Calls.Count | Should -Be 0
        foreach ($m in "unknown key extra", "bad-name is not a valid variable name", "env.LIST: value must be", "secrets.DB: must name a Key Vault secret", "LIST is in both env and secrets") {
            $r.Output | Should -Match ([regex]::Escape($m))
        }
    }

    It "names the missing Key Vault variable when the file has secrets" {
        $r = Invoke-Config "secrets:`n  DATABASE_URL: database-url" -KeyVault ""
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "set HCM_AZURE_KEY_VAULT_NAME on the 'dev' GitHub environment"
        $r.Calls.Count | Should -Be 0
    }

    It "the action passes every input to the script by env" {
        $step = @((Read-Yaml (Join-Path $script:Actions "runtime-config/action.yml")).runs.steps)[0]
        foreach ($kv in @{ CONFIG_FILE = "config-file"; APP_KIND = "app-kind"; APP = "app-name"; RG = "resource-group"; KEY_VAULT_NAME = "key-vault-name"
                           DEPLOY_IDENTITY_ID = "deploy-identity-id"; PLATFORM_BINDINGS = "platform-bindings"; HTTP_INGRESS = "http-ingress"
                           VARS_PREFIX = "vars-prefix"; ENVIRONMENT = "environment" }.GetEnumerator()) {
            $step.env[$kv.Key] | Should -Be "`${{ inputs.$($kv.Value) }}"
        }
    }
}

Describe "runtime-config platform bindings (plan B0d)" {
    BeforeAll {
        # The fake az answers `keyvault secret show` with $Doc (the secret's
        # value, as `--query value --output tsv` prints it), or fails when
        # $Doc is $null.
        function Invoke-Bindings {
            param([string]$Yaml = "env:`n  LOG_LEVEL: info", $Doc, [string]$Flag = "true", [string]$KeyVault = "kv-con-dev")
            $file = Join-Path $TestDrive "$([guid]::NewGuid()).yaml"
            $Yaml | Set-Content $file
            $body = if ($null -eq $Doc) {
                'case "$*" in *"keyvault secret show"*) echo "ERROR: (SecretNotFound) A secret with (name/id) platform-bindings was not found in this key vault." >&2; exit 3 ;; esac'
            } else {
                $docFile = Join-Path $TestDrive "$([guid]::NewGuid()).json"
                $(if ($Doc -is [string]) { $Doc } else { $Doc | ConvertTo-Json -Depth 5 -Compress }) | Set-Content -NoNewline $docFile
                "case `"`$*`" in *`"keyvault secret show`"*) cat `"$docFile`"; echo ;; esac"
            }
            Invoke-Script "runtime-config/apply-runtime-config.sh" @{
                CONFIG_FILE = $file; APP_KIND = "containerapp"; APP = "concur-connector"; RG = "rg-mdm-dev"
                KEY_VAULT_NAME = $KeyVault; DEPLOY_IDENTITY_ID = "/subscriptions/s/uami"; PLATFORM_BINDINGS = $Flag
                VARS_PREFIX = "CONCUR_CONNECTOR_"; ENVIRONMENT = "dev"
            } -AzBody $body
        }

        $script:Doc = @{
            schemaVersion = 1; component = "concur-connector"; tier = "dev"
            identity = @{ clientId = "11111111-1111-1111-1111-111111111111" }
            serviceBus = @{
                namespace = "sb-mdm-dev-eastus2-001.servicebus.windows.net"
                entities = @(@{ topic = "employee-changes"; subscription = "concur-connector"; access = "receive" }, @{ queue = "retry-in"; access = "send" })
            }
            appInsights = @{ connectionString = "InstrumentationKey=22222222-2222-2222-2222-222222222222;IngestionEndpoint=https://eastus2-0.in.applicationinsights.azure.com/" }
        }
    }

    It "off (the default) reads nothing and applies the file exactly as before" {
        $r = Invoke-Bindings -Flag "false" -Doc $script:Doc
        $r.ExitCode | Should -Be 0
        $r.Calls | Should -Be @("containerapp update --name concur-connector --resource-group rg-mdm-dev --replace-env-vars LOG_LEVEL=info --output none")
    }

    It "reads the secret from the app's vault and adds its values after the file's env vars" {
        $r = Invoke-Bindings -Doc $script:Doc
        $r.ExitCode | Should -Be 0
        $r.Calls.Count | Should -Be 2
        $r.Calls[0] | Should -Be "keyvault secret show --vault-name kv-con-dev --name platform-bindings --query value --output tsv"
        $r.Calls[1] | Should -Be ("containerapp update --name concur-connector --resource-group rg-mdm-dev --replace-env-vars LOG_LEVEL=info " +
            "APPLICATIONINSIGHTS_CONNECTION_STRING=InstrumentationKey=22222222-2222-2222-2222-222222222222;IngestionEndpoint=https://eastus2-0.in.applicationinsights.azure.com/ " +
            "AZURE_CLIENT_ID=11111111-1111-1111-1111-111111111111 " +
            "PLATFORM_SERVICEBUS_NAMESPACE=sb-mdm-dev-eastus2-001.servicebus.windows.net " +
            "PLATFORM_SERVICEBUS_QUEUE_RETRY_IN=retry-in " +
            "PLATFORM_SERVICEBUS_SUBSCRIPTION_EMPLOYEE_CHANGES=concur-connector " +
            "PLATFORM_SERVICEBUS_TOPIC_EMPLOYEE_CHANGES=employee-changes --output none")
    }

    It "keeps the file's Key Vault references beside the bindings" {
        $r = Invoke-Bindings -Doc $script:Doc -Yaml "secrets:`n  CONCUR_CLIENT_SECRET: concur-client-secret"
        $r.ExitCode | Should -Be 0
        $r.Calls[1] | Should -Match "^containerapp secret set "
        $r.Calls[2] | Should -Match "--replace-env-vars APPLICATIONINSIGHTS_CONNECTION_STRING=\S+ AZURE_CLIENT_ID=\S+ .* CONCUR_CLIENT_SECRET=secretref:concur-client-secret --output none$"
    }

    It "leaves out the sections the document doesn't have" {
        $r = Invoke-Bindings -Doc @{ schemaVersion = 1; component = "concur-connector"; tier = "dev"; identity = @{ clientId = "11111111-1111-1111-1111-111111111111" } } -Yaml "{}"
        $r.ExitCode | Should -Be 0
        $r.Calls[1] | Should -Be "containerapp update --name concur-connector --resource-group rg-mdm-dev --replace-env-vars AZURE_CLIENT_ID=11111111-1111-1111-1111-111111111111 --output none"
    }

    It "names only the variables, never their values, in the summary" {
        $summary = Join-Path $TestDrive "summary.md"
        $file = Join-Path $TestDrive "$([guid]::NewGuid()).yaml"; "{}" | Set-Content $file
        $docFile = Join-Path $TestDrive "doc.json"; ($script:Doc | ConvertTo-Json -Depth 5 -Compress) | Set-Content -NoNewline $docFile
        $r = Invoke-Script "runtime-config/apply-runtime-config.sh" @{
            CONFIG_FILE = $file; APP_KIND = "containerapp"; APP = "concur-connector"; RG = "rg-mdm-dev"; KEY_VAULT_NAME = "kv-con-dev"
            DEPLOY_IDENTITY_ID = "/subscriptions/s/uami"; PLATFORM_BINDINGS = "true"; GITHUB_STEP_SUMMARY = $summary
        } -AzBody "case `"`$*`" in *`"keyvault secret show`"*) cat `"$docFile`"; echo ;; esac"
        $r.ExitCode | Should -Be 0
        $text = Get-Content -Raw $summary
        $text | Should -Match "Platform bindings from ``platform-bindings`` \(names only\): APPLICATIONINSIGHTS_CONNECTION_STRING, AZURE_CLIENT_ID, PLATFORM_SERVICEBUS_NAMESPACE"
        $text | Should -Not -Match "InstrumentationKey|11111111|servicebus\.windows\.net"
        $r.Output | Should -Not -Match "InstrumentationKey"
    }

    It "refuses a file that also sets a bound variable, and changes nothing" {
        $r = Invoke-Bindings -Doc $script:Doc -Yaml "env:`n  AZURE_CLIENT_ID: x`nsecrets:`n  APPLICATIONINSIGHTS_CONNECTION_STRING: appinsights-connection-string"
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "platform bindings set APPLICATIONINSIGHTS_CONNECTION_STRING, AZURE_CLIENT_ID: remove them from the file"
        @($r.Calls | Where-Object { $_ -like "containerapp*" }).Count | Should -Be 0
    }

    It "fails, naming what writes it, when the secret can't be read" {
        $r = Invoke-Bindings -Doc $null
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "could not read secret platform-bindings from kv-con-dev: the app's unit writes it once the component has platformBindings on"
        @($r.Calls | Where-Object { $_ -like "containerapp*" }).Count | Should -Be 0
    }

    It "names the missing Key Vault variable, before calling az" {
        $r = Invoke-Bindings -Doc $script:Doc -KeyVault ""
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "platform-bindings needs the app's Key Vault: set CONCUR_CONNECTOR_AZURE_KEY_VAULT_NAME on the 'dev' GitHub environment"
        $r.Calls.Count | Should -Be 0
    }

    It "refuses a schema version this release doesn't read" {
        $r = Invoke-Bindings -Doc @{ schemaVersion = 2; component = "concur-connector" }
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "schemaVersion 2 isn't one this build-deploy release reads \(\[1\]\)"
        @($r.Calls | Where-Object { $_ -like "containerapp*" }).Count | Should -Be 0
    }

    It "refuses a value that isn't a JSON object" {
        $r = Invoke-Bindings -Doc "not json"
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "isn't a JSON object"
    }

    It "refuses a value with a newline, which would split into another variable" {
        $bad = @{ schemaVersion = 1; component = "concur-connector"; identity = @{ clientId = "a`nEVIL=1" } }
        $r = Invoke-Bindings -Doc $bad
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "newline or control character"
        @($r.Calls | Where-Object { $_ -like "containerapp*" }).Count | Should -Be 0
    }

    It "warns, and still applies, when the document is for another component" {
        $other = $script:Doc.Clone(); $other.component = "query-api"
        $r = Invoke-Bindings -Doc $other
        $r.ExitCode | Should -Be 0
        $r.Output | Should -Match "::warning::platform-bindings in kv-con-dev is for component 'query-api', not 'concur-connector'"
    }

    It "refuses a flag that isn't true or false" {
        $r = Invoke-Bindings -Doc $script:Doc -Flag "yes"
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "PLATFORM_BINDINGS must be 'true' or 'false'"
        $r.Calls.Count | Should -Be 0
    }
}

Describe "runtime-config scale (plan B1)" {
    BeforeAll {
        # The fake az answers the bindings secret with $Doc, the app's
        # current template with $Template, and provisioning with $State.
        function Invoke-Scale {
            param([string]$Yaml, $Doc = $script:ScaleDoc, [string]$Bindings = "true", [string]$Ingress = "false",
                  [string]$Kind = "containerapp", [string]$Identity = "/subscriptions/s/resourceGroups/rg-mdm-dev/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-concur-connector",
                  [string]$Template = '{"revisionSuffix":"abc","containers":[{"name":"concur-connector","image":"cr/concur-connector:1"}],"scale":{"minReplicas":0,"maxReplicas":3,"rules":null,"cooldownPeriod":300}}',
                  [string]$State = "Succeeded")
            $file = Join-Path $TestDrive "$([guid]::NewGuid()).yaml"
            $Yaml | Set-Content $file
            $docFile = Join-Path $TestDrive "$([guid]::NewGuid()).json"
            ($Doc | ConvertTo-Json -Depth 5 -Compress) | Set-Content -NoNewline $docFile
            $tmplFile = Join-Path $TestDrive "$([guid]::NewGuid()).json"
            $Template | Set-Content -NoNewline $tmplFile
            $body = @"
case "`$*" in
  *"keyvault secret show"*) cat "$docFile"; echo ;;
  "account show"*) echo 00000000-0000-0000-0000-00000000000a ;;
  *"--query properties.template"*) cat "$tmplFile"; echo ;;
  *"--query properties.provisioningState"*) echo $State ;;
esac
"@
            Invoke-Script "runtime-config/apply-runtime-config.sh" @{
                CONFIG_FILE = $file; APP_KIND = $Kind; APP = "concur-connector"; RG = "rg-mdm-dev"; KEY_VAULT_NAME = "kv-con-dev"
                DEPLOY_IDENTITY_ID = $Identity; PLATFORM_BINDINGS = $Bindings; HTTP_INGRESS = $Ingress
                VARS_PREFIX = "CONCUR_CONNECTOR_"; ENVIRONMENT = "dev"
            } -AzBody $body
        }

        # The PATCH body the script sent, as an object.
        function Get-Patch {
            param($Result)
            $patch = @($Result.Calls | Where-Object { $_ -like "rest --method patch *" })
            $patch.Count | Should -Be 1
            return ($patch[0] -replace '^rest --method patch --url \S+ --body ', '' -replace ' --output none$', '') | ConvertFrom-Json -AsHashtable
        }

        $script:ScaleDoc = @{
            schemaVersion = 1; component = "concur-connector"; tier = "dev"
            identity = @{ clientId = "11111111-1111-1111-1111-111111111111" }
            serviceBus = @{
                namespace = "sb-mdm-dev-eastus2-001.servicebus.windows.net"
                entities = @(
                    @{ topic = "employee-changes"; subscription = "concur-connector"; access = "receive" }
                    @{ queue = "retry-in"; access = "receive" }
                    @{ queue = "audit-out"; access = "send" }
                )
            }
        }
        $script:Url = "https://management.azure.com/subscriptions/00000000-0000-0000-0000-00000000000a/resourceGroups/rg-mdm-dev/providers/Microsoft.App/containerApps/concur-connector?api-version=2025-07-01"
        $script:Sb = @"
scale:
  minReplicas: 0
  maxReplicas: 10
  rules:
    - type: azure-servicebus
      topic: employee-changes
      messageCount: 20
"@
    }

    It "without scale, touches nothing but env vars (today's behaviour)" {
        $r = Invoke-Scale "env:`n  LOG_LEVEL: info" -Bindings "false"
        $r.ExitCode | Should -Be 0
        $r.Calls | Should -Be @("containerapp update --name concur-connector --resource-group rg-mdm-dev --replace-env-vars LOG_LEVEL=info --output none")
    }

    It "turns a Service Bus topic rule into a KEDA rule on the bound namespace and subscription, as the app's identity" {
        $r = Invoke-Scale $script:Sb
        $r.ExitCode | Should -Be 0 -Because $r.Output
        $r.Calls | Should -Contain "rest --method get --url $($script:Url) --query properties.template --output json"
        $scale = (Get-Patch $r).properties.template.scale
        $scale.minReplicas | Should -Be 0
        $scale.maxReplicas | Should -Be 10
        $scale.cooldownPeriod | Should -Be 300 -Because "scale settings the file doesn't name are kept"
        $scale.rules.Count | Should -Be 1
        $rule = $scale.rules[0]
        $rule.name | Should -Be "azure-servicebus-1"
        $rule.custom.type | Should -Be "azure-servicebus"
        $rule.custom.identity | Should -Be "/subscriptions/s/resourceGroups/rg-mdm-dev/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-concur-connector"
        $rule.custom.metadata.namespace | Should -Be "sb-mdm-dev-eastus2-001" -Because "KEDA takes the namespace name, not the FQDN"
        $rule.custom.metadata.topicName | Should -Be "employee-changes"
        $rule.custom.metadata.subscriptionName | Should -Be "concur-connector"
        $rule.custom.metadata.messageCount | Should -Be "20"
        $r.Calls[-1] | Should -Be "rest --method get --url $($script:Url) --query properties.provisioningState --output tsv"
    }

    It "sends no connection string, secret or auth: KEDA authenticates only with the identity" {
        $r = Invoke-Scale $script:Sb
        $rule = (Get-Patch $r).properties.template.scale.rules[0]
        $rule.custom.Keys | Should -Not -Contain "auth"
        $rule.custom.metadata.Keys | Where-Object { $_ -match "connection|secret|key" } | Should -BeNullOrEmpty
        @($r.Calls | Where-Object { $_ -match "secret set" }).Count | Should -Be 0
    }

    It "keeps the rest of the template and drops revisionSuffix, so only scale changes" {
        $tmpl = (Get-Patch (Invoke-Scale $script:Sb)).properties.template
        $tmpl.containers[0].image | Should -Be "cr/concur-connector:1"
        $tmpl.Keys | Should -Not -Contain "revisionSuffix"
    }

    It "turns queue, http and cron rules into Container Apps rules, with the names given or by position" {
        $r = Invoke-Scale -Ingress "true" @"
scale:
  minReplicas: 1
  maxReplicas: 30
  rules:
    - type: azure-servicebus
      name: retry
      queue: retry-in
      activationMessageCount: 2
    - type: http
      concurrentRequests: 50
    - type: cron
      timezone: America/New_York
      start: "0 6 * * 1-5"
      end: "0 18 * * 1-5"
      desiredReplicas: 2
"@
        $r.ExitCode | Should -Be 0 -Because $r.Output
        $rules = (Get-Patch $r).properties.template.scale.rules
        $rules[0].name | Should -Be "retry"
        $rules[0].custom.metadata.queueName | Should -Be "retry-in"
        $rules[0].custom.metadata.messageCount | Should -Be "5" -Because "KEDA's default, stated rather than left to the scaler"
        $rules[0].custom.metadata.activationMessageCount | Should -Be "2"
        $rules[0].custom.metadata.Keys | Should -Not -Contain "topicName"
        $rules[1].name | Should -Be "http-2"
        $rules[1].http.metadata.concurrentRequests | Should -Be "50"
        $rules[2].name | Should -Be "cron-3"
        $rules[2].custom.type | Should -Be "cron"
        $rules[2].custom.metadata.timezone | Should -Be "America/New_York"
        $rules[2].custom.metadata.desiredReplicas | Should -Be "2"
    }

    It "rules: [] removes every rule (the file is the whole set)" {
        $r = Invoke-Scale "scale:`n  minReplicas: 1`n  maxReplicas: 3`n  rules: []" -Bindings "false" -Template '{"containers":[],"scale":{"minReplicas":0,"maxReplicas":3,"rules":[{"name":"old","http":{"metadata":{"concurrentRequests":"10"}}}]}}'
        $r.ExitCode | Should -Be 0
        $scale = (Get-Patch $r).properties.template.scale
        $scale.rules.Count | Should -Be 0
        $scale.minReplicas | Should -Be 1
    }

    It "doesn't patch when the app's scale already matches, so a deploy adds no revision" {
        $live = '{"containers":[],"scale":{"minReplicas":0,"maxReplicas":10,"cooldownPeriod":300,"pollingInterval":30,"rules":[{"name":"azure-servicebus-1","http":null,"tcp":null,"azureQueue":null,"custom":{"type":"azure-servicebus","identity":"/SUBSCRIPTIONS/S/RESOURCEGROUPS/RG-MDM-DEV/PROVIDERS/MICROSOFT.MANAGEDIDENTITY/USERASSIGNEDIDENTITIES/ID-CONCUR-CONNECTOR","auth":[],"metadata":{"namespace":"sb-mdm-dev-eastus2-001","topicName":"employee-changes","subscriptionName":"concur-connector","messageCount":"20"}}}]}}'
        $r = Invoke-Scale $script:Sb -Template $live
        $r.ExitCode | Should -Be 0
        @($r.Calls | Where-Object { $_ -like "rest --method patch *" }).Count | Should -Be 0
        $r.Output | Should -Match "Scale already as in"
    }

    It "refuses maxReplicas above the release's ceiling, and changes nothing" {
        $r = Invoke-Scale "scale:`n  minReplicas: 0`n  maxReplicas: 31" -Bindings "false"
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "scale.maxReplicas 31 is above this release's ceiling of 30"
        $r.Calls.Count | Should -Be 0
    }

    It "refuses a rule type that isn't on the allow-list, and changes nothing" -ForEach @(
        @{ Type = "kafka" }, @{ Type = "azure-eventhub" }, @{ Type = "cpu" }, @{ Type = "azure-queue" }
    ) {
        $r = Invoke-Scale "scale:`n  minReplicas: 0`n  maxReplicas: 3`n  rules:`n    - type: $Type" -Bindings "false"
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "scale.rules\[0\]: type $Type isn't allowed \(allowed: azure-servicebus, http, cron\)"
        $r.Calls.Count | Should -Be 0
    }

    It "refuses a connection string, namespace, identity or auth in a rule: the platform supplies them" -ForEach @(
        @{ Key = "connection"; Value = "Endpoint=sb://x/;SharedAccessKey=y" }, @{ Key = "connectionFromEnv"; Value = "SB_CONN" }
        @{ Key = "namespace"; Value = "sb-other" }, @{ Key = "identity"; Value = "system" }
    ) {
        $r = Invoke-Scale "scale:`n  minReplicas: 0`n  maxReplicas: 3`n  rules:`n    - type: azure-servicebus`n      queue: retry-in`n      ${Key}: $Value"
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "unknown key $Key for azure-servicebus: the platform supplies the namespace and the identity; no connection strings or secrets"
        $r.Calls.Count | Should -Be 0
    }

    It "reports every problem in a bad scale section and calls nothing" {
        $r = Invoke-Scale -Bindings "false" @"
scale:
  minReplicas: 4
  maxReplicas: 2
  surge: 1
  rules:
    - type: http
    - type: cron
      desiredReplicas: 3
    - type: azure-servicebus
    - type: azure-servicebus
      queue: a
      topic: b
      messageCount: 0
    - type: http
      name: Bad_Name
      concurrentRequests: 1.5
"@
        $r.ExitCode | Should -Be 1
        $r.Calls.Count | Should -Be 0
        foreach ($m in "scale: unknown key surge", "scale.minReplicas is above maxReplicas", "scale.rules[0].concurrentRequests: must be a whole number",
                       "scale.rules[1].timezone: required", "scale.rules[1].desiredReplicas is above maxReplicas", "scale.rules[2]: name a queue, or a topic",
                       "scale.rules[3]: name a queue or a topic, not both", "scale.rules[3].messageCount: must be a whole number, 1 or more",
                       "scale.rules[4].name: lowercase letters", "scale.rules[4].concurrentRequests: must be a whole number") {
            $r.Output | Should -Match ([regex]::Escape($m))
        }
    }

    It "refuses two rules with the same name" {
        $r = Invoke-Scale "scale:`n  minReplicas: 0`n  maxReplicas: 3`n  rules:`n    - {type: cron, name: day, timezone: UTC, start: '0 6 * * *', end: '0 18 * * *', desiredReplicas: 1}`n    - {type: cron, name: day, timezone: UTC, start: '0 6 * * 6', end: '0 9 * * 6', desiredReplicas: 1}" -Bindings "false"
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "rule name day is used twice"
    }

    It "refuses a Service Bus rule on an entity the component doesn't receive on" -ForEach @(
        @{ Rule = "queue: audit-out"; Shown = "audit-out" }
        @{ Rule = "queue: someone-elses-queue"; Shown = "someone-elses-queue" }
        @{ Rule = "topic: employee-changes`n      subscription: another-app"; Shown = "employee-changes/another-app" }
    ) {
        $r = Invoke-Scale "scale:`n  minReplicas: 0`n  maxReplicas: 3`n  rules:`n    - type: azure-servicebus`n      $Rule"
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match ([regex]::Escape("scale.rules[0]: $Shown isn't an entity this component receives on in its platform bindings"))
        @($r.Calls | Where-Object { $_ -like "containerapp*" -or $_ -like "rest*" }).Count | Should -Be 0
    }

    It "refuses a Service Bus rule without platform bindings: apps never hand in the namespace" {
        $r = Invoke-Scale $script:Sb -Bindings "false"
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "azure-servicebus scale rules take the namespace from the platform bindings: set platform-bindings: true"
        $r.Calls.Count | Should -Be 0
    }

    It "refuses a Service Bus rule without the app's identity" {
        $r = Invoke-Scale $script:Sb -Identity ""
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "authenticate as the app's identity: set CONCUR_CONNECTOR_AZURE_DEPLOY_IDENTITY_ID on the 'dev' GitHub environment"
        @($r.Calls | Where-Object { $_ -like "containerapp*" -or $_ -like "rest*" }).Count | Should -Be 0
    }

    It "refuses an http rule on an app without HTTP ingress (worker)" {
        $r = Invoke-Scale "scale:`n  minReplicas: 0`n  maxReplicas: 3`n  rules:`n    - type: http`n      concurrentRequests: 10" -Bindings "false"
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "an http scale rule needs HTTP ingress"
        $r.Calls.Count | Should -Be 0
    }

    It "refuses scale on a Schedule or Manual Container Apps job (only an Event job has one, plan B2)" {
        $r = Invoke-Scale "scale:`n  minReplicas: 0`n  maxReplicas: 3" -Kind "containerapp job" -Bindings "false"
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "scale on a job needs trigger-type: Event \(a Schedule job runs on its trigger\)"
        $r.Calls.Count | Should -Be 0
    }

    It "fails when the app ends up <State> after the patch" -ForEach @(@{ State = "Failed" }, @{ State = "Canceled" }) {
        $r = Invoke-Scale $script:Sb -State $State
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "setting scale left concur-connector $State"
    }

    It "names the scale and rules, not the namespace, in the summary" {
        $summary = Join-Path $TestDrive "scale-summary.md"
        $file = Join-Path $TestDrive "$([guid]::NewGuid()).yaml"; "scale:`n  minReplicas: 0`n  maxReplicas: 3`n  rules: []" | Set-Content $file
        $r = Invoke-Script "runtime-config/apply-runtime-config.sh" @{
            CONFIG_FILE = $file; APP_KIND = "containerapp"; APP = "concur-connector"; RG = "rg-mdm-dev"; KEY_VAULT_NAME = ""
            DEPLOY_IDENTITY_ID = "/subscriptions/s/uami"; PLATFORM_BINDINGS = "false"; GITHUB_STEP_SUMMARY = $summary
        } -AzBody 'case "$*" in "account show"*) echo sub ;; *"properties.template"*) echo "{\"scale\":{\"minReplicas\":0,\"maxReplicas\":3}}" ;; *provisioningState*) echo Succeeded ;; esac'
        $r.ExitCode | Should -Be 0 -Because $r.Output
        Get-Content -Raw $summary | Should -Match "Scale: 0 to 3 replicas; rules: none"
    }

    It "refuses an http-ingress flag that isn't true or false" {
        $r = Invoke-Scale $script:Sb -Ingress "maybe"
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "HTTP_INGRESS must be 'true' or 'false'"
        $r.Calls.Count | Should -Be 0
    }
}

Describe "runtime-config ingress (plan B3)" {
    BeforeAll {
        # The fake az answers `ingress show --query external` with $Current
        # ("true" for external ingress, "false" for internal).
        function Invoke-Ingress {
            param([string]$Yaml, [string]$Current = "true", [string]$Ingress = "true", [string]$Kind = "containerapp", [string]$Summary = "")
            $file = Join-Path $TestDrive "$([guid]::NewGuid()).yaml"
            $Yaml | Set-Content $file
            Invoke-Script "runtime-config/apply-runtime-config.sh" @{
                CONFIG_FILE = $file; APP_KIND = $Kind; APP = "query-api"; RG = "rg-mdm-dev"; KEY_VAULT_NAME = ""
                DEPLOY_IDENTITY_ID = "/subscriptions/s/uami"; PLATFORM_BINDINGS = "false"; HTTP_INGRESS = $Ingress
                GITHUB_STEP_SUMMARY = $Summary
            } -AzBody "case `"`$*`" in *`"ingress show`"*) echo $Current ;; esac"
        }
        $script:Env = "containerapp update --name query-api --resource-group rg-mdm-dev --replace-env-vars LOG_LEVEL=info --output none"
        $script:Show = "containerapp ingress show --name query-api --resource-group rg-mdm-dev --query external --output tsv"
    }

    It "without ingress, leaves it as the deploy step set it (today's behaviour)" {
        $r = Invoke-Ingress "env:`n  LOG_LEVEL: info"
        $r.ExitCode | Should -Be 0
        $r.Calls | Should -Be @($script:Env)
    }

    It "internal turns an external app's ingress internal, after the env vars" {
        $r = Invoke-Ingress "env:`n  LOG_LEVEL: info`ningress: internal" -Current "true"
        $r.ExitCode | Should -Be 0 -Because $r.Output
        $r.Calls | Should -Be @($script:Env, $script:Show,
            "containerapp ingress update --name query-api --resource-group rg-mdm-dev --type internal --output none")
    }

    It "external reopens an internal app (the rollback)" {
        $r = Invoke-Ingress "env:`n  LOG_LEVEL: info`ningress: external" -Current "false"
        $r.ExitCode | Should -Be 0 -Because $r.Output
        $r.Calls[-1] | Should -Be "containerapp ingress update --name query-api --resource-group rg-mdm-dev --type external --output none"
    }

    It "doesn't update ingress that already matches" -ForEach @(@{ Type = "internal"; Current = "false" }, @{ Type = "external"; Current = "true" }) {
        $r = Invoke-Ingress "env:`n  LOG_LEVEL: info`ningress: $Type" -Current $Current
        $r.ExitCode | Should -Be 0
        $r.Calls | Should -Be @($script:Env, $script:Show)
        $r.Output | Should -Match "Ingress already $Type"
    }

    It "refuses ingress that isn't internal or external (<Value>), and changes nothing" -ForEach @(
        @{ Value = "private" }, @{ Value = "true" }, @{ Value = "[internal]" }, @{ Value = "Internal" }
    ) {
        $r = Invoke-Ingress "ingress: $Value"
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "ingress: must be internal or external"
        $r.Calls.Count | Should -Be 0
    }

    It "refuses ingress on a <What>, which has none, and changes nothing" -ForEach @(
        @{ What = "worker"; Kind = "containerapp"; Ingress = "false" }
        @{ What = "Container Apps job"; Kind = "containerapp job"; Ingress = "false" }
        @{ What = "job even if told it has ingress"; Kind = "containerapp job"; Ingress = "true" }
    ) {
        $r = Invoke-Ingress "ingress: internal" -Kind $Kind -Ingress $Ingress
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "ingress is for an app with HTTP ingress"
        $r.Calls.Count | Should -Be 0
    }

    It "names ingress among the allowed keys when the file has an unknown one" {
        $r = Invoke-Ingress "egress: internal"
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match ([regex]::Escape("unknown key egress (allowed: env, secrets, scale, ingress)"))
    }

    It "states the ingress in the summary" {
        $summary = Join-Path $TestDrive "ingress-summary.md"
        $r = Invoke-Ingress "ingress: internal" -Summary $summary
        $r.ExitCode | Should -Be 0 -Because $r.Output
        Get-Content -Raw $summary | Should -Match "Ingress: internal"
    }
}

Describe "runtime-config for a job whose unit owns its trigger (trigger-type Registry, ADR-0013)" {
    # build-deploy-container-apps-job.yml passes Manual for a Registry job
    # (runtime-config knows Schedule, Manual and Event). These pin that the
    # mapping is needed and that it keeps runtime-config off the trigger.
    BeforeAll {
        function Invoke-RegistryConfig {
            param([string]$Yaml, [string]$Trigger)
            $file = Join-Path $TestDrive "$([guid]::NewGuid()).yaml"
            $Yaml | Set-Content $file
            Invoke-Script "runtime-config/apply-runtime-config.sh" @{
                CONFIG_FILE = $file; APP_KIND = "containerapp job"; APP = "hcm-extractor"; RG = "rg-mdm-dev"; KEY_VAULT_NAME = "kv-hcm"
                DEPLOY_IDENTITY_ID = "/subscriptions/s/uami"; PLATFORM_BINDINGS = "false"; TRIGGER_TYPE = $Trigger
                VARS_PREFIX = "HCM_"; ENVIRONMENT = "dev"
            } -AzBody 'case "$*" in *"--query properties.configuration"*) echo "{\"triggerType\":\"Schedule\",\"replicaTimeout\":3600}" ;; esac'
        }
    }

    It "applies the variables and never reads or patches the job's trigger or timeout" {
        $r = Invoke-RegistryConfig "env:`n  LOG_LEVEL: info`nsecrets:`n  ORACLE_SECRET: oracle-hcm-client-secret" -Trigger "Manual"
        $r.ExitCode | Should -Be 0 -Because $r.Output
        $r.Calls | Where-Object { $_ -like "rest *" } | Should -BeNullOrEmpty -Because "the trigger and timeout are the unit's (ci/units/job-triggers.sh)"
        $r.Calls | Where-Object { $_ -match "--cron-expression|--replica-timeout|--trigger-type" } | Should -BeNullOrEmpty
        @($r.Calls | Where-Object { $_ -like "containerapp job update*" }) | Should -HaveCount 1
    }

    It "refuses a scale section, which only an Event job's config may have" {
        $r = Invoke-RegistryConfig "scale:`n  maxExecutions: 3`n  rules:`n    - type: azure-servicebus`n      queue: q" -Trigger "Manual"
        $r.ExitCode | Should -Be 1
        $r.Calls.Count | Should -Be 0
    }

    It "refuses Registry itself, which is why the workflow passes Manual" {
        $r = Invoke-RegistryConfig "env:`n  LOG_LEVEL: info" -Trigger "Registry"
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "TRIGGER_TYPE must be Schedule, Manual or Event"
    }
}

Describe "runtime-config event-triggered jobs (plan B2)" {
    BeforeAll {
        # The fake az answers the bindings secret with $Doc, the job's
        # current configuration with $Conf, and provisioning with $State.
        function Invoke-EventJob {
            param([string]$Yaml, [string]$Trigger = "Event", $Doc = $script:JobDoc, [string]$Bindings = "true",
                  [string]$Identity = "/subscriptions/s/resourceGroups/rg-mdm-dev/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-change-applier",
                  [string]$Conf = '{"triggerType":"Manual","replicaTimeout":1800,"manualTriggerConfig":{"parallelism":1,"replicaCompletionCount":1},"scheduleTriggerConfig":null,"eventTriggerConfig":null}',
                  [string]$State = "Succeeded", [string]$Summary = "")
            $file = Join-Path $TestDrive "$([guid]::NewGuid()).yaml"
            $Yaml | Set-Content $file
            $docFile = Join-Path $TestDrive "$([guid]::NewGuid()).json"
            ($Doc | ConvertTo-Json -Depth 5 -Compress) | Set-Content -NoNewline $docFile
            $confFile = Join-Path $TestDrive "$([guid]::NewGuid()).json"
            $Conf | Set-Content -NoNewline $confFile
            $body = @"
case "`$*" in
  *"keyvault secret show"*) cat "$docFile"; echo ;;
  "account show"*) echo 00000000-0000-0000-0000-00000000000a ;;
  *"--query properties.configuration"*) cat "$confFile"; echo ;;
  *"--query properties.provisioningState"*) echo $State ;;
esac
"@
            Invoke-Script "runtime-config/apply-runtime-config.sh" @{
                CONFIG_FILE = $file; APP_KIND = "containerapp job"; APP = "change-applier"; RG = "rg-mdm-dev"; KEY_VAULT_NAME = "kv-cha-dev"
                DEPLOY_IDENTITY_ID = $Identity; PLATFORM_BINDINGS = $Bindings; TRIGGER_TYPE = $Trigger
                VARS_PREFIX = "CHANGE_APPLIER_"; ENVIRONMENT = "dev"; GITHUB_STEP_SUMMARY = $Summary
            } -AzBody $body
        }

        function Get-JobPatch {
            param($Result)
            $patch = @($Result.Calls | Where-Object { $_ -like "rest --method patch *" })
            $patch.Count | Should -Be 1
            return ($patch[0] -replace '^rest --method patch --url \S+ --body ', '' -replace ' --output none$', '') | ConvertFrom-Json -AsHashtable
        }

        $script:JobDoc = @{
            schemaVersion = 1; component = "change-applier"; tier = "dev"
            identity = @{ clientId = "33333333-3333-3333-3333-333333333333" }
            serviceBus = @{
                namespace = "sb-mdm-dev-eastus2-001.servicebus.windows.net"
                entities = @(
                    @{ queue = "changes-in"; access = "receive" }
                    @{ topic = "employee-changes"; subscription = "change-applier"; access = "receive" }
                    @{ queue = "changes-out"; access = "send" }
                )
            }
        }
        $script:JobUrl = "https://management.azure.com/subscriptions/00000000-0000-0000-0000-00000000000a/resourceGroups/rg-mdm-dev/providers/Microsoft.App/jobs/change-applier?api-version=2025-07-01"
        $script:Queue = @"
scale:
  minExecutions: 0
  maxExecutions: 10
  rules:
    - type: azure-servicebus
      queue: changes-in
"@
    }

    It "switches the job to an Event trigger on the bound queue, one execution per message, as the job's identity" {
        $r = Invoke-EventJob $script:Queue
        $r.ExitCode | Should -Be 0 -Because $r.Output
        $r.Calls | Should -Contain "rest --method get --url $($script:JobUrl) --query properties.configuration --output json"
        $c = (Get-JobPatch $r).properties.configuration
        $c.triggerType | Should -Be "Event"
        $c.eventTriggerConfig.parallelism | Should -Be 1
        $c.eventTriggerConfig.replicaCompletionCount | Should -Be 1
        $c.ContainsKey("manualTriggerConfig") | Should -BeTrue
        $c.manualTriggerConfig | Should -BeNullOrEmpty -Because "null in a merge patch clears the old trigger"
        $c.ContainsKey("scheduleTriggerConfig") | Should -BeTrue
        $c.scheduleTriggerConfig | Should -BeNullOrEmpty
        $scale = $c.eventTriggerConfig.scale
        $scale.minExecutions | Should -Be 0
        $scale.maxExecutions | Should -Be 10
        $scale.rules.Count | Should -Be 1
        $rule = $scale.rules[0]
        $rule.name | Should -Be "azure-servicebus-1"
        $rule.type | Should -Be "azure-servicebus" -Because "a job's rule is flat, not under custom"
        $rule.Keys | Should -Not -Contain "custom"
        $rule.identity | Should -Be "/subscriptions/s/resourceGroups/rg-mdm-dev/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-change-applier"
        $rule.metadata.namespace | Should -Be "sb-mdm-dev-eastus2-001"
        $rule.metadata.queueName | Should -Be "changes-in"
        $rule.metadata.messageCount | Should -Be "1" -Because "one execution per message by default"
        $r.Calls[-1] | Should -Be "rest --method get --url $($script:JobUrl) --query properties.provisioningState --output tsv"
    }

    It "sends no connection string, secret or auth: KEDA authenticates only with the identity" {
        $rule = (Get-JobPatch (Invoke-EventJob $script:Queue)).properties.configuration.eventTriggerConfig.scale.rules[0]
        $rule.Keys | Should -Not -Contain "auth"
        $rule.metadata.Keys | Where-Object { $_ -match "connection|secret|key" } | Should -BeNullOrEmpty
    }

    It "turns a topic rule into the bound subscription, with the name and counts given" {
        $r = Invoke-EventJob @"
scale:
  minExecutions: 0
  maxExecutions: 5
  rules:
    - type: azure-servicebus
      name: employees
      topic: employee-changes
      messageCount: 10
      activationMessageCount: 2
"@
        $r.ExitCode | Should -Be 0 -Because $r.Output
        $rule = (Get-JobPatch $r).properties.configuration.eventTriggerConfig.scale.rules[0]
        $rule.name | Should -Be "employees"
        $rule.metadata.topicName | Should -Be "employee-changes"
        $rule.metadata.subscriptionName | Should -Be "change-applier"
        $rule.metadata.messageCount | Should -Be "10"
        $rule.metadata.activationMessageCount | Should -Be "2"
    }

    It "keeps trigger settings the file doesn't name (polling interval)" {
        $live = '{"triggerType":"Event","eventTriggerConfig":{"parallelism":1,"replicaCompletionCount":1,"scale":{"minExecutions":0,"maxExecutions":3,"pollingInterval":60,"rules":[]}}}'
        $scale = (Get-JobPatch (Invoke-EventJob $script:Queue -Conf $live)).properties.configuration.eventTriggerConfig.scale
        $scale.pollingInterval | Should -Be 60
        $scale.maxExecutions | Should -Be 10
    }

    It "doesn't patch when the job's Event trigger already matches" {
        $live = '{"triggerType":"Event","manualTriggerConfig":null,"scheduleTriggerConfig":null,"eventTriggerConfig":{"parallelism":1,"replicaCompletionCount":1,"scale":{"minExecutions":0,"maxExecutions":10,"pollingInterval":30,"rules":[{"name":"azure-servicebus-1","type":"azure-servicebus","auth":[],"identity":"/SUBSCRIPTIONS/S/RESOURCEGROUPS/RG-MDM-DEV/PROVIDERS/MICROSOFT.MANAGEDIDENTITY/USERASSIGNEDIDENTITIES/ID-CHANGE-APPLIER","metadata":{"namespace":"sb-mdm-dev-eastus2-001","queueName":"changes-in","messageCount":"1"}}]}}}'
        $r = Invoke-EventJob $script:Queue -Conf $live
        $r.ExitCode | Should -Be 0 -Because $r.Output
        @($r.Calls | Where-Object { $_ -like "rest --method patch *" }).Count | Should -Be 0
        $r.Output | Should -Match "Event trigger already as in"
    }

    It "patches an Event job whose rules changed" {
        $live = '{"triggerType":"Event","eventTriggerConfig":{"parallelism":1,"replicaCompletionCount":1,"scale":{"minExecutions":0,"maxExecutions":10,"rules":[{"name":"azure-servicebus-1","type":"azure-servicebus","identity":"/subscriptions/s/resourceGroups/rg-mdm-dev/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-change-applier","metadata":{"namespace":"sb-mdm-dev-eastus2-001","queueName":"changes-in","messageCount":"5"}}]}}}'
        (Get-JobPatch (Invoke-EventJob $script:Queue -Conf $live)).properties.configuration.eventTriggerConfig.scale.rules[0].metadata.messageCount | Should -Be "1"
    }

    It "refuses an Event job without scale: nothing would start it" {
        $r = Invoke-EventJob "env:`n  LOG_LEVEL: info"
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "trigger-type Event needs a scale section with an azure-servicebus rule"
        $r.Calls.Count | Should -Be 0
    }

    It "refuses scale on a <Trigger> job" -ForEach @(@{ Trigger = "Schedule" }, @{ Trigger = "Manual" }) {
        $r = Invoke-EventJob $script:Queue -Trigger $Trigger
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "scale on a job needs trigger-type: Event \(a $Trigger job runs on its trigger\)"
        $r.Calls.Count | Should -Be 0
    }

    It "refuses a rule type other than azure-servicebus on a job (<Type>)" -ForEach @(@{ Type = "http" }, @{ Type = "cron" }, @{ Type = "kafka" }) {
        $r = Invoke-EventJob "scale:`n  minExecutions: 0`n  maxExecutions: 3`n  rules:`n    - type: $Type"
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "scale.rules\[0\]: type $Type isn't allowed \(allowed: azure-servicebus\)"
        $r.Calls.Count | Should -Be 0
    }

    It "reports every problem in a bad event trigger, with the job's key names, and calls nothing" {
        $r = Invoke-EventJob @"
scale:
  minReplicas: 0
  minExecutions: 4
  maxExecutions: 31
  rules: []
"@
        $r.ExitCode | Should -Be 1
        $r.Calls.Count | Should -Be 0
        foreach ($m in "scale: unknown key minReplicas (allowed: minExecutions, maxExecutions, rules)",
                       "scale.maxExecutions 31 is above this release's ceiling of 30",
                       "scale.rules: an Event job needs at least one rule") {
            $r.Output | Should -Match ([regex]::Escape($m))
        }
    }

    It "refuses an entity the job doesn't receive on" -ForEach @(
        @{ Rule = "queue: changes-out"; Shown = "changes-out" }, @{ Rule = "queue: other-team-in"; Shown = "other-team-in" }
    ) {
        $r = Invoke-EventJob "scale:`n  minExecutions: 0`n  maxExecutions: 3`n  rules:`n    - type: azure-servicebus`n      $Rule"
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match ([regex]::Escape("scale.rules[0]: $Shown isn't an entity this component receives on in its platform bindings"))
        @($r.Calls | Where-Object { $_ -like "containerapp*" -or $_ -like "rest*" }).Count | Should -Be 0
    }

    It "refuses an Event job without platform bindings or without the job's identity" {
        (Invoke-EventJob $script:Queue -Bindings "false").Output | Should -Match "take the namespace from the platform bindings: set platform-bindings: true"
        $r = Invoke-EventJob $script:Queue -Identity ""
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "set CHANGE_APPLIER_AZURE_DEPLOY_IDENTITY_ID"
    }

    It "refuses a trigger type it doesn't know" {
        $r = Invoke-EventJob $script:Queue -Trigger "Webhook"
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "TRIGGER_TYPE must be Schedule, Manual or Event"
        $r.Calls.Count | Should -Be 0
    }

    It "fails when the job ends up <State> after the patch" -ForEach @(@{ State = "Failed" }, @{ State = "Canceled" }) {
        $r = Invoke-EventJob $script:Queue -State $State
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "setting the event trigger left change-applier $State"
    }

    It "names the executions and entities, not the namespace, in the summary" {
        $summary = Join-Path $TestDrive "event-summary.md"
        $r = Invoke-EventJob $script:Queue -Summary $summary
        $r.ExitCode | Should -Be 0 -Because $r.Output
        $text = Get-Content -Raw $summary
        $text | Should -Match "Event trigger: 0 to 10 executions; rules: azure-servicebus-1 \(changes-in\)"
        $text | Should -Not -Match "sb-mdm-dev"
    }
}

Describe "canary (plan B4)" {
    BeforeAll {
        # A fake Container App: FAKE_* env vars answer the reads canary.sh
        # makes; writes are only recorded in az.log.
        $script:CanaryAz = @'
case "$*" in
  "containerapp show --name myapp --resource-group rg-app --query properties.configuration.activeRevisionsMode -o tsv")
    [ -n "$FAKE_MODE" ] || exit 3; echo "$FAKE_MODE" ;;
  "containerapp show --name myapp --resource-group rg-app -o json")
    [ -n "$FAKE_APP" ] || exit 3; echo "$FAKE_APP" ;;
  *"--query properties.latestRevisionName"*) echo "$FAKE_LATEST" ;;
  *"--query id"*) echo "/subscriptions/s/resourceGroups/rg-app/providers/Microsoft.App/containerApps/myapp" ;;
  *"--query properties.configuration.ingress.fqdn"*) echo "myapp.happy-sea.eastus2.azurecontainerapps.io" ;;
  "containerapp revision list"*) printf '%s\n' myapp--r1 myapp--r2 ;;
  *"--metric RestartCount"*) echo "{\"value\":[{\"timeseries\":[{\"data\":[{\"total\":${FAKE_RESTARTS:-0}}]}]}]}" ;;
  *"--metric Requests"*) echo "{\"value\":[{\"timeseries\":[
      {\"metadatavalues\":[{\"name\":{\"value\":\"statusCodeCategory\"},\"value\":\"2xx\"}],\"data\":[{\"total\":${FAKE_OK:-0}}]},
      {\"metadatavalues\":[{\"name\":{\"value\":\"statusCodeCategory\"},\"value\":\"5xx\"}],\"data\":[{\"total\":${FAKE_5XX:-0}}]}]}]}" ;;
  # Labels, the way Container Apps keeps them: one per traffic entry, so
  # adding a label to a revision replaces the one it had (and moves the
  # label off any other revision); removing a label no entry has fails.
  # FAKE_LABELS is a file of "<revision> <label>" lines.
  "containerapp revision label add"*)
    rev=$(sed -E 's/.*--revision ([^ ]+).*/\1/' <<<"$*"); label=$(sed -E 's/.*--label ([^ ]+).*/\1/' <<<"$*")
    { grep -v -e "^$rev " -e " $label\$" "$FAKE_LABELS" || true; echo "$rev $label"; } > "$FAKE_LABELS.new"
    mv "$FAKE_LABELS.new" "$FAKE_LABELS" ;;
  "containerapp revision label remove"*)
    label=$(sed -E 's/.*--label ([^ ]+).*/\1/' <<<"$*")
    if ! grep -q " $label\$" "$FAKE_LABELS"; then
      echo "ERROR: Please specify a label name with an associated traffic weight." >&2; exit 1
    fi
    grep -v " $label\$" "$FAKE_LABELS" > "$FAKE_LABELS.new" || true
    mv "$FAKE_LABELS.new" "$FAKE_LABELS" ;;
esac
'@
        function Invoke-Canary([hashtable]$Env) {
            $all = @{ APP = "myapp"; RG = "rg-app"; BAKE_SECONDS = "0"; FAKE_LABELS = (Join-Path $TestDrive "labels-$([guid]::NewGuid())") }
            foreach ($k in $Env.Keys) { $all[$k] = $Env[$k] }
            if (-not (Test-Path $all.FAKE_LABELS)) { New-Item -ItemType File -Path $all.FAKE_LABELS | Out-Null }
            $r = Invoke-Script -Script "canary/canary.sh" -Env $all -AzBody $script:CanaryAz
            $r | Add-Member -NotePropertyName Labels -NotePropertyValue @(Get-Content $all.FAKE_LABELS)
            $r
        }
        # $script:Rollout with these keys added or replaced.
        function With([hashtable]$Over) { $h = $script:Rollout.Clone(); foreach ($k in $Over.Keys) { $h[$k] = $Over[$k] }; $h }
        function Get-Writes($Run) { @($Run.Calls | Where-Object { $_ -notmatch "containerapp show|revision list|monitor metrics" }) }
        $script:Rollout = @{ MODE = "rollout"; STABLE = "myapp--r1"; FAKE_LATEST = "myapp--r2"; STEPS = "10,50,100" }
    }

    Context "single (every deploy without canary)" {
        It "changes nothing for an app in single mode, the way every app is today" {
            $r = Invoke-Canary @{ MODE = "single"; FAKE_MODE = "Single" }
            $r.ExitCode | Should -Be 0
            @(Get-Writes $r).Count | Should -Be 0
        }

        It "puts an app a canary run left in multiple mode back to single" {
            $r = Invoke-Canary @{ MODE = "single"; FAKE_MODE = "Multiple" }
            $r.ExitCode | Should -Be 0
            Get-Writes $r | Should -Be @("containerapp revision set-mode --name myapp --resource-group rg-app --mode single --output none")
        }

        It "does nothing for a new app" {
            $r = Invoke-Canary @{ MODE = "single"; FAKE_MODE = "" }
            $r.ExitCode | Should -Be 0
            @(Get-Writes $r).Count | Should -Be 0
        }
    }

    Context "prepare" {
        It "turns on multiple mode and pins all traffic to the serving revision by name" {
            $app = '{"properties":{"latestRevisionName":"myapp--r1","configuration":{"activeRevisionsMode":"Single","ingress":{"traffic":[{"latestRevision":true,"weight":100}]}}}}'
            $r = Invoke-Canary @{ MODE = "prepare"; FAKE_APP = $app }
            $r.ExitCode | Should -Be 0 -Because $r.Output
            Get-Writes $r | Should -Be @(
                "containerapp revision set-mode --name myapp --resource-group rg-app --mode multiple --output none",
                "containerapp ingress traffic set --name myapp --resource-group rg-app --revision-weight myapp--r1=100 --output none")
            $r.Outputs.stable | Should -Be "myapp--r1"
        }

        It "keeps a revision already pinned by name, without switching mode again" {
            $app = '{"properties":{"latestRevisionName":"myapp--r3","configuration":{"activeRevisionsMode":"Multiple","ingress":{"traffic":[{"revisionName":"myapp--r2","weight":100}]}}}}'
            $r = Invoke-Canary @{ MODE = "prepare"; FAKE_APP = $app }
            $r.Outputs.stable | Should -Be "myapp--r2"
            Get-Writes $r | Should -Be @("containerapp ingress traffic set --name myapp --resource-group rg-app --revision-weight myapp--r2=100 --output none")
        }

        It "refuses to deploy while traffic is still split from an unfinished rollout" {
            $app = '{"properties":{"latestRevisionName":"myapp--r2","configuration":{"activeRevisionsMode":"Multiple","ingress":{"traffic":[{"revisionName":"myapp--r1","weight":50},{"revisionName":"myapp--r2","weight":50}]}}}}'
            $r = Invoke-Canary @{ MODE = "prepare"; FAKE_APP = $app }
            $r.ExitCode | Should -Not -Be 0
            $r.Output | Should -Match "traffic is split"
            @(Get-Writes $r).Count | Should -Be 0
        }

        It "lets a new app deploy normally, with no stable revision" {
            $r = Invoke-Canary @{ MODE = "prepare"; FAKE_APP = "" }
            $r.ExitCode | Should -Be 0
            $r.Outputs.stable | Should -Be ""
            @(Get-Writes $r).Count | Should -Be 0
        }
    }

    Context "rollout" {
        It "shifts traffic step by step, then promotes, labels it stable and deactivates the rest" {
            $r = Invoke-Canary (With @{ FAKE_OK = "100" })
            $r.ExitCode | Should -Be 0 -Because $r.Output
            Get-Writes $r | Should -Be @(
                "containerapp revision label add --name myapp --resource-group rg-app --label canary --revision myapp--r2 --yes --output none",
                "containerapp ingress traffic set --name myapp --resource-group rg-app --revision-weight myapp--r2=10 myapp--r1=90 --output none",
                "containerapp ingress traffic set --name myapp --resource-group rg-app --revision-weight myapp--r2=50 myapp--r1=50 --output none",
                "containerapp ingress traffic set --name myapp --resource-group rg-app --revision-weight myapp--r2=100 myapp--r1=0 --output none",
                "containerapp revision label remove --name myapp --resource-group rg-app --label canary --output none",
                "containerapp revision label add --name myapp --resource-group rg-app --label stable --revision myapp--r2 --yes --output none",
                "containerapp revision deactivate --name myapp --resource-group rg-app --revision myapp--r1 --output none")
            $r.Labels | Should -Be @("myapp--r2 stable")
        }

        It "promotes over an earlier stable revision, though a revision holds one label (v2.5.0 failed here)" {
            # v2.5.0 added `stable` to the canary, which replaced its `canary`
            # label, then removed `canary` and failed: the old revision stayed
            # active (telemetry-canary run 44355048958).
            $labels = Join-Path $TestDrive "labels-$([guid]::NewGuid())"
            "myapp--r1 stable" | Set-Content $labels
            $r = Invoke-Canary (With @{ FAKE_OK = "100"; FAKE_LABELS = $labels })
            $r.ExitCode | Should -Be 0 -Because $r.Output
            $r.Output | Should -Not -Match "associated traffic weight"
            $r.Labels | Should -Be @("myapp--r2 stable")
            Get-Writes $r | Should -Contain "containerapp revision deactivate --name myapp --resource-group rg-app --revision myapp--r1 --output none"
        }

        It "judges only the canary revision's metrics" {
            $r = Invoke-Canary (With @{ FAKE_OK = "100" })
            @($r.Calls | Where-Object { $_ -match "monitor metrics" }) | ForEach-Object { $_ | Should -Match "revisionName eq 'myapp--r2'" }
        }

        It "rolls back when more than max-error-percent of its requests are 5xx" {
            $r = Invoke-Canary (With @{ FAKE_OK = "90"; FAKE_5XX = "10"; MAX_ERROR_PERCENT = "5" })
            $r.ExitCode | Should -Not -Be 0
            $r.Output | Should -Match "10 of 100 requests were 5xx at 10%"
            $w = Get-Writes $r
            $w | Should -Contain "containerapp ingress traffic set --name myapp --resource-group rg-app --revision-weight myapp--r1=100 --output none"
            $w | Should -Contain "containerapp revision deactivate --name myapp --resource-group rg-app --revision myapp--r2 --output none"
            $w | Should -Not -Contain "containerapp revision label add --name myapp --resource-group rg-app --label stable --revision myapp--r2 --yes --output none"
            ($w | Where-Object { $_ -match "myapp--r2=50" }) | Should -BeNullOrEmpty -Because "it stops at the first failing step"
        }

        It "rolls back on a restart" {
            $r = Invoke-Canary (With @{ FAKE_OK = "100"; FAKE_RESTARTS = "1" })
            $r.ExitCode | Should -Not -Be 0
            $r.Output | Should -Match "1 restart\(s\) at 10%"
            Get-Writes $r | Should -Contain "containerapp ingress traffic set --name myapp --resource-group rg-app --revision-weight myapp--r1=100 --output none"
        }

        It "doesn't judge the error rate on too few requests, but still checks restarts" {
            $r = Invoke-Canary (With @{ FAKE_5XX = "5"; MIN_REQUESTS = "20" })
            $r.ExitCode | Should -Be 0 -Because $r.Output
            $r.Output | Should -Match "too few to judge"
        }

        It "rolls back before any traffic moves when the smoke test fails, and gives it the label URL" {
            $r = Invoke-Canary (With @{ FAKE_OK = "100"; SMOKE_TEST_COMMAND = 'echo "url=$CANARY_URL"; exit 1' })
            $r.ExitCode | Should -Not -Be 0
            $r.Output | Should -Match "url=https://myapp---canary.happy-sea.eastus2.azurecontainerapps.io"
            ($r.Calls | Where-Object { $_ -match "myapp--r2=10" }) | Should -BeNullOrEmpty
        }

        It "does nothing when the deploy made no new revision" {
            $r = Invoke-Canary (With @{ FAKE_LATEST = "myapp--r1" })
            $r.ExitCode | Should -Be 0
            @(Get-Writes $r).Count | Should -Be 0
        }

        It "refuses steps that <Why>" -ForEach @(
            @{ Steps = "50,10,100"; Why = "don't rise" }, @{ Steps = "10,50"; Why = "don't end at 100" },
            @{ Steps = "10,150"; Why = "go past 100" }, @{ Steps = "ten"; Why = "aren't numbers" }
        ) {
            $r = Invoke-Canary (With @{ STEPS = $Steps })
            $r.ExitCode | Should -Not -Be 0
            @(Get-Writes $r).Count | Should -Be 0
        }
    }
}

