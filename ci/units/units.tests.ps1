#Requires -Modules Pester

<#
.SYNOPSIS
Tests for ci/units/ (ADR-0007 Phase 1): validate-units.sh, affected-units.sh,
and bicep-impact.sh after its move from ai-dev-factory/orchestrator/.

.DESCRIPTION
No Azure access needed. Runs against the fixture repo in ./fixtures/repo (see
its README for the dependency shape). Invalid cases copy that fixture into
TestDrive and break one thing each, so every rule is shown to fire on its own.
Also validates the REAL repo's units, so an invalid unit.json can never merge.

Run: Invoke-Pester ci/units/units.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Here = $PSScriptRoot
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $script:Fixture = Join-Path $PSScriptRoot "fixtures/repo"
    $script:Validate = Join-Path $PSScriptRoot "validate-units.sh"
    $script:Affected = Join-Path $PSScriptRoot "affected-units.sh"
    $script:Impact = Join-Path $PSScriptRoot "bicep-impact.sh"

    function Copy-Fixture {
        $dest = Join-Path $TestDrive ([guid]::NewGuid().ToString())
        Copy-Item -Path $script:Fixture -Destination $dest -Recurse
        return $dest
    }

    function Set-UnitJson {
        param([string]$Root, [string]$UnitPath, [scriptblock]$Mutate)
        $file = Join-Path $Root "$UnitPath/unit.json"
        $u = Get-Content $file -Raw | ConvertFrom-Json -AsHashtable
        & $Mutate $u
        $u | ConvertTo-Json -Depth 5 | Set-Content -Path $file
    }

    function Invoke-Validate {
        param([string]$Root = $script:Fixture)
        $env:PIKE_REPO_ROOT = $Root
        try {
            $out = & bash $script:Validate --json 2>&1
            $code = $LASTEXITCODE
        } finally { Remove-Item Env:PIKE_REPO_ROOT -ErrorAction SilentlyContinue }
        $stderr = ($out | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] } | ForEach-Object { $_.ToString() }) -join "`n"
        $stdout = ($out | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] }) -join "`n"
        $units = if ($code -eq 0 -and $stdout) { $stdout | ConvertFrom-Json } else { $null }
        return [PSCustomObject]@{ ExitCode = $code; Units = $units; Errors = $stderr }
    }

    function Invoke-Affected {
        param([string[]]$Changed, [string]$Root = $script:Fixture, [int]$Threshold = 10)
        $list = Join-Path $TestDrive "changed-$([guid]::NewGuid()).txt"
        Set-Content -Path $list -Value ($Changed -join "`n")
        $env:PIKE_REPO_ROOT = $Root
        try {
            $stdout = & bash $script:Affected --changed $list --threshold $Threshold 2>$null
            $code = $LASTEXITCODE
        } finally { Remove-Item Env:PIKE_REPO_ROOT -ErrorAction SilentlyContinue }
        $result = if ($code -eq 0) { ($stdout -join "`n") | ConvertFrom-Json } else { $null }
        return [PSCustomObject]@{ ExitCode = $code; Result = $result }
    }

    function Get-Unit {
        param($Result, [string]$Name)
        return $Result.units | Where-Object name -eq $Name
    }
}

Describe "script hygiene" {
    It "<_> parses (bash -n): a syntax error must never look like a pass" -ForEach @(
        "ci/units/validate-units.sh", "ci/units/affected-units.sh", "ci/units/bicep-impact.sh",
        "ai-dev-factory/orchestrator/bicep-impact.sh",
        "ci/what-if-gate/run-gate.sh", "ci/what-if-gate/evaluate-what-if.sh"
    ) {
        & bash -n (Join-Path $script:RepoRoot $_) 2>$null
        $LASTEXITCODE | Should -Be 0
    }
}

