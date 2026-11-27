#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for modules/communication-services (plan D1). No Azure access;
runs in CI.

.DESCRIPTION
Pins strategy §3.8: Communication Services linked to an Email Communication
Service on the Azure-managed domain, data in the United States, local (key)
auth off, diagnostics to the workspace, and the sender role granted only to
the principals passed in, on this resource only.

Run: Invoke-Pester modules/communication-services/communication-services.tests.ps1 -Output Detailed
#>

BeforeAll {
    $json = & az bicep build --file (Join-Path $PSScriptRoot "main.bicep") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for modules/communication-services/main.bicep" }
    $script:Arm = ($json -join "`n") | ConvertFrom-Json -AsHashtable
    $script:Acs = $script:Arm.resources.communicationService.properties.parameters
    $script:Ecs = $script:Arm.resources.emailService.properties.parameters
}

Describe "modules/communication-services" {
    It "holds data in the United States only" {
        $script:Arm.parameters.dataLocation.allowedValues | Should -Be @("United States")
        $script:Acs.dataLocation.value | Should -Be "[parameters('dataLocation')]"
        $script:Ecs.dataLocation.value | Should -Be "[parameters('dataLocation')]"
    }

    It "turns local (key) auth off, so senders must use Entra ID" {
        $script:Acs.disableLocalAuth.value | Should -BeTrue
    }

    It "sends from the Azure-managed domain, with engagement tracking off" {
        $d = $script:Ecs.domains.value[0]
        $d.domainManagement | Should -Be "AzureManaged"
        $d.name | Should -Be "AzureManagedDomain"
        $d.userEngagementTracking | Should -Be "Disabled"
        $script:Acs.linkedDomains.value | Should -Be "[reference('emailService').outputs.domainResourceIds.value]"
    }

    It "grants Communication and Email Service Owner to the senders passed in, on this resource only" {
        $c = $script:Acs.roleAssignments.copy[0]
        $c.count | Should -Be "[length(parameters('senderPrincipalIds'))]"
        $c.input | Should -Be "[createObject('principalId', parameters('senderPrincipalIds')[copyIndex('value')], 'principalType', 'ServicePrincipal', 'roleDefinitionIdOrName', subscriptionResourceId('Microsoft.Authorization/roleDefinitions', variables('senderRoleId')))]"
        $script:Arm.variables.senderRoleId | Should -Be "09976791-48a7-449e-bb21-39d1a415f350"
        $script:Arm.parameters.senderPrincipalIds.defaultValue.Count | Should -Be 0 -Because "nobody sends until named"
    }

    It "sends diagnostics to the workspace and tags with the mandatory set" {
        $script:Acs.diagnosticSettings.value[0].workspaceResourceId | Should -Be "[parameters('logAnalyticsWorkspaceId')]"
        foreach ($k in "CostCenter", "Environment", "Owner", "Application") { $script:Arm.variables.mandatoryTags.Keys | Should -Contain $k }
    }
}
