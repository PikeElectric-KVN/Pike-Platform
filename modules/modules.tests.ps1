#Requires -Modules Pester

<#
.SYNOPSIS
Module-level test harness: runs a real `az deployment group what-if`
for each platform module, asserting a clean plan (no errors, only
Create changes — these are all net-new fixtures).

.DESCRIPTION
`what-if` resolves live Azure references at plan time (a Log Analytics
workspace, a subnet) — the synthetic fixture values in each module's
main.tests.bicepparam (fake 00000000-... subscription IDs) are enough
for PSRule's static analysis, but not for this: a real what-if needs
real resource IDs to actually resolve. Requires:

  PIKE_WHATIF_SUBSCRIPTION   - subscription ID to target (must already
                                be logged in via `az login` as a
                                principal with at least Contributor on
                                PIKE_WHATIF_RESOURCE_GROUP)
  PIKE_WHATIF_RESOURCE_GROUP - resource group name (must already exist)
  PIKE_WHATIF_LAW_ID         - real Log Analytics workspace resource ID
  PIKE_WHATIF_SUBNET_ID      - real subnet resource ID (for aks/container-apps)
  PIKE_WHATIF_LB_SUBNET_ID   - real NON-delegated subnet resource ID (for
                                load-balancer; the Container Apps subnets
                                are delegated and can't hold a frontend)

Run: Invoke-Pester modules/modules.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Subscription = $env:PIKE_WHATIF_SUBSCRIPTION
    $script:ResourceGroup = $env:PIKE_WHATIF_RESOURCE_GROUP
    $script:LawId = $env:PIKE_WHATIF_LAW_ID
    $script:SubnetId = $env:PIKE_WHATIF_SUBNET_ID
    $script:LbSubnetId = $env:PIKE_WHATIF_LB_SUBNET_ID

    if (-not $script:Subscription -or -not $script:ResourceGroup -or -not $script:LawId) {
        throw "PIKE_WHATIF_SUBSCRIPTION, PIKE_WHATIF_RESOURCE_GROUP, and PIKE_WHATIF_LAW_ID must all be set — real Azure references are required for what-if to resolve; the synthetic fixture values alone aren't enough."
    }

    $script:RepoRoot = Split-Path -Parent $PSScriptRoot
    $script:StderrCapturePath = Join-Path ([System.IO.Path]::GetTempPath()) "pike-whatif-stderr-$PID.log"

    function Invoke-ModuleWhatIf {
        param(
            [string]$ModuleName,
            [string[]]$Parameters
        )
        $templateFile = Join-Path $script:RepoRoot "modules/$ModuleName/main.bicep"
        $args = @(
            "deployment", "group", "what-if",
            "--resource-group", $script:ResourceGroup,
            "--subscription", $script:Subscription,
            "--template-file", $templateFile,
            "--no-pretty-print",
            "-o", "json"
        )
        foreach ($p in $Parameters) { $args += @("--parameters", $p) }
        # stdout and stderr are captured separately on purpose: az emits
        # diagnostic warnings (e.g. "A new Bicep release is available") on
        # stderr, and merging them into stdout (2>&1) corrupts the JSON
        # stream before ConvertFrom-Json ever sees it. --no-pretty-print is
        # also required — without it, `what-if` renders its own colorized
        # human diff regardless of the global -o json flag.
        $stdout = & az @args 2>$script:StderrCapturePath | Out-String
        $exitCode = $LASTEXITCODE
        $stderr = Get-Content -Raw -Path $script:StderrCapturePath -ErrorAction SilentlyContinue
        $parsed = $null
        if ($exitCode -eq 0) {
            try { $parsed = $stdout | ConvertFrom-Json } catch { $parsed = $null }
        }
        return [PSCustomObject]@{
            ExitCode  = $exitCode
            RawOutput = "$stdout`n--- stderr ---`n$stderr"
            Parsed    = $parsed
        }
    }

    # Shared params every module needs, matching each main.tests.bicepparam's
    # non-reference values — kept in sync manually since this harness
    # constructs --parameters directly rather than reusing the .bicepparam
    # file (avoids uncertain inline-override-vs-file merge behavior).
    $script:CommonParams = @(
        "workloadName=pesterwi",
        "environment=dev",
        "costCenter=CC-TEST",
        "owner=platform-team",
        "applicationName=pester-whatif-test"
    )
}

Describe "modules/network what-if" {
    It "produces a clean plan (no errors, only Create changes)" {
        $params = $script:CommonParams + @("logAnalyticsWorkspaceId=$script:LawId")
        $result = Invoke-ModuleWhatIf -ModuleName "network" -Parameters $params
        $result.ExitCode | Should -Be 0 -Because $result.RawOutput
        $result.Parsed | Should -Not -BeNullOrEmpty
        $result.Parsed.status | Should -Be "Succeeded"
        $result.Parsed.changes.Count | Should -BeGreaterThan 0
        # All changes should be Create — these fixtures are net-new,
        # never Modify/Delete against something already there.
        ($result.Parsed.changes | Where-Object { $_.changeType -ne "Create" }).Count | Should -Be 0
    }
}

