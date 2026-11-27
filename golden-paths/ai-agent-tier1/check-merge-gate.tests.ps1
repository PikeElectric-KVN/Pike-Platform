#Requires -Modules Pester

<#
.SYNOPSIS
Tests for golden-paths/ai-agent-tier1/check-merge-gate.sh, run against a stub
`gh` on PATH that serves PR metadata and file contents from TestDrive. No
GitHub access needed.

.DESCRIPTION
Focuses on the ADR-0007 behaviour: a deployment unit's main.bicepparam is
classified against its unit.json stage, which the gate has to fetch even
though the PR didn't change it. Also pins the existing all-or-nothing rules
(a Tier 1 branch plus the marker is required; any prod or unconfirmable file
refuses the whole PR).

Run: Invoke-Pester golden-paths/ai-agent-tier1/check-merge-gate.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Gate = Join-Path $PSScriptRoot "check-merge-gate.sh"
    $script:Marker = "Opened automatically by the Tier 1 (diagnose & propose) AI agent"

    # Stub gh: `pr view` returns $STUB_PR_JSON; `api repos/<repo>/contents/<path>?ref=...`
    # prints the base64 of $STUB_FILES/<path>, or fails if it doesn't exist.
    $script:BinDir = Join-Path $TestDrive "bin"
    New-Item -ItemType Directory -Path $script:BinDir | Out-Null
    Set-Content -Path (Join-Path $script:BinDir "gh") -Value @'
#!/usr/bin/env bash
if [ "$1" = "pr" ] && [ "$2" = "view" ]; then cat "$STUB_PR_JSON"; exit 0; fi
if [ "$1" = "api" ]; then
  path="${2#repos/*/*/contents/}"; path="${path%%\?*}"
  [ -f "$STUB_FILES/$path" ] || exit 1
  base64 < "$STUB_FILES/$path" | tr -d '\n'; echo
  exit 0
fi
echo "stub gh: unexpected call: $*" >&2; exit 1
'@
    & chmod +x (Join-Path $script:BinDir "gh")

    function Invoke-Gate {
        param([hashtable]$Files, [string[]]$Changed, [string]$Branch = "tier1-agent/fix-1", [string]$Body = $script:Marker)
        $root = Join-Path $TestDrive ([guid]::NewGuid().ToString())
        foreach ($k in $Files.Keys) {
            $p = Join-Path $root $k
            New-Item -ItemType Directory -Path (Split-Path $p) -Force | Out-Null
            Set-Content -Path $p -Value $Files[$k]
        }
        $pr = Join-Path $TestDrive "pr-$([guid]::NewGuid()).json"
        @{ headRefName = $Branch; body = $Body; files = @($Changed | ForEach-Object { @{ path = $_ } }) } | ConvertTo-Json -Depth 4 | Set-Content $pr
        $env:STUB_PR_JSON = $pr; $env:STUB_FILES = $root
        $oldPath = $env:PATH; $env:PATH = "$($script:BinDir):$oldPath"
        try { $out = & bash $script:Gate --repo o/r --pr 1 2>$null; $code = $LASTEXITCODE }
        finally { $env:PATH = $oldPath; Remove-Item Env:STUB_PR_JSON, Env:STUB_FILES -ErrorAction SilentlyContinue }
        return [PSCustomObject]@{ ExitCode = $code; Result = (($out -join "`n") | ConvertFrom-Json) }
    }

    $script:DevUnit = @{
        "workloads/demo/nonprod/rg-demo-dev/main.bicepparam" = "param environment = 'dev'"
        "workloads/demo/nonprod/rg-demo-dev/unit.json" = '{"name": "demo-dev", "stage": "nonprod"}'
    }
}

Describe "check-merge-gate.sh" {
    It "fetches the unchanged sibling unit.json and allows a confirmed nonprod unit change" {
        $run = Invoke-Gate -Files $script:DevUnit -Changed @("workloads/demo/nonprod/rg-demo-dev/main.bicepparam")
        $run.ExitCode | Should -Be 0
        $run.Result.mergeable | Should -Be $true
        $run.Result.checks[0].environment | Should -Be "dev"
    }

    It "refuses when the sibling unit.json can't be fetched" {
        $files = @{ "workloads/demo/nonprod/rg-demo-dev/main.bicepparam" = "param environment = 'dev'" }
        $run = Invoke-Gate -Files $files -Changed @("workloads/demo/nonprod/rg-demo-dev/main.bicepparam")
        $run.Result.mergeable | Should -Be $false
        $run.Result.checks[0].reason | Should -Match "unit.json"
    }

    It "refuses a prod unit even though the PR only touched its param file" {
        $files = @{
            "workloads/demo/prod/rg-demo-app/main.bicepparam" = "param environment = 'prod'"
            "workloads/demo/prod/rg-demo-app/unit.json" = '{"name": "demo-app", "stage": "prod"}'
        }
        $run = Invoke-Gate -Files $files -Changed @("workloads/demo/prod/rg-demo-app/main.bicepparam")
        $run.Result.mergeable | Should -Be $false
        $run.Result.reason | Should -Match "targets production"
    }

    It "refuses when the PR also changes the unit's manifest" {
        $run = Invoke-Gate -Files $script:DevUnit -Changed @("workloads/demo/nonprod/rg-demo-dev/main.bicepparam", "workloads/demo/nonprod/rg-demo-dev/unit.json")
        $run.Result.mergeable | Should -Be $false
        $run.Result.checks[1].reason | Should -Match "manifest"
    }

    It "still requires the Tier 1 branch and attribution marker" {
        (Invoke-Gate -Files $script:DevUnit -Changed @("workloads/demo/nonprod/rg-demo-dev/main.bicepparam") -Branch "feature/x").Result.mergeable | Should -Be $false
        (Invoke-Gate -Files $script:DevUnit -Changed @("workloads/demo/nonprod/rg-demo-dev/main.bicepparam") -Body "no marker").Result.mergeable | Should -Be $false
    }
}
