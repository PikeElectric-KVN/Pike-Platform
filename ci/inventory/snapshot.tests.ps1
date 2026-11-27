#Requires -Modules Pester

<#
.SYNOPSIS
Tests for ci/inventory/snapshot.sh (ADR-0007 Phase 4a): the read-only
Resource Graph inventory snapshot.

.DESCRIPTION
No Azure access needed. A stub `az` serves the paged responses in ./fixtures
and logs every call. Beyond correctness (paging, normalization, the
per-subscription split), these pin two safety properties:
  - data minimization: the queries project exactly the allowlisted columns,
    never raw `properties`, and never role assignments;
  - fail closed: any query error leaves the previous snapshot untouched,
    never a partial one.

Run: Invoke-Pester ci/inventory/snapshot.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Snapshot = Join-Path $PSScriptRoot "snapshot.sh"
    $script:Fixtures = Join-Path $PSScriptRoot "fixtures"
    $script:S1 = "11111111-1111-1111-1111-111111111111"
    $script:S2 = "22222222-2222-2222-2222-222222222222"

    $script:StubAz = Join-Path $TestDrive "az"
    Set-Content -Path $script:StubAz -Value @'
#!/usr/bin/env bash
# Logs each call as one JSON line, then serves <query>.<page>.json.
if [ "$1" = "account" ] && [ "$2" = "show" ]; then
  [ -n "${STUB_NO_TENANT:-}" ] && exit 1
  echo "99999999-9999-9999-9999-999999999999"; exit 0
fi
q=""; token="1"; mg=""
while [ $# -gt 0 ]; do
  case "$1" in
    --graph-query) q="$2"; shift 2 ;;
    --skip-token) token="$2"; shift 2 ;;
    --management-groups) mg="$2"; shift 2 ;;
    *) shift ;;
  esac
done
jq -cn --arg q "$q" --arg t "$token" --arg mg "$mg" '{query: $q, token: $t, mg: $mg}' >> "$STUB_LOG"
case "$q" in
  *microsoft.management/managementgroups*) name=management-groups ;;
  *"microsoft.resources/subscriptions/resourcegroups"*) name=resource-groups ;;
  *microsoft.resources/subscriptions*) name=subscriptions ;;
  resources*) name=resources ;;
  *) echo "stub: unknown query" >&2; exit 1 ;;
esac
if [ -n "${STUB_FAIL_ON:-}" ] && [ "$name" = "$STUB_FAIL_ON" ]; then
  echo "ERROR: (AuthorizationFailed) stub failure for $name" >&2; exit 1
fi
if [ -n "${STUB_GARBAGE_ON:-}" ] && [ "$name" = "$STUB_GARBAGE_ON" ]; then
  echo '{"unexpected": true}'; exit 0
fi
cat "$STUB_DIR/$name.$token.json"
'@
    & chmod +x $script:StubAz

    function Invoke-Snapshot {
        param([string]$Out = (Join-Path $TestDrive "out-$([guid]::NewGuid())"), [string]$Mg = "",
              [string]$FailOn = "", [string]$GarbageOn = "", [string]$FixtureDir = $script:Fixtures, [string]$MaxPages = "")
        $log = Join-Path $TestDrive "az-$([guid]::NewGuid()).log"
        $env:INVENTORY_AZ = $script:StubAz; $env:STUB_DIR = $FixtureDir; $env:STUB_LOG = $log
        $env:STUB_FAIL_ON = $FailOn; $env:STUB_GARBAGE_ON = $GarbageOn; $env:INVENTORY_NOW = "2026-09-27T00:00:00Z"
        if ($MaxPages) { $env:INVENTORY_MAX_PAGES = $MaxPages }
        try {
            $mgArgs = if ($Mg) { @("--management-group", $Mg) } else { @() }
            & bash $script:Snapshot --out $Out @mgArgs 2>$null | Out-Null
            $code = $LASTEXITCODE
        } finally {
            Remove-Item Env:INVENTORY_AZ, Env:STUB_DIR, Env:STUB_LOG, Env:STUB_FAIL_ON, Env:STUB_GARBAGE_ON, Env:INVENTORY_NOW, Env:INVENTORY_MAX_PAGES -ErrorAction SilentlyContinue
        }
        $calls = if (Test-Path $log) { @(Get-Content $log | ForEach-Object { $_ | ConvertFrom-Json }) } else { @() }
        return [PSCustomObject]@{ ExitCode = $code; Out = $Out; Calls = $calls }
    }

    function Read-Json { param([string]$Path) Get-Content $Path -Raw | ConvertFrom-Json }
}

