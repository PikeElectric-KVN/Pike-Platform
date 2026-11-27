#Requires -Modules Pester

<#
.SYNOPSIS
Tests for new-app onboarding's repo step (O6): new-app-repo.sh's checks and
values, the guard rails in .github/workflows/repo-request.yml, and
publish-template-repos.sh's dry run. No GitHub or Azure access needed.

Run: Invoke-Pester golden-paths/github-repo-request/new-app-repo.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Repo = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $script:Script = Join-Path $PSScriptRoot "new-app-repo.sh"

    function Invoke-NewAppRepo {
        param([hashtable]$Changes = @{}, [string]$Root = "")
        $vars = @{ REPO_NAME = "crewboard"; DOMAIN = "field-services"; ARCHETYPE = "api-service"; OWNING_TEAM = "field-services-developers"
                   OWNER = "field-services-team"; COST_CENTER = "CC-FIELDSERVICES"; ORG = "PikeElectric" }
        foreach ($k in $Changes.Keys) { $vars[$k] = $Changes[$k] }
        foreach ($k in $vars.Keys) { Set-Item "Env:$k" $vars[$k] }
        try {
            $rootArgs = if ($Root) { @("--root", $Root) } else { @() }
            $err = Join-Path $TestDrive "err-$([guid]::NewGuid())"
            $out = & bash $script:Script @rootArgs 2>$err
            $code = $LASTEXITCODE
        } finally { foreach ($k in $vars.Keys) { Remove-Item "Env:$k" -ErrorAction SilentlyContinue } }
        return [PSCustomObject]@{ ExitCode = $code; Json = (($out -join "`n") | ConvertFrom-Json -ErrorAction SilentlyContinue); Err = (Get-Content $err -Raw) }
    }
}

Describe "new-app-repo.sh" {
    It "resolves the template and the dev values from the domain's topology" {
        $r = Invoke-NewAppRepo
        $r.ExitCode | Should -Be 0
        $r.Json.repository | Should -Be "PikeElectric/crewboard"
        $r.Json.template | Should -Be "PikeElectric/pike-new-service-api-service"
        $topo = Get-Content (Join-Path $script:Repo "domains/field-services.json") -Raw | ConvertFrom-Json
        $r.Json.values.ACR_LOGIN_SERVER | Should -Be "$($topo.tiers.dev.sharedAcrName).azurecr.io"
        $r.Json.values.CONTAINER_APPS_ENVIRONMENT_NAME | Should -Be $topo.tiers.dev.containerAppsEnvironmentName
        $r.Json.values.RESOURCE_GROUP | Should -Be "rg-crewboard-dev"
        $r.Json.values.ENVIRONMENT | Should -Be "dev"
    }

    It "resolves the Python templates too (Tier 1: Python or Node.js)" -ForEach @("api-service-python", "worker-python") {
        $r = Invoke-NewAppRepo -Changes @{ ARCHETYPE = $_ }
        $r.ExitCode | Should -Be 0
        $r.Json.template | Should -Be "PikeElectric/pike-new-service-$_"
    }

    It "fills every token the templates use" {
        # Case-sensitive, as substitute-tokens.py is: Python's own __main__
        # and __name__ aren't tokens.
        $tokens = Get-ChildItem (Join-Path $script:Repo "golden-paths/new-service/templates") -Recurse -File |
            Select-String -Pattern "__([A-Z][A-Z0-9_]*)__" -AllMatches -CaseSensitive | ForEach-Object { $_.Matches } | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique
        $values = (Invoke-NewAppRepo).Json.values.PSObject.Properties.Name
        foreach ($t in $tokens) { $values | Should -Contain $t }
    }

    It "refuses <Case>" -ForEach @(
        @{ Case = "a name that isn't a workload name"; Changes = @{ REPO_NAME = "Crew_Board" }; Match = "isn't a valid workload name" }
        @{ Case = "a reserved prefix"; Changes = @{ REPO_NAME = "pike-platform-x" }; Match = "reserved prefix 'pike-platform'" }
        @{ Case = "a template repo's name"; Changes = @{ REPO_NAME = "pike-new-service-x" }; Match = "reserved prefix 'pike-new-service-'" }
        @{ Case = "an unknown archetype"; Changes = @{ ARCHETYPE = "mainframe" }; Match = "Unrecognized archetype" }
        # A name no domains/<domain>.json has (mdm got its topology in #405).
        @{ Case = "a domain with no topology"; Changes = @{ DOMAIN = "no-such-domain" }; Match = "has no topology" }
        @{ Case = "a malformed team"; Changes = @{ OWNING_TEAM = "Field Services" }; Match = "isn't a GitHub team slug" }
        @{ Case = "a malformed cost center"; Changes = @{ COST_CENTER = "1234" }; Match = "Cost center" }
        @{ Case = "a missing input"; Changes = @{ OWNER = "" }; Match = "OWNER is required" }
    ) {
        $r = Invoke-NewAppRepo -Changes $Changes
        $r.ExitCode | Should -Be 1
        $r.Err | Should -Match ([regex]::Escape($Match))
    }

    It "enforces the domain's repo name prefix when it sets one, and refuses a domain without onboarding" {
        $root = Join-Path $TestDrive "root"
        New-Item -ItemType Directory -Path (Join-Path $root "domains"), (Join-Path $root "workload-requests") -Force | Out-Null
        Copy-Item (Join-Path $script:Repo "workload-requests/request.schema.json") (Join-Path $root "workload-requests/")
        $topo = Get-Content (Join-Path $script:Repo "domains/field-services.json") -Raw | ConvertFrom-Json -AsHashtable
        $topo.onboarding.repoNamePrefix = "fs-"
        $topo | ConvertTo-Json -Depth 10 | Set-Content (Join-Path $root "domains/field-services.json")
        (Invoke-NewAppRepo -Root $root).Err | Should -Match "must start with 'fs-'"
        (Invoke-NewAppRepo -Root $root -Changes @{ REPO_NAME = "fs-crewboard" }).ExitCode | Should -Be 0
        $topo.Remove("onboarding")
        $topo | ConvertTo-Json -Depth 10 | Set-Content (Join-Path $root "domains/field-services.json")
        (Invoke-NewAppRepo -Root $root).Err | Should -Match "isn't set up for new-app onboarding"
    }
}

