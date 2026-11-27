#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for the third-party actions our workflows call. No GitHub
access needed; runs in CI.

.DESCRIPTION
Found 2026-11-06: every run warned "Node.js 20 is deprecated", because
actions/checkout@v4, azure/login@v2 and 13 others still declared
`runs.using: node20`. GitHub forces them onto Node 24 today and will stop
running Node 20 actions outright.

$MinimumMajor is the first major of each action that runs on Node 24 (or
isn't a JavaScript action at all). These tests fail a pull request that
adds an older one, or an action nobody has checked yet: look up its
action.yml at the tag you want, then add it here.

Run: Invoke-Pester ci/github/action-runtimes.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Repo = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path

    $script:MinimumMajor = @{
        "actions/attest-build-provenance"   = 3
        "actions/cache"                     = 5
        "actions/checkout"                  = 5
        "actions/create-github-app-token"   = 3
        "actions/download-artifact"         = 7
        "actions/setup-go"                  = 6
        "actions/setup-node"                = 5
        "actions/setup-python"              = 6
        "actions/upload-artifact"           = 6
        "astral-sh/setup-uv"                = 7
        "azure/cli"                         = 3
        "azure/login"                       = 3
        "Azure/static-web-apps-deploy"      = 1   # a Docker action
        "docker/build-push-action"          = 7
        "docker/login-action"               = 4
        "dorny/paths-filter"                = 4
        "github/codeql-action/upload-sarif" = 4
    }

    # Every `uses: owner/repo[/path]@ref` in our workflows. Local actions
    # (./...) and our own reusable workflows are not third-party.
    $script:Uses = foreach ($f in Get-ChildItem (Join-Path $script:Repo ".github/workflows") -Filter *.yml) {
        foreach ($m in Select-String -Path $f.FullName -Pattern '^\s*(?:-\s*)?uses:\s*([^\s#]+)') {
            $ref = $m.Matches[0].Groups[1].Value.Trim('"', "'")
            if ($ref -like "./*" -or $ref -like "PikeElectric/*") { continue }
            $action, $version = $ref -split "@", 2
            [pscustomobject]@{ Where = "$($f.Name):$($m.LineNumber)"; Action = $action; Version = $version }
        }
    }
}

Describe "third-party actions" {
    It "finds the workflows' actions" {
        @($script:Uses).Count | Should -BeGreaterThan 50
    }

    It "only uses actions whose runtime has been checked" {
        $unknown = $script:Uses | Where-Object {
            $_.Version -notmatch '^[0-9a-f]{40}$' -and -not $script:MinimumMajor.ContainsKey($_.Action)
        } | ForEach-Object { "$($_.Where) $($_.Action)" }
        $unknown | Should -BeNullOrEmpty -Because "add each new action to `$MinimumMajor in this file"
    }

    It "uses no major that still runs on Node 20" {
        $old = $script:Uses | Where-Object { $script:MinimumMajor.ContainsKey($_.Action) } | Where-Object {
            -not ($_.Version -match '^v(\d+)') -or [int]$Matches[1] -lt $script:MinimumMajor[$_.Action]
        } | ForEach-Object { "$($_.Where) $($_.Action)@$($_.Version)" }
        $old | Should -BeNullOrEmpty
    }

    It "pins setup-uv to a full version, since it no longer publishes major tags" {
        foreach ($u in $script:Uses | Where-Object Action -eq "astral-sh/setup-uv") {
            $u.Version | Should -Match '^v\d+\.\d+\.\d+$' -Because $u.Where
        }
    }
}
