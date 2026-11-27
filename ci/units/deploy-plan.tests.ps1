#Requires -Modules Pester

<#
.SYNOPSIS
Tests for ci/units/deploy-plan.sh (ADR-0007 Phase 3, dry-run stage): which
affected units would deploy, in what order, and with what command.

.DESCRIPTION
No Azure access needed; the planner never runs anything. Inputs are built in
TestDrive in the exact shape affected-units.sh emits. Also runs the planner
against the REAL repo's units, so the plan deploy-units.yml publishes is
always computable.

Run: Invoke-Pester ci/units/deploy-plan.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Plan = Join-Path $PSScriptRoot "deploy-plan.sh"
    $script:Affected = Join-Path $PSScriptRoot "affected-units.sh"
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path

    function New-Unit {
        param([string]$Name, [string]$Path = "", [string]$Stage = "nonprod", [string]$Status = "active",
              [string]$Scope = "resourceGroup", [string[]]$DependsOn = @(), [bool]$PreviewOnly = $false,
              [string]$Aou = "detachAll", [string]$Deny = "none", [string]$Mode = "managed")
        if (-not $Path) { $Path = "workloads/demo/$Stage/$Name" }
        return @{
            path = $Path; name = $Name; scope = $Scope; mode = $Mode; stage = $Stage; status = $Status
            subscriptionId = "44444444-4444-4444-4444-444444444444"; resourceGroup = $Name
            template = "modules/m/main.bicep"; parameters = "$Path/main.bicepparam"
            stack = @{ actionOnUnmanage = $Aou; denySettingsMode = $Deny }
            dependsOn = $DependsOn; reasons = @("changed: $Path/main.bicepparam"); previewOnly = $PreviewOnly
        }
    }

    function Invoke-Plan {
        param([object[]]$Units, [switch]$WithOutputs)
        $in = Join-Path $TestDrive "affected-$([guid]::NewGuid()).json"
        @{ totalUnits = $Units.Count; wideBlastRadius = $false; units = @($Units) } | ConvertTo-Json -Depth 6 | Set-Content $in
        $md = Join-Path $TestDrive "plan-$([guid]::NewGuid()).md"
        $uo = Join-Path $TestDrive "units-out-$([guid]::NewGuid()).json"
        $stdout = & bash $script:Plan --units $in --markdown $md --units-out $uo 2>$null
        $code = $LASTEXITCODE
        return [PSCustomObject]@{
            ExitCode = $code
            Result = if ($code -eq 0) { ($stdout -join "`n") | ConvertFrom-Json } else { $null }
            Markdown = (Get-Content $md -Raw -ErrorAction SilentlyContinue)
            UnitsOut = if (Test-Path $uo) { Get-Content $uo -Raw | ConvertFrom-Json } else { $null }
        }
    }
}