Describe ".github/workflows/repo-request.yml" {
    BeforeAll {
        $script:Wf = Get-Content -Raw (Join-Path $script:Repo ".github/workflows/repo-request.yml")
    }

    It "is dispatch-only and runs only from main, in the main-only platform-repos environment" {
        $script:Wf | Should -Match "(?m)^on:\r?\n  workflow_dispatch:"
        $script:Wf | Should -Not -Match "(?m)^  (push|pull_request|pull_request_target|repository_dispatch):"
        $script:Wf | Should -Match "if: github.ref == 'refs/heads/main'"
        $script:Wf | Should -Match "environment: platform-repos"
    }

    It "never interpolates an input into a script" {
        foreach ($block in [regex]::Matches($script:Wf, "(?ms)^        run: \|\r?\n(.*?)(?=^      - |\z)")) {
            $block.Groups[1].Value | Should -Not -Match '\$\{\{\s*(inputs|github\.event)'
        }
        [regex]::Matches($script:Wf, "(?m)^        run: (?!\|).*$") | ForEach-Object { $_.Value | Should -Not -Match '\$\{\{' }
    }

    It "checks team membership, refuses an existing repo and creates it private" {
        $script:Wf | Should -Match 'memberships/\$ACTOR'
        $script:Wf | Should -Match 'already exists; this never takes over an existing repo'
        $script:Wf | Should -Match 'gh repo create "\$REPO" --template "\$TEMPLATE" --private'
    }

    It "never deletes or archives anything" {
        $script:Wf | Should -Not -Match "--method DELETE|-X DELETE|repo delete|repo archive"
    }
}

Describe "publish-template-repos.sh" {
    It "changes nothing without --apply and names the repos resolve-archetype.sh resolves" {
        $bin = Join-Path $TestDrive "bin"
        New-Item -ItemType Directory -Path $bin -Force | Out-Null
        $log = Join-Path $TestDrive "gh.log"
        "#!/usr/bin/env bash`necho `"`$*`" >> '$log'`nexit 1" | Set-Content (Join-Path $bin "gh")
        & chmod +x (Join-Path $bin "gh")
        $saved = $env:PATH
        try {
            $env:PATH = "${bin}:$saved"
            $out = & bash (Join-Path $script:Repo "golden-paths/new-service/publish-template-repos.sh") 2>&1
            $code = $LASTEXITCODE
        } finally { $env:PATH = $saved }
        $code | Should -Be 0
        ($out -join "`n") | Should -Match "would run: gh repo create PikeElectric/pike-new-service-api-service --private"
        ($out -join "`n") | Should -Match "would sync .*templates/worker -> PikeElectric/pike-new-service-worker"
        ($out -join "`n") | Should -Match "would sync .*templates/api-service-python -> PikeElectric/pike-new-service-api-service-python"
        ($out -join "`n") | Should -Match "would sync .*templates/worker-python -> PikeElectric/pike-new-service-worker-python"
        (Get-Content $log) | ForEach-Object { $_ | Should -Match "^api repos/" }
    }

    It "the template deploy workflows can be dispatched (the app team starts the first deploy once its variables are set)" {
        foreach ($a in "api-service", "worker", "static-frontend", "api-service-python", "worker-python") {
            Get-Content -Raw (Join-Path $script:Repo "golden-paths/new-service/templates/$a/.github/workflows/deploy.yml") | Should -Match "(?m)^  workflow_dispatch:"
        }
    }
}
