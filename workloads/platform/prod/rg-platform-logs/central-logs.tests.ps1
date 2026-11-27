#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for the central Log Analytics workspaces per band (ADR-0014).
No Azure access needed; runs in CI.

.DESCRIPTION
Pins what ADR-0014 decided, so it can't drift quietly:
- exactly two workspaces, law-platform-nonprod and law-platform-prod;
- resource-context access on both (app teams read only their own logs);
- 30 days in non-prod, 90 in prod;
- prod replicates to a second region, non-prod doesn't (waived);
- the unit deploys through deploy-prod.yml: managed, stage prod, granted.

Run: Invoke-Pester workloads/platform/prod/rg-platform-logs/central-logs.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Root = (Resolve-Path (Join-Path $PSScriptRoot "../../../..")).Path
    $json = & az bicep build-params --file (Join-Path $PSScriptRoot "main.bicepparam") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build-params failed for rg-platform-logs" }
    $built = ($json -join "`n") | ConvertFrom-Json -AsHashtable
    $script:Template = $built.templateJson | ConvertFrom-Json -AsHashtable
    $script:Params = ($built.parametersJson | ConvertFrom-Json -AsHashtable).parameters
    $res = $script:Template.resources
    $script:Resources = if ($res -is [System.Collections.IDictionary]) { @($res.Values) } else { @($res) }
    $script:Workspaces = @($script:Resources | Where-Object { $_.type -eq "Microsoft.OperationalInsights/workspaces" })
    function Get-Ws([string]$Name) { @($script:Workspaces | Where-Object { $_.name -eq $Name })[0] }
    $script:Unit = Get-Content (Join-Path $PSScriptRoot "unit.json") -Raw | ConvertFrom-Json -AsHashtable
}

Describe "rg-platform-logs: central workspaces per band (ADR-0014)" {
    It "holds exactly the two band workspaces and nothing else" {
        ($script:Workspaces.name | Sort-Object) | Should -Be @("law-platform-nonprod", "law-platform-prod")
        $script:Resources.Count | Should -Be 2
    }

    It "<Name> gives resource-context access, so app teams read only their own resources' logs" -ForEach @(
        @{ Name = "law-platform-nonprod" }, @{ Name = "law-platform-prod" }
    ) {
        (Get-Ws $Name).properties.features | Should -Match "variables\('accessFeatures'\)"
        $script:Template.variables.accessFeatures.enableLogAccessUsingOnlyResourcePermissions | Should -BeTrue
        (Get-Ws $Name).properties.sku.name | Should -Be "PerGB2018"
    }

    It "keeps non-prod logs 30 days and prod logs 90 days" {
        (Get-Ws "law-platform-nonprod").properties.retentionInDays | Should -Match "nonprodRetentionDays"
        (Get-Ws "law-platform-prod").properties.retentionInDays | Should -Match "prodRetentionDays"
        $script:Template.parameters.nonprodRetentionDays.defaultValue | Should -Be 30
        $script:Template.parameters.prodRetentionDays.defaultValue | Should -Be 90
        $script:Params.Keys | Should -Not -Contain "nonprodRetentionDays" -Because "retention changes are an ADR change, made in main.bicep's defaults"
        $script:Params.Keys | Should -Not -Contain "prodRetentionDays"
    }

    It "replicates prod to East US 2's pair, and only prod" {
        $r = (Get-Ws "law-platform-prod").properties.replication
        $r.enabled | Should -BeTrue
        $script:Template.parameters.prodReplicationLocation.defaultValue | Should -Be "centralus"
        (Get-Ws "law-platform-nonprod").properties.ContainsKey("replication") | Should -BeFalse
        (Get-Content (Join-Path $script:Root "ps-rule.yaml") -Raw) | Should -Not -Match "(?m)^\s*-\s*law-platform-prod\s*$" -Because "prod workspaces are never waived"
    }

    It "tags both with the mandatory tags and their band" {
        $tags = $script:Template.variables.baseTags
        foreach ($k in "CostCenter", "Owner", "Application", "ManagedBy") { $tags.Keys | Should -Contain $k }
        (Get-Ws "law-platform-nonprod").tags | Should -Match "non-prod"
        (Get-Ws "law-platform-prod").tags | Should -Match "'prod'"
    }

    It "is a managed prod unit in Shared Services, deployed only through deploy-prod.yml with a hand-applied grant" {
        $script:Unit.mode | Should -Be "managed"
        $script:Unit.stage | Should -Be "prod"
        $script:Unit.subscriptionId | Should -Be "dd3b0df5-64b5-4957-91d9-460799751de0"
        $script:Unit.resourceGroup | Should -Be "rg-platform-logs"
        $granted = Get-Content (Join-Path $script:Root "ci/units/granted-prod-units.txt") | ForEach-Object { $_.Trim() }
        $granted | Should -Contain $script:Unit.name
        Test-Path (Join-Path $script:Root "modules/iac-deploy-workloads-prod-rg-grant/instances/$($script:Unit.name).bicepparam") | Should -BeTrue
    }
}