Describe "fail-closed exit handling" {
    It "every ci/ script with an EXIT trap uses the fail-closed on_exit pattern: <_>" -ForEach @(
        Get-ChildItem (Join-Path $PSScriptRoot "..") -Recurse -Filter "*.sh" |
            Where-Object { $_.FullName -notmatch "[\\/]fixtures[\\/]" -and (Select-String -Path $_.FullName -Pattern "^\s*trap " -Quiet) } |
            ForEach-Object { $_.FullName.Substring((Resolve-Path (Join-Path $PSScriptRoot "../..")).Path.Length + 1) }
    ) {
        # bash 3.2 (macOS) exits 0 on a fatal error in a script with an EXIT
        # trap. COMPLETED is set only at the very end, and on_exit turns any
        # exit without it into a failure (2026-09-27).
        $text = Get-Content (Join-Path $script:RepoRoot $_) -Raw
        $text | Should -Match "trap on_exit EXIT"
        $text | Should -Match 'COMPLETED=""'
        $text | Should -Match '\[ -z "\$COMPLETED" \] && \[ "\$rc" -eq 0 \]'
        $text | Should -Match "(?m)^\s*COMPLETED=1\s*$"
    }
}

Describe "validate-units.sh" {
    Context "valid trees" {
        It "accepts the fixture and resolves each unit's template, including a unit-local main.bicep" {
            $run = Invoke-Validate
            $run.ExitCode | Should -Be 0
            $run.Units.Count | Should -Be 5
            (Get-Unit @{ units = $run.Units } "demo-nonprod-rg-demo-dev").template | Should -Be "modules/net/main.bicep"
            (Get-Unit @{ units = $run.Units } "demo-nonprod-rg-demo-qa").template | Should -Be "workloads/demo/nonprod/rg-demo-qa/main.bicep"
            (Get-Unit @{ units = $run.Units } "demo-nonprod-rg-demo-dev").parameters | Should -Be "workloads/demo/nonprod/rg-demo-dev/main.bicepparam"
        }

        It "the REAL repo's units are all valid" {
            (Invoke-Validate -Root $script:RepoRoot).ExitCode | Should -Be 0
        }

        It "ignores unit.json files outside the unit roots" {
            $root = Copy-Fixture
            New-Item -ItemType Directory -Path (Join-Path $root "modules/stray") | Out-Null
            Copy-Item (Join-Path $root "workloads/demo/nonprod/rg-demo-dev/unit.json") (Join-Path $root "modules/stray/unit.json")
            (Invoke-Validate -Root $root).Units.Count | Should -Be 5
        }
    }

    Context "schema rules (read from unit.schema.json)" {
        It "rejects a missing required property" {
            $root = Copy-Fixture
            Set-UnitJson $root "workloads/demo/nonprod/rg-demo-dev" { param($u) $u.Remove("stage") }
            $run = Invoke-Validate -Root $root
            $run.ExitCode | Should -Be 1
            $run.Errors | Should -Match "missing required property 'stage'"
        }

        It "rejects a value outside the enum (the ADR shorthand 'detach' is not an az value)" {
            $root = Copy-Fixture
            Set-UnitJson $root "workloads/demo/nonprod/rg-demo-dev" { param($u) $u.stack.actionOnUnmanage = "detach" }
            $run = Invoke-Validate -Root $root
            $run.ExitCode | Should -Be 1
            $run.Errors | Should -Match "unit.stack.actionOnUnmanage: 'detach' is not one of"
        }

        It "rejects an unknown property (typos must not be silently ignored)" {
            $root = Copy-Fixture
            Set-UnitJson $root "workloads/demo/nonprod/rg-demo-dev" { param($u) $u.moed = "managed" }
            (Invoke-Validate -Root $root).Errors | Should -Match "unknown property 'moed'"
        }

        It "rejects a malformed subscription ID" {
            $root = Copy-Fixture
            Set-UnitJson $root "workloads/demo/nonprod/rg-demo-dev" { param($u) $u.subscriptionId = "not-a-guid" }
            (Invoke-Validate -Root $root).Errors | Should -Match "subscriptionId: 'not-a-guid' does not match"
        }

        It "rejects a wrongly typed array item" {
            $root = Copy-Fixture
            Set-UnitJson $root "workloads/demo/nonprod/rg-demo-dev" { param($u) $u.dependsOn = @(42) }
            (Invoke-Validate -Root $root).Errors | Should -Match "unit.dependsOn\[0\]: must be a string"
        }

        It "rejects invalid JSON" {
            $root = Copy-Fixture
            Set-Content -Path (Join-Path $root "workloads/demo/nonprod/rg-demo-dev/unit.json") -Value "{ nope"
            (Invoke-Validate -Root $root).Errors | Should -Match "not a valid JSON object"
        }
    }

    Context "scope rules" {
        It "requires resourceGroup for an RG-scope unit" {
            $root = Copy-Fixture
            Set-UnitJson $root "workloads/demo/nonprod/rg-demo-dev" { param($u) $u.Remove("resourceGroup") }
            (Invoke-Validate -Root $root).Errors | Should -Match "scope 'resourceGroup' requires 'resourceGroup'"
        }

        It "rejects IDs that belong to a different scope" {
            $root = Copy-Fixture
            Set-UnitJson $root "workloads/demo/nonprod/rg-demo-dev" { param($u) $u.managementGroupId = "pike-root" }
            (Invoke-Validate -Root $root).Errors | Should -Match "'managementGroupId' does not apply to scope 'resourceGroup'"
        }

        It "requires location for a tenant-scope unit" {
            $root = Copy-Fixture
            Set-UnitJson $root "landing-zone/management-groups" { param($u) $u.Remove("location") }
            (Invoke-Validate -Root $root).Errors | Should -Match "scope 'tenant' requires 'location'"
        }
    }

    Context "planned units (status: planned, no subscription yet)" {
        It "accepts a planned RG unit without a subscriptionId" {
            $root = Copy-Fixture
            Set-UnitJson $root "workloads/demo/nonprod/rg-demo-dev" { param($u) $u.Remove("subscriptionId"); $u.status = "planned" }
            (Invoke-Validate -Root $root).ExitCode | Should -Be 0
        }

        It "still requires subscriptionId on an active unit (status defaults to active)" {
            $root = Copy-Fixture
            Set-UnitJson $root "workloads/demo/nonprod/rg-demo-dev" { param($u) $u.Remove("subscriptionId") }
            (Invoke-Validate -Root $root).Errors | Should -Match "scope 'resourceGroup' requires 'subscriptionId'"
        }

        It "still requires resourceGroup on a planned RG unit" {
            $root = Copy-Fixture
            Set-UnitJson $root "workloads/demo/nonprod/rg-demo-dev" { param($u) $u.Remove("subscriptionId"); $u.Remove("resourceGroup"); $u.status = "planned" }
            (Invoke-Validate -Root $root).Errors | Should -Match "requires 'resourceGroup'"
        }

        It "accepts a disabled unit, which still requires its subscriptionId" {
            $root = Copy-Fixture
            Set-UnitJson $root "workloads/demo/nonprod/rg-demo-dev" { param($u) $u.status = "disabled" }
            (Invoke-Validate -Root $root).ExitCode | Should -Be 0
            Set-UnitJson $root "workloads/demo/nonprod/rg-demo-dev" { param($u) $u.Remove("subscriptionId") }
            (Invoke-Validate -Root $root).Errors | Should -Match "scope 'resourceGroup' requires 'subscriptionId'"
        }

        It "rejects an unknown status" {
            $root = Copy-Fixture
            Set-UnitJson $root "workloads/demo/nonprod/rg-demo-dev" { param($u) $u.status = "draft" }
            (Invoke-Validate -Root $root).Errors | Should -Match "status: 'draft' is not one of"
        }

        It "rejects two planned units in the same domain/stage claiming one RG" {
            $root = Copy-Fixture
            Set-UnitJson $root "workloads/demo/nonprod/rg-demo-dev" { param($u) $u.Remove("subscriptionId"); $u.status = "planned" }
            Set-UnitJson $root "workloads/demo/nonprod/rg-demo-qa" { param($u) $u.Remove("subscriptionId"); $u.status = "planned"; $u.resourceGroup = "rg-demo-dev" }
            (Invoke-Validate -Root $root).Errors | Should -Match "is already owned by unit"
        }

        It "affected-units reports the unit's status" {
            $root = Copy-Fixture
            Set-UnitJson $root "workloads/demo/nonprod/rg-demo-dev" { param($u) $u.Remove("subscriptionId"); $u.status = "planned" }
            $run = Invoke-Affected -Root $root -Changed @("workloads/demo/nonprod/rg-demo-dev/main.bicepparam")
            $run.Result.units[0].status | Should -Be "planned"
            (Invoke-Affected -Changed @("workloads/demo/nonprod/rg-demo-qa/main.bicepparam")).Result.units[0].status | Should -Be "active"
        }
    }

    Context "main.bicepparam rules" {
        It "requires main.bicepparam" {
            $root = Copy-Fixture
            Remove-Item (Join-Path $root "workloads/demo/nonprod/rg-demo-dev/main.bicepparam")
            (Invoke-Validate -Root $root).Errors | Should -Match "must contain main.bicepparam"
        }

        It "rejects a second .bicepparam in the unit folder" {
            $root = Copy-Fixture
            Copy-Item (Join-Path $root "workloads/demo/nonprod/rg-demo-dev/main.bicepparam") (Join-Path $root "workloads/demo/nonprod/rg-demo-dev/extra.bicepparam")
            (Invoke-Validate -Root $root).Errors | Should -Match "exactly one .bicepparam \(found 2\)"
        }

        It "rejects a using path that doesn't resolve" {
            $root = Copy-Fixture
            Set-Content -Path (Join-Path $root "workloads/demo/nonprod/rg-demo-dev/main.bicepparam") -Value "using '../../../../modules/gone/main.bicep'"
            (Invoke-Validate -Root $root).Errors | Should -Match "does not resolve to a file"
        }
    }

    Context "cross-unit rules" {
        It "rejects duplicate unit names" {
            $root = Copy-Fixture
            Set-UnitJson $root "workloads/demo/nonprod/rg-demo-qa" { param($u) $u.name = "demo-nonprod-rg-demo-dev" }
            (Invoke-Validate -Root $root).Errors | Should -Match "unit name 'demo-nonprod-rg-demo-dev' is also used by"
        }

        It "rejects two units owning the same resource group, case-insensitively (one unit per RG)" {
            $root = Copy-Fixture
            Set-UnitJson $root "workloads/demo/nonprod/rg-demo-qa" { param($u) $u.resourceGroup = "RG-DEMO-DEV" }
            (Invoke-Validate -Root $root).Errors | Should -Match "is already owned by unit"
        }

        It "rejects a second subscription-scope unit for the same subscription" {
            $root = Copy-Fixture
            $dup = Join-Path $root "subscription-vending/subscriptions/demo-nonprod-dup"
            Copy-Item (Join-Path $root "subscription-vending/subscriptions/demo-nonprod") $dup -Recurse
            Set-UnitJson $root "subscription-vending/subscriptions/demo-nonprod-dup" { param($u) $u.name = "demo-nonprod-subscription-dup" }
            (Invoke-Validate -Root $root).Errors | Should -Match "already has a subscription-scope unit"
        }

        It "rejects a unit nested inside another unit" {
            $root = Copy-Fixture
            $nested = Join-Path $root "workloads/demo/nonprod/rg-demo-dev/inner"
            Copy-Item (Join-Path $root "workloads/demo/nonprod/rg-demo-qa") $nested -Recurse
            Set-UnitJson $root "workloads/demo/nonprod/rg-demo-dev/inner" { param($u) $u.name = "inner"; $u.resourceGroup = "rg-inner" }
            (Invoke-Validate -Root $root).Errors | Should -Match "units cannot nest"
        }

        It "rejects dependsOn naming a unit that doesn't exist" {
            $root = Copy-Fixture
            Set-UnitJson $root "workloads/demo/nonprod/rg-demo-dev" { param($u) $u.dependsOn = @("nope") }
            (Invoke-Validate -Root $root).Errors | Should -Match "dependsOn 'nope' is not a known unit name"
        }

        It "rejects a dependsOn cycle" {
            $root = Copy-Fixture
            Set-UnitJson $root "subscription-vending/subscriptions/demo-nonprod" { param($u) $u.dependsOn = @("demo-nonprod-rg-demo-dev") }
            (Invoke-Validate -Root $root).Errors | Should -Match "dependsOn cycle involving: demo-nonprod-subscription"
        }
    }
}

