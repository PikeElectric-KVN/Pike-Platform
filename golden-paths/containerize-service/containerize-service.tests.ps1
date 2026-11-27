#Requires -Modules Pester

<#
.SYNOPSIS
Tests for the containerize-service golden path's approved base images:
base-images.md, the Dockerfile templates, import-base-images.sh and
check-base-image-majors.py. Also each template's telemetry bootstrap and
its end-to-end hello world (plan item A8): python, dotnet and node, and
the new-service api-service, worker, api-service-python and worker-python
templates (the Python ones' own pytest tests too).

.DESCRIPTION
base-images.md is the source of truth: two versions per stack
(Recommended and Latest). These tests keep the templates and the import
script in step with it, and check the weekly version check's logic
offline with fixtures. No Azure: az is stubbed on PATH. The A8 tests
need PyPI (for a venv of python/requirements.txt) and, for the container
runs, Docker, openssl and the package registries; they never call Azure.
Behind a TLS-inspecting proxy, set PIKE_BUILD_CA_CERT to its root
certificate (PEM) so the Node images' npm ci can reach the registry.

Run: Invoke-Pester golden-paths/containerize-service/containerize-service.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Here = $PSScriptRoot
    $script:Repo = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $script:Check = Join-Path $PSScriptRoot "check-base-image-majors.py"

    # One object per table row of base-images.md: stack, Recommended or
    # Latest, and the build and runtime images as written.
    function Get-ApprovedRows {
        Get-Content (Join-Path $script:Here "base-images.md") |
            Where-Object { $_ -match '^\| (\.NET|Node\.js|Python) \| \*\*(Recommended|Latest):' } |
            ForEach-Object {
                $cells = $_.Trim('|').Split('|') | ForEach-Object { $_.Trim() }
                [PSCustomObject]@{
                    Stack   = $cells[0]
                    Kind    = $Matches[2]
                    Build   = $cells[2].Trim('`')
                    Runtime = $cells[3].Trim('`')
                }
            }
    }

    # Images import-base-images.sh will import: fully qualified only.
    function Get-Importable {
        Get-ApprovedRows | ForEach-Object { $_.Build; $_.Runtime } |
            Where-Object { $_ -match '^(mcr\.microsoft\.com|docker\.io/library)/' } | Sort-Object -Unique
    }

    function Get-From {
        param([string]$Dockerfile)
        Get-Content $Dockerfile | Where-Object { $_ -match '^FROM ' } | ForEach-Object { ($_ -split '\s+')[1] }
    }

    function Invoke-Check {
        param([hashtable]$Fixtures)
        $f = Join-Path $TestDrive ([guid]::NewGuid().ToString() + ".json")
        $Fixtures | ConvertTo-Json -Depth 6 | Set-Content $f
        $out = & python3 $script:Check --fixtures $f 2>&1
        [PSCustomObject]@{ ExitCode = $LASTEXITCODE; Output = ($out -join "`n") }
    }

    # The world as it stood on 2026-10-29: .NET 11 at RC (bare 11.0 tag,
    # no dash-free patch tag), Node 26 LTS since 2026-10-28, Python 3.15
    # released and 3.16 not yet.
    function New-Fixtures {
        @{
            today        = "2026-10-29"
            mcr          = @{ "dotnet/sdk" = @("10.0", "10.0.100", "11.0", "11.0.100-rc.3") }
            docker       = @{ node = @("24-slim", "26-slim"); python = @("3.14-slim", "3.15-slim") }
            nodeSchedule = @{
                v24 = @{ start = "2025-05-06"; lts = "2025-10-28"; end = "2028-04-30" }
                v25 = @{ start = "2025-10-15"; end = "2026-06-01" }
                v26 = @{ start = "2026-05-05"; lts = "2026-10-28"; end = "2029-04-30" }
            }
        }
    }
}

Describe "base-images.md" {
    It "approves exactly one Recommended and one Latest version for each stack" {
        $rows = Get-ApprovedRows
        foreach ($stack in ".NET", "Node.js", "Python") {
            @($rows | Where-Object { $_.Stack -eq $stack -and $_.Kind -eq "Recommended" }).Count | Should -Be 1 -Because "$stack Recommended"
            @($rows | Where-Object { $_.Stack -eq $stack -and $_.Kind -eq "Latest" }).Count | Should -Be 1 -Because "$stack Latest"
        }
    }

    It "has no Java stack or template any more" {
        Get-ApprovedRows | Where-Object { $_.Stack -eq "Java" } | Should -BeNullOrEmpty
        Test-Path (Join-Path $script:Here "java") | Should -BeFalse
    }

    It "pins a version tag on every image, never latest" {
        foreach ($image in (Get-ApprovedRows | ForEach-Object { $_.Build; $_.Runtime })) {
            $image | Should -Match ':[0-9]' -Because "$image must pin a version tag"
            $image | Should -Not -Match ':latest$'
        }
    }

    It "keeps .NET 11 out of the importable set until it reaches GA" {
        Get-Importable | Where-Object { $_ -match ':11\.0' } | Should -BeNullOrEmpty
    }
}