Describe "deploy-plan.sh" {
    It "plans a single active workloads unit with the exact az stack command, as a dry run" {
        $run = Invoke-Plan @((New-Unit "rg-a"))
        $run.ExitCode | Should -Be 0
        $run.Result.mode | Should -Be "dry-run"
        $run.Result.deployCount | Should -Be 1
        $cmd = $run.Result.waves[0].units[0].command
        $cmd | Should -Match "^az stack group create --name rg-a --subscription 44444444-4444-4444-4444-444444444444 --resource-group rg-a"
        $cmd | Should -Match "--template-file modules/m/main.bicep --parameters workloads/demo/nonprod/rg-a/main.bicepparam"
        $cmd | Should -Match "--action-on-unmanage detachAll --deny-settings-mode none --yes$"
        $run.Markdown | Should -Match "Nothing was deployed"
    }

    It "uses each unit's own stack settings" {
        $run = Invoke-Plan @((New-Unit "rg-a" -Aou "deleteResources" -Deny "denyWriteAndDelete"))
        $run.Result.waves[0].units[0].command | Should -Match "--action-on-unmanage deleteResources --deny-settings-mode denyWriteAndDelete"
    }

    It "orders units within a wave by dependsOn, not by name" {
        $run = Invoke-Plan @(
            (New-Unit "rg-a-app" -DependsOn @("rg-z-shared")),
            (New-Unit "rg-z-shared"),
            (New-Unit "rg-m-other" -DependsOn @("rg-a-app"))
        )
        $run.Result.waves[0].units.name | Should -Be @("rg-z-shared", "rg-a-app", "rg-m-other")
    }

    It "treats a dependency that isn't in this deploy as already deployed" {
        $run = Invoke-Plan @((New-Unit "rg-a" -DependsOn @("some-subscription-unit")))
        $run.ExitCode | Should -Be 0
        $run.Result.waves[0].units.name | Should -Be @("rg-a")
    }

    It "deploys nonprod before prod, and marks the prod wave as requiring approval" {
        $run = Invoke-Plan @((New-Unit "rg-p" -Stage "prod"), (New-Unit "rg-n" -Stage "nonprod"))
        $run.Result.waves.stage | Should -Be @("nonprod", "prod")
        $run.Result.waves[0].requiresApproval | Should -Be $false
        $run.Result.waves[1].requiresApproval | Should -Be $true
        $run.Markdown | Should -Match "requires approval"
    }

    It "fails when a unit depends on one that deploys in a later wave" {
        $run = Invoke-Plan @((New-Unit "rg-n" -Stage "nonprod" -DependsOn @("rg-p")), (New-Unit "rg-p" -Stage "prod"))
        $run.ExitCode | Should -Be 1
    }

    It "skips, with a reason, units that must not deploy: <Label>" -ForEach @(
        @{ Label = "planned"; Unit = @{ Name = "rg-pl"; Status = "planned" }; Reason = "planned: no subscription yet" }
        @{ Label = "disabled"; Unit = @{ Name = "rg-di"; Status = "disabled" }; Reason = "disabled: the subscription is disabled in Azure" }
        @{ Label = "adoption mode"; Unit = @{ Name = "rg-ad"; Mode = "adoption" }; Reason = "adoption mode" }
        @{ Label = "preview-only"; Unit = @{ Name = "rg-po"; PreviewOnly = $true }; Reason = "preview only" }
        @{ Label = "landing-zone"; Unit = @{ Name = "mg"; Path = "landing-zone/management-groups"; Scope = "tenant"; Stage = "global" }; Reason = "out of scope for Phase 3: landing-zone/" }
        @{ Label = "subscription unit"; Unit = @{ Name = "sub"; Path = "subscription-vending/subscriptions/demo"; Scope = "subscription" }; Reason = "out of scope for Phase 3: subscription-vending/" }
        @{ Label = "non-RG scope in workloads"; Unit = @{ Name = "odd"; Scope = "subscription" }; Reason = "subscription-scope units deploy in a later phase" }
    ) {
        $u = New-Unit @Unit
        $run = Invoke-Plan @($u, (New-Unit "rg-ok"))
        $run.ExitCode | Should -Be 0
        $run.Result.deployCount | Should -Be 1
        $run.Result.waves[0].units.name | Should -Be @("rg-ok")
        $run.Result.skipped[0].reason | Should -Match ([regex]::Escape($Reason))
        $run.Markdown | Should -Match "Skipped: 1 affected unit"
    }

    It "writes only the deployable units to --units-out, for the what-if re-check" {
        $run = Invoke-Plan @((New-Unit "rg-ok"), (New-Unit "rg-pl" -Status "planned"))
        @($run.UnitsOut.units).Count | Should -Be 1
        $run.UnitsOut.units[0].name | Should -Be "rg-ok"
    }

    It "handles a plan too large to pass as one argument (every unit skipped, as on a global change)" {
        # Linux caps one argument at 128 KiB and macOS caps all of them at
        # about 1 MiB; this plan is well over both. Found 2026-10-30:
        # deploy-units failed with "jq: Argument list too long" after a
        # ps-rule.yaml change listed all 617 units under skipped.
        $units = @(1..6000 | ForEach-Object {
            New-Unit -Name "rg-big-$_" -Path "workloads/demo/nonprod/rg-a-deliberately-long-unit-folder-name-$_" -PreviewOnly $true
        })
        $units += New-Unit -Name "rg-real"
        $r = Invoke-Plan -Units $units
        $r.ExitCode | Should -Be 0
        $r.Result.deployCount | Should -Be 1
        $r.Result.skipped.Count | Should -Be 6000
        @($r.UnitsOut.units).Count | Should -Be 1
        $r.UnitsOut.units[0].name | Should -Be "rg-real"
    }

    It "produces an empty plan cleanly" {
        $run = Invoke-Plan @()
        $run.ExitCode | Should -Be 0
        $run.Result.deployCount | Should -Be 0
        $run.Markdown | Should -Match "No deployment units would deploy"
    }

    It "rejects input that isn't affected-units output" {
        $bad = Join-Path $TestDrive "bad.json"
        '{"nope": 1}' | Set-Content $bad
        & bash $script:Plan --units $bad 2>$null | Out-Null
        $LASTEXITCODE | Should -Be 1
    }

    It "never plans a deploy for any adoption-mode unit in the REAL repo (adopted units must only ever be previewed)" {
        $units = & bash (Join-Path $PSScriptRoot "validate-units.sh") --json 2>$null | ConvertFrom-Json
        $adoptionNames = @($units | Where-Object { $_.mode -eq "adoption" } | ForEach-Object { $_.name })
        $adoptionNames.Count | Should -BeGreaterThan 0 -Because "the repo has adopted units to protect"
        $changed = Join-Path $TestDrive "all-units-adoption.txt"
        $units.parameters | Set-Content $changed
        $aff = Join-Path $TestDrive "real-affected-adoption.json"
        & bash $script:Affected --changed $changed 2>$null | Set-Content $aff
        $plan = ((& bash $script:Plan --units $aff 2>$null) -join "`n") | ConvertFrom-Json
        $planned = @($plan.waves | ForEach-Object { $_.units } | ForEach-Object { $_.name })
        foreach ($n in $adoptionNames) { $planned | Should -Not -Contain $n }
    }

    It "plans the REAL repo's units: the active sandbox unit deploys; planned acme units are skipped" {
        $changed = Join-Path $TestDrive "all-units.txt"
        (& bash (Join-Path $PSScriptRoot "validate-units.sh") --json 2>$null | ConvertFrom-Json).parameters | Set-Content $changed
        $aff = Join-Path $TestDrive "real-affected.json"
        & bash $script:Affected --changed $changed 2>$null | Set-Content $aff
        $out = & bash $script:Plan --units $aff 2>$null
        $LASTEXITCODE | Should -Be 0
        $plan = ($out -join "`n") | ConvertFrom-Json
        # Any wave, not waves[0]: since #232, platform-shared (stage global)
        # deploys in the first wave, ahead of nonprod.
        @($plan.waves | ForEach-Object { $_.units } | ForEach-Object { $_.name }) | Should -Contain "field-services-nonprod-rg-pike-dev-sandbox"
        ($plan.skipped | Where-Object { $_.path -like "workloads/acme-services/*" }).Count | Should -Be 3
    }
}