Describe "affected-units.sh" {
    It "a changed file inside a unit affects only that unit" {
        $run = Invoke-Affected -Changed @("workloads/demo/nonprod/rg-demo-dev/main.bicepparam")
        $run.ExitCode | Should -Be 0
        $run.Result.units.name | Should -Be @("demo-nonprod-rg-demo-dev")
        $run.Result.units[0].reasons | Should -Be @("changed: workloads/demo/nonprod/rg-demo-dev/main.bicepparam")
    }

    It "a changed module affects direct AND transitive consumers (net -> composite -> qa's local main.bicep)" {
        $run = Invoke-Affected -Changed @("modules/net/main.bicep")
        ($run.Result.units.name | Sort-Object) | Should -Be @("demo-nonprod-rg-demo-dev", "demo-nonprod-rg-demo-qa", "demo-nonprod-rg-demo-shared")
        (Get-Unit $run.Result "demo-nonprod-rg-demo-qa").reasons | Should -Be @("module: modules/net/main.bicep")
    }

    It "a non-unit .bicepparam consumer (a module test fixture) is not reported as a unit" {
        $run = Invoke-Affected -Changed @("modules/net/main.bicep")
        $run.Result.units.path | Should -Not -Contain "modules/net"
        $run.Result.units.Count | Should -Be 3
    }

    It "an unused module and a non-IaC file affect nothing" {
        $run = Invoke-Affected -Changed @("modules/unused/main.bicep", "README.md")
        $run.ExitCode | Should -Be 0
        @($run.Result.units).Count | Should -Be 0
    }

    It "passes a subscription unit's location and subscription through, for the subscription-scope what-if" {
        $run = Invoke-Affected -Changed @("subscription-vending/subscriptions/demo-nonprod/main.bicepparam")
        $u = Get-Unit $run.Result "demo-nonprod-subscription"
        $u.scope | Should -Be "subscription"
        $u.location | Should -Be "eastus2"
        $u.subscriptionId | Should -Be "11111111-1111-1111-1111-111111111111"
    }

    It "a changed unit.json also affects the units that dependsOn it" {
        $run = Invoke-Affected -Changed @("subscription-vending/subscriptions/demo-nonprod/unit.json")
        $run.Result.units.Count | Should -Be 4
        (Get-Unit $run.Result "demo-nonprod-rg-demo-dev").reasons | Should -Be @("dependency: demo-nonprod-subscription unit.json changed")
    }

    It "a global file affects every unit as preview-only, without raising the wide flag" {
        $run = Invoke-Affected -Changed @("bicepconfig.json")
        $run.Result.global | Should -Be $true
        $run.Result.units.Count | Should -Be 5
        ($run.Result.units | Where-Object { -not $_.previewOnly }).Count | Should -Be 0
        ($run.Result.units | Where-Object { $_.staticOnly }).Count | Should -Be 0 -Because "a global match is previewed by the what-if gate"
        $run.Result.wideBlastRadius | Should -Be $false
    }

    It "the request generator, its tests and the docs are not global: they can't change any unit's what-if" {
        $run = Invoke-Affected -Changed @("ci/units/generate-from-request.sh", "ci/units/generate-from-request.tests.ps1", "ci/units/fixtures/requests/field-services/pdf-extractor.json", "ci/units/README.md")
        $run.ExitCode | Should -Be 0
        $run.Result.global | Should -Be $false
        @($run.Result.units).Count | Should -Be 0
    }

    It "the gate's own code and noise.json are still global" {
        foreach ($f in @("ci/what-if-gate/noise.json", "ci/what-if-gate/evaluate-what-if.sh", "ci/what-if-gate/run-gate.sh",
                         "ci/units/affected-units.sh", "ci/units/validate-units.sh", "ci/units/unit.schema.json")) {
            $run = Invoke-Affected -Changed @($f)
            $run.Result.global | Should -Be $true -Because "$f can change the verdict for any unit"
            $run.Result.units.Count | Should -Be 5 -Because "$f can change the verdict for any unit"
        }
    }

    It "ps-rule.yaml lists every unit for lint and PSRule, but none for what-if (ADR-0007 §4, amended 2026-10-30)" {
        # PR #259: a one-line PSRule waiver previewed all 617 units for 56
        # minutes, and drift in an unrelated unit blocked it. PSRule must
        # still re-check every unit (a waiver can hide a finding anywhere),
        # so the units stay listed, flagged staticOnly for run-gate.sh.
        $run = Invoke-Affected -Changed @("ps-rule.yaml")
        $run.Result.global | Should -Be $false
        $run.Result.units.Count | Should -Be 5
        ($run.Result.units | Where-Object { -not $_.staticOnly }).Count | Should -Be 0
        ($run.Result.units | Where-Object { -not $_.previewOnly }).Count | Should -Be 0 -Because "a static match never deploys"
        (Get-Unit $run.Result "demo-nonprod-rg-demo-dev").reasons | Should -Be @("static: ps-rule.yaml")
        $run.Result.wideBlastRadius | Should -Be $false
    }

    It "classifies every ci/units script and jq library on purpose, global or not (a new one must be added to one list)" {
        # A ci/units file nobody classified falls through to global and
        # previews every unit: #470 previewed 620 for a dispatch script.
        $global = @("affected-units.sh", "bicep-impact.sh", "validate-units.sh", "provider-preflight.sh",
                    "lib/cross-check.jq", "lib/schema-check.jq", "lib/scope-check.jq", "lib/required-providers.jq")
        $notGlobal = @("generate-from-request.sh", "scaffold-adoption.sh", "lib/scaffold-bicep.jq", "lib/export-curation.jq",
                       "deploy-plan.sh", "lib/deploy-plan.jq", "lint-targets.sh",
                       "request-from-dispatch.sh", "onboard-units.sh", "deploy-base.sh", "prod-release.sh", "job-triggers.sh", "run-job.sh")
        $units = Join-Path $script:RepoRoot "ci/units"
        $files = @(Get-ChildItem $units -Filter *.sh | ForEach-Object Name) + @(Get-ChildItem (Join-Path $units "lib") -Filter *.jq | ForEach-Object { "lib/$($_.Name)" })
        foreach ($f in $files) {
            ($f -in $global -or $f -in $notGlobal) | Should -BeTrue -Because "ci/units/$f needs a decision: can it change which units are previewed or their verdict?"
            $run = Invoke-Affected -Changed @("ci/units/$f")
            $run.Result.global | Should -Be ($f -in $global) -Because "ci/units/$f"
        }
    }

    It "docs, tests, fixtures, scaffolding and deploy-plan files affect no unit" {
        $files = @("ci/units/README.md", "ci/what-if-gate/README.md", "ci/units/units.tests.ps1", "ci/what-if-gate/what-if-gate.tests.ps1",
                   "ci/units/fixtures/adoption/export-curation.json", "ci/what-if-gate/fixtures/adoption-drift.json",
                   "ci/units/scaffold-adoption.sh", "ci/units/lib/scaffold-bicep.jq", "ci/units/lib/export-curation.jq",
                   "ci/units/deploy-plan.sh", "ci/units/lib/deploy-plan.jq", "ci/units/granted-nonprod-units.txt",
                   "ci/units/granted-prod-units.txt", "ci/units/lint-targets.sh",
                   "ci/units/request-from-dispatch.sh", "ci/units/onboard-units.sh", "ci/units/deploy-base.sh", "ci/units/prod-release.sh",
                   "ci/units/job-triggers.sh", "ci/units/run-job.sh")
        foreach ($f in $files) {
            $run = Invoke-Affected -Changed @($f)
            $run.ExitCode | Should -Be 0
            $run.Result.global | Should -Be $false -Because "$f can't change any unit's what-if or verdict"
            @($run.Result.units).Count | Should -Be 0 -Because "$f can't change any unit's what-if or verdict"
        }
    }

    It "lists the files that made it global (run-gate.sh compares gates only when all are under ci/)" {
        $run = Invoke-Affected -Changed @("bicepconfig.json", "ci/what-if-gate/noise.json", "ci/units/README.md")
        @($run.Result.globalFiles) | Should -Be @("bicepconfig.json", "ci/what-if-gate/noise.json")
        @((Invoke-Affected -Changed @("ci/units/README.md")).Result.globalFiles).Count | Should -Be 0
    }

    It "collapses several global files into one reason line" {
        $run = Invoke-Affected -Changed @("bicepconfig.json", "ci/what-if-gate/noise.json", "ci/units/validate-units.sh")
        (Get-Unit $run.Result "demo-nonprod-rg-demo-dev").reasons | Should -Be @("global: bicepconfig.json (+2 more)")
    }

    It "a unit that is both globally and statically affected is previewed" {
        $run = Invoke-Affected -Changed @("ps-rule.yaml", "bicepconfig.json")
        $u = Get-Unit $run.Result "demo-nonprod-rg-demo-dev"
        $u.staticOnly | Should -Be $false
        $u.previewOnly | Should -Be $true
        $u.reasons | Should -Be @("global: bicepconfig.json", "static: ps-rule.yaml")
    }

    It "a unit that is both globally and directly affected is not preview-only" {
        $run = Invoke-Affected -Changed @("bicepconfig.json", "workloads/demo/nonprod/rg-demo-dev/main.bicepparam")
        (Get-Unit $run.Result "demo-nonprod-rg-demo-dev").previewOnly | Should -Be $false
    }

    It "a unit that is both statically and directly affected is previewed and deployable" {
        $run = Invoke-Affected -Changed @("ps-rule.yaml", "workloads/demo/nonprod/rg-demo-dev/main.bicepparam")
        $u = Get-Unit $run.Result "demo-nonprod-rg-demo-dev"
        $u.previewOnly | Should -Be $false
        $u.staticOnly | Should -Be $false
        (Get-Unit $run.Result "demo-nonprod-rg-demo-qa").staticOnly | Should -Be $true
    }

    It "a changed data file compiled in with loadJsonContent affects its loader's consumers (catalog -> composite -> shared and qa)" {
        $run = Invoke-Affected -Changed @("catalogs/sizes.json")
        $run.ExitCode | Should -Be 0
        ($run.Result.units.name | Sort-Object) | Should -Be @("demo-nonprod-rg-demo-qa", "demo-nonprod-rg-demo-shared")
        (Get-Unit $run.Result "demo-nonprod-rg-demo-shared").reasons | Should -Be @("module: catalogs/sizes.json")
        (Get-Unit $run.Result "demo-nonprod-rg-demo-shared").previewOnly | Should -Be $false
    }

    It "a .bicepparam's import counts: changing the imported file or the data it loads affects that unit (GAPS #130)" {
        $root = Copy-Fixture
        New-Item -ItemType Directory -Force -Path (Join-Path $root "landing-zone") | Out-Null
        Set-Content -Path (Join-Path $root "landing-zone/band.json") -Value '{"hub": "vnet-hub"}'
        Set-Content -Path (Join-Path $root "landing-zone/exports.bicep") -Value @"
var band = loadJsonContent('band.json')
@export()
var landingZone = { hub: band.hub }
"@
        $bp = Join-Path $root "workloads/demo/nonprod/rg-demo-dev/main.bicepparam"
        $lines = [System.Collections.Generic.List[string]](Get-Content $bp)
        $lines.Insert(1, "import { landingZone } from '../../../../landing-zone/exports.bicep'")
        Set-Content -Path $bp -Value $lines
        foreach ($changed in @("landing-zone/exports.bicep", "landing-zone/band.json")) {
            $run = Invoke-Affected -Changed @($changed) -Root $root
            $run.ExitCode | Should -Be 0 -Because $changed
            $run.Result.units.name | Should -Be @("demo-nonprod-rg-demo-dev") -Because $changed
        }
    }

    It "a data file nothing loads affects nothing" {
        $run = Invoke-Affected -Changed @("catalogs/unloaded.json")
        $run.ExitCode | Should -Be 0
        @($run.Result.units).Count | Should -Be 0
    }

    It "a changed data file still raises the wide flag above the threshold" {
        (Invoke-Affected -Changed @("catalogs/sizes.json") -Threshold 1).Result.wideBlastRadius | Should -Be $true
        (Invoke-Affected -Changed @("catalogs/sizes.json") -Threshold 2).Result.wideBlastRadius | Should -Be $false
    }

    It "skips a deleted data file rather than failing" {
        $root = Copy-Fixture
        Remove-Item (Join-Path $root "catalogs/sizes.json")
        $run = Invoke-Affected -Changed @("catalogs/sizes.json") -Root $root
        $run.ExitCode | Should -Be 0
        @($run.Result.units).Count | Should -Be 0
    }

    It "flags a wide blast radius above the threshold" {
        (Invoke-Affected -Changed @("modules/net/main.bicep") -Threshold 2).Result.wideBlastRadius | Should -Be $true
        (Invoke-Affected -Changed @("modules/net/main.bicep") -Threshold 3).Result.wideBlastRadius | Should -Be $false
    }

    It "always flags a landing-zone unit as wide blast radius" {
        $run = Invoke-Affected -Changed @("modules/mg/main.bicep")
        $run.Result.units.name | Should -Be @("management-groups")
        $run.Result.wideBlastRadius | Should -Be $true
    }

    It "skips a deleted .bicep file rather than failing" {
        $run = Invoke-Affected -Changed @("modules/deleted/main.bicep")
        $run.ExitCode | Should -Be 0
        @($run.Result.units).Count | Should -Be 0
    }

    It "fails when units are invalid, instead of computing an untrustworthy blast radius" {
        $root = Copy-Fixture
        Set-UnitJson $root "workloads/demo/nonprod/rg-demo-dev" { param($u) $u.Remove("mode") }
        (Invoke-Affected -Changed @("modules/net/main.bicep") -Root $root).ExitCode | Should -Be 1
    }

    It "--base diffs the branch against its merge base" {
        $root = Copy-Fixture
        & git -C $root init -q -b main 2>$null
        & git -C $root -c user.email=t@t -c user.name=t add -A
        & git -C $root -c user.email=t@t -c user.name=t commit -q -m base
        & git -C $root checkout -q -b feature
        Add-Content -Path (Join-Path $root "workloads/demo/nonprod/rg-demo-shared/main.bicepparam") -Value "// change"
        & git -C $root -c user.email=t@t -c user.name=t commit -q -am change
        $env:PIKE_REPO_ROOT = $root
        try { $out = & bash $script:Affected --base main 2>$null; $code = $LASTEXITCODE }
        finally { Remove-Item Env:PIKE_REPO_ROOT -ErrorAction SilentlyContinue }
        $code | Should -Be 0
        (($out -join "`n") | ConvertFrom-Json).units.name | Should -Be @("demo-nonprod-rg-demo-shared")
    }

    It "rejects passing both --base and --changed" {
        & bash $script:Affected --base main --changed x 2>$null | Out-Null
        $LASTEXITCODE | Should -Be 1
    }
}