Describe "Dockerfile templates" {
    It "<Name> builds from its stack's Recommended images" -ForEach @(
        @{ Name = "dotnet"; Stack = ".NET" }
        @{ Name = "node"; Stack = "Node.js" }
        @{ Name = "python"; Stack = "Python" }
    ) {
        $rec = Get-ApprovedRows | Where-Object { $_.Stack -eq $Stack -and $_.Kind -eq "Recommended" }
        Get-From (Join-Path $script:Here "$Name/Dockerfile") | Should -Be @($rec.Build, $rec.Runtime)
    }

    It "node applies Azure Linux's updates in the runtime image, so fixed findings don't fail the scan" {
        $final = (Get-Content -Raw (Join-Path $script:Here "node/Dockerfile")) -split '(?m)^FROM .* AS final$' | Select-Object -Last 1
        $final | Should -Match 'tdnf -y upgrade'
    }

    It "python upgrades Debian packages and drops pip in the runtime image, so fixed findings don't fail the scan" {
        $final = (Get-Content -Raw (Join-Path $script:Here "python/Dockerfile")) -split '(?m)^FROM .* AS final$' | Select-Object -Last 1
        $final | Should -Match 'apt-get -y upgrade'
        $final | Should -Match 'pip uninstall -y [^\n]*pip'
    }

    It "new-service template <Name> applies Azure Linux's updates in the runtime image, so fixed findings don't fail the scan" -ForEach @(
        @{ Name = "api-service" }
        @{ Name = "worker" }
    ) {
        $final = (Get-Content -Raw (Join-Path $script:Repo "golden-paths/new-service/templates/$Name/Dockerfile")) -split '(?m)^FROM .* AS final$' | Select-Object -Last 1
        $final | Should -Match '(?m)^RUN tdnf -y upgrade && tdnf clean all$'
        Get-Content -Raw (Join-Path $script:Repo "golden-paths/new-service/templates/$Name/db/Dockerfile") | Should -Match '(?m)^RUN tdnf -y upgrade && '
    }

    It "new-service template <Name> upgrades Debian packages and drops pip in the runtime and migrations images, so fixed findings don't fail the scan" -ForEach @(
        @{ Name = "api-service-python" }
        @{ Name = "worker-python" }
    ) {
        $final = (Get-Content -Raw (Join-Path $script:Repo "golden-paths/new-service/templates/$Name/Dockerfile")) -split '(?m)^FROM .* AS final$' | Select-Object -Last 1
        $final | Should -Match 'apt-get -y upgrade'
        $final | Should -Match 'pip uninstall -y [^\n]*pip'
        $db = Get-Content -Raw (Join-Path $script:Repo "golden-paths/new-service/templates/$Name/db/Dockerfile")
        $db | Should -Match 'apt-get -y upgrade'
        $db | Should -Match 'pip uninstall -y [^\n]*pip'
    }

    It "new-service template <Name>'s version has a dated changelog entry" -ForEach @(
        @{ Name = "api-service" }
        @{ Name = "worker" }
        @{ Name = "api-service-python" }
        @{ Name = "worker-python" }
    ) {
        $first = Get-Content (Join-Path $script:Repo "golden-paths/new-service/templates/$Name/Dockerfile") -TotalCount 1
        $first -match "^# Pike golden path: new-service / $Name template \(v(\d+\.\d+\.\d+)\)$" | Should -BeTrue -Because "the version is the Dockerfile's first line"
        $version = $Matches[1]
        $log = Get-Content -Raw (Join-Path $script:Repo "golden-paths/new-service/CHANGELOG.md")
        $section = ($log -split '(?m)^## ' | Where-Object { $_ -match "^$Name\r?\n" })
        $section | Should -Match "(?m)^### v$([regex]::Escape($version)) \(\d{4}-\d{2}-\d{2}\)$"
    }

    It "<Name>'s version has a dated changelog entry" -ForEach @(
        @{ Name = "dotnet" }
        @{ Name = "node" }
        @{ Name = "python" }
    ) {
        $first = Get-Content (Join-Path $script:Here "$Name/Dockerfile") -TotalCount 1
        $first -match "^# Pike golden path: containerize-service / $Name \(v(\d+\.\d+\.\d+)\)$" | Should -BeTrue -Because "the version is the Dockerfile's first line"
        $version = $Matches[1]
        $log = Get-Content -Raw (Join-Path $script:Here "CHANGELOG.md")
        $section = ($log -split '(?m)^## ' | Where-Object { $_ -match "^$Name\r?\n" })
        $section | Should -Match "(?m)^### v$([regex]::Escape($version)) \(\d{4}-\d{2}-\d{2}\)$"
    }

    It "new-service template <Name> builds only from approved images" -ForEach @(
        @{ Name = "api-service" }
        @{ Name = "worker" }
        @{ Name = "api-service/db" }
        @{ Name = "worker/db" }
        @{ Name = "api-service-python" }
        @{ Name = "worker-python" }
        @{ Name = "api-service-python/db" }
        @{ Name = "worker-python/db" }
    ) {
        $approved = Get-Importable
        foreach ($from in (Get-From (Join-Path $script:Repo "golden-paths/new-service/templates/$Name/Dockerfile"))) {
            $approved | Should -Contain $from
        }
    }

    It "new-service template <_> builds from Python's Recommended image" -ForEach @("api-service-python", "worker-python", "api-service-python/db", "worker-python/db") {
        $rec = Get-ApprovedRows | Where-Object { $_.Stack -eq "Python" -and $_.Kind -eq "Recommended" }
        foreach ($from in (Get-From (Join-Path $script:Repo "golden-paths/new-service/templates/$_/Dockerfile"))) {
            $from | Should -Be $rec.Runtime
        }
    }
}

