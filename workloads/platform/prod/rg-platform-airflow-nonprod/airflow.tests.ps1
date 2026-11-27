#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for the non-prod Airflow (ADR-0013 Phase 3). No Azure access
needed; runs in CI.

.DESCRIPTION
Pins what ADR-0013 and Joel's 2026-11-19 answers decided, so it can't drift:
- Airflow's identity holds no role on any job here: Job Starter comes only
  from each job's own unit (decision 7), and only the vault roles and the
  task-log container's writer are assigned in this unit;
- task logs go to an Entra-only blob container (2026-11-24), because the
  api-server can't reach the scheduler's log server in Container Apps;
- the stock image from the mirror registry, Pike's files from this folder
  (airflow/), and no conf/template path into a job;
- the metadata database: password auth (D4, non-prod) with the password in
  Key Vault and never in the template;
- a public UI with Entra sign-in (FAB auth manager), roles per domain;
- every log to law-platform-nonprod (ADR-0014);
- a managed prod-stage unit in Shared Services with a hand-applied grant.

The Python in airflow/ is tested in platform-mcp/tests/test_airflow_runtime.py,
and dags.json by the generator's --check (platform-mcp/tests/test_airflow.py).

Run: Invoke-Pester workloads/platform/prod/rg-platform-airflow-nonprod/airflow.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Root = (Resolve-Path (Join-Path $PSScriptRoot "../../../..")).Path
    $json = & az bicep build-params --file (Join-Path $PSScriptRoot "main.bicepparam") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build-params failed for rg-platform-airflow-nonprod" }
    $built = ($json -join "`n") | ConvertFrom-Json -AsHashtable
    $script:Template = $built.templateJson | ConvertFrom-Json -AsHashtable
    $script:Params = ($built.parametersJson | ConvertFrom-Json -AsHashtable).parameters
    $res = $script:Template.resources
    $script:Resources = if ($res -is [System.Collections.IDictionary]) { @($res.Values) } else { @($res) }
    function Get-Res([string]$Type) { @($script:Resources | Where-Object { $_.type -eq $Type }) }
    # @(): a function returning one item unrolls it.
    $script:App = @(Get-Res "Microsoft.App/containerApps")[0]
    $script:Container = $script:App.properties.template.containers[0]
    $script:Env = @{}; foreach ($e in $script:Container.env) { $script:Env[$e.name] = $e }
    # loadTextContent() compiles to a variable per file: "[variables('$fxv#0')]".
    function Get-Loaded([string]$Ref) { if ($Ref -match "variables\('(.+)'\)") { $script:Template.variables[$Matches[1]] } else { $Ref } }
    $script:Unit = Get-Content (Join-Path $PSScriptRoot "unit.json") -Raw | ConvertFrom-Json -AsHashtable
    $script:Text = Get-Content (Join-Path $PSScriptRoot "main.bicep") -Raw
}

