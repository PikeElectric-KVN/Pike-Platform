#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for modules/alert-fire-test-identity and its use in rg-mdm-dev.
No Azure access needed; runs in CI.

.DESCRIPTION
Joel, 2026-11-08: the alert fire test (ci/alert-fire-test) is codified, with
its own identity. Pins its reach: dev only; trusted by one GitHub
environment (the one .github/workflows/alert-fire-test.yml runs its fault
in); Monitoring Reader on its resource group and nothing else from this
module; in rg-mdm-dev, Service Bus data roles on the employee-changes topic
(send) and the concur-connector subscription (receive), never the namespace;
and the deploy pipeline's ABAC allowlist covering every role it needs.

Run: Invoke-Pester modules/alert-fire-test-identity/alert-fire-test-identity.tests.ps1 -Output Detailed
#>

BeforeAll {
    $repo = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    function Get-Arm($path) {
        $json = & az bicep build --file $path --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for $path" }
        ($json -join "`n") | ConvertFrom-Json -AsHashtable
    }
    function Get-Resources($arm) {
        if ($arm.resources -is [System.Collections.IDictionary]) { @($arm.resources.Values) } else { @($arm.resources) }
    }

    $script:Arm = Get-Arm (Join-Path $PSScriptRoot "main.bicep")
    $script:Resources = Get-Resources $script:Arm
    $script:Identity = @($script:Resources | Where-Object { $_.type -eq "Microsoft.Resources/deployments" })[0]
    $script:Assignments = @($script:Resources | Where-Object { $_.type -eq "Microsoft.Authorization/roleAssignments" })

    $unit = Get-Resources (Get-Arm (Join-Path $repo "workloads/mdm/nonprod/rg-mdm-dev/main.bicep"))
    $script:UnitIdentity = @($unit | Where-Object { $_.name -eq "alert-fire-test-identity" })[0]
    $script:UnitGrants = @($unit | Where-Object { $_.name -eq "alert-fire-test-service-bus-grants" })[0]

    $grant = & az bicep build-params --file (Join-Path $repo "modules/iac-deploy-workloads-nonprod-rg-grant/instances/mdm-nonprod-rg-mdm-dev.bicepparam") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build-params failed for the rg-mdm-dev grant instance" }
    $script:Grantable = @(((($grant -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters.appGrantableRoleIds.value)

    $script:Workflow = Get-Content -Raw (Join-Path $repo ".github/workflows/alert-fire-test.yml")
}

Describe "modules/alert-fire-test-identity" {
    It "is dev only, with no way to pass another tier" {
        $script:Arm.parameters.ContainsKey("environment") | Should -Be $false
        $script:Arm.variables.environment | Should -Be "dev"
    }

    It "is named id-alert-fire-test-{domain}-{tier}-{region}-{instance}" {
        $script:Arm.variables.identityName | Should -Be "[format('id-alert-fire-test-{0}-{1}-{2}-{3}', parameters('workloadName'), variables('environment'), parameters('regionCode'), parameters('instance'))]"
    }

    It "trusts one GitHub environment, by numeric org and repo IDs" {
        $creds = $script:Identity.properties.parameters.federatedIdentityCredentials.value
        @($creds).Count | Should -Be 1
        $creds[0].subject | Should -Be "[format('repo:{0}@{1}/{2}@{3}:environment:{4}', parameters('githubOrg'), parameters('githubOrgId'), parameters('githubRepo'), parameters('githubRepoId'), parameters('githubEnvironment'))]"
        $creds[0].issuer | Should -Be "https://token.actions.githubusercontent.com"
    }

    It "trusts the environment the workflow runs its fault in" {
        $script:Arm.parameters.githubEnvironment.defaultValue | Should -Be "alert-fire-test"
        $script:Workflow | Should -Match "(?m)^\s+environment: alert-fire-test\s*$"
    }

    It "grants Monitoring Reader on its resource group, and nothing else" {
        $script:Assignments.Count | Should -Be 1
        $script:Arm.variables.monitoringReaderRoleId | Should -Be "43d0d8ad-25c7-4714-9337-8ba259a9fe05"
        $script:Assignments[0].properties.roleDefinitionId | Should -Match "variables\('monitoringReaderRoleId'\)"
        $script:Assignments[0].properties.principalType | Should -Be "ServicePrincipal"
        $script:Assignments[0].ContainsKey("scope") | Should -Be $false
    }

    It "carries the mandatory tags" {
        foreach ($k in "CostCenter", "Environment", "Owner", "Application", "ManagedBy") { $script:Arm.variables.mandatoryTags.Keys | Should -Contain $k }
    }
}

Describe "rg-mdm-dev alert fire test" {
    It "creates the dev identity with Pike's real GitHub org and repo IDs" {
        $p = $script:UnitIdentity.properties.parameters
        $p.githubOrgId.value | Should -Be "2332488"
        $p.githubRepoId.value | Should -Be "1383830109"
    }

    It "grants send on employee-changes and receive on concur-connector's subscription, nothing at the namespace" {
        $g = $script:UnitGrants.properties.parameters.grants.value
        @($g).Count | Should -Be 2
        @($g | Where-Object { $_.scope -eq "namespace" }).Count | Should -Be 0
        $send = @($g | Where-Object { $_.access -eq "send" })
        $send.Count | Should -Be 1
        $send[0].scope | Should -Be "topic"
        $send[0].topic | Should -Be "employee-changes"
        $recv = @($g | Where-Object { $_.access -eq "receive" })
        $recv.Count | Should -Be 1
        $recv[0].scope | Should -Be "subscription"
        $recv[0].topic | Should -Be "employee-changes"
        $recv[0].subscription | Should -Be "concur-connector"
        foreach ($x in $g) { $x.principalId | Should -Be "[reference('alertFireTestIdentity').outputs.principalId.value]" }
    }

    It "lets the deploy pipeline assign every role it needs (ABAC allowlist)" {
        $script:Grantable | Should -Contain "43d0d8ad-25c7-4714-9337-8ba259a9fe05"  # Monitoring Reader
        $script:Grantable | Should -Contain "69a216fc-b8fb-44d8-bc22-1f3c2cd27a39"  # Azure Service Bus Data Sender
        $script:Grantable | Should -Contain "4f6d3b9b-027b-4f4c-9142-0e5a2a2247e0"  # Azure Service Bus Data Receiver
    }
}