Describe "template-image-scan (containerize-service-tests.yml)" {
    BeforeAll {
        function Read-Yaml([string]$Path) {
            $json = & ruby -ryaml -rjson -e 'd = YAML.load_file(ARGV[0]); d["on"] = d.delete(true) if d.key?(true); puts JSON.dump(d)' $Path
            if ($LASTEXITCODE -ne 0) { throw "could not parse $Path" }
            ($json -join "`n") | ConvertFrom-Json -AsHashtable
        }
        $script:Scan = (Read-Yaml (Join-Path $script:Repo ".github/workflows/containerize-service-tests.yml")).jobs['template-image-scan']
        $script:Trivy = @($script:Scan.steps | Where-Object { $_.uses -like "aquasecurity/trivy-action@*" })
        $action = Read-Yaml (Join-Path $script:Repo ".github/actions/build-scan-push/action.yml")
        $script:Gate = @($action.runs.steps | Where-Object { $_.name -eq "Trivy vulnerability scan (gate)" })[0]
    }

    It "scans every template stack, every new-service template with an image, and the migrations image" {
        $stacks = @(Get-ChildItem $script:Here -Directory | Where-Object { Test-Path (Join-Path $_.FullName "Dockerfile") } | ForEach-Object Name)
        $templates = @(Get-ChildItem (Join-Path $script:Repo "golden-paths/new-service/templates") -Directory | Where-Object { Test-Path (Join-Path $_.FullName "Dockerfile") } | ForEach-Object Name)
        $templates | Should -Contain "api-service"
        $templates | Should -Contain "worker"
        $templates | Should -Contain "api-service-python"
        $templates | Should -Contain "worker-python"
        $named = @($script:Trivy | ForEach-Object { ($_.name -replace '^Trivy gate, ([\w-]+)$', '$1') } | Sort-Object)
        $named | Should -Be @(@($stacks) + @($templates) + "migrate" + "migrate-python" | Sort-Object)
    }

    It "uses build-deploy's gate exactly: same action version, severity, unfixed handling and exit code" {
        foreach ($t in $script:Trivy) {
            $t.uses | Should -Be $script:Gate.uses
            foreach ($k in @("severity", "ignore-unfixed", "exit-code")) { "$($t.with[$k])" | Should -Be "$($script:Gate.with[$k])" -Because "$($t.name): $k" }
        }
    }

    It "builds every template's real image from its own starter app" {
        $build = @($script:Scan.steps | Where-Object { $_.name -eq "Build each template's image" })[0].run
        $build | Should -Match 'for stack in dotnet node python'
        $build | Should -Match '"\$dir/\$stack/Dockerfile" "\$dir/\$stack"'
        $build | Should -Not -Match 'scan-fixtures'
        foreach ($t in $script:Trivy) { $t.with['image-ref'] | Should -Be "template-$($t.name -replace '^Trivy gate, ', ''):ci" }
        Test-Path (Join-Path $script:Here "dotnet/YourApp.csproj") | Should -BeTrue -Because "the dotnet template builds YourApp.csproj"
        foreach ($f in @("package.json", "package-lock.json", "src/index.js")) { Test-Path (Join-Path $script:Here "node/$f") | Should -BeTrue -Because "the node template copies $f and builds dist/ from src/" }
    }

    It "builds the new-service templates from their own starter apps, and the migrations images from db/ with db/migrations/" {
        $build = @($script:Scan.steps | Where-Object { $_.name -eq "Build each template's image" })[0].run
        $build | Should -Match 'ns=golden-paths/new-service/templates'
        $templates = @(Get-ChildItem (Join-Path $script:Repo "golden-paths/new-service/templates") -Directory | Where-Object { Test-Path (Join-Path $_.FullName "Dockerfile") } | ForEach-Object Name | Sort-Object)
        $build -match '(?m)for template in ([\w -]+); do' | Should -BeTrue
        @($Matches[1].Trim() -split ' ' | Sort-Object) | Should -Be $templates
        $build | Should -Match '"\$ns/\$template/Dockerfile" "\$ns/\$template"'
        # One migrations image per language: worker's db/ is api-service's,
        # worker-python's is api-service-python's (db-migrate.tests.ps1).
        $build | Should -Match 'for pair in api-service:migrate api-service-python:migrate-python; do'
        $build | Should -Match 'cp -R "\$ns/\$\{pair%%:\*\}/db" "\$ctx/"'
        $build | Should -Match 'mkdir -p "\$ctx/db/migrations"'
        $build | Should -Match '-t "template-\$\{pair##\*:\}:ci" -f "\$ctx/db/Dockerfile" "\$ctx"'
    }

    It "runs when anything a new-service image is built from changes" {
        $wf = Get-Content -Raw (Join-Path $script:Repo ".github/workflows/containerize-service-tests.yml")
        foreach ($f in @("golden-paths/new-service/templates/**/Dockerfile", "golden-paths/new-service/templates/*/package.json", "golden-paths/new-service/templates/*/package-lock.json",
                         "golden-paths/new-service/templates/*/requirements*.txt", "golden-paths/new-service/templates/*/pyproject.toml", "golden-paths/new-service/templates/*/tests/**",
                         "golden-paths/new-service/templates/*/src/**", "golden-paths/new-service/templates/*/db/migrate.sh")) {
            $wf | Should -Match ([regex]::Escape("- '$f'"))
        }
    }

    It "is one job, so it can be a required check, and runs weekly as well as on pull requests" {
        $script:Scan.strategy | Should -BeNullOrEmpty
        $wf = Read-Yaml (Join-Path $script:Repo ".github/workflows/containerize-service-tests.yml")
        $wf.on.schedule | Should -Not -BeNullOrEmpty
        $required = (Get-Content -Raw (Join-Path $script:Repo ".github/rulesets/main-checks.json") | ConvertFrom-Json -AsHashtable).rules |
            Where-Object { $_.type -eq "required_status_checks" } | ForEach-Object { $_.parameters.required_status_checks } | ForEach-Object { $_.context }
        foreach ($c in @("containerize-service-tests changes", "containerize-service-tests", "template-image-scan")) { $required | Should -Contain $c }
    }
}

