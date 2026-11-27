#Requires -Modules Pester

<#
.SYNOPSIS
Tests for ci/github/bicep-restore.sh: iac-ci lint restores Bicep modules
serially, with retries, before its parallel no-restore build.

.DESCRIPTION
A fake `bicep` (BICEP_PATH) records each call and fails a file a set number
of times, so the retry behaviour is tested without the network. The last
test pins the lint job's wiring: restore first, then build with
--no-restore.

Run: Invoke-Pester ci/github/bicep-restore.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Restore = Join-Path $PSScriptRoot "bicep-restore.sh"
    $script:Workflow = Join-Path $PSScriptRoot "../../.github/workflows/iac-ci.yml"

    # A fake bicep that fails `restore <file>` the first N times for files
    # named in FAIL_TIMES ("name=N,name=N"), and logs every call.
    function New-FakeBicep {
        $dir = Join-Path $TestDrive ([guid]::NewGuid().ToString())
        New-Item -ItemType Directory -Path $dir | Out-Null
        $fake = Join-Path $dir "bicep"
        @'
#!/usr/bin/env bash
echo "$*" >> "$FAKE_LOG"
f="$(basename "$2")"
n=0
for kv in ${FAIL_TIMES//,/ }; do [ "${kv%%=*}" = "$f" ] && n="${kv#*=}"; done
count_file="$FAKE_DIR/$f.count"
c=$(( $(cat "$count_file" 2>/dev/null || echo 0) + 1 ))
echo "$c" > "$count_file"
if [ "$c" -le "$n" ]; then echo "BCP190: The artifact has not been restored." >&2; exit 1; fi
exit 0
'@ | Set-Content $fake
        & chmod +x $fake
        return $dir
    }

    function Invoke-Restore {
        param([string[]]$Files, [string]$FailTimes = "", [int]$Attempts = 3)
        $dir = New-FakeBicep
        $env:BICEP_PATH = Join-Path $dir "bicep"
        $env:FAKE_DIR = $dir
        $env:FAKE_LOG = Join-Path $dir "calls.log"
        $env:FAIL_TIMES = $FailTimes
        $env:RESTORE_RETRY_DELAY = "0"
        try {
            $out = & bash -c "printf '%s\0' `"`$@`" | bash '$script:Restore' $Attempts" bash @Files 2>&1
            $code = $LASTEXITCODE
        } finally {
            Remove-Item Env:BICEP_PATH, Env:FAKE_DIR, Env:FAIL_TIMES, Env:RESTORE_RETRY_DELAY -ErrorAction SilentlyContinue
        }
        $calls = if (Test-Path $env:FAKE_LOG) { @(Get-Content $env:FAKE_LOG) } else { @() }
        Remove-Item Env:FAKE_LOG -ErrorAction SilentlyContinue
        return [PSCustomObject]@{ ExitCode = $code; Output = ($out -join "`n"); Calls = $calls }
    }
}

Describe "bicep-restore.sh" {
    It "restores each file once when nothing fails" {
        $r = Invoke-Restore -Files @("modules/a/main.bicep", "modules/b/main.bicep")
        $r.ExitCode | Should -Be 0
        $r.Calls | Should -Be @("restore modules/a/main.bicep", "restore modules/b/main.bicep")
    }

    It "retries a file that fails transiently, then succeeds" {
        $r = Invoke-Restore -Files @("modules/storage/x.bicep") -FailTimes "x.bicep=2"
        $r.ExitCode | Should -Be 0
        $r.Calls.Count | Should -Be 3 -Because "two failures, then a success"
    }

    It "fails, naming the file, when every attempt fails" {
        $r = Invoke-Restore -Files @("modules/ok.bicep", "modules/bad.bicep") -FailTimes "bad.bicep=9"
        $r.ExitCode | Should -Be 1
        $r.Output | Should -Match "::error file=modules/bad.bicep::bicep restore failed after 3 attempts"
        ($r.Calls | Where-Object { $_ -eq "restore modules/bad.bicep" }).Count | Should -Be 3
    }
}

Describe "iac-ci lint wiring" {
    BeforeAll {
        $script:Yaml = Get-Content $script:Workflow -Raw
    }

    It "restores serially before the parallel build" {
        $restore = $script:Yaml.IndexOf("bash ci/github/bicep-restore.sh")
        $build = $script:Yaml.IndexOf("- name: Bicep build (syntax + type check), parallel")
        $restore | Should -BeGreaterThan 0
        $restore | Should -BeLessThan $build
    }

    It "builds modules with --no-restore, so parallel builds never fetch" {
        $script:Yaml | Should -Match '"\$BICEP_PATH" build --no-restore \{\}'
    }
}