Describe "modules/key-vault what-if" {
    It "produces a clean plan (no errors, only Create changes)" {
        $params = $script:CommonParams + @("logAnalyticsWorkspaceId=$script:LawId")
        $result = Invoke-ModuleWhatIf -ModuleName "key-vault" -Parameters $params
        $result.ExitCode | Should -Be 0 -Because $result.RawOutput
        $result.Parsed | Should -Not -BeNullOrEmpty
        $result.Parsed.status | Should -Be "Succeeded"
        $result.Parsed.changes.Count | Should -BeGreaterThan 0
        # All changes should be Create — these fixtures are net-new,
        # never Modify/Delete against something already there.
        ($result.Parsed.changes | Where-Object { $_.changeType -ne "Create" }).Count | Should -Be 0
    }
}

Describe "modules/storage-account what-if" {
    It "produces a clean plan (no errors, only Create changes)" {
        $params = $script:CommonParams + @("logAnalyticsWorkspaceId=$script:LawId")
        $result = Invoke-ModuleWhatIf -ModuleName "storage-account" -Parameters $params
        $result.ExitCode | Should -Be 0 -Because $result.RawOutput
        $result.Parsed | Should -Not -BeNullOrEmpty
        $result.Parsed.status | Should -Be "Succeeded"
        $result.Parsed.changes.Count | Should -BeGreaterThan 0
        # All changes should be Create — these fixtures are net-new,
        # never Modify/Delete against something already there.
        ($result.Parsed.changes | Where-Object { $_.changeType -ne "Create" }).Count | Should -Be 0
    }
}

Describe "modules/aks what-if" {
    It "produces a clean plan (no errors, only Create changes)" {
        if (-not $script:SubnetId) {
            Set-ItResult -Skipped -Because "PIKE_WHATIF_SUBNET_ID not set"
            return
        }
        $params = $script:CommonParams + @(
            "logAnalyticsWorkspaceId=$script:LawId",
            "subnetId=$script:SubnetId"
        )
        $result = Invoke-ModuleWhatIf -ModuleName "aks" -Parameters $params
        $result.ExitCode | Should -Be 0 -Because $result.RawOutput
        $result.Parsed | Should -Not -BeNullOrEmpty
        $result.Parsed.status | Should -Be "Succeeded"
        $result.Parsed.changes.Count | Should -BeGreaterThan 0
        # All changes should be Create — these fixtures are net-new,
        # never Modify/Delete against something already there.
        ($result.Parsed.changes | Where-Object { $_.changeType -ne "Create" }).Count | Should -Be 0
    }
}

Describe "modules/container-apps what-if" {
    It "produces a clean plan (no errors, only Create changes)" {
        if (-not $script:SubnetId) {
            Set-ItResult -Skipped -Because "PIKE_WHATIF_SUBNET_ID not set"
            return
        }
        $params = $script:CommonParams + @(
            "logAnalyticsWorkspaceId=$script:LawId",
            "subnetId=$script:SubnetId"
        )
        $result = Invoke-ModuleWhatIf -ModuleName "container-apps" -Parameters $params
        $result.ExitCode | Should -Be 0 -Because $result.RawOutput
        $result.Parsed | Should -Not -BeNullOrEmpty
        $result.Parsed.status | Should -Be "Succeeded"
        $result.Parsed.changes.Count | Should -BeGreaterThan 0
        # All changes should be Create — these fixtures are net-new,
        # never Modify/Delete against something already there.
        ($result.Parsed.changes | Where-Object { $_.changeType -ne "Create" }).Count | Should -Be 0
    }
}

Describe "modules/load-balancer what-if" {
    It "produces a clean plan (no errors, only Create changes)" {
        if (-not $script:LbSubnetId) {
            Set-ItResult -Skipped -Because "PIKE_WHATIF_LB_SUBNET_ID not set"
            return
        }
        $rules = '[{"name":"https","protocol":"Tcp","frontendPort":443,"backendPort":443,"probe":{"protocol":"Https","requestPath":"/health"}}]'
        $params = $script:CommonParams + @(
            "logAnalyticsWorkspaceId=$script:LawId",
            "subnetId=$script:LbSubnetId",
            "rules=$rules"
        )
        $result = Invoke-ModuleWhatIf -ModuleName "load-balancer" -Parameters $params
        $result.ExitCode | Should -Be 0 -Because $result.RawOutput
        $result.Parsed | Should -Not -BeNullOrEmpty
        $result.Parsed.status | Should -Be "Succeeded"
        $result.Parsed.changes.Count | Should -BeGreaterThan 0
        # Ignore = resources already in the target RG that this template
        # doesn't touch; anything else (Modify, Delete) would be wrong.
        ($result.Parsed.changes | Where-Object { $_.changeType -notin @("Create", "Ignore") }).Count | Should -Be 0
        @($result.Parsed.changes | Where-Object { $_.changeType -eq "Create" -and $_.resourceId -match "loadBalancers/lbi-" }).Count | Should -BeGreaterThan 0
    }
}

AfterAll {
    Remove-Item -Path $script:StderrCapturePath -ErrorAction SilentlyContinue
}