Describe "import-base-images.sh" {
    It "imports every fully qualified approved image, keeping MCR paths and putting Docker Official Images under library/" {
        $bin = Join-Path $TestDrive "stub-bin"
        New-Item -ItemType Directory -Path $bin -Force | Out-Null
        $log = Join-Path $TestDrive "az.log"
        "#!/usr/bin/env bash`necho ""`$*"" >> '$log'" | Set-Content (Join-Path $bin "az")
        & chmod +x (Join-Path $bin "az")
        $old = $env:PATH
        try {
            $env:PATH = "${bin}:$old"
            & bash (Join-Path $script:Here "import-base-images.sh") crtest *> $null
            $LASTEXITCODE | Should -Be 0
        } finally { $env:PATH = $old }

        $calls = Get-Content $log
        $sources = $calls | ForEach-Object { ($_ -split '--source ')[1].Split(' ')[0] }
        $sources | Sort-Object | Should -Be (Get-Importable)
        $calls | Should -Contain "acr import --name crtest --source mcr.microsoft.com/dotnet/sdk:10.0 --image dotnet/sdk:10.0 --force"
        $calls | Should -Contain "acr import --name crtest --source docker.io/library/python:3.14-slim --image library/python:3.14-slim --force"
    }
}

Describe "check-base-image-majors.py" {
    It "reports nothing when every stack's Latest is current" {
        $r = Invoke-Check (New-Fixtures)
        $r.ExitCode | Should -Be 0
        $r.Output | Should -BeNullOrEmpty
    }

    It "ignores a .NET release candidate and reports it once a GA tag exists" {
        $f = New-Fixtures
        (Invoke-Check $f).Output | Should -Not -Match "dotnet"
        $f.mcr."dotnet/sdk" += "11.0.100"
        (Invoke-Check $f).Output | Should -Be "NEW_MAJOR dotnet 10 -> 11"
    }

    It "ignores a new Node.js major until its LTS starts" {
        $f = New-Fixtures
        $f.docker.node += "28-slim"
        $f.nodeSchedule.v28 = @{ start = "2027-04-20"; lts = "2027-10-20"; end = "2030-04-30" }
        $f.today = "2027-05-01"
        (Invoke-Check $f).Output | Should -BeNullOrEmpty
        $f.today = "2027-10-21"
        (Invoke-Check $f).Output | Should -Be "NEW_MAJOR node 26 -> 28"
    }

    It "ignores a Python release candidate and reports the final release" {
        $f = New-Fixtures
        $f.docker.python += "3.16-rc-slim"
        (Invoke-Check $f).Output | Should -BeNullOrEmpty
        $f.docker.python += "3.16-slim"
        (Invoke-Check $f).Output | Should -Be "NEW_MAJOR python 3.15 -> 3.16"
    }

    It "warns but never fails when a source can't be read" {
        $f = New-Fixtures
        $f.Remove("nodeSchedule")
        $r = Invoke-Check $f
        $r.ExitCode | Should -Be 0
        $r.Output | Should -Match "WARN: node: check failed"
    }
}

# Plan item A8: python/telemetry.py, main.py and requirements.txt. The
# harness runs the template's app in-process against a local HTTPS
# stand-in for App Insights ingestion, with a fake Entra credential, so
# nothing here reaches Azure. Needs PyPI for the venv.
Describe "python template: telemetry bootstrap (A8)" {
    BeforeAll {
        $script:Py = Join-Path $script:Here "python"
        $script:Harness = Join-Path $script:Here "python-telemetry-harness.py"
        $venv = Join-Path $TestDrive "venv"
        $python = (Get-Command python3.14 -ErrorAction SilentlyContinue) ?? (Get-Command python3)
        & $python.Source -m venv $venv
        $script:VenvPython = Join-Path $venv "bin/python"
        & $script:VenvPython -m pip install --quiet --disable-pip-version-check -r (Join-Path $script:Py "requirements.txt") 2>&1 | Out-Null
        $LASTEXITCODE | Should -Be 0 -Because "the pinned requirements install"

        function Invoke-Harness {
            param([string]$Scenario)
            $out = & $script:VenvPython $script:Harness $Scenario $script:Py 2>$null
            $LASTEXITCODE | Should -Be 0 -Because "the $Scenario harness run exits cleanly"
            ($out | Select-Object -Last 1) | ConvertFrom-Json
        }
    }

    It "pins every requirement to one exact version" {
        $reqs = Get-Content (Join-Path $script:Py "requirements.txt") | Where-Object { $_ -and $_ -notmatch '^\s*#' }
        $reqs | Should -Not -BeNullOrEmpty
        foreach ($r in $reqs) { $r | Should -Match '^[A-Za-z0-9_.-]+==[0-9][0-9A-Za-z.]*$' }
        ($reqs -join "`n") | Should -Match '(?m)^azure-monitor-opentelemetry=='
        ($reqs -join "`n") | Should -Match '(?m)^azure-identity=='
    }

    It "main.py configures telemetry before it imports anything else" {
        $code = Get-Content (Join-Path $script:Py "main.py") | Where-Object { $_ -and $_ -notmatch '^\s*#' }
        $code[0] | Should -Be "import telemetry"
        $code[1] | Should -Be "telemetry.configure()"
    }

    It "runs with telemetry off when no connection string is set" {
        $r = Invoke-Harness "off"
        $r.configured | Should -BeFalse
        $r.sdkProviders | Should -Be @($false, $false, $false) -Because "no OpenTelemetry SDK is installed"
        $r.health[0] | Should -Be 200
        $r.hello[0] | Should -Be 200
        $r.paths | Should -BeNullOrEmpty
    }

    It "sends requests, logs and metrics with an Entra token, as the Container App's name" {
        $r = Invoke-Harness "on"
        $r.frameworkLoadedBefore | Should -BeFalse
        $r.sdkProviders | Should -Be @($true, $true, $true)
        $r.health[0] | Should -Be 200
        $r.hello[0] | Should -Be 200
        $r.hello[1].message | Should -Be "Hello from hello-harness"
        $r.requests | Should -Be @("GET /") -Because "the FastAPI request is traced and /health is excluded"
        $r.messages | Should -Contain "hello requested"
        $r.types | Should -Contain "MetricData"
        $r.roles | Should -Be @("hello-harness") -Because "cloud_RoleName is the Container App's name"
        $r.auth | Should -Be @("Bearer pike-harness-token") -Because "local auth is off: every upload carries the Entra token"
        $r.scopes | Should -Be @("https://monitor.azure.com//.default")
        $r.warnings | Should -BeNullOrEmpty
    }

    It "warns when the web framework was imported before configure()" {
        $r = Invoke-Harness "late"
        $r.configured | Should -BeTrue
        $r.warnings | Should -Match "fastapi imported before telemetry.configure\(\): the Distro can.t instrument it"
    }
}

