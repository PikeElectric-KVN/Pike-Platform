#Requires -Modules Pester

<#
.SYNOPSIS
Tests for ci/units/request-from-dispatch.sh and the wiring of
.github/workflows/workload-request-pr.yml (G8, the requests GitHub App). No
Azure or GitHub access needed.

Run: Invoke-Pester ci/units/request-from-dispatch.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $script:Script = Join-Path $PSScriptRoot "request-from-dispatch.sh"

    function New-Root {
        $root = Join-Path $TestDrive ([guid]::NewGuid().ToString())
        New-Item -ItemType Directory -Path (Join-Path $root "domains") -Force | Out-Null
        '{"domain":"field-services"}' | Set-Content (Join-Path $root "domains/field-services.json")
        return $root
    }

    function New-Request {
        param([hashtable]$Extra = @{})
        $r = [ordered]@{
            workload = "crewboard"; applicationName = "Crew Board"; owner = "field-services-team"
            costCenter = "CC-FIELDSERVICES"; environments = @("dev"); githubRepo = "crewboard"
            secretsOfficers = @(@{ name = "Field Services Developers" })
        }
        foreach ($k in $Extra.Keys) { $r[$k] = $Extra[$k] }
        return ($r | ConvertTo-Json -Depth 5 -Compress)
    }

    function Invoke-Dispatch {
        param([string]$Root, [hashtable]$Env = @{}, [string[]]$More = @())
        $vars = @{
            DOMAIN = "field-services"; WORKLOAD = "crewboard"; REQUEST = (New-Request)
            REQUESTED_BY = "pat.doe@pike.com"; REQUEST_ID = "REQ-1234"
        }
        foreach ($k in $Env.Keys) { $vars[$k] = $Env[$k] }
        $saved = @{}
        foreach ($k in $vars.Keys) { $saved[$k] = [Environment]::GetEnvironmentVariable($k); [Environment]::SetEnvironmentVariable($k, $vars[$k]) }
        try {
            $out = & bash $script:Script --root $Root @More 2>&1
            $code = $LASTEXITCODE
        } finally {
            foreach ($k in $saved.Keys) { [Environment]::SetEnvironmentVariable($k, $saved[$k]) }
        }
        $text = ($out | ForEach-Object { "$_" }) -join "`n"
        $json = try { $text | ConvertFrom-Json } catch { $null }
        return [PSCustomObject]@{ ExitCode = $code; Text = $text; Json = $json }
    }
}

Describe "request-from-dispatch.sh" {
    It "writes a new request and reports its branch and requester" {
        $root = New-Root
        $r = Invoke-Dispatch $root
        $r.ExitCode | Should -Be 0
        $r.Json.path | Should -Be "workload-requests/field-services/crewboard.json"
        $r.Json.branch | Should -Be "request/field-services/crewboard"
        $r.Json.githubRepo | Should -Be "crewboard"
        $r.Json.requestedBy | Should -Be "pat.doe@pike.com"
        $r.Json.requestId | Should -Be "REQ-1234"
        (Get-Content -Raw (Join-Path $root $r.Json.path) | ConvertFrom-Json).workload | Should -Be "crewboard"
    }

    It "writes nothing with --dry-run" {
        $root = New-Root
        (Invoke-Dispatch $root -More "--dry-run").ExitCode | Should -Be 0
        Test-Path (Join-Path $root "workload-requests") | Should -BeFalse
    }

    It "refuses <Case>" -ForEach @(
        @{ Case = "an unknown domain"; Env = @{ DOMAIN = "payroll" }; Msg = "No domain topology" }
        @{ Case = "a path in the domain"; Env = @{ DOMAIN = "../domains/field-services" }; Msg = "isn't a domain name" }
        @{ Case = "a workload outside the schema pattern"; Env = @{ WORKLOAD = "Crew_Board" }; Msg = "workload pattern" }
        @{ Case = "a workload that isn't the request's"; Env = @{ WORKLOAD = "other" }; Msg = "doesn't match workload" }
        @{ Case = "a request that isn't an object"; Env = @{ REQUEST = "[1]" }; Msg = "isn't a JSON object" }
        @{ Case = "a missing requester"; Env = @{ REQUESTED_BY = "" }; Msg = "requestedBy" }
        @{ Case = "a requester that isn't a sign-in"; Env = @{ REQUESTED_BY = "pat; rm -rf /" }; Msg = "requestedBy" }
        @{ Case = "a bad request ID"; Env = @{ REQUEST_ID = "a b" }; Msg = "requestId" }
    ) {
        $r = Invoke-Dispatch (New-Root) -Env $Env
        $r.ExitCode | Should -Be 1
        $r.Text | Should -Match ([regex]::Escape($Msg))
    }

    It "refuses a supplied githubRepoId: IDs are resolved, never supplied" {
        $r = Invoke-Dispatch (New-Root) -Env @{ REQUEST = (New-Request @{ githubRepoId = "1" }) }
        $r.ExitCode | Should -Be 1
        $r.Text | Should -Match "sets githubRepoId"
    }

    It "refuses a supplied developers objectId" {
        $req = New-Request @{ developers = @{ name = "x"; objectId = "00000000-0000-0000-0000-000000000000" } }
        $r = Invoke-Dispatch (New-Root) -Env @{ REQUEST = $req }
        $r.ExitCode | Should -Be 1
        $r.Text | Should -Match "sets a developers objectId"
    }

    It "takes a developers group by name: the workflow resolves it" {
        $r = Invoke-Dispatch (New-Root) -Env @{ REQUEST = (New-Request @{ developers = @{ name = "Crewboard Developers" } }) } -More "--dry-run"
        $r.ExitCode | Should -Be 0
    }

    It "refuses a supplied secretsOfficers objectId" {
        $req = New-Request @{ secretsOfficers = @(@{ name = "x"; objectId = "00000000-0000-0000-0000-000000000000" }) }
        $r = Invoke-Dispatch (New-Root) -Env @{ REQUEST = $req }
        $r.ExitCode | Should -Be 1
        $r.Text | Should -Match "objectId"
    }

    It "refuses a request that already exists, and leaves it alone" {
        $root = New-Root
        New-Item -ItemType Directory -Path (Join-Path $root "workload-requests/field-services") -Force | Out-Null
        '{"workload":"crewboard","keep":true}' | Set-Content (Join-Path $root "workload-requests/field-services/crewboard.json")
        $r = Invoke-Dispatch $root
        $r.ExitCode | Should -Be 1
        $r.Text | Should -Match "already exists"
        (Get-Content -Raw (Join-Path $root "workload-requests/field-services/crewboard.json") | ConvertFrom-Json).keep | Should -BeTrue
    }
}

