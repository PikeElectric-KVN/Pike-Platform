#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for ADR-0013 Phase 2's modules: job-starter-role,
job-start-grants, job-fail-drill, run-job-identity and jobs-workbook, and
how rg-mdm-dev composes them. Compiles with the real `az bicep`; no Azure.

.DESCRIPTION
Pins D5 (the start-only role has exactly three actions, no wildcard, so no
listSecrets), that start grants are per job and per principal, scoped to the
job, that the run-job identity is granted nothing by its own module, that
the drill job can only fail and runs as an identity with AcrPull only, and
that the workbook reads only its workspace and lists the registered jobs.

The workbook's KQL was run against rg-mdm-dev's workspace when it was
written (PR description).

Run: Invoke-Pester modules/jobs-workbook/jobs.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Repo = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    function Build([string]$Rel) {
        $json = & az bicep build --file (Join-Path $script:Repo $Rel) --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for $Rel" }
        return ($json -join "`n") | ConvertFrom-Json -AsHashtable
    }
    function Resources($Arm) { if ($Arm.resources -is [System.Collections.IDictionary]) { @($Arm.resources.Values) } else { @($Arm.resources) } }
    $script:Role = Build "modules/job-starter-role/main.bicep"
    $script:Grants = Build "modules/job-start-grants/main.bicep"
    $script:Drill = Build "modules/job-fail-drill/main.bicep"
    $script:Identity = Build "modules/run-job-identity/main.bicep"
    $script:Workbook = Build "modules/jobs-workbook/main.bicep"
    $script:WorkbookRaw = Get-Content -Raw (Join-Path $PSScriptRoot "workbook.json")
    $script:UnitBicep = Get-Content -Raw (Join-Path $script:Repo "workloads/mdm/nonprod/rg-mdm-dev/main.bicep")
}

Describe "job-starter-role (D5)" {
    It "has exactly start, read and execution history, and nothing else" {
        $def = @(Resources $script:Role | Where-Object { $_.type -eq "Microsoft.Authorization/roleDefinitions" })[0]
        $perm = $def.properties.permissions[0]
        $perm.actions | Should -Be "[variables('actions')]"
        $actions = $script:Role.variables.actions
        @($actions | Sort-Object) | Should -Be @("Microsoft.App/jobs/executions/read", "Microsoft.App/jobs/read", "Microsoft.App/jobs/start/action")
        $actions | Where-Object { $_ -match '\*' } | Should -BeNullOrEmpty -Because "a wildcard action matches listSecrets"
        @($perm.dataActions) | Should -HaveCount 0
        $script:Role.parameters.roleName.defaultValue | Should -Be "Pike Container Apps Job Starter"
    }

    It "the units and grant instance use the role's GUID at mg-pikeroot" {
        # guid('/providers/Microsoft.Management/managementGroups/mg-pikeroot', 'Pike Container Apps Job Starter')
        $guid = "620058a8-7ec4-5a17-a934-4c18c3713864"
        Get-Content -Raw (Join-Path $script:Repo "modules/iac-deploy-workloads-nonprod-rg-grant/instances/mdm-nonprod-rg-mdm-dev.bicepparam") | Should -Match $guid
        Get-Content -Raw (Join-Path $script:Repo "modules/job-starter-role/main.bicep") | Should -Match $guid
    }
}

Describe "job-start-grants" {
    It "assigns the role on each job, per principal, scoped to the job" {
        $ra = @(Resources $script:Grants | Where-Object { $_.type -eq "Microsoft.Authorization/roleAssignments" })[0]
        $ra.scope | Should -Match "Microsoft.App/jobs"
        $ra.name | Should -Match "guid\(resourceId\('Microsoft.App/jobs'"
        $ra.properties.principalType | Should -Be "ServicePrincipal"
        $ra.copy | Should -Not -BeNullOrEmpty
    }
}