# The template's end-to-end hello world (AGENTS.md §4): the real image,
# built from python/, serving with and without a connection string. With
# one, the token request fails (there's no managed identity here) and the
# app must keep serving. Skipped where Docker isn't available.
Describe "python template: container end to end (A8)" -Skip:(-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    BeforeAll {
        $script:Image = "pike-containerize-python-test:$([guid]::NewGuid().ToString('n').Substring(0, 8))"
        & docker build --quiet --tag $script:Image (Join-Path $script:Here "python") | Out-Null
        $LASTEXITCODE | Should -Be 0 -Because "the template image builds"

        function Start-Hello {
            param([string[]]$EnvVars)
            $dockerArgs = @("run", "--detach", "--rm", "--publish", "127.0.0.1::8080")
            foreach ($e in $EnvVars) { $dockerArgs += @("--env", $e) }
            $id = (& docker @dockerArgs $script:Image).Trim()
            $port = ((& docker port $id 8080) | Select-Object -First 1).Split(":")[-1]
            $deadline = (Get-Date).AddSeconds(60)
            while ((Get-Date) -lt $deadline) {
                try { Invoke-RestMethod "http://127.0.0.1:$port/health" -TimeoutSec 2 | Out-Null; break } catch { Start-Sleep -Milliseconds 500 }
            }
            [PSCustomObject]@{ Id = $id; Url = "http://127.0.0.1:$port" }
        }
    }

    AfterAll {
        & docker image rm --force $script:Image *> $null
    }

    It "serves /health and / as UID 1000 with telemetry <Name>" -ForEach @(
        @{ Name = "off"; EnvVars = @(); Expect = "Hello from python-service"; Log = "telemetry is off" }
        @{ Name = "on"; Expect = "Hello from hello-e2e"; Log = "Telemetry on: sending to Application Insights as hello-e2e"
           EnvVars = @("CONTAINER_APP_NAME=hello-e2e",
                       "APPLICATIONINSIGHTS_CONNECTION_STRING=InstrumentationKey=00000000-0000-0000-0000-000000000000;IngestionEndpoint=https://127.0.0.1:9/;LiveEndpoint=https://127.0.0.1:9/",
                       "APPLICATIONINSIGHTS_STATSBEAT_DISABLED_ALL=true", "APPLICATIONINSIGHTS_CONTROLPLANE_DISABLED=true") }
    ) {
        $c = Start-Hello -EnvVars $EnvVars
        try {
            (Invoke-RestMethod "$($c.Url)/health").status | Should -Be "ok"
            (Invoke-RestMethod "$($c.Url)/").message | Should -Be $Expect
            (& docker exec $c.Id id -u).Trim() | Should -Be "1000"
            ((& docker logs $c.Id 2>&1) -join "`n") | Should -Match ([regex]::Escape($Log))
        } finally {
            & docker rm --force $c.Id *> $null
        }
    }

    # v2.2.0: what build-deploy's Trivy gate failed on before (2026-11-14):
    # zlib1g from before Debian's security update, and pip's vendored
    # packages. The Debian revision is checked loosely (any +debNNuN
    # security update), so a later update doesn't break this test.
    It "runs with Debian's security updates and without pip" {
        (& docker run --rm --entrypoint dpkg-query $script:Image -W -f '${Version}' zlib1g) | Should -Match '\+deb\d+u\d+$'
        $pip = (& docker run --rm --entrypoint python3 $script:Image -m pip --version 2>&1) -join "`n"
        $LASTEXITCODE | Should -Not -Be 0
        $pip | Should -Match "No module named pip"
    }
}

