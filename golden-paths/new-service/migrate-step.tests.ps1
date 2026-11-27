#Requires -Modules Pester

<#
.SYNOPSIS
Runs each template's "Run the migrations once, as the migrate identity" step
against a fake az, and checks what it passes to Container Apps.

.DESCRIPTION
On 2026-11-24 expense-writeback's copy of this step failed `az containerapp
job identity assign` with BadRequest: "Resource identifier '<id>\n<name>' is
invalid". The step asked for `[0].[id, name]` with `--output tsv`, which az
2.88 prints as two lines, not one tab-separated line, and `cut -f1` kept
both. The fake az here prints a multi-value projection the same way, one
value per line, so that bug fails these tests.

Run: Invoke-Pester golden-paths/new-service/migrate-step.tests.ps1 -Output Detailed
#>

BeforeDiscovery {
    $root = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $script:Cases = foreach ($f in Get-ChildItem (Join-Path $root "golden-paths/new-service/templates") -Recurse -Force -Include deploy.yml, promote-prod.yml) {
        if ((Get-Content $f.FullName -Raw) -match "Run the migrations once, as the migrate identity") {
            @{ File = $f.FullName; Name = ($f.FullName.Substring($root.Length + 1)) }
        }
    }
}

BeforeAll {
    # The step's `run:` block, unindented, from the workflow text.
    function Get-MigrateStep([string]$File) {
        $lines = Get-Content $File
        $i = [array]::FindIndex($lines, [Predicate[string]] { param($l) $l -match "name: Run the migrations once, as the migrate identity" })
        $run = $i + 1
        while ($lines[$run] -notmatch "^\s+run: \|") { $run++ }
        $indent = ([regex]::Match($lines[$run + 1], "^\s*")).Value.Length
        $body = for ($j = $run + 1; $j -lt $lines.Count; $j++) {
            $l = $lines[$j]
            if ($l.Trim() -ne "" -and ([regex]::Match($l, "^\s*")).Value.Length -lt $indent) { break }
            if ($l.Length -ge $indent) { $l.Substring($indent) } else { "" }
        }
        $body -join "`n"
    }

    # az 2.88's tsv: a projection of several values prints one per line.
    $script:FakeAz = Join-Path $TestDrive "az"
    @'
#!/usr/bin/env bash
echo "az $*" >> "$FAKE_AZ_LOG"
case "$*" in
  "extension add"*) exit 0 ;;
  "identity list"*"[0].[id, name]"*) printf '%s\n%s\n' "$MI_ID" "${MI_ID##*/}" ;;
  "identity list"*"[0].id"*) printf '%s\n' "$MI_ID" ;;
  "containerapp job start"*) echo "exec-1" ;;
  "containerapp job execution show"*) echo "Succeeded" ;;
  *) exit 0 ;;
esac
'@ | Set-Content $script:FakeAz
    chmod +x $script:FakeAz
}

Describe "the migrate step in <Name>" -ForEach $script:Cases {
    It "attaches the migrate identity by its resource ID alone, and signs in as its name" {
        $step = Get-MigrateStep $File
        $script = Join-Path $TestDrive "step-$([guid]::NewGuid()).sh"
        Set-Content $script $step
        $log = Join-Path $TestDrive "az-$([guid]::NewGuid()).log"
        $id = "/subscriptions/s/resourceGroups/rg-x-dev/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-migrate-x-dev"
        $env:PATH = "$TestDrive$([IO.Path]::PathSeparator)$env:PATH"
        $env:FAKE_AZ_LOG = $log; $env:MI_ID = $id; $env:GITHUB_STEP_SUMMARY = Join-Path $TestDrive "summary.md"
        $env:JOB = "x-migrate"; $env:RG = "rg-x-dev"; $env:MIGRATE_CLIENT_ID = "mc"; $env:SERVER = "psql"; $env:DATABASE = "db"
        $env:DEPLOY_IDENTITY_ID = "/subscriptions/s/resourceGroups/rg-x-dev/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-deploy-x-dev"
        try {
            $out = & bash $script 2>&1
            $LASTEXITCODE | Should -Be 0 -Because ($out -join "`n")
        } finally {
            $env:PATH = ($env:PATH -split [IO.Path]::PathSeparator | Where-Object { $_ -ne $TestDrive }) -join [IO.Path]::PathSeparator
            Remove-Item Env:FAKE_AZ_LOG, Env:MI_ID, Env:GITHUB_STEP_SUMMARY, Env:JOB, Env:RG, Env:MIGRATE_CLIENT_ID, Env:SERVER, Env:DATABASE, Env:DEPLOY_IDENTITY_ID -ErrorAction SilentlyContinue
        }
        $calls = Get-Content $log
        $assign = @($calls | Where-Object { $_ -match "^az containerapp job identity assign" })
        $assign.Count | Should -Be 1 -Because "one call, on one line: an ID with a newline in it splits the call"
        $assign[0] | Should -Match ([regex]::Escape("--user-assigned $id --output none"))
        ($calls | Where-Object { $_ -match "^az containerapp job update" }) | Should -Match "PGUSER=id-migrate-x-dev "
    }
}