Describe "run-job-identity" {
    It "grants nothing itself and trusts one environment" {
        $text = Get-Content -Raw (Join-Path $script:Repo "modules/run-job-identity/main.bicep")
        $text | Should -Not -Match "Microsoft.Authorization/roleAssignments"
        $text | Should -Match ":environment:\$\{githubEnvironment\}"
        $script:Identity.parameters.githubEnvironment.defaultValue | Should -Be "[format('run-job-{0}', parameters('band'))]"
    }
}

Describe "job-fail-drill" {
    BeforeAll {
        $script:Job = @(Resources $script:Drill | Where-Object { $_.type -eq "Microsoft.App/jobs" })[0]
    }
    It "is a Manual job that exits 1 with no retry" {
        $c = $script:Job.properties.configuration
        $c.triggerType | Should -Be "Manual"
        $c.replicaRetryLimit | Should -Be 0
        $script:Job.properties.template.containers[0].command -join " " | Should -Match "sys.exit\(1\)"
        $script:Job.properties.template.containers[0].PSObject.Properties.Name + $script:Job.properties.template.containers[0].Keys | Should -Not -Contain "env"
        $c.Keys | Should -Not -Contain "secrets"
    }
    It "pulls as its own identity, which gets AcrPull and nothing else besides the starters' grants" {
        $text = Get-Content -Raw (Join-Path $script:Repo "modules/job-fail-drill/main.bicep")
        $text | Should -Match "role: 'AcrPull'"
        ([regex]::Matches($text, "Microsoft.Authorization/roleAssignments")).Count | Should -Be 1 -Because "only the starters' Job Starter grants"
    }
}

Describe "jobs-workbook" {
    It "reads only the workspace and the registered jobs tokens" {
        $script:WorkbookRaw | Should -Not -Match "/subscriptions/"
        $found = [regex]::Matches($script:WorkbookRaw, "__[A-Z_]+__") | ForEach-Object Value | Sort-Object -Unique
        $found | Should -Be @("__REGISTERED_JOBS__", "__WORKSPACE_ID__")
    }
    It "has the registered-jobs grid, the executions grid and execution logs" {
        $wb = $script:WorkbookRaw | ConvertFrom-Json -AsHashtable
        @($wb.items | ForEach-Object name) | Should -Contain "registered-jobs"
        @($wb.items | ForEach-Object name) | Should -Contain "executions"
        @($wb.items | ForEach-Object name) | Should -Contain "execution-logs"
        ($wb.items | Where-Object name -eq "registered-jobs").content.query | Should -Match "not registered"
    }
    It "fills both tokens in main.bicep" {
        $text = Get-Content -Raw (Join-Path $PSScriptRoot "main.bicep")
        $text | Should -Match "'__WORKSPACE_ID__', logAnalyticsWorkspaceId"
        $text | Should -Match "'__REGISTERED_JOBS__', rows"
    }
}

Describe "rg-mdm-dev composes them" {
    It "reads the registered jobs from the engine's jobs.json, never a hand-kept list" {
        Get-Content -Raw (Join-Path $script:Repo "workloads/mdm/nonprod/rg-mdm-dev/main.bicepparam") | Should -Match "param registeredJobs = loadJsonContent\('jobs.json'\).jobs"
    }
    It "grants start on schedule and manual jobs only, and only once the role GUID and principals are set" {
        $script:UnitBicep | Should -Match "if \(!empty\(jobStarterRoleGuid\) && !empty\(runJobPrincipalIds\)\)"
        $script:UnitBicep | Should -Match "filter\(registeredJobs, j => j.triggerType != 'Event'\)"
    }
    It "gives the drill a failure alert, and only the alert-fire-test identity may start it" {
        $script:UnitBicep | Should -Match "module jobFailDrillAlert '../../../../modules/alerts-container-apps-job/main.bicep'"
        $script:UnitBicep | Should -Match "starterPrincipalIds: \[alertFireTestIdentity.outputs.principalId\]"
    }
}