Describe "workload-request-pr.yml" {
    BeforeAll {
        $script:Workflow = Get-Content -Raw (Join-Path $script:RepoRoot ".github/workflows/workload-request-pr.yml")
        function Get-Job([string]$Name) {
            $block = [regex]::Match($script:Workflow, "(?ms)^  $([regex]::Escape($Name)):\r?\n.*?(?=^  [a-z][a-z-]*:\r?\n|\z)").Value
            ($block -split "`n" | Where-Object { $_ -notmatch '^\s*#' }) -join "`n"
        }
        $script:Check = Get-Job "check"
        $script:RepoId = Get-Job "repo-id"
        $script:OpenPr = Get-Job "open-pr"
    }

    It "runs only on the workload-request dispatch, which GitHub runs from main" {
        $script:Workflow | Should -Match "(?ms)^on:\s*\n  repository_dispatch:\s*\n    types: \[workload-request\]\s*\n\s*\npermissions:"
        $script:Workflow | Should -Not -Match "pull_request|workflow_dispatch|push:"
        $script:Check | Should -Match "if: github.ref == 'refs/heads/main'"
    }

    It "never interpolates the payload into a script, only into env" {
        foreach ($line in ($script:Workflow -split "`n" | Where-Object { $_ -match "client_payload" })) {
            $line | Should -Match "^\s+([A-Z_]+: |group: )" -Because $line
        }
    }

    It "checks the payload before any job reads a key" {
        $script:Check | Should -Not -Match "environment:|secrets\.|id-token"
        $script:Check | Should -Match "request-from-dispatch.sh --dry-run"
        $script:RepoId | Should -Match "needs: check"
        $script:OpenPr | Should -Match "needs: \[check, repo-id\]"
    }

    It "reads the app repo's ID with the provisioning App, one repo, metadata read only" {
        $script:RepoId | Should -Match "environment: platform-repos"
        $script:RepoId | Should -Match "repositories: \$\{\{ needs.check.outputs.github_repo \}\}"
        $script:RepoId | Should -Match "permission-metadata: read"
        ([regex]::Matches($script:RepoId, "permission-")).Count | Should -Be 1
        $script:RepoId | Should -Not -Match "azure/login|REQUESTS_APP"
    }

    It "opens the PR as the requests App, with a token for pike-platform only" {
        $script:OpenPr | Should -Match "environment: platform-requests"
        $script:OpenPr | Should -Match "app-id: \$\{\{ vars.REQUESTS_APP_ID \}\}"
        $script:OpenPr | Should -Match "private-key: \$\{\{ secrets.REQUESTS_APP_PRIVATE_KEY \}\}"
        $script:OpenPr | Should -Match "repositories: \$\{\{ github.event.repository.name \}\}"
        $script:OpenPr | Should -Not -Match "REPO_REQUEST_APP"
    }

    It "logs into Azure only as the Entra read identity, never a deploy, plan or onboarding one" {
        $script:OpenPr | Should -Match "client-id: \$\{\{ vars.AZURE_REQUEST_RESOLVE_CLIENT_ID \}\}"
        $script:Workflow | Should -Not -Match "AZURE_DEPLOY_CLIENT_ID|AZURE_ONBOARD_CLIENT_ID|AZURE_PLAN_CLIENT_ID|subscription-id"
    }

    It "resolves, renders and checks before it pushes, and commits only the request's output" {
        $script:OpenPr | Should -Match "(?s)--resolve.*generate-from-request.sh `"\`$path`".*--check.*git push"
        $script:OpenPr | Should -Match "Rendering changed files outside the request's output"
        $script:OpenPr | Should -Match "Requested-by: \`$by"
    }

    It "never merges, approves or enables auto-merge, and never pushes to main" {
        $script:Workflow | Should -Not -Match "gh pr merge|--auto|gh pr review|pulls/[^ ]*/merge"
        $script:OpenPr | Should -Match '"HEAD:refs/heads/\$branch"'
        $script:OpenPr | Should -Match "--base main --head `"\`$branch`""
    }
}
