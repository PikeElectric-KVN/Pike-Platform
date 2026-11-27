#Requires -Modules Pester

<#
.SYNOPSIS
Tests for domain-config.py (BACKLOG.md S19.3/S19.4, plan F5) — the
exact script github-repo-request-fulfillment.yml runs to read a
domain's values from domains/<domain>.json.

.DESCRIPTION
Offline, on a fixture repo root (a throwaway domains/ folder), so a
change to the real domain files can't change these answers. Pins the
output shape the workflow and generate-addon-requests.py read: the
same nine keys, null where the domain file records nothing.

Run: Invoke-Pester golden-paths/new-service/domain-config.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Script = Join-Path $PSScriptRoot "domain-config.py"
    $script:Keys = @("subscriptionId", "resourceGroup", "containerAppsEnvironmentName", "logAnalyticsWorkspaceId",
        "acrLoginServer", "costCenter", "owner", "dbAdminGroupId", "dbAdminGroupName")

    $script:Root = Join-Path ([System.IO.Path]::GetTempPath()) "pike-domain-config-test-$PID-$(Get-Random)"
    New-Item -ItemType Directory -Path (Join-Path $script:Root "domains") | Out-Null
    @{
        domain = "demo"
        bands  = @{
            nonprod = @{ subscriptionId = "00000000-0000-0000-0000-000000000001" }
            prod    = @{
                subscriptionId          = "00000000-0000-0000-0000-000000000002"
                resourceGroupName       = "rg-demo-platform-prod"
                logAnalyticsWorkspaceId = "/subscriptions/00000000-0000-0000-0000-000000000002/resourceGroups/rg-demo-platform-prod/providers/Microsoft.OperationalInsights/workspaces/log-demo-prod"
            }
        }
        tiers  = @{}
    } | ConvertTo-Json -Depth 5 | Set-Content (Join-Path $script:Root "domains/demo.json")
    @{ domain = "nobands"; tiers = @{} } | ConvertTo-Json | Set-Content (Join-Path $script:Root "domains/nobands.json")

    function Invoke-DomainConfig {
        param([string]$Domain, [string]$Environment)
        $stdout = & python3 $script:Script $Domain $Environment --root $script:Root
        return [PSCustomObject]@{ ExitCode = $LASTEXITCODE; Config = ($stdout | ConvertFrom-Json -AsHashtable) }
    }
}

AfterAll {
    Remove-Item -Recurse -Force $script:Root -ErrorAction SilentlyContinue
}

Describe "domain-config.py" {
    It "reads dev, qa and uat from the nonprod band" -ForEach @("dev", "qa", "uat") {
        $r = Invoke-DomainConfig "demo" $_
        $r.ExitCode | Should -Be 0
        $r.Config.subscriptionId | Should -Be "00000000-0000-0000-0000-000000000001"
        $r.Config.resourceGroup | Should -BeNullOrEmpty
        $r.Config.logAnalyticsWorkspaceId | Should -BeNullOrEmpty
    }

    It "reads prod from the prod band, with its resource group and workspace" {
        $r = Invoke-DomainConfig "demo" "prod"
        $r.ExitCode | Should -Be 0
        $r.Config.subscriptionId | Should -Be "00000000-0000-0000-0000-000000000002"
        $r.Config.resourceGroup | Should -Be "rg-demo-platform-prod"
        $r.Config.logAnalyticsWorkspaceId | Should -Match "/workspaces/log-demo-prod$"
    }

    It "always has the nine keys the workflow reads, null where the domain file records nothing" {
        $r = Invoke-DomainConfig "demo" "dev"
        @($r.Config.Keys | Sort-Object) | Should -Be @($script:Keys | Sort-Object)
        foreach ($k in "containerAppsEnvironmentName", "acrLoginServer", "costCenter", "owner", "dbAdminGroupId", "dbAdminGroupName") {
            $r.Config[$k] | Should -BeNullOrEmpty
        }
    }

    It "prints {} and exits 2 for a domain with no topology file" {
        $r = Invoke-DomainConfig "pipeline-safety" "dev"
        $r.ExitCode | Should -Be 2
        $r.Config.Count | Should -Be 0
    }

    It "prints {} and exits 2 for a domain with no band for the environment" {
        $r = Invoke-DomainConfig "nobands" "prod"
        $r.ExitCode | Should -Be 2
        $r.Config.Count | Should -Be 0
    }
}