Describe "rg-platform-airflow-nonprod: the non-prod Airflow (ADR-0013 Phase 3)" {
    It "is a managed prod unit in Shared Services, deployed only through deploy-prod.yml with a hand-applied grant" {
        $script:Unit.mode | Should -Be "managed"
        $script:Unit.stage | Should -Be "prod"
        $script:Unit.subscriptionId | Should -Be "dd3b0df5-64b5-4957-91d9-460799751de0"
        $script:Unit.resourceGroup | Should -Be "rg-platform-airflow-nonprod"
        $script:Unit.dependsOn | Should -Contain "platform-prod-rg-platform-logs"
        $granted = Get-Content (Join-Path $script:Root "ci/units/granted-prod-units.txt") | ForEach-Object { $_.Trim() }
        $granted | Should -Contain $script:Unit.name
        $instance = Join-Path $script:Root "modules/iac-deploy-workloads-prod-rg-grant/instances/$($script:Unit.name).bicepparam"
        Test-Path $instance | Should -BeTrue
        (Get-Content $instance -Raw) | Should -Match "APPLIED BY HAND"
    }

    It "runs api-server, scheduler and dag-processor, one replica each, from the mirrored stock image" {
        $script:Template.variables.components.component | Should -Be @("api-server", "scheduler", "dag-processor")
        $script:App.properties.template.scale.minReplicas | Should -Be 1
        $script:App.properties.template.scale.maxReplicas | Should -Be 1 -Because "LocalExecutor runs tasks inside the one scheduler"
        $script:Template.parameters.airflowImage.defaultValue | Should -Match "^crpikebaseimages\.azurecr\.io/apache/airflow:3\.\d+\.\d+-python3\.\d+$"
        $script:Container.image | Should -Match "parameters\('airflowImage'\)"
    }

    It "writes exactly this unit's airflow/ files into AIRFLOW_HOME, and they fit in one environment variable" {
        ($script:Template.variables.files.Keys | Sort-Object) | Should -Be @(
            "dags/dags.json", "dags/pike_dags.py", "pike_bootstrap.py", "pike_roles.py", "plugins/pike_aca.py", "webserver_config.py"
        )
        foreach ($k in $script:Template.variables.files.Keys) {
            Get-Loaded $script:Template.variables.files[$k] | Should -Be (Get-Content (Join-Path $PSScriptRoot "airflow/$k") -Raw) -Because "$k is loaded from airflow/$k"
        }
        $size = 0; foreach ($k in $script:Template.variables.files.Keys) { $size += (Get-Loaded $script:Template.variables.files[$k]).Length }
        $size | Should -BeLessThan 96KB -Because "Linux caps one environment string at 128 KiB"
        $script:Template.variables.writeFiles | Should -Match "PIKE_AIRFLOW_FILES"
        $script:Container.command[2] | Should -Match 'pike_bootstrap\.py'
    }

    It "holds no role on any job: the only roles it assigns are on its own vault and its task-log container" {
        $ra = @(Get-Res "Microsoft.Authorization/roleAssignments")
        $ra.Count | Should -Be 3
        @($ra | Where-Object { $_.scope -match "Microsoft.KeyVault/vaults" }).Count | Should -Be 2
        $blob = @($ra | Where-Object { $_.scope -match "Microsoft.Storage/storageAccounts/blobServices/containers.+logContainerName" })
        $blob.Count | Should -Be 1
        $blob[0].properties.roleDefinitionId | Should -Match "blobDataContributorRoleId"
        $script:Template.variables.blobDataContributorRoleId | Should -Be "ba92f5b4-2d11-453d-a403-e96b0029c9fe" -Because "Storage Blob Data Contributor, on the container only"
        $blob[0].properties.principalId | Should -Match "identity" -Because "Airflow's own identity, never a person or group"
        $script:Text | Should -Not -Match "Microsoft.App/jobs"
        $script:Text | Should -Not -Match "620058a8-7ec4-5a17-a934-4c18c3713864" -Because "Job Starter is granted by each job's unit (ADR-0013 decision 7)"
    }

    It "the grant instance lets the deploy identity assign only those vault and task-log roles" {
        $json = & az bicep build-params --file (Join-Path $script:Root "modules/iac-deploy-workloads-prod-rg-grant/instances/$($script:Unit.name).bicepparam") --stdout 2>$null
        $p = (((($json -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson) | ConvertFrom-Json -AsHashtable).parameters
        ($p.appGrantableRoleIds.value | Sort-Object) | Should -Be @("4633458b-17de-408a-b874-0445c86b69e6", "b86a8fe4-44ce-4948-aee5-eccb2c155cd7", "ba92f5b4-2d11-453d-a403-e96b0029c9fe")
        $p.appResourceGroupName.value | Should -Be "rg-platform-airflow-nonprod"
        @($p.sharedResourceGroups.value).Count | Should -Be 0
    }

    It "keeps the database password out of the template: generated per deploy, stored in Key Vault, read by reference" {
        $script:Template.parameters.databasePassword.type | Should -Be "securestring"
        $script:Template.parameters.databasePassword.defaultValue | Should -Match "newGuid"
        $script:Params.Keys | Should -Not -Contain "databasePassword"
        $script:Params.Keys | Should -Not -Contain "jwtSecret"
        $secrets = (Get-Res "Microsoft.KeyVault/vaults/secrets").name -join " "
        foreach ($n in "airflow-db-password", "airflow-db-conn", "airflow-jwt-secret", "airflow-api-secret-key") { $secrets | Should -Match $n }
        foreach ($s in $script:App.properties.configuration.secrets) {
            $s.ContainsKey("value") | Should -BeFalse -Because "container app secrets are Key Vault references"
            $s.keyVaultUrl | Should -Not -BeNullOrEmpty
        }
        $script:Env["AIRFLOW__DATABASE__SQL_ALCHEMY_CONN"].secretRef | Should -Be "db-conn"
        $script:Env["AIRFLOW__API_AUTH__JWT_SECRET"].secretRef | Should -Be "jwt-secret"
    }

    It "the metadata database: password auth (D4) with Entra on, TLS, geo backup, no HA in non-prod" {
        $pg = @(Get-Res "Microsoft.Resources/deployments" | Where-Object { $_.name -match "serverName" })[0].properties.parameters
        $pg.authConfig.value.passwordAuth | Should -Be "Enabled"
        $pg.authConfig.value.activeDirectoryAuth | Should -Be "Enabled"
        $pg.highAvailability.value | Should -Be "Disabled"
        $pg.geoRedundantBackup.value | Should -Be "Enabled"
        $pg.firewallRules.value.startIpAddress | Should -Be @("0.0.0.0") -Because "Azure-hosted clients only; no public IP range"
    }

    It "signs people in with Entra through the FAB auth manager, behind public ingress" {
        $env = $script:Env
        $env["AIRFLOW__CORE__AUTH_MANAGER"].value | Should -Be "airflow.providers.fab.auth_manager.fab_auth_manager.FabAuthManager"
        $env["AIRFLOW__CORE__EXECUTOR"].value | Should -Be "LocalExecutor"
        $env["AIRFLOW__CORE__LOAD_EXAMPLES"].value | Should -Be "False"
        $env["AIRFLOW__API__EXPOSE_CONFIG"].value | Should -Be "False"
        $env["PIKE_SSO_CLIENT_ID"].value | Should -Match "parameters\('ssoClientId'\)"
        $env.Keys | Should -Not -Contain "_AIRFLOW_WWW_USER_PASSWORD" -Because "no Airflow passwords: Entra only"
        $script:Text | Should -Match "external: true"
        $script:Text | Should -Match "allowInsecure: false"
    }

    It "sends every log to law-platform-nonprod (ADR-0014)" {
        $script:Template.parameters.logAnalyticsWorkspaceName.defaultValue | Should -Be "law-platform-nonprod"
        $script:Template.parameters.logAnalyticsResourceGroupName.defaultValue | Should -Be "rg-platform-logs"
        $script:Text | Should -Match "diagnosticSettings: \[\s*\{ workspaceResourceId: workspace.id \}"
        @(Get-Res "Microsoft.Insights/diagnosticSettings" | Where-Object { $_.scope -match "Microsoft.KeyVault/vaults" }).Count | Should -Be 1 -Because "the vault's; Postgres and the environment set theirs through AVM"
        Test-Path (Join-Path $script:Root "modules/iac-deploy-log-destination-grant/instances/law-platform-nonprod-prod-deploy.bicepparam") | Should -BeTrue
    }

    It "keeps task logs in an Entra-only blob container that the api-server reads (2026-11-24)" {
        $acct = @(Get-Res "Microsoft.Storage/storageAccounts")
        $acct.Count | Should -Be 1
        $acct[0].properties.allowSharedKeyAccess | Should -BeFalse -Because "Entra only: no account keys, no SAS"
        $acct[0].properties.allowBlobPublicAccess | Should -BeFalse
        $acct[0].properties.minimumTlsVersion | Should -Be "TLS1_2"
        @(Get-Res "Microsoft.Storage/storageAccounts/blobServices/containers")[0].properties.publicAccess | Should -Be "None"
        $rule = @(Get-Res "Microsoft.Storage/storageAccounts/managementPolicies")[0].properties.policy.rules[0]
        $rule.definition.actions.baseBlob.delete.daysAfterModificationGreaterThan | Should -Be "[parameters('taskLogRetentionDays')]"
        $script:Template.parameters.taskLogRetentionDays.defaultValue | Should -Be 30
        $script:Env["AIRFLOW__LOGGING__REMOTE_LOGGING"].value | Should -Be "True"
        $script:Env["AIRFLOW__LOGGING__REMOTE_BASE_LOG_FOLDER"].value | Should -Match "^wasb" -Because "airflow_local_settings picks the wasb handler by this prefix"
        $script:Env["AIRFLOW__AZURE_REMOTE_LOGGING__REMOTE_WASB_LOG_CONTAINER"].value | Should -Be "[variables('logContainerName')]"
        $script:Env["AIRFLOW_CONN_WASB_DEFAULT"].value | Should -Not -Match "(?i)key|sas|password|connection_string" -Because "the hook falls back to DefaultAzureCredential and AZURE_CLIENT_ID"
        $script:Env["AZURE_CLIENT_ID"] | Should -Not -BeNullOrEmpty
        @(Get-Res "Microsoft.Insights/diagnosticSettings" | Where-Object { $_.scope -match "blobServices" }).Count | Should -Be 1 -Because "blob access is audited in law-platform-nonprod"
    }

    It "tags everything with the mandatory tags, as non-prod" {
        $tags = $script:Template.variables.tags
        foreach ($k in "CostCenter", "Owner", "Application", "ManagedBy", "Environment") { $tags.Keys | Should -Contain $k }
        $tags.Environment | Should -Be "non-prod"
    }

    It "lists every domain that has a DAG, and the Entra registration has their roles" {
        $dags = Get-Content (Join-Path $PSScriptRoot "airflow/dags/dags.json") -Raw | ConvertFrom-Json -AsHashtable
        $domains = @($dags.dags | ForEach-Object { $_.domain } | Sort-Object -Unique)
        foreach ($d in $domains) { $script:Params.domains.value | Should -Contain $d }
        $entra = Get-Content (Join-Path $script:Root "modules/entra-app-registration/instances/platform-airflow-nonprod.bicepparam") -Raw
        foreach ($d in $script:Params.domains.value) {
            $entra | Should -Match "value: '$d-op'"
            $entra | Should -Match "value: '$d-viewer'"
        }
    }
}