# The new-service api-service-python and worker-python templates: the
# Python starters for Tier 1 apps. Static checks, then each template's own
# pytest tests in a venv of its requirements-dev.txt (needs PyPI). Their
# images run end to end in "dotnet, node and python templates: container
# end to end" below.
Describe "new-service Python templates: telemetry bootstrap and tests (A8)" {
    BeforeAll {
        $script:NewService = Join-Path $script:Repo "golden-paths/new-service/templates"
    }

    It "<_> pins every requirement to one exact version, runtime and dev apart" -ForEach @("api-service-python", "worker-python") {
        $dir = Join-Path $script:NewService $_
        $reqs = Get-Content (Join-Path $dir "requirements.txt") | Where-Object { $_ -and $_ -notmatch '^\s*#' }
        foreach ($r in $reqs) { $r | Should -Match '^[A-Za-z0-9_.-]+==[0-9][0-9A-Za-z.]*$' }
        ($reqs -join "`n") | Should -Match '(?m)^azure-monitor-opentelemetry=='
        ($reqs -join "`n") | Should -Match '(?m)^azure-identity=='
        ($reqs -join "`n") | Should -Not -Match '(?m)^pytest==' -Because "the image installs requirements.txt only"
        $dev = @(Get-Content (Join-Path $dir "requirements-dev.txt") | Where-Object { $_ -and $_ -notmatch '^\s*#' })
        $dev[0] | Should -Be "-r requirements.txt"
        foreach ($r in $dev[1..($dev.Count - 1)]) { $r | Should -Match '^[A-Za-z0-9_.-]+==[0-9][0-9A-Za-z.]*$' }
        ($dev -join "`n") | Should -Match '(?m)^pytest=='
    }

    It "<_> uses containerize-service python's Distro, identity and web framework versions" -ForEach @("api-service-python", "worker-python") {
        $ref = @{}
        Get-Content (Join-Path $script:Here "python/requirements.txt") | Where-Object { $_ -match '^([A-Za-z0-9_.-]+)==(.+)$' } | ForEach-Object { $ref[$Matches[1]] = $Matches[2] }
        Get-Content (Join-Path $script:NewService "$_/requirements.txt") | Where-Object { $_ -match '^([A-Za-z0-9_.-]+)==(.+)$' } | ForEach-Object {
            if ($ref.ContainsKey($Matches[1])) { $Matches[2] | Should -Be $ref[$Matches[1]] -Because "$($Matches[1])" }
        }
    }

    It "the two ship the same telemetry.py, with shutdown(), and the same db/ files" {
        $api = Join-Path $script:NewService "api-service-python"
        $worker = Join-Path $script:NewService "worker-python"
        Get-Content -Raw (Join-Path $worker "src/telemetry.py") | Should -BeExactly (Get-Content -Raw (Join-Path $api "src/telemetry.py"))
        Get-Content -Raw (Join-Path $api "src/telemetry.py") | Should -Match '(?m)^def shutdown\('
        foreach ($f in "Dockerfile", "migrate.sh", "README.md") {
            (Get-FileHash (Join-Path $worker "db/$f")).Hash | Should -Be (Get-FileHash (Join-Path $api "db/$f")).Hash -Because "db/$f"
        }
    }

    It "<_> configures telemetry before it imports anything else, and flushes it on shutdown" -ForEach @("api-service-python", "worker-python") {
        $main = Join-Path $script:NewService "$_/src/main.py"
        $code = Get-Content $main | Where-Object { $_ -and $_ -notmatch '^\s*#' }
        $code[0] | Should -Be "import telemetry"
        $code[1] | Should -Be "telemetry.configure()"
        Get-Content -Raw $main | Should -Match 'telemetry\.shutdown\(\)'
        Get-Content -Raw $main | Should -Match 'signal\.SIGTERM'
    }

    It "the image copies only src/ and requirements.txt, runs as UID 1000, and api-service-python exposes 8080" {
        foreach ($t in "api-service-python", "worker-python") {
            $docker = Get-Content -Raw (Join-Path $script:NewService "$t/Dockerfile")
            @([regex]::Matches($docker, '(?m)^COPY (?!--from)(.+)$') | ForEach-Object { $_.Groups[1].Value }) | Should -Be @("requirements.txt .", "src/ .") -Because $t
            $docker | Should -Match '(?m)^USER 1000:1000$'
            $docker | Should -Match '(?m)^ENTRYPOINT \["python3", "main\.py"\]$'
        }
        Get-Content -Raw (Join-Path $script:NewService "api-service-python/Dockerfile") | Should -Match '(?m)^EXPOSE 8080$'
        Get-Content -Raw (Join-Path $script:NewService "worker-python/Dockerfile") | Should -Not -Match '(?m)^EXPOSE '
    }

    It "<_>'s own pytest tests pass" -ForEach @("api-service-python", "worker-python") {
        $dir = Join-Path $script:NewService $_
        $venv = Join-Path $TestDrive "venv-$_"
        $python = (Get-Command python3.14 -ErrorAction SilentlyContinue) ?? (Get-Command python3)
        & $python.Source -m venv $venv
        $venvPython = Join-Path $venv "bin/python"
        & $venvPython -m pip install --quiet --disable-pip-version-check -r (Join-Path $dir "requirements-dev.txt") 2>&1 | Out-Null
        $LASTEXITCODE | Should -Be 0 -Because "the pinned dev requirements install"
        Push-Location $dir
        try {
            $out = & $venvPython -m pytest -q -p no:cacheprovider -W error 2>&1
            $code = $LASTEXITCODE
        } finally {
            Pop-Location
            Get-ChildItem $dir -Recurse -Directory -Filter "__pycache__" | Remove-Item -Recurse -Force
        }
        $code | Should -Be 0 -Because ($out -join "`n")
        if ($_ -eq "worker-python") {
            # The one tracer: the opentelemetry-api the worker pins is the one the Distro installs.
            $pinned = (Get-Content (Join-Path $dir "requirements.txt") | Where-Object { $_ -match '^opentelemetry-api==(.+)$' } | ForEach-Object { $Matches[1] })
            (& $venvPython -c "import importlib.metadata as m; print(m.version('opentelemetry-sdk'))") | Should -Be $pinned
        }
    }
}

