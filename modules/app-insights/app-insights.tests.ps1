#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for modules/app-insights. No Azure access needed; runs in CI.

.DESCRIPTION
Plan item A7 (2026-11-06). Pins what no caller can change: workspace-based
on the workspace passed in, local auth off (Entra-only ingestion, PSRule
Azure.AppInsights.LocalAuth), client IPs masked, the per-tier name and the
mandatory tags, and the telemetry grant: Monitoring Metrics Publisher on
this resource only, to the identities passed in (Joel, 2026-11-07), and
rg-mdm-dev passing every component's runtime identity. PSRule checks the expanded fixture too; this catches the
same things without the PSRule install and pins the AVM version.

Run: Invoke-Pester modules/app-insights/app-insights.tests.ps1 -Output Detailed
#>

BeforeAll {
    $json = & az bicep build --file (Join-Path $PSScriptRoot "main.bicep") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for modules/app-insights/main.bicep" }
    $script:Arm = ($json -join "`n") | ConvertFrom-Json -AsHashtable
    $all = if ($script:Arm.resources -is [System.Collections.IDictionary]) { $script:Arm.resources.Values } else { $script:Arm.resources }
    $script:Component = @($all | Where-Object { $_.type -eq "Microsoft.Resources/deployments" })[0]
    $script:Params = $script:Component.properties.parameters

    $unit = & az bicep build --file (Join-Path $PSScriptRoot "../../workloads/mdm/nonprod/rg-mdm-dev/main.bicep") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for rg-mdm-dev" }
    $unitArm = ($unit -join "`n") | ConvertFrom-Json -AsHashtable
    $unitAll = if ($unitArm.resources -is [System.Collections.IDictionary]) { $unitArm.resources.Values } else { $unitArm.resources }
    # App Insights comes from modules/domain-platform tier-services.bicep
    # (new-domain plan A-3), deployed as 'domain-platform-services'.
    $script:UnitServices = @($unitAll | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.name -eq "domain-platform-services" })[0]
    $servicesAll = if ($script:UnitServices.properties.template.resources -is [System.Collections.IDictionary]) { $script:UnitServices.properties.template.resources.Values } else { $script:UnitServices.properties.template.resources }
    $script:UnitAppInsights = @($servicesAll | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.name -eq "app-insights" })[0]
    $script:UnitRoleAssignments = @($unitAll | Where-Object { $_.type -eq "Microsoft.Authorization/roleAssignments" })

    $grant = & az bicep build-params --file (Join-Path $PSScriptRoot "../iac-deploy-workloads-nonprod-rg-grant/instances/mdm-nonprod-rg-mdm-dev.bicepparam") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build-params failed for the rg-mdm-dev grant instance" }
    $script:MdmDevGrantable = @(((($grant -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters.appGrantableRoleIds.value)
}

Describe "modules/app-insights" {
    It "wraps AVM insights/component" {
        $script:Component.properties.template.metadata.name | Should -Be "Application Insights"
    }

    It "is workspace-based, on the workspace passed in" {
        $script:Params.workspaceResourceId.value | Should -Be "[parameters('logAnalyticsWorkspaceId')]"
    }

    It "turns local auth off" {
        $script:Params.disableLocalAuth.value | Should -Be $true
    }

    It "masks client IPs (AVM's default keeps them)" {
        $script:Params.disableIpMasking.value | Should -Be $false
    }

    It "is named appi-{domain}-{tier}-{region}-{instance}" {
        $script:Arm.variables.name | Should -Be "[format('appi-{0}-{1}-{2}-{3}', parameters('workloadName'), parameters('environment'), parameters('regionCode'), parameters('instance'))]"
    }

    It "carries the mandatory tags" {
        $tags = $script:Arm.variables.mandatoryTags
        foreach ($k in "CostCenter", "Environment", "Owner", "Application") { $tags.Keys | Should -Contain $k }
        $script:Params.tags.value | Should -Be "[variables('mandatoryTags')]"
    }

    It "outputs the resource ID, name and connection string" {
        $script:Arm.outputs.Keys | Should -Contain "resourceId"
        $script:Arm.outputs.Keys | Should -Contain "name"
        $script:Arm.outputs.Keys | Should -Contain "connectionString"
    }

    It "grants each identity passed in Monitoring Metrics Publisher, and nothing else" {
        $copy = @($script:Params.roleAssignments.copy)
        $copy.Count | Should -Be 1
        $copy[0].count | Should -Be "[length(parameters('metricsPublisherPrincipalIds'))]"
        $copy[0].input | Should -Match "'roleDefinitionIdOrName', 'Monitoring Metrics Publisher'"
        $copy[0].input | Should -Match "'principalType', 'ServicePrincipal'"
        $copy[0].input | Should -Match "metricsPublisherPrincipalIds'\)\[copyIndex\('value'\)\]"
    }

    It "grants nobody unless asked" {
        $script:Arm.parameters.Keys | Should -Contain "metricsPublisherPrincipalIds"
        $script:Arm.parameters.metricsPublisherPrincipalIds.defaultValue.Count | Should -Be 0
    }

    It "scopes the grants to the App Insights resource (AVM's role assignments are extension resources on it)" {
        @($script:Arm.resources | Where-Object { $_.type -eq "Microsoft.Authorization/roleAssignments" }).Count | Should -Be 0
    }

    It "allows dev, qa, uat and prod only (no stg)" {
        $script:Arm.parameters.environment.allowedValues | Should -Be @("dev", "qa", "uat", "prod")
    }
}

Describe "rg-mdm-dev telemetry grants" {
    It "gives every component's runtime identity Monitoring Metrics Publisher on App Insights" {
        $script:UnitAppInsights.properties.parameters.metricsPublisherPrincipalIds.value | Should -Be "[parameters('metricsPublisherPrincipalIds')]"
        $script:UnitServices.properties.parameters.metricsPublisherPrincipalIds.copy[0].count | Should -Be "[length(range(0, length(parameters('components'))))]"
        $script:UnitServices.properties.parameters.metricsPublisherPrincipalIds.copy[0].input | Should -Match "componentBatches.*outputs\.stacks\.value.*\.deployIdentityPrincipalId"
    }

    It "lets the deploy pipeline assign Monitoring Metrics Publisher there (its ABAC allowlist)" {
        $script:MdmDevGrantable | Should -Contain "3913510d-42f4-4e42-8a64-420c390055eb"
    }

    It "adds no role assignment of its own at resource-group scope" {
        $script:UnitRoleAssignments.Count | Should -Be 0
    }
}
