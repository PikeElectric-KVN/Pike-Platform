#Requires -Modules Pester

<#
.SYNOPSIS
Tests for golden-paths/ai-agent-tier1/classify-file-environment.sh
(BACKLOG.md S11.3) — run against real repo files (deployment unit param
files, a real shared module), the retired environments/ files kept as
legacy-layout fixtures, and small test-only fixtures for edge cases. No Azure/GitHub access needed.

Run: Invoke-Pester golden-paths/ai-agent-tier1/classify-file-environment.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Script = Join-Path $PSScriptRoot "classify-file-environment.sh"
    $script:RepoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
    $script:TestFixturesDir = Join-Path $PSScriptRoot "test-fixtures"

    function Invoke-Classify {
        param([string]$Path)
        $stdout = & bash $script:Script $Path 2>$null
        return [PSCustomObject]@{ ExitCode = $LASTEXITCODE; Result = ($stdout | ConvertFrom-Json) }
    }
}

Describe "golden-paths/ai-agent-tier1/classify-file-environment" {
    # environments/ was retired by ADR-0007 Phase 2. Its three real files are
    # kept as legacy-layout fixtures (test-fixtures/environments/), since the
    # classifier still applies the environments/ path rules to anything
    # shaped that way.
    Context "legacy environments/ layout (the retired repo files, kept as fixtures)" {
        It "confirms a real dev environments file as non-production" {
            $run = Invoke-Classify -Path (Join-Path $script:TestFixturesDir "environments/dev/network.bicepparam")
            $run.ExitCode | Should -Be 0
            $run.Result.environment | Should -Be "dev"
        }

        It "confirms a real staging environments file as non-production" {
            $run = Invoke-Classify -Path (Join-Path $script:TestFixturesDir "environments/staging/network.bicepparam")
            $run.ExitCode | Should -Be 0
            $run.Result.environment | Should -Be "stg"
        }

        It "flags a real prod environments file as prod, loudly, not just 'not confirmed non-prod'" {
            $run = Invoke-Classify -Path (Join-Path $script:TestFixturesDir "environments/prod/network.bicepparam")
            $run.ExitCode | Should -Be 0
            $run.Result.environment | Should -Be "prod"
        }
    }

    Context "the central safety rule: shared modules are never confirmable" {
        It "refuses to confirm environment for a real shared module file" {
            $run = Invoke-Classify -Path (Join-Path $script:RepoRoot "modules/tier1-agent-identity/main.bicep")
            $run.ExitCode | Should -Be 0
            $run.Result.environment | Should -Be "unconfirmable"
            $run.Result.reason | Should -Match "shared Bicep module"
        }
    }

    Context "defense in depth: path and value must agree" {
        It "refuses when a file under environments/prod/ has a non-prod param value" {
            $run = Invoke-Classify -Path (Join-Path $script:TestFixturesDir "environments/prod/mismatch.bicepparam")
            $run.ExitCode | Should -Be 0
            $run.Result.environment | Should -Be "unconfirmable"
            $run.Result.reason | Should -Match "disagree"
        }
    }

    Context "deployment units (ADR-0007): value, folder and unit.json stage must all agree" {
        BeforeAll {
            # Built in TestDrive rather than checked in, so these fake
            # .bicepparam files never show up as module consumers.
            function New-UnitFixture {
                param([string]$RelPath, [string]$EnvValue, [string]$Stage)
                $dir = Join-Path $TestDrive $RelPath
                New-Item -ItemType Directory -Path $dir -Force | Out-Null
                if ($EnvValue) { "param environment = '$EnvValue'" | Set-Content -Path (Join-Path $dir "main.bicepparam") }
                else { "param other = 'x'" | Set-Content -Path (Join-Path $dir "main.bicepparam") }
                if ($Stage) { @{ name = "u"; stage = $Stage } | ConvertTo-Json | Set-Content -Path (Join-Path $dir "unit.json") }
                return (Join-Path $dir "main.bicepparam")
            }
        }

        It "confirms a nonprod unit with value <_> as non-production" -ForEach @("dev", "qa", "uat") {
            $f = New-UnitFixture -RelPath "workloads/demo/nonprod/rg-demo-$_" -EnvValue $_ -Stage "nonprod"
            (Invoke-Classify -Path $f).Result.environment | Should -Be $_
        }

        It "flags a prod unit as prod, loudly" {
            $f = New-UnitFixture -RelPath "workloads/demo/prod/rg-demo-app" -EnvValue "prod" -Stage "prod"
            (Invoke-Classify -Path $f).Result.environment | Should -Be "prod"
        }

        It "refuses a file in a prod unit whose param value says dev (the environments/prod/ check, carried over)" {
            $f = New-UnitFixture -RelPath "workloads/demo/prod/rg-demo-mismatch" -EnvValue "dev" -Stage "prod"
            $run = Invoke-Classify -Path $f
            $run.Result.environment | Should -Be "unconfirmable"
            $run.Result.reason | Should -Match "disagree"
        }

        It "refuses when the folder says nonprod but unit.json says prod" {
            $f = New-UnitFixture -RelPath "workloads/demo/nonprod/rg-demo-stage" -EnvValue "dev" -Stage "prod"
            $run = Invoke-Classify -Path $f
            $run.Result.environment | Should -Be "unconfirmable"
            $run.Result.reason | Should -Match "unit.json stage = 'prod'"
        }

        It "refuses a nonprod unit whose param value says prod" {
            $f = New-UnitFixture -RelPath "workloads/demo/nonprod/rg-demo-prodval" -EnvValue "prod" -Stage "nonprod"
            (Invoke-Classify -Path $f).Result.environment | Should -Be "unconfirmable"
        }

        It "refuses a unit param file whose unit.json is missing (the merge gate may not have it)" {
            $f = New-UnitFixture -RelPath "workloads/demo/nonprod/rg-demo-nounit" -EnvValue "dev" -Stage ""
            $run = Invoke-Classify -Path $f
            $run.Result.environment | Should -Be "unconfirmable"
            $run.Result.reason | Should -Match "unit.json"
        }

        It "refuses a workloads/ file outside a nonprod/ or prod/ folder" {
            $f = New-UnitFixture -RelPath "workloads/demo/staging/rg-demo-x" -EnvValue "dev" -Stage "nonprod"
            (Invoke-Classify -Path $f).Result.environment | Should -Be "unconfirmable"
        }

        It "never confirms anything under <_>, even with a dev value" -ForEach @("landing-zone/management-groups", "subscription-vending/subscriptions/demo-nonprod", "connectivity/hub") {
            $f = New-UnitFixture -RelPath $_ -EnvValue "dev" -Stage "nonprod"
            $run = Invoke-Classify -Path $f
            $run.Result.environment | Should -Be "unconfirmable"
            $run.Result.reason | Should -Match "platform-wide unit root"
        }

        It "a prod unit.json is prod; a nonprod unit.json is unconfirmable (manifest changes need a human)" {
            $prod = New-UnitFixture -RelPath "workloads/demo/prod/rg-demo-manifest" -EnvValue "prod" -Stage "prod"
            (Invoke-Classify -Path (Join-Path (Split-Path $prod) "unit.json")).Result.environment | Should -Be "prod"
            $np = New-UnitFixture -RelPath "workloads/demo/nonprod/rg-demo-manifest" -EnvValue "dev" -Stage "nonprod"
            $run = Invoke-Classify -Path (Join-Path (Split-Path $np) "unit.json")
            $run.Result.environment | Should -Be "unconfirmable"
            $run.Result.reason | Should -Match "manifest"
        }

        It "a unit-local main.bicep is still a shared-module-style file: unconfirmable" {
            $f = New-UnitFixture -RelPath "workloads/demo/nonprod/rg-demo-local" -EnvValue "dev" -Stage "nonprod"
            $bicep = Join-Path (Split-Path $f) "main.bicep"
            "param x string" | Set-Content -Path $bicep
            (Invoke-Classify -Path $bicep).Result.environment | Should -Be "unconfirmable"
        }
    }

    Context "the real repo's deployment units" {
        It "confirms the real field-services sandbox unit as non-production" {
            $run = Invoke-Classify -Path (Join-Path $script:RepoRoot "workloads/field-services/nonprod/rg-pike-dev-sandbox/main.bicepparam")
            $run.Result.environment | Should -Be "dev"
        }

        It "confirms the real acme-services qa unit (a planned unit) as non-production" {
            $run = Invoke-Classify -Path (Join-Path $script:RepoRoot "workloads/acme-services/nonprod/rg-acme-services-qa/main.bicepparam")
            $run.Result.environment | Should -Be "qa"
        }
    }

    Context "JSON golden-path request configs" {
        It "confirms a JSON config with environment: dev" {
            $run = Invoke-Classify -Path (Join-Path $script:TestFixturesDir "config-dev.json")
            $run.ExitCode | Should -Be 0
            $run.Result.environment | Should -Be "dev"
        }

        It "confirms a JSON config with environment: qa (Pike's tiers are dev/qa/uat)" {
            $f = Join-Path $TestDrive "config-qa.json"
            '{"environment": "qa"}' | Set-Content -Path $f
            (Invoke-Classify -Path $f).Result.environment | Should -Be "qa"
        }

        It "flags a JSON config with environment: prod, loudly" {
            $run = Invoke-Classify -Path (Join-Path $script:TestFixturesDir "config-prod.json")
            $run.ExitCode | Should -Be 0
            $run.Result.environment | Should -Be "prod"
        }
    }

    Context "unrecognized input" {
        It "refuses to guess on a file type it has no rule for" {
            $tempFile = Join-Path ([System.IO.Path]::GetTempPath()) "classify-unknown-$PID.txt"
            "hello" | Set-Content -Path $tempFile
            try {
                $run = Invoke-Classify -Path $tempFile
                $run.ExitCode | Should -Be 0
                $run.Result.environment | Should -Be "unconfirmable"
            }
            finally { Remove-Item -Path $tempFile -ErrorAction SilentlyContinue }
        }

        It "errors clearly on a missing file" {
            & bash $script:Script "/tmp/does-not-exist-$PID.bicepparam" 2>$null
            $LASTEXITCODE | Should -Be 1
        }
    }
}