# Plan item A8 for the other stacks: the dotnet and node starter apps and
# the new-service api-service and worker templates (Node, the same
# telemetry.js). Static checks first; the container runs follow.
Describe "dotnet and node templates: telemetry bootstrap (A8)" {
    BeforeAll {
        $script:NewService = Join-Path $script:Repo "golden-paths/new-service/templates"
        function Get-NodeDir([string]$Name) {
            if ($Name -eq "node") { Join-Path $script:Here "node" } else { Join-Path $script:NewService $Name }
        }
    }

    It "dotnet pins its package references to one exact version" {
        [xml]$proj = Get-Content -Raw (Join-Path $script:Here "dotnet/YourApp.csproj")
        $refs = @($proj.Project.ItemGroup.PackageReference | Where-Object { $_ })
        @($refs.Include | Sort-Object) | Should -Be @("Azure.Identity", "Azure.Monitor.OpenTelemetry.AspNetCore")
        foreach ($r in $refs) { $r.Version | Should -Match '^\[\d+\.\d+\.\d+\]$' -Because "$($r.Include) is pinned exactly" }
    }

    It "<_> pins every dependency exactly, with a lockfile that matches" -ForEach @("node", "api-service", "worker") {
        $dir = Get-NodeDir $_
        $pkg = Get-Content -Raw (Join-Path $dir "package.json") | ConvertFrom-Json -AsHashtable
        $pkg.dependencies.Keys | Should -Contain "@azure/monitor-opentelemetry"
        $pkg.dependencies.Keys | Should -Contain "@azure/identity"
        $lock = Get-Content -Raw (Join-Path $dir "package-lock.json") | ConvertFrom-Json -AsHashtable
        foreach ($name in $pkg.dependencies.Keys) {
            $pkg.dependencies[$name] | Should -Match '^\d+\.\d+\.\d+$' -Because "$name is pinned exactly"
            $lock.packages[""].dependencies[$name] | Should -Be $pkg.dependencies[$name] -Because "the lockfile is current"
            $lock.packages["node_modules/$name"].version | Should -Be $pkg.dependencies[$name]
        }
        $lock.name | Should -Be $pkg.name
    }

    It "the three Node templates ship the same telemetry.js and Distro versions" {
        $ref = Get-Content -Raw (Join-Path $script:Here "node/src/telemetry.js")
        $refDeps = (Get-Content -Raw (Join-Path $script:Here "node/package.json") | ConvertFrom-Json -AsHashtable).dependencies
        foreach ($t in "api-service", "worker") {
            Get-Content -Raw (Join-Path $script:NewService "$t/src/telemetry.js") | Should -BeExactly $ref -Because "$t's copy is identical"
            $deps = (Get-Content -Raw (Join-Path $script:NewService "$t/package.json") | ConvertFrom-Json -AsHashtable).dependencies
            foreach ($name in $refDeps.Keys) { $deps[$name] | Should -Be $refDeps[$name] -Because "$t's $name" }
        }
    }

    It "worker's @opentelemetry/api is the one the Distro uses, so they share one tracer" {
        $lock = Get-Content -Raw (Join-Path $script:NewService "worker/package-lock.json") | ConvertFrom-Json -AsHashtable
        @($lock.packages.Keys | Where-Object { $_ -like "*node_modules/@opentelemetry/api" }) | Should -Be @("node_modules/@opentelemetry/api")
    }

    It "<_> configures telemetry before it requires anything else, and flushes it on SIGTERM" -ForEach @("node", "api-service", "worker") {
        $index = Join-Path (Get-NodeDir $_) "src/index.js"
        $code = Get-Content $index | Where-Object { $_ -and $_ -notmatch '^\s*//' }
        $code[0] | Should -Be 'const telemetry = require("./telemetry");'
        $code[1] | Should -Be "telemetry.configure();"
        Get-Content -Raw $index | Should -Match 'process\.once\("SIGTERM"[\s\S]*telemetry\.shutdown\(\)'
    }

    It "dotnet configures telemetry before it builds the app" {
        $program = Get-Content -Raw (Join-Path $script:Here "dotnet/Program.cs")
        $program.IndexOf("builder.AddPikeTelemetry()") | Should -BeGreaterThan 0
        $program.IndexOf("builder.AddPikeTelemetry()") | Should -BeLessThan $program.IndexOf("builder.Build()")
    }
}