Describe "snapshot.sh" {
    Context "output" {
        BeforeAll { $script:Run = Invoke-Snapshot }

        It "writes every inventory file, with a resources file per subscription" {
            $script:Run.ExitCode | Should -Be 0
            foreach ($f in "management-groups.json", "subscriptions.json", "resource-groups.json", "summary.json",
                           "resources/$($script:S1).json", "resources/$($script:S2).json") {
                Join-Path $script:Run.Out $f | Should -Exist
            }
            @(Read-Json (Join-Path $script:Run.Out "resources/$($script:S1).json")).Count | Should -Be 2
            @(Read-Json (Join-Path $script:Run.Out "resources/$($script:S2).json")).Count | Should -Be 1
        }

        It "follows skip tokens across pages" {
            @(Read-Json (Join-Path $script:Run.Out "resource-groups.json")).Count | Should -Be 3
            @($script:Run.Calls | Where-Object { $_.token -eq "p2" }).Count | Should -Be 1
        }

        It "sorts rows by id case-insensitively" {
            (Read-Json (Join-Path $script:Run.Out "resource-groups.json")).name | Should -Be @("RG-Demo-App", "rg-demo-qa", "rg-demo-prod")
        }

        It "turns null tags into {} so 'no tags' reads the same everywhere" {
            $qa = (Read-Json (Join-Path $script:Run.Out "resource-groups.json")) | Where-Object name -eq "rg-demo-qa"
            ($qa.tags | ConvertTo-Json -Compress) | Should -Be "{}"
        }

        It "reduces management-group ancestry to names" {
            $sub = (Read-Json (Join-Path $script:Run.Out "subscriptions.json")) | Where-Object subscriptionId -eq $script:S1
            $sub.managementGroupAncestors | Should -Be @("mg-businessapps", "mg-pike-root")
        }

        It "summarizes counts, including untagged resource groups" {
            $s = Read-Json (Join-Path $script:Run.Out "summary.json")
            $s.counts.managementGroups | Should -Be 2
            $s.counts.subscriptions | Should -Be 2
            $s.counts.resourceGroups | Should -Be 3
            $s.counts.untaggedResourceGroups | Should -Be 2
            $s.counts.resources | Should -Be 3
            $s.scope | Should -Be "all readable"
        }

        It "is deterministic: two runs produce byte-identical files" {
            $again = Invoke-Snapshot
            foreach ($f in Get-ChildItem $script:Run.Out -Recurse -File) {
                $rel = $f.FullName.Substring($script:Run.Out.Length)
                (Get-FileHash $f.FullName).Hash | Should -Be (Get-FileHash (Join-Path $again.Out $rel)).Hash
            }
        }
    }

    Context "data minimization" {
        BeforeAll { $script:Queries = (Invoke-Snapshot).Calls.query | Sort-Object -Unique }

        It "never queries role assignments or other authorization data" {
            ($script:Queries -join "`n") | Should -Not -Match "authorizationresources|roleassignments"
        }

        It "projects exactly the allowlisted columns for resources (never raw properties)" {
            $q = $script:Queries | Where-Object { $_ -match "^resources" }
            $project = ([regex]::Match($q, "\|\s*project\s+([^\n|]+)")).Groups[1].Value
            ($project -split "," | ForEach-Object { $_.Trim() } | Sort-Object) |
                Should -Be (@("id", "name", "type", "location", "resourceGroup", "subscriptionId", "kind", "sku", "tags", "managedBy") | Sort-Object)
        }

        It "reads only named fields from properties, never the whole properties bag" {
            foreach ($q in $script:Queries) {
                $project = ([regex]::Match($q, "\|\s*project\s+([^\n|]+)")).Groups[1].Value
                $project | Should -Not -Match "(^|,)\s*properties\s*(,|$)"
            }
        }
    }

    Context "failing closed" {
        It "exits 1 and leaves the previous snapshot untouched when a query fails" {
            $out = (Invoke-Snapshot).Out
            $before = (Get-FileHash (Join-Path $out "resource-groups.json")).Hash
            $run = Invoke-Snapshot -Out $out -FailOn "resources"
            $run.ExitCode | Should -Be 1
            (Get-FileHash (Join-Path $out "resource-groups.json")).Hash | Should -Be $before
        }

        It "writes nothing at all when the first run fails" {
            $out = Join-Path $TestDrive "never-written"
            (Invoke-Snapshot -Out $out -FailOn "subscriptions").ExitCode | Should -Be 1
            $out | Should -Not -Exist
        }

        It "rejects a malformed Resource Graph response" {
            (Invoke-Snapshot -GarbageOn "resource-groups").ExitCode | Should -Be 1
        }

        It "stops at the page limit instead of looping forever" {
            (Invoke-Snapshot -MaxPages "1").ExitCode | Should -Be 1
        }
    }

    Context "management-group scope (live bug, 2026-09-27)" {
        It "queries management groups at tenant-root scope by default, since they sit above subscriptions" {
            $run = Invoke-Snapshot
            $mgCall = $run.Calls | Where-Object { $_.query -match "managementgroups" }
            $mgCall.mg | Should -Be "99999999-9999-9999-9999-999999999999"
            # The other queries keep the default subscription scope.
            @($run.Calls | Where-Object { $_.query -notmatch "managementgroups" -and $_.mg -ne "" }).Count | Should -Be 0
        }

        It "fails closed if the tenant ID can't be read" {
            $env:STUB_NO_TENANT = "1"
            try { (Invoke-Snapshot).ExitCode | Should -Be 1 } finally { Remove-Item Env:STUB_NO_TENANT }
        }
    }

    Context "scope" {
        It "passes --management-group through to every query" {
            $run = Invoke-Snapshot -Mg "mg-businessapps"
            $run.ExitCode | Should -Be 0
            @($run.Calls | Where-Object { $_.mg -ne "mg-businessapps" }).Count | Should -Be 0
            (Read-Json (Join-Path $run.Out "summary.json")).scope | Should -Be "management group mg-businessapps"
        }

        It "requires --out" {
            & bash $script:Snapshot 2>$null | Out-Null
            $LASTEXITCODE | Should -Be 1
        }
    }
}
