#Requires -Modules Pester

<#
.SYNOPSIS
Tests for golden-paths/sandbox-decommission's real scripts, run
against real Azure — verify-sandbox.sh's hard scope check and
dry-run-summary.sh's inventory, called exactly as the workflow calls
them.

.DESCRIPTION
Requires real Azure access (same pattern as modules/modules.tests.ps1,
policies/policies.tests.ps1): a known real sandbox subscription and a
known real non-sandbox subscription to prove the scope check actually
discriminates between them, not just returns a plausible-looking
answer.

Requires:
  PIKE_SANDBOX_TEST_SUBSCRIPTION      - a real subscription under the Sandbox management group
  PIKE_NON_SANDBOX_TEST_SUBSCRIPTION  - a real subscription NOT under Sandbox

Run: Invoke-Pester golden-paths/sandbox-decommission/sandbox-decommission.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:SandboxSub = $env:PIKE_SANDBOX_TEST_SUBSCRIPTION
    $script:NonSandboxSub = $env:PIKE_NON_SANDBOX_TEST_SUBSCRIPTION

    if (-not $script:SandboxSub -or -not $script:NonSandboxSub) {
        throw "PIKE_SANDBOX_TEST_SUBSCRIPTION and PIKE_NON_SANDBOX_TEST_SUBSCRIPTION must both be set."
    }

    $script:VerifyScript = Join-Path $PSScriptRoot "verify-sandbox.sh"
    $script:DryRunScript = Join-Path $PSScriptRoot "dry-run-summary.sh"

    function Invoke-Verify {
        param([string]$SubscriptionId)
        $stdout = & bash $script:VerifyScript $SubscriptionId 2>$null
        return [PSCustomObject]@{ ExitCode = $LASTEXITCODE; Result = ($stdout | ConvertFrom-Json) }
    }
}

Describe "golden-paths/sandbox-decommission/verify-sandbox" {
    It "confirms a real sandbox subscription is recognized as a sandbox" {
        $run = Invoke-Verify -SubscriptionId $script:SandboxSub
        $run.ExitCode | Should -Be 0
        $run.Result.isSandbox | Should -Be $true
        $run.Result.managementGroupChain | Should -Contain "mg-sandbox"
    }

    It "refuses a real non-sandbox subscription, with a clear reason, no override path" {
        $run = Invoke-Verify -SubscriptionId $script:NonSandboxSub
        $run.ExitCode | Should -Be 0
        $run.Result.isSandbox | Should -Be $false
        $run.Result.reason | Should -Match "will not be decommissioned"
    }

    It "errors loudly on a nonexistent subscription rather than silently reporting anything" {
        $run = Invoke-Verify -SubscriptionId "00000000-0000-0000-0000-000000000000"
        $run.ExitCode | Should -Not -Be 0
    }

    It "handles a real sandbox with no ExpiryDate/Owner tags set without crashing (confirmed real state: none currently have these tags)" {
        $run = Invoke-Verify -SubscriptionId $script:SandboxSub
        $run.ExitCode | Should -Be 0
        # Explicitly not asserting null vs a real value here — whichever
        # is actually true for the fixture subscription, the important
        # thing is the script didn't error out handling the missing case.
        $run.Result.PSObject.Properties.Name | Should -Contain "expiryDate"
        $run.Result.PSObject.Properties.Name | Should -Contain "owner"
    }
}

Describe "golden-paths/sandbox-decommission/dry-run-summary" {
    It "produces a real, non-empty inventory for a real sandbox with actual resources" {
        $stdout = & bash $script:DryRunScript $script:SandboxSub 2>$null
        $exitCode = $LASTEXITCODE
        $result = $stdout | ConvertFrom-Json

        $exitCode | Should -Be 0
        $result.resourceGroupCount | Should -BeGreaterThan 0
        $result.resourceTypeBreakdown | Should -Not -BeNullOrEmpty
    }
}