# The real images, run with container-telemetry-harness.py: telemetry off,
# and on against local stand-ins for App Insights ingestion and Container
# Apps' managed identity endpoint. Skipped where Docker isn't available.
Describe "dotnet, node and python templates: container end to end (A8)" -Skip:(-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    BeforeAll {
        $script:Harness = Join-Path $script:Here "container-telemetry-harness.py"
        $tag = [guid]::NewGuid().ToString('n').Substring(0, 8)
        $templates = [ordered]@{
            "dotnet"      = Join-Path $script:Here "dotnet"
            "node"        = Join-Path $script:Here "node"
            "api-service" = Join-Path $script:Repo "golden-paths/new-service/templates/api-service"
            "worker"      = Join-Path $script:Repo "golden-paths/new-service/templates/worker"
            "api-service-python" = Join-Path $script:Repo "golden-paths/new-service/templates/api-service-python"
            "worker-python"      = Join-Path $script:Repo "golden-paths/new-service/templates/worker-python"
        }
        $script:Images = @{}
        foreach ($name in $templates.Keys) {
            $context = $templates[$name]
            if ($env:PIKE_BUILD_CA_CERT) {
                # Local runs behind a TLS-inspecting proxy only: a copy of the
                # template whose stages trust the proxy's root for npm (every
                # stage) and NuGet (the .NET SDK stage; SSL_CERT_FILE replaces
                # the trust store, so not where tdnf needs the system one).
                $copy = Join-Path $TestDrive "ctx-$name"
                Copy-Item -Recurse $context $copy
                Copy-Item $env:PIKE_BUILD_CA_CERT (Join-Path $copy ".build-ca.pem")
                Get-Content (Join-Path $context "Dockerfile") | ForEach-Object {
                    $_
                    if ($_ -match '^FROM ') { "COPY .build-ca.pem /tmp/build-ca.pem"; "ENV NODE_EXTRA_CA_CERTS=/tmp/build-ca.pem" }
                    if ($_ -match '^FROM .*/dotnet/sdk:') { "ENV SSL_CERT_FILE=/tmp/build-ca.pem" }
                    if ($_ -match '^FROM .*/python:') { "ENV PIP_CERT=/tmp/build-ca.pem" }
                } | Set-Content (Join-Path $copy "Dockerfile")
                $context = $copy
            }
            $image = "pike-containerize-$($name)-test:$tag"
            & docker build --quiet --tag $image $context | Out-Null
            $LASTEXITCODE | Should -Be 0 -Because "the $name template image builds"
            $script:Images[$name] = $image
        }

        function Invoke-ContainerHarness {
            param([string]$Name, [string]$Scenario, [string]$Kind, [string]$Stack, [string]$Ratio = "1.0")
            $out = & python3 $script:Harness $script:Images[$Name] $Scenario $Kind $Stack $Ratio 2>$null
            $LASTEXITCODE | Should -Be 0 -Because "the $Name $Scenario harness run exits cleanly"
            ($out | Select-Object -Last 1) | ConvertFrom-Json
        }
    }

    AfterAll {
        foreach ($image in $script:Images.Values) { & docker image rm --force $image *> $null }
    }

    It "<Name> runs as <User> with telemetry off and sends nothing" -ForEach @(
        @{ Name = "dotnet"; Kind = "http"; Stack = "dotnet"; User = "1654"; Hello = "Hello from hello-harness" }
        @{ Name = "node"; Kind = "http"; Stack = "node"; User = "1000:1000"; Hello = "Hello from hello-harness" }
        @{ Name = "api-service"; Kind = "http"; Stack = "node"; User = "1000:1000"; Hello = "Hello from __APP_NAME__" }
        @{ Name = "worker"; Kind = "worker"; Stack = "node"; User = "1000:1000"; Hello = $null }
        @{ Name = "api-service-python"; Kind = "http"; Stack = "python"; User = "1000:1000"; Hello = "Hello from __APP_NAME__" }
        @{ Name = "worker-python"; Kind = "worker"; Stack = "python"; User = "1000:1000"; Hello = $null }
    ) {
        $r = Invoke-ContainerHarness $Name "off" $Kind $Stack
        $r.ready | Should -BeTrue
        $r.user | Should -Be $User
        if ($Kind -eq "http") {
            $r.health[0] | Should -Be 200
            $r.hello[0] | Should -Be 200
            $r.hello[1].message | Should -Be $Hello
        }
        $r.exitCode | Should -Be 0 -Because "SIGTERM stops it cleanly"
        $r.paths | Should -BeNullOrEmpty
        $r.tokens | Should -BeNullOrEmpty
        ($r.logs -join "`n") | Should -Match "telemetry is off"
    }

    It "<Name> sends <Request> with an Entra token for AZURE_CLIENT_ID, as the Container App's name" -ForEach @(
        @{ Name = "dotnet"; Kind = "http"; Stack = "dotnet"; Request = "GET /"; Message = "hello requested" }
        @{ Name = "node"; Kind = "http"; Stack = "node"; Request = "GET"; Message = "hello requested" }
        @{ Name = "api-service"; Kind = "http"; Stack = "node"; Request = "GET"; Message = "__APP_NAME__ listening on port 8080" }
        @{ Name = "worker"; Kind = "worker"; Stack = "node"; Request = "heartbeat"; Message = "__APP_NAME__ heartbeat:" }
        @{ Name = "api-service-python"; Kind = "http"; Stack = "python"; Request = "GET /"; Message = "hello requested" }
        @{ Name = "worker-python"; Kind = "worker"; Stack = "python"; Request = "heartbeat"; Message = "__APP_NAME__ heartbeat:" }
    ) {
        $r = Invoke-ContainerHarness $Name "on" $Kind $Stack
        $r.ready | Should -BeTrue
        $r.exitCode | Should -Be 0 -Because "SIGTERM flushes telemetry and exits cleanly"
        $r.requests | Should -Be @($Request) -Because "the request is traced and /health is excluded"
        if ($Kind -eq "http") { $r.requestUrls | Should -Be @("/") }
        $r.types | Should -Contain "MetricData"
        $r.types | Should -Contain "MessageData"
        ($r.messages -join "`n") | Should -Match ([regex]::Escape($Message)) -Because "logs reach App Insights"
        ($r.messages -join "`n") | Should -Match "Telemetry on: sending to Application Insights as hello-harness"
        $r.roles | Should -Be @("hello-harness") -Because "cloud_RoleName is the Container App's name"
        $r.auth | Should -Be @("Bearer pike-harness-token") -Because "local auth is off: every upload carries the Entra token"
        $r.tokenClientIds | Should -Be @("11111111-2222-3333-4444-555555555555") -Because "DefaultAzureCredential asks for the identity in AZURE_CLIENT_ID"
        foreach ($t in $r.tokens) {
            $t.resource | Should -Match '^https://monitor\.azure\.com/?$'
            $t.header | Should -BeTrue -Because "the request carries Container Apps' X-IDENTITY-HEADER"
        }
    }

    It "<_> runs with Debian's security updates and without pip" -ForEach @("api-service-python", "worker-python") {
        (& docker run --rm --entrypoint dpkg-query $script:Images[$_] -W -f '${Version}' zlib1g) | Should -Match '\+deb\d+u\d+$'
        $pip = (& docker run --rm --entrypoint python3 $script:Images[$_] -m pip --version 2>&1) -join "`n"
        $LASTEXITCODE | Should -Not -Be 0
        $pip | Should -Match "No module named pip"
    }

    # The .NET Distro 1.6.0 reads neither OTEL_TRACES_SAMPLER variable, so
    # Telemetry.cs applies them: the prod config-file's 25% depends on it.
    It "dotnet applies OTEL_TRACES_SAMPLER itself: a ratio of 0 sends no requests" {
        $r = Invoke-ContainerHarness "dotnet" "on" "http" "dotnet" "0.0"
        $r.hello[0] | Should -Be 200
        $r.requests | Should -BeNullOrEmpty
        $r.types | Should -Contain "MetricData" -Because "only traces are sampled"
    }
}
