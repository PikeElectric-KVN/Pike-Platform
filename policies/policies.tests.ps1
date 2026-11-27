#Requires -Modules Pester

<#
.SYNOPSIS
Fixture set for policies/*.json — for each Deny-capable policy definition,
proves a violating resource is blocked and a compliant one is not.

.DESCRIPTION
The mechanism: `az deployment group what-if` evaluates policy assignments
that are in scope at plan time and reports a `RequestDisallowedByPolicy`
error for a Deny effect — without ever creating anything. That gives a
real (not simulated) Azure Policy engine to test against, at what-if speed
(seconds), with no resources ever actually created. Confirmed empirically
before building this harness: what-if returns a policy-violation error for
a disallowed fixture and a clean plan for a compliant one, on assignments
that had only just been created.

Each Describe block, for the duration of its own tests only:
  1. Creates a policy definition + assignment scoped to a scratch resource
     group (forcing effect=Deny via assignment params where the policy's
     default effect isn't already Deny — see sandbox-baseline below).
  2. Runs what-if for a "should fail" fixture and a "should pass" fixture
     against that assignment.
  3. Removes the assignment and definition in AfterAll, so no test-only
     policy objects are left behind in the subscription.

One policy, audit-diagnostic-settings, is NOT exercised this way — see the
"structural checks only" Describe block at the bottom for why.

Requires:
  PIKE_POLICY_TEST_SUBSCRIPTION   - subscription ID to target
  PIKE_POLICY_TEST_RESOURCE_GROUP - scratch resource group (must already exist)

Run: Invoke-Pester policies/policies.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Subscription = $env:PIKE_POLICY_TEST_SUBSCRIPTION
    $script:ResourceGroup = $env:PIKE_POLICY_TEST_RESOURCE_GROUP

    if (-not $script:Subscription -or -not $script:ResourceGroup) {
        throw "PIKE_POLICY_TEST_SUBSCRIPTION and PIKE_POLICY_TEST_RESOURCE_GROUP must both be set — a real policy assignment needs a real scope to bind to."
    }

    $script:RepoRoot = Split-Path -Parent $PSScriptRoot
    $script:FixtureTemplate = Join-Path $script:RepoRoot "policies/fixtures/storage-fixture.bicep"
    $script:StderrCapturePath = Join-Path ([System.IO.Path]::GetTempPath()) "pike-policy-stderr-$PID.log"
    $script:Scope = "/subscriptions/$script:Subscription/resourceGroups/$script:ResourceGroup"

    function New-TestPolicyAssignment {
        param(
            [string]$PolicyName,
            [string]$PolicyFile,
            [hashtable]$AssignmentParams = @{}
        )
        $ruleFile = Join-Path ([System.IO.Path]::GetTempPath()) "pike-policy-rule-$PolicyName.json"
        $paramsFile = Join-Path ([System.IO.Path]::GetTempPath()) "pike-policy-params-$PolicyName.json"
        $definitionJson = Get-Content -Raw (Join-Path $script:RepoRoot $PolicyFile) | ConvertFrom-Json
        $definitionJson.properties.policyRule | ConvertTo-Json -Depth 20 | Set-Content -Path $ruleFile
        $definitionJson.properties.parameters | ConvertTo-Json -Depth 20 | Set-Content -Path $paramsFile

        # displayName/description are passed for real, not skipped — a
        # description over Azure's 512-char limit (a real bug found in
        # policies/require-tags.json 2026-09-18, silently missed until an
        # actual live deployment, precisely because this harness didn't
        # exercise these fields before) would otherwise pass every test
        # here while still being undeployable.
        az policy definition create `
            --name $PolicyName `
            --subscription $script:Subscription `
            --display-name $definitionJson.properties.displayName `
            --description $definitionJson.properties.description `
            --rules $ruleFile `
            --params $paramsFile `
            --mode Indexed | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "Failed to create test policy definition '$PolicyName'" }

        $assignArgs = @(
            "policy", "assignment", "create",
            "--name", "$PolicyName-assign",
            "--scope", $script:Scope,
            "--policy", $PolicyName,
            "--subscription", $script:Subscription
        )
        if ($AssignmentParams.Count -gt 0) {
            $paramsPayload = @{}
            foreach ($key in $AssignmentParams.Keys) {
                $paramsPayload[$key] = @{ value = $AssignmentParams[$key] }
            }
            $assignArgs += @("--params", ($paramsPayload | ConvertTo-Json -Depth 10 -Compress))
        }
        az @assignArgs | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "Failed to create test policy assignment for '$PolicyName'" }

        Remove-Item -Path $ruleFile, $paramsFile -ErrorAction SilentlyContinue
    }

    function Remove-TestPolicyAssignment {
        param([string]$PolicyName)
        az policy assignment delete --name "$PolicyName-assign" --scope $script:Scope --subscription $script:Subscription 2>$null | Out-Null
        az policy definition delete --name $PolicyName --subscription $script:Subscription 2>$null | Out-Null
    }

    function Invoke-FixtureWhatIf {
        param([string[]]$Parameters)
        $args = @(
            "deployment", "group", "what-if",
            "--resource-group", $script:ResourceGroup,
            "--subscription", $script:Subscription,
            "--template-file", $script:FixtureTemplate,
            "--no-pretty-print",
            "-o", "json"
        )
        foreach ($p in $Parameters) { $args += @("--parameters", $p) }
        # See modules/modules.tests.ps1 for why stdout/stderr are captured
        # separately rather than merged with 2>&1 — the same corruption
        # risk applies here.
        $stdout = & az @args 2>$script:StderrCapturePath | Out-String
        $exitCode = $LASTEXITCODE
        $stderr = Get-Content -Raw -Path $script:StderrCapturePath -ErrorAction SilentlyContinue
        $parsed = $null
        if ($exitCode -eq 0) {
            try { $parsed = $stdout | ConvertFrom-Json } catch { $parsed = $null }
        }
        return [PSCustomObject]@{
            ExitCode  = $exitCode
            Stdout    = $stdout
            Stderr    = $stderr
            Parsed    = $parsed
        }
    }
}

AfterAll {
    Remove-Item -Path $script:StderrCapturePath -ErrorAction SilentlyContinue
}

Describe "policies/allowed-locations" {
    BeforeAll {
        New-TestPolicyAssignment -PolicyName "pike-fixture-allowed-locations" -PolicyFile "policies/allowed-locations.json"
    }
    AfterAll {
        Remove-TestPolicyAssignment -PolicyName "pike-fixture-allowed-locations"
    }

    It "denies a resource deployed outside the approved regions" {
        $result = Invoke-FixtureWhatIf -Parameters @("location=centralus", "uniqueSuffix=denyloc")
        $result.ExitCode | Should -Not -Be 0
        $result.Stderr | Should -Match "RequestDisallowedByPolicy"
        $result.Stderr | Should -Match "pike-fixture-allowed-locations"
    }

    It "allows eastus, Pike's primary region (480 of 620 RGs, decided 2026-09-28)" {
        $result = Invoke-FixtureWhatIf -Parameters @("location=eastus", "uniqueSuffix=allowlocue")
        $result.ExitCode | Should -Be 0 -Because $result.Stderr
        $result.Parsed.status | Should -Be "Succeeded"
    }

    It "denies westeurope (a placeholder in the original default, never a Pike region)" {
        $result = Invoke-FixtureWhatIf -Parameters @("location=westeurope", "uniqueSuffix=denylocweu")
        $result.ExitCode | Should -Not -Be 0
        $result.Stderr | Should -Match "RequestDisallowedByPolicy"
    }

    It "allows a resource deployed inside an approved region" {
        $result = Invoke-FixtureWhatIf -Parameters @("location=eastus2", "uniqueSuffix=allowloc")
        $result.ExitCode | Should -Be 0 -Because $result.Stderr
        $result.Parsed.status | Should -Be "Succeeded"
    }
}

Describe "policies/require-tags" {
    BeforeAll {
        New-TestPolicyAssignment -PolicyName "pike-fixture-require-tags" -PolicyFile "policies/require-tags.json"
    }
    AfterAll {
        Remove-TestPolicyAssignment -PolicyName "pike-fixture-require-tags"
    }

    It "denies a resource missing a required tag" {
        # Missing 'Owner' on purpose.
        $tags = '{"CostCenter":"CC-TEST","Environment":"dev","Application":"pike-platform","ManagedBy":"platform-team"}'
        $result = Invoke-FixtureWhatIf -Parameters @("tags=$tags", "uniqueSuffix=denytags")
        $result.ExitCode | Should -Not -Be 0
        $result.Stderr | Should -Match "RequestDisallowedByPolicy"
        $result.Stderr | Should -Match "pike-fixture-require-tags"
    }

    It "allows a resource with every required tag present" {
        $tags = '{"CostCenter":"CC-TEST","Environment":"dev","Owner":"platform-team","Application":"pike-platform","ManagedBy":"platform-team"}'
        $result = Invoke-FixtureWhatIf -Parameters @("tags=$tags", "uniqueSuffix=allowtags")
        $result.ExitCode | Should -Be 0 -Because $result.Stderr
        $result.Parsed.status | Should -Be "Succeeded"
    }
}

Describe "policies/deny-public-network-prod" {
    BeforeAll {
        New-TestPolicyAssignment -PolicyName "pike-fixture-deny-public-net" -PolicyFile "policies/deny-public-network-prod.json"
    }
    AfterAll {
        Remove-TestPolicyAssignment -PolicyName "pike-fixture-deny-public-net"
    }

    It "denies a prod storage account with public network access enabled" {
        $tags = '{"Environment":"prod"}'
        $result = Invoke-FixtureWhatIf -Parameters @("tags=$tags", "publicNetworkAccess=Enabled", "uniqueSuffix=denypub")
        $result.ExitCode | Should -Not -Be 0
        $result.Stderr | Should -Match "RequestDisallowedByPolicy"
        $result.Stderr | Should -Match "pike-fixture-deny-public-net"
    }

    It "allows a prod storage account with public network access disabled" {
        $tags = '{"Environment":"prod"}'
        $result = Invoke-FixtureWhatIf -Parameters @("tags=$tags", "publicNetworkAccess=Disabled", "uniqueSuffix=allowpub")
        $result.ExitCode | Should -Be 0 -Because $result.Stderr
        $result.Parsed.status | Should -Be "Succeeded"
    }

    It "allows a non-prod storage account with public network access enabled" {
        # The policy only fires when tags['Environment'] == 'prod' — this
        # proves it doesn't over-fire on non-prod resources.
        $tags = '{"Environment":"dev"}'
        $result = Invoke-FixtureWhatIf -Parameters @("tags=$tags", "publicNetworkAccess=Enabled", "uniqueSuffix=allownonprod")
        $result.ExitCode | Should -Be 0 -Because $result.Stderr
        $result.Parsed.status | Should -Be "Succeeded"
    }
}

Describe "policies/sandbox-baseline" {
    BeforeAll {
        # Production default is Audit (see policies/sandbox-baseline.json) —
        # Audit doesn't block at request time, so what-if can't observe it.
        # Overriding tagEffect=Deny for this test exercises the exact same
        # `if` condition the real Audit assignment uses; only the effect
        # differs, and effect isn't what's under test here.
        New-TestPolicyAssignment -PolicyName "pike-fixture-sandbox-baseline" -PolicyFile "policies/sandbox-baseline.json" -AssignmentParams @{ tagEffect = "Deny" }
    }
    AfterAll {
        Remove-TestPolicyAssignment -PolicyName "pike-fixture-sandbox-baseline"
    }

    It "flags a resource missing Owner or ExpiryDate" {
        $tags = '{"Owner":"platform-team"}'
        $result = Invoke-FixtureWhatIf -Parameters @("tags=$tags", "uniqueSuffix=denysandbox")
        $result.ExitCode | Should -Not -Be 0
        $result.Stderr | Should -Match "RequestDisallowedByPolicy"
        $result.Stderr | Should -Match "pike-fixture-sandbox-baseline"
    }

    It "allows a resource with both Owner and ExpiryDate present" {
        $tags = '{"Owner":"platform-team","ExpiryDate":"2026-12-31"}'
        $result = Invoke-FixtureWhatIf -Parameters @("tags=$tags", "uniqueSuffix=allowsandbox")
        $result.ExitCode | Should -Be 0 -Because $result.Stderr
        $result.Parsed.status | Should -Be "Succeeded"
    }
}

Describe "policies/audit-diagnostic-settings (structural checks only)" {
    # This policy's effect is AuditIfNotExists/Disabled only — it has no
    # Deny option, so the what-if trick above doesn't apply, and what it
    # actually needs to prove (a matching diagnosticSettings child resource
    # exists) can't be observed at plan time at all: it depends on Azure's
    # async policy compliance scan. Empirically timed before writing this:
    # triggering an on-demand scan (`az policy state trigger-scan`) against
    # a real fixture in the sandbox and polling every 30s produced no
    # compliance result within 3 minutes — unbounded and far too slow for
    # a fixture set meant to run in CI on every PR (AGENTS.md §4).
    #
    # Revisit if/when: a scheduled (not per-PR) compliance job exists that
    # can afford to wait out a real scan, or Azure Policy adds a synchronous
    # what-if-evaluable equivalent for AuditIfNotExists.
    #
    # Until then, this proves the policy's *logic* is structurally correct
    # — the right resource types are in scope, and the existence check
    # points at the right condition — without claiming to have exercised
    # live enforcement.
    BeforeAll {
        $script:PolicyJson = Get-Content -Raw (Join-Path (Split-Path -Parent $PSScriptRoot) "policies/audit-diagnostic-settings.json") | ConvertFrom-Json
        $script:Rule = $script:PolicyJson.properties.policyRule
    }

    It "scopes to the resource types that should have diagnostics wired" {
        $expectedTypes = @(
            "Microsoft.KeyVault/vaults",
            "Microsoft.Storage/storageAccounts",
            "Microsoft.ContainerService/managedClusters",
            "Microsoft.Network/virtualNetworks"
        )
        $script:Rule.if.field | Should -Be "type"
        Compare-Object -ReferenceObject $expectedTypes -DifferenceObject $script:Rule.if.in | Should -BeNullOrEmpty
    }

    It "checks existence of a diagnostic setting routed to the configured workspace" {
        $script:Rule.then.details.type | Should -Be "Microsoft.Insights/diagnosticSettings"
        $script:Rule.then.details.existenceCondition.field | Should -Be "Microsoft.Insights/diagnosticSettings/workspaceId"
        $script:Rule.then.details.existenceCondition.equals | Should -Be "[parameters('logAnalyticsWorkspaceId')]"
    }

    It "defaults to an audit-only effect (never blocks deployment)" {
        $script:PolicyJson.properties.parameters.effect.defaultValue | Should -Be "AuditIfNotExists"
        $script:PolicyJson.properties.parameters.effect.allowedValues | Should -Not -Contain "Deny"
    }
}