Describe "bicep-impact.sh (moved to ci/units/)" {
    It "the old ai-dev-factory/orchestrator path still works and returns the same result" {
        $old = & bash (Join-Path $script:RepoRoot "ai-dev-factory/orchestrator/bicep-impact.sh") --module modules/network/main.bicep --json 2>$null
        $new = & bash $script:Impact --module modules/network/main.bicep --json 2>$null
        ($old -join "`n") | Should -Be ($new -join "`n")
        (($new -join "`n") | ConvertFrom-Json).consumers.Count | Should -BeGreaterThan 0
    }

    It "reports the .bicep files that load a data file as loads-file consumers" {
        $env:PIKE_REPO_ROOT = $script:Fixture
        try { $out = & bash $script:Impact --module catalogs/sizes.json --json 2>$null; $code = $LASTEXITCODE }
        finally { Remove-Item Env:PIKE_REPO_ROOT -ErrorAction SilentlyContinue }
        $code | Should -Be 0
        $c = (($out -join "`n") | ConvertFrom-Json).consumers
        $c.file | Should -Be @("modules/composite/main.bicep")
        $c.kind | Should -Be @("loads-file")
    }

    It "--list-loads lists every loaded file with its loader" {
        $env:PIKE_REPO_ROOT = $script:Fixture
        try { $out = & bash $script:Impact --list-loads 2>$null; $code = $LASTEXITCODE }
        finally { Remove-Item Env:PIKE_REPO_ROOT -ErrorAction SilentlyContinue }
        $code | Should -Be 0
        $out | Should -Be @("catalogs/sizes.json`tmodules/composite/main.bicep")
    }

    It "honours PIKE_REPO_ROOT" {
        $env:PIKE_REPO_ROOT = $script:Fixture
        try { $out = & bash $script:Impact --module modules/composite/main.bicep --json 2>$null }
        finally { Remove-Item Env:PIKE_REPO_ROOT -ErrorAction SilentlyContinue }
        $files = (($out -join "`n") | ConvertFrom-Json).consumers.file
        $files | Should -Contain "workloads/demo/nonprod/rg-demo-shared/main.bicepparam"
        $files | Should -Contain "workloads/demo/nonprod/rg-demo-qa/main.bicep"
    }
}
