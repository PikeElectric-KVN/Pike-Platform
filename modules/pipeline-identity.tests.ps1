#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for the ADR-0008 identity and grant modules:
modules/iac-whatif-operator-role, modules/iac-ci-whatif-identity,
modules/iac-deploy-network-joiner-role, modules/iac-deploy-deployment-records-role,
modules/iac-deploy-blob-containers-role, modules/iac-deploy-environment-storage-role,
modules/iac-deploy-workloads-nonprod-rg-grant, modules/iac-deploy-workloads-prod-identity,
modules/iac-deploy-workloads-prod-rg-grant, modules/iac-plan-read-grants,
modules/iac-pim-operator-role, modules/iac-pim-identity and modules/iac-pim-operator-grant. They compile each module with
`az bicep build` and assert on the generated ARM template, so no Azure access
is needed and they run in CI.

.DESCRIPTION
These pin the security properties that matter, so a later edit can't
quietly weaken them:
  - the What-If Operator role grants exactly whatIf + validate, nothing else,
    and no data-plane access;
  - the PR what-if identity gets Reader + that role, and no Contributor or
    any other write-capable built-in role;
  - its OIDC trust stays pull_request-only with immutable org/repo IDs;
  - the Network Joiner role can join and read, never write;
  - the Deployment Records role can only create, read and cancel
    deployment records;
  - the Blob Containers role can only read and write containers, with no
    data actions, no account settings, no keys and no delete;
  - the Environment Storage role can only read an environment and manage
    its storage registrations, and is assigned only on the environment;
  - the workload RG grant gives Contributor only on the app RG and on a
    listed Service Bus namespace, every RBAC Grantor assignment carries its
    ABAC condition (Service Bus Data Sender/Receiver only on a namespace,
    Storage Blob Data Reader/Contributor only on a storage account),
    and no instance lets the deploy identity hand out Owner-level roles.
  - developer read (non-prod, 2026-11-16) assigns only Reader on the app RG
    and Log Analytics Reader on the tier's workspace, only to a group, from
    roles fixed in developer-read.bicep; the prod grant has none, and the
    onboarding identity may make it only for a group;
  - the prod deploy identity assigns itself nothing and trusts only
    environment:prod, and a prod grant instance can't be marked ready while
    its deploy principal is still the placeholder.

modules/modules.tests.ps1 covers live what-if behaviour; it needs Azure and
isn't run in CI.

Run: Invoke-Pester modules/pipeline-identity.tests.ps1 -Output Detailed
#>

BeforeDiscovery {
    # Built-in roles that can write. None may ever be assigned to a plan
    # identity. (-ForEach data is evaluated at discovery, so it lives here.)
    $script:WriteCapableRoleCases = @(
        @{ Id = "b24988ac-6180-42a0-ab88-20f7382dd24c"; Role = "Contributor" }
        @{ Id = "8e3af657-a8ff-443c-a75c-2fe8c4bcb635"; Role = "Owner" }
        @{ Id = "18d7d88d-d35e-4fb5-a5c3-7773c20a72d9"; Role = "User Access Administrator" }
        @{ Id = "f58310d9-a9f6-439a-9e8d-f62e7b41a168"; Role = "Role Based Access Control Administrator" }
    )
}

BeforeAll {
    # Compiled templates hold resources as an array or, with symbolic names
    # (languageVersion 2.0), an object. Handle both.
    function Get-Resources {
        param($Arm, [string]$Type)
        $all = if ($Arm.resources -is [System.Collections.IDictionary]) { $Arm.resources.Values } else { $Arm.resources }
        # Leading comma: stop PowerShell unwrapping a one-element array into
        # the bare hashtable (whose .Count would be its number of keys).
        return ,@($all | Where-Object { $_.type -eq $Type })
    }

    function Get-Arm {
        param([string]$Path)
        $json = & az bicep build --file (Join-Path $PSScriptRoot $Path) --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for $Path" }
        return ($json -join "`n") | ConvertFrom-Json -AsHashtable
    }

    $script:ReaderRoleId = "acdd72a7-3385-48ef-bd42-f606fba81ae7"

    $script:Role = Get-Arm "iac-whatif-operator-role/main.bicep"
    $script:Identity = Get-Arm "iac-ci-whatif-identity/main.bicep"
    $script:IdentityText = $script:Identity | ConvertTo-Json -Depth 50

    $script:Joiner = Get-Arm "iac-deploy-network-joiner-role/main.bicep"
    $script:Grant = Get-Arm "iac-deploy-workloads-nonprod-rg-grant/main.bicep"
    $script:RgGrants = Get-Arm "iac-deploy-workloads-nonprod-rg-grant/rg-grants.bicep"
    $script:ZoneJoin = Get-Arm "iac-deploy-workloads-nonprod-rg-grant/zone-join.bicep"
    $script:NsGrants = Get-Arm "iac-deploy-workloads-nonprod-rg-grant/namespace-grants.bicep"
    $script:Records = Get-Arm "iac-deploy-deployment-records-role/main.bicep"
    $script:StGrants = Get-Arm "iac-deploy-workloads-nonprod-rg-grant/storage-grants.bicep"
    $script:Containers = Get-Arm "iac-deploy-blob-containers-role/main.bicep"
    $script:EnvStorage = Get-Arm "iac-deploy-environment-storage-role/main.bicep"
    $script:EnvStorageGrant = Get-Arm "iac-deploy-workloads-nonprod-rg-grant/environment-storage.bicep"
    $script:EnvReaderGrant = Get-Arm "iac-deploy-workloads-nonprod-rg-grant/environment-reader.bicep"
    $script:DevRead = Get-Arm "iac-deploy-workloads-nonprod-rg-grant/developer-read.bicep"
    $script:LogAnalyticsReaderRoleId = "73c42c96-874c-492b-b04d-ab87d138a893"
}

Describe "modules/iac-whatif-operator-role" {
    BeforeAll {
        $script:RoleRes = Get-Resources $script:Role "Microsoft.Authorization/roleDefinitions"
    }

    It "deploys at management-group scope (one definition per tenant, assignable below it)" {
        $script:Role['$schema'] | Should -Match "managementGroupDeploymentTemplate"
        $script:RoleRes.Count | Should -Be 1
    }

    It "grants exactly deployments/whatIf and deployments/validate, nothing else" {
        $perm = $script:RoleRes[0].properties.permissions
        @($perm).Count | Should -Be 1
        $actions = $script:Role.variables.actions
        ($actions | Sort-Object) | Should -Be @(
            "Microsoft.Resources/deployments/validate/action",
            "Microsoft.Resources/deployments/whatIf/action"
        )
        @($perm[0].notActions).Count | Should -Be 0
    }

    It "grants no data-plane access and no wildcards" {
        $perm = $script:RoleRes[0].properties.permissions[0]
        $perm.ContainsKey("dataActions") | Should -Be $false
        ($script:Role.variables.actions -join " ") | Should -Not -Match "\*"
    }

    It "is a CustomRole whose assignable scopes default to its own management group" {
        $script:RoleRes[0].properties.type | Should -Be "CustomRole"
        $script:Role.parameters.assignableScopes.defaultValue | Should -Match "managementGroup\(\)\.id"
    }
}

Describe "modules/iac-ci-whatif-identity (PR plan identity)" {
    BeforeAll {
        $script:Assignments = Get-Resources $script:Identity "Microsoft.Authorization/roleAssignments"
    }

    It "has exactly two role assignments: Reader and the What-If Operator role" {
        $script:Assignments.Count | Should -Be 2
        $script:Identity.variables.readerRoleId | Should -Be $script:ReaderRoleId
        $defs = $script:Assignments | ForEach-Object { $_.properties.roleDefinitionId }
        ($defs -join " ") | Should -Match "variables\('readerRoleId'\)"
        ($defs -join " ") | Should -Match "parameters\('whatIfOperatorRoleDefinitionGuid'\)"
    }

    # Scoped to OUR assignments and variables on purpose: the AVM
    # managed-identity module embeds a lookup table of built-in role GUIDs
    # (Contributor, Owner and so on) for its optional roleAssignments
    # parameter, so a whole-template text search would always match.
    It "never assigns <Role>, directly or through a variable" -ForEach $script:WriteCapableRoleCases {
        ($script:Identity.variables | ConvertTo-Json -Depth 10) | Should -Not -Match $Id
        ($script:Assignments | ConvertTo-Json -Depth 10) | Should -Not -Match $Id
    }

    It "doesn't hand any roles to the AVM identity module (no roleAssignments parameter)" {
        $avm = @(Get-Resources $script:Identity "Microsoft.Resources/deployments")
        $avm.Count | Should -Be 1
        $avm[0].properties.parameters.Keys | Should -Not -Contain "roleAssignments"
    }

    It "requires the What-If Operator role GUID as a parameter (no default to fall back on)" {
        $p = $script:Identity.parameters.whatIfOperatorRoleDefinitionGuid
        $p | Should -Not -BeNullOrEmpty
        $p.ContainsKey("defaultValue") | Should -Be $false
    }

    It "still trusts only pull_request tokens, with immutable org and repo IDs" {
        $script:IdentityText | Should -Match "github-oidc-pull-request"
        $script:IdentityText | Should -Match ":pull_request"
        $script:IdentityText | Should -Match "parameters\('githubOrgId'\)"
        $script:IdentityText | Should -Match "parameters\('githubRepoId'\)"
        $script:IdentityText | Should -Not -Match ":environment:|refs/heads"
    }
}

Describe "modules/iac-deploy-network-joiner-role" {
    BeforeAll {
        $script:JoinerRes = Get-Resources $script:Joiner "Microsoft.Authorization/roleDefinitions"
    }

    It "deploys one CustomRole at management-group scope, assignable at its own management group by default" {
        $script:Joiner['$schema'] | Should -Match "managementGroupDeploymentTemplate"
        $script:JoinerRes.Count | Should -Be 1
        $script:JoinerRes[0].properties.type | Should -Be "CustomRole"
        $script:Joiner.parameters.assignableScopes.defaultValue | Should -Match "managementGroup\(\)\.id"
    }

    It "grants exactly subnet join (direct and by service endpoint) and private DNS zone join, plus the reads they need" {
        ($script:Joiner.variables.actions | Sort-Object) | Should -Be @(
            "Microsoft.Network/privateDnsZones/join/action",
            "Microsoft.Network/privateDnsZones/read",
            "Microsoft.Network/virtualNetworks/read",
            "Microsoft.Network/virtualNetworks/subnets/join/action",
            "Microsoft.Network/virtualNetworks/subnets/joinViaServiceEndpoint/action",
            "Microsoft.Network/virtualNetworks/subnets/read"
        )
        @($script:JoinerRes[0].properties.permissions[0].notActions).Count | Should -Be 0
    }

    It "can't write or delete anything, has no wildcards and no data-plane access" {
        $text = $script:Joiner.variables.actions -join " "
        $text | Should -Not -Match "/write|/delete|\*"
        $script:JoinerRes[0].properties.permissions[0].ContainsKey("dataActions") | Should -Be $false
    }
}

Describe "modules/iac-deploy-deployment-records-role (plan A4)" {
    BeforeAll {
        $script:RecordsRes = Get-Resources $script:Records "Microsoft.Authorization/roleDefinitions"
    }

    It "deploys one CustomRole at management-group scope, assignable at its own management group by default" {
        $script:Records['$schema'] | Should -Match "managementGroupDeploymentTemplate"
        $script:RecordsRes.Count | Should -Be 1
        $script:RecordsRes[0].properties.type | Should -Be "CustomRole"
        $script:Records.parameters.assignableScopes.defaultValue | Should -Match "managementGroup\(\)\.id"
        $script:Records.parameters.roleName.defaultValue | Should -Be "Pike IaC Deploy Deployment Records"
    }

    It "grants exactly deployments write, read, cancel and operation status read, nothing else" {
        ($script:Records.variables.actions | Sort-Object) | Should -Be @(
            "Microsoft.Resources/deployments/cancel/action",
            "Microsoft.Resources/deployments/operationstatuses/read",
            "Microsoft.Resources/deployments/read",
            "Microsoft.Resources/deployments/write"
        )
        $script:RecordsRes[0].properties.permissions[0].actions | Should -Match "variables\('actions'\)"
        @($script:RecordsRes[0].properties.permissions[0].notActions).Count | Should -Be 0
    }

    It "has no wildcards, no delete, no role assignment action and no data-plane access" {
        $text = $script:Records.variables.actions -join " "
        $text | Should -Not -Match "\*|/delete|Microsoft.Authorization|sharedkeys"
        $script:RecordsRes[0].properties.permissions[0].ContainsKey("dataActions") | Should -Be $false
    }
}

Describe "Service Bus namespace grants (plan A4, namespace-grants.bicep)" {
    BeforeAll {
        # namespace-grants.bicep compiles without symbolic names, so find
        # each assignment by the role it references.
        $script:NsAssignments = Get-Resources $script:NsGrants "Microsoft.Authorization/roleAssignments"
        $script:NsByName = @{}
        foreach ($a in $script:NsAssignments) {
            switch -Regex ($a.properties.roleDefinitionId) {
                "variables\('contributorRoleId'\)" { $script:NsByName["contributor"] = $a }
                "parameters\('grantorRoleGuid'\)" { $script:NsByName["grantor"] = $a }
                "parameters\('deploymentRecordsRoleGuid'\)" { $script:NsByName["deploymentRecords"] = $a }
            }
        }
    }

    It "is off by default: no namespaces and no Deployment Records role GUID unless an instance sets them" {
        $script:Grant.parameters.serviceBusNamespaces.defaultValue.Count | Should -Be 0
        $script:Grant.parameters.deploymentRecordsRoleGuid.defaultValue | Should -Be ""
    }

    It "runs once per listed namespace, in that namespace's resource group" {
        $ng = $script:Grant.resources.namespaceGrants
        $ng.copy.count | Should -Match "parameters\('serviceBusNamespaces'\)"
        $ng.resourceGroup | Should -Match "parameters\('serviceBusNamespaces'\)\[copyIndex\(\)\]\.resourceGroupName"
        $ng.properties.parameters.principalId.value | Should -Match "parameters\('deployPrincipalId'\)"
        $ng.properties.parameters.deploymentRecordsRoleGuid.value | Should -Match "parameters\('deploymentRecordsRoleGuid'\)"
    }

    It "makes exactly three assignments: Contributor, the conditioned Grantor and Deployment Records" {
        $script:NsAssignments.Count | Should -Be 3
        ($script:NsByName.Keys | Sort-Object) | Should -Be @("contributor", "deploymentRecords", "grantor")
    }

    It "scopes Contributor and the Grantor to the namespace, never its resource group" {
        foreach ($k in "contributor", "grantor") {
            $script:NsByName[$k].scope | Should -Match "Microsoft.ServiceBus/namespaces" -Because $k
        }
        $script:NsGrants.variables.contributorRoleId | Should -Be "b24988ac-6180-42a0-ab88-20f7382dd24c"
    }

    It "gives the resource group only the Deployment Records role" {
        $r = $script:NsByName["deploymentRecords"]
        $r.ContainsKey("scope") | Should -Be $false
    }

    It "always conditions the Grantor to Service Bus Data Sender and Data Receiver, and nothing else" {
        $g = $script:NsByName["grantor"]
        $g.properties.conditionVersion | Should -Be "2.0"
        $g.properties.condition | Should -Match "variables\('grantorCondition'\)"
        ($script:NsGrants.variables.serviceBusDataRoleIds | Sort-Object) | Should -Be @(
            "4f6d3b9b-027b-4f4c-9142-0e5a2a2247e0",  # Azure Service Bus Data Receiver
            "69a216fc-b8fb-44d8-bc22-1f3c2cd27a39"   # Azure Service Bus Data Sender
        )
        $script:NsGrants.variables.grantorCondition | Should -Match "ActionMatches\{+''Microsoft.Authorization/roleAssignments/write''\}+"
        $script:NsGrants.variables.grantorCondition | Should -Match "ForAnyOfAnyValues:GuidEquals"
        $script:NsGrants.variables.grantorCondition | Should -Match "variables\('serviceBusDataRoleIds'\)"
    }

    It "doesn't let an instance widen the allowlist (no parameter for it)" {
        $script:NsGrants.parameters.Keys | Should -Not -Contain "grantableRoleIds"
        $script:NsGrants.parameters.Keys | Should -Not -Contain "serviceBusDataRoleIds"
    }

    It "allows exactly the roles modules/service-bus assigns" {
        $types = Get-Content (Join-Path $PSScriptRoot "service-bus/types.bicep") -Raw
        foreach ($id in $script:NsGrants.variables.serviceBusDataRoleIds) { $types | Should -Match $id }
    }

    It "never assigns <Role> through a variable, except Contributor on the namespace" -ForEach $script:WriteCapableRoleCases {
        if ($Role -eq "Contributor") { return }
        ($script:NsGrants.variables | ConvertTo-Json -Depth 10) | Should -Not -Match $Id
    }

    It "adopts live assignment names when given, and otherwise keeps the deterministic default (<Key>)" -ForEach @(
        @{ Key = "contributor" }, @{ Key = "grantor" }, @{ Key = "deploymentRecords" }
    ) {
        $r = $script:NsByName[$Key]
        $r.name | Should -Match "tryGet\(parameters\('assignmentNames'\), '$Key'\)"
        $r.name | Should -Match "guid\("
    }

    It "every instance that lists a namespace also passes the Deployment Records role GUID" {
        foreach ($f in Get-ChildItem (Join-Path $PSScriptRoot "iac-deploy-workloads-nonprod-rg-grant/instances") -Filter *.bicepparam) {
            $json = & az bicep build-params --file $f.FullName --stdout 2>$null
            $LASTEXITCODE | Should -Be 0 -Because "$($f.Name) must compile"
            $p = (($json -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable
            if (-not $p.parameters.ContainsKey("serviceBusNamespaces")) { continue }
            if (@($p.parameters.serviceBusNamespaces.value).Count -eq 0) { continue }
            $p.parameters.deploymentRecordsRoleGuid.value | Should -Not -BeNullOrEmpty -Because $f.Name
        }
    }
}

Describe "modules/iac-deploy-blob-containers-role (plan S-3)" {
    BeforeAll {
        $script:ContainersRes = Get-Resources $script:Containers "Microsoft.Authorization/roleDefinitions"
    }

    It "deploys one CustomRole at management-group scope, assignable at its own management group by default" {
        $script:Containers['$schema'] | Should -Match "managementGroupDeploymentTemplate"
        $script:ContainersRes.Count | Should -Be 1
        $script:ContainersRes[0].properties.type | Should -Be "CustomRole"
        $script:Containers.parameters.assignableScopes.defaultValue | Should -Match "managementGroup\(\)\.id"
        $script:Containers.parameters.roleName.defaultValue | Should -Be "Pike IaC Deploy Blob Containers"
    }

    It "grants exactly account read, blob service read and container read and write, nothing else" {
        ($script:Containers.variables.actions | Sort-Object) | Should -Be @(
            "Microsoft.Storage/storageAccounts/blobServices/containers/read",
            "Microsoft.Storage/storageAccounts/blobServices/containers/write",
            "Microsoft.Storage/storageAccounts/blobServices/read",
            "Microsoft.Storage/storageAccounts/read"
        )
        $script:ContainersRes[0].properties.permissions[0].actions | Should -Match "variables\('actions'\)"
        @($script:ContainersRes[0].properties.permissions[0].notActions).Count | Should -Be 0
    }

    It "has no wildcards, no delete, no keys, no account write and no data-plane access" {
        $text = $script:Containers.variables.actions -join " "
        $text | Should -Not -Match "\*|/delete|listKeys|regenerateKey|Microsoft.Authorization|storageAccounts/write|/action"
        $script:ContainersRes[0].properties.permissions[0].ContainsKey("dataActions") | Should -Be $false
    }
}

Describe "Storage account grants (plan S-3, storage-grants.bicep)" {
    BeforeAll {
        $script:StAssignments = Get-Resources $script:StGrants "Microsoft.Authorization/roleAssignments"
        $script:StByName = @{}
        foreach ($a in $script:StAssignments) {
            switch -Regex ($a.properties.roleDefinitionId) {
                "parameters\('blobContainersRoleGuid'\)" { $script:StByName["blobContainers"] = $a }
                "parameters\('grantorRoleGuid'\)" { $script:StByName["grantor"] = $a }
                "parameters\('deploymentRecordsRoleGuid'\)" { $script:StByName["deploymentRecords"] = $a }
            }
        }
    }

    It "is off by default: no accounts and no Blob Containers role GUID unless an instance sets them" {
        $script:Grant.parameters.storageAccounts.defaultValue.Count | Should -Be 0
        $script:Grant.parameters.blobContainersRoleGuid.defaultValue | Should -Be ""
    }

    It "runs once per listed account, in that account's resource group" {
        $sg = $script:Grant.resources.storageGrants
        $sg.copy.count | Should -Match "parameters\('storageAccounts'\)"
        $sg.resourceGroup | Should -Match "parameters\('storageAccounts'\)\[copyIndex\(\)\]\.resourceGroupName"
        $sg.properties.parameters.principalId.value | Should -Match "parameters\('deployPrincipalId'\)"
        $sg.properties.parameters.deploymentRecordsRoleGuid.value | Should -Match "parameters\('deploymentRecordsRoleGuid'\)"
        $sg.properties.parameters.blobContainersRoleGuid.value | Should -Match "parameters\('blobContainersRoleGuid'\)"
    }

    It "makes exactly three assignments: Blob Containers, the conditioned Grantor and Deployment Records" {
        $script:StAssignments.Count | Should -Be 3
        ($script:StByName.Keys | Sort-Object) | Should -Be @("blobContainers", "deploymentRecords", "grantor")
    }

    It "scopes Blob Containers and the Grantor to the account, never its resource group" {
        foreach ($k in "blobContainers", "grantor") {
            $script:StByName[$k].scope | Should -Match "Microsoft.Storage/storageAccounts" -Because $k
        }
    }

    It "gives the resource group only the Deployment Records role" {
        $script:StByName["deploymentRecords"].ContainsKey("scope") | Should -Be $false
    }

    It "always conditions the Grantor to Storage Blob Data Reader and Contributor, and nothing else" {
        $g = $script:StByName["grantor"]
        $g.properties.conditionVersion | Should -Be "2.0"
        $g.properties.condition | Should -Match "variables\('grantorCondition'\)"
        ($script:StGrants.variables.blobDataRoleIds | Sort-Object) | Should -Be @(
            "2a2b9908-6ea1-4ae2-8e65-a410df84e7d1",  # Storage Blob Data Reader
            "ba92f5b4-2d11-453d-a403-e96b0029c9fe"   # Storage Blob Data Contributor
        )
        $script:StGrants.variables.grantorCondition | Should -Match "ActionMatches\{+''Microsoft.Authorization/roleAssignments/write''\}+"
        $script:StGrants.variables.grantorCondition | Should -Match "ForAnyOfAnyValues:GuidEquals"
        $script:StGrants.variables.grantorCondition | Should -Match "variables\('blobDataRoleIds'\)"
    }

    It "doesn't let an instance widen the allowlist (no parameter for it)" {
        $script:StGrants.parameters.Keys | Should -Not -Contain "grantableRoleIds"
        $script:StGrants.parameters.Keys | Should -Not -Contain "blobDataRoleIds"
    }

    It "allows exactly the roles capabilities/storage grants" {
        $cat = Get-Content (Join-Path $PSScriptRoot "../capabilities/storage/catalog.json") -Raw | ConvertFrom-Json
        ($script:StGrants.variables.blobDataRoleIds | Sort-Object) | Should -Be (@($cat.access.read.roleDefinitionId, $cat.access.readwrite.roleDefinitionId) | Sort-Object)
    }

    It "never assigns <Role>, not even Contributor on the account" -ForEach $script:WriteCapableRoleCases {
        ($script:StGrants | ConvertTo-Json -Depth 30) | Should -Not -Match $Id
    }

    It "adopts live assignment names when given, and otherwise keeps the deterministic default (<Key>)" -ForEach @(
        @{ Key = "blobContainers" }, @{ Key = "grantor" }, @{ Key = "deploymentRecords" }
    ) {
        $r = $script:StByName[$Key]
        $r.name | Should -Match "tryGet\(parameters\('assignmentNames'\), '$Key'\)"
        $r.name | Should -Match "guid\("
    }

    It "every instance that lists an account also passes the Blob Containers and Deployment Records role GUIDs" {
        foreach ($f in Get-ChildItem (Join-Path $PSScriptRoot "iac-deploy-workloads-nonprod-rg-grant/instances") -Filter *.bicepparam) {
            $json = & az bicep build-params --file $f.FullName --stdout 2>$null
            $LASTEXITCODE | Should -Be 0 -Because "$($f.Name) must compile"
            $p = (($json -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable
            if (-not $p.parameters.ContainsKey("storageAccounts")) { continue }
            if (@($p.parameters.storageAccounts.value).Count -eq 0) { continue }
            $p.parameters.deploymentRecordsRoleGuid.value | Should -Not -BeNullOrEmpty -Because $f.Name
            $p.parameters.blobContainersRoleGuid.value | Should -Not -BeNullOrEmpty -Because $f.Name
        }
    }
}

Describe "modules/iac-deploy-workloads-nonprod-rg-grant" {
    BeforeAll {
        $script:RgAssignments = Get-Resources $script:RgGrants "Microsoft.Authorization/roleAssignments"
        $script:ByName = @{}
        $all = if ($script:RgGrants.resources -is [System.Collections.IDictionary]) { $script:RgGrants.resources } else { @{} }
        foreach ($k in $all.Keys) { $script:ByName[$k] = $all[$k] }
        $script:Instances = @(Get-ChildItem (Join-Path $PSScriptRoot "iac-deploy-workloads-nonprod-rg-grant/instances") -Filter *.bicepparam)
    }

    It "deploys at subscription scope and calls the RG grants for the app RG, the shared RG and each zone" {
        $script:Grant['$schema'] | Should -Match "subscriptionDeploymentTemplate"
        $script:Grant.resources.Keys | Should -Contain "appGrants"
        $script:Grant.resources.Keys | Should -Contain "sharedGrants"
        $script:Grant.resources.Keys | Should -Contain "zoneGrants"
        $script:Grant.resources.Keys | Should -Contain "namespaceGrants"
        $script:Grant.resources.Keys | Should -Contain "storageGrants"
    }

    It "creates the app RG only when an instance asks, before granting on it, and never anything else at subscription scope" {
        $script:Grant.parameters.createAppResourceGroup.defaultValue | Should -BeFalse
        $rg = $script:Grant.resources.appResourceGroup
        $rg.type | Should -Be "Microsoft.Resources/resourceGroups"
        $rg.condition | Should -Match "parameters\('createAppResourceGroup'\)"
        $rg.name | Should -Match "parameters\('appResourceGroupName'\)"
        ($script:Grant.resources.appGrants.dependsOn -join " ") | Should -Match "appResourceGroup"
        $direct = @($script:Grant.resources.Values | Where-Object { $_.type -ne "Microsoft.Resources/deployments" })
        $direct.Count | Should -Be 1
    }

    It "grants Contributor on the app RG only: the shared RG call passes no Contributor" {
        $script:Grant.resources.appGrants.properties.parameters.contributorRoleId.value | Should -Match "variables\('contributorRoleId'\)"
        $script:Grant.variables.contributorRoleId | Should -Be "b24988ac-6180-42a0-ab88-20f7382dd24c"
        $script:Grant.resources.sharedGrants.properties.parameters.contributorRoleId.value | Should -Be ""
    }

    It "always attaches the ABAC allowlist condition to the RBAC Grantor assignment" {
        $g = $script:ByName["grantor"]
        $g | Should -Not -BeNullOrEmpty
        $g.properties.conditionVersion | Should -Be "2.0"
        $g.properties.condition | Should -Match "variables\('grantorCondition'\)"
        $script:RgGrants.variables.grantorCondition | Should -Match "ActionMatches\{+''Microsoft.Authorization/roleAssignments/write''\}+"
        $script:RgGrants.variables.grantorCondition | Should -Match "ForAnyOfAnyValues:GuidEquals"
        $script:RgGrants.variables.grantorCondition | Should -Match "parameters\('grantableRoleIds'\)"
    }

    It "requires a non-empty app allowlist, with no default" {
        $script:Grant.parameters.appGrantableRoleIds.minLength | Should -Be 1
        $script:Grant.parameters.appGrantableRoleIds.ContainsKey("defaultValue") | Should -Be $false
    }

    It "assigns Network Joiner at the VNet and zone resources, not their resource groups" {
        $script:ByName["vnetJoiner"].scope | Should -Match "Microsoft.Network/virtualNetworks"
        (Get-Resources $script:ZoneJoin "Microsoft.Authorization/roleAssignments")[0].scope | Should -Match "Microsoft.Network/privateDnsZones"
    }

    It "never assigns <Role> through a variable" -ForEach $script:WriteCapableRoleCases {
        if ($Role -eq "Contributor") { return }  # the app RG grant, pinned above
        foreach ($t in @($script:Grant, $script:RgGrants, $script:ZoneJoin)) {
            ($t.variables | ConvertTo-Json -Depth 10) | Should -Not -Match $Id
        }
    }

    It "has at least one instance" {
        $script:Instances.Count | Should -BeGreaterThan 0
    }

    It "zone-joins.bicep makes main.bicep's zone grants, under the same deployment and assignment names" {
        $zj = Get-Arm "iac-deploy-workloads-nonprod-rg-grant/zone-joins.bicep"
        $zj['$schema'] | Should -Match "subscriptionDeploymentTemplate"
        $zj.resources.zoneGrants.name | Should -Be $script:Grant.resources.zoneGrants.name
        $zj.resources.zoneGrants.properties.template | ConvertTo-Json -Depth 30 | Should -Be ($script:Grant.resources.zoneGrants.properties.template | ConvertTo-Json -Depth 30)
        (Get-Resources $zj "Microsoft.Authorization/roleAssignments").Count | Should -Be 0
    }

    # rg-mdm-dev (2026-11-09, option A): id-iac-onboard-nonprod applies a
    # PIPELINE-APPLIED instance, and it has no rights outside the unit's
    # subscription, so such an instance joins no DNS zone; its zones are in
    # zone-instances/, a cloud team lead's deploy. The split moves rg-mdm-dev's
    # three hub zones without dropping any (nothing to delete).
    It "a pipeline-applied instance joins no DNS zone, and its zones moved to zone-instances/ intact" {
        $applied = @($script:Instances | Where-Object { (Get-Content $_.FullName -TotalCount 1) -like "// PIPELINE-APPLIED by deploy-units' onboard job*" })
        $applied.BaseName | Should -Contain "mdm-nonprod-rg-mdm-dev"
        foreach ($f in $applied) {
            $json = & az bicep build-params --file $f.FullName --stdout 2>$null
            $LASTEXITCODE | Should -Be 0
            $p = ((($json -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
            if ($p.ContainsKey("privateDnsZoneIds")) { @($p.privateDnsZoneIds.value).Count | Should -Be 0 -Because $f.Name }
            $p.ContainsKey("createAppResourceGroup") | Should -BeFalse -Because "$($f.Name)'s group already exists"
            $p.appResourceGroupLocation.value | Should -Not -BeNullOrEmpty -Because "the onboard job deploys at that location"
        }
        $json = & az bicep build-params --file (Join-Path $PSScriptRoot "iac-deploy-workloads-nonprod-rg-grant/zone-instances/mdm-nonprod-rg-mdm-dev.bicepparam") --stdout 2>$null
        $LASTEXITCODE | Should -Be 0
        $z = ((($json -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
        # Case-sensitive: the assignment names are guid()s of these IDs, as live.
        ($z.privateDnsZoneIds.value | Sort-Object) | Should -BeExactly @(
            "/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/privateDnsZones/privatelink.blob.core.windows.net"
            "/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-dns-privatelink/providers/Microsoft.Network/privateDnsZones/privatelink.eastus2.azurecontainerapps.io"
            "/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-dns-privatelink/providers/Microsoft.Network/privateDnsZones/privatelink.postgres.database.azure.com"
        )
        $z.deployPrincipalId.value | Should -Be "ad0f642c-9314-4de3-a409-c43085552016"
        $z.networkJoinerRoleGuid.value | Should -Be "c633f96c-2bfc-5e9d-b624-624da7fa3026"
    }

    It "no instance lets the deploy identity assign Owner, User Access Administrator, RBAC Administrator or the Grantor itself" {
        foreach ($f in $script:Instances) {
            $json = & az bicep build-params --file $f.FullName --stdout 2>$null
            $LASTEXITCODE | Should -Be 0 -Because "$($f.Name) must compile"
            $p = (($json -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable
            $sharedAllowed = @($p.parameters.sharedResourceGroups.value | ForEach-Object { $_.grantableRoleIds })
            $allowed = @($p.parameters.appGrantableRoleIds.value) + $sharedAllowed
            $allowed.Count | Should -BeGreaterThan 0 -Because "$($f.Name) must have been read"
            $forbidden = @(
                "8e3af657-a8ff-443c-a75c-2fe8c4bcb635",  # Owner
                "18d7d88d-d35e-4fb5-a5c3-7773c20a72d9",  # User Access Administrator
                "f58310d9-a9f6-439a-9e8d-f62e7b41a168",  # Role Based Access Control Administrator
                $p.parameters.grantorRoleGuid.value
            )
            foreach ($id in $forbidden) { $allowed | Should -Not -Contain $id -Because "$($f.Name)" }
            $sharedAllowed | Should -Not -Contain "b24988ac-6180-42a0-ab88-20f7382dd24c" -Because "$($f.Name): Contributor in a shared RG would make it a pipeline deploy"
        }
    }

    It "adopts live assignment names when given, and otherwise keeps the deterministic default (<Key>)" -ForEach @(
        @{ Key = "contributor" }, @{ Key = "grantor" }, @{ Key = "vnetJoiner" }, @{ Key = "planReader" }, @{ Key = "planWhatIf" }
    ) {
        $r = $script:ByName[$Key]
        $r.name | Should -Match "tryGet\(parameters\('assignmentNames'\), '$Key'\)"
        $r.name | Should -Match "guid\("
    }

    It "passes each shared RG's names, allowlist and plan switch, and never Contributor there" {
        $sg = $script:Grant.resources.sharedGrants
        $sg.copy.count | Should -Match "parameters\('sharedResourceGroups'\)"
        $sg.properties.parameters.contributorRoleId.value | Should -Be ""
        $sg.properties.parameters.grantableRoleIds.value | Should -Match "grantableRoleIds"
        $sg.properties.parameters.assignmentNames.value | Should -Match "'assignmentNames'"
        # plan defaults to true when omitted
        $sg.properties.parameters.planPrincipalId | Should -Match "coalesce\(tryGet\(parameters\('sharedResourceGroups'\)\[copyIndex\(\)\], 'plan'\), true\(\)\)"
    }

    It "registers environment storage only with the role passed in, only for a shared RG that names an environment (#349 SS-5)" {
        $e = $script:Grant.resources.environmentStorageGrants
        $e.properties.parameters.environmentStorageRoleGuid.value | Should -Match "parameters\('environmentStorageRoleGuid'\)"
        $e.properties.parameters.principalId.value | Should -Match "parameters\('deployPrincipalId'\)"
        $e.condition | Should -Match "managedEnvironmentName"
        $e.copy.count | Should -Match "parameters\('sharedResourceGroups'\)"
        $script:Grant.parameters.environmentStorageRoleGuid.defaultValue | Should -Be ""
    }

    It "gives Reader on an environment only for a shared RG that names one to read, to the deploy and plan identities (job run alerts)" {
        $e = $script:Grant.resources.environmentReaders
        $e.condition | Should -Match "readEnvironmentName"
        $e.copy.count | Should -Match "parameters\('sharedResourceGroups'\)"
        $e.properties.parameters.deployPrincipalId.value | Should -Match "parameters\('deployPrincipalId'\)"
        $e.properties.parameters.planPrincipalId.value | Should -Match "parameters\('planPrincipalId'\)"
    }

    It "an instance that names an environment uses the Environment Storage role, on its own tier's environment" {
        foreach ($f in Get-ChildItem (Join-Path $PSScriptRoot "iac-deploy-workloads-nonprod-rg-grant/instances") -Filter *.bicepparam) {
            $json = & az bicep build-params --file $f.FullName --stdout 2>$null
            $LASTEXITCODE | Should -Be 0 -Because "$($f.Name) must compile"
            $p = ((($json -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
            $envs = @($p.sharedResourceGroups.value | Where-Object { $_.ContainsKey("managedEnvironmentName") })
            if ($envs.Count -eq 0) { continue }
            $p.environmentStorageRoleGuid.value | Should -Be "93ca469d-0dec-553a-9d4b-e185fefef202" -Because "$($f.Name): Pike IaC Deploy Environment Storage, guid(mg-pikeroot, roleName)"
            foreach ($s in $envs) {
                $tier = $s.name -replace '^rg-fieldservices-', ''
                $s.managedEnvironmentName | Should -Be "cae-fieldservices-$tier-eastus2-001" -Because "$($f.Name): the environment in $($s.name)"
            }
        }
    }
}

# Joel, 2026-11-16: a workload request's developers group gets standing read
# in non-prod only. The roles are fixed in developer-read.bicep, so no
# instance (or request) can turn this into a write, data-plane, Key Vault or
# secret role, or point it at a person.
Describe "developer read (developer-read.bicep, non-prod only)" {
    BeforeAll {
        $script:DevAssignments = Get-Resources $script:DevRead "Microsoft.Authorization/roleAssignments"
    }

    It "takes only a principal and a workspace name: never a role" {
        ($script:DevRead.parameters.Keys | Sort-Object) | Should -Be @("principalId", "workspaceName")
        $script:DevRead.parameters.workspaceName.defaultValue | Should -Be ""
    }

    It "assigns exactly Reader and Log Analytics Reader, from fixed variables" {
        $script:DevRead.variables.readerRoleId | Should -Be $script:ReaderRoleId
        $script:DevRead.variables.logAnalyticsReaderRoleId | Should -Be $script:LogAnalyticsReaderRoleId
        $script:DevAssignments.Count | Should -Be 2
        $roles = @($script:DevAssignments | ForEach-Object { $_.properties.roleDefinitionId })
        $roles | Should -Match "variables\('(readerRoleId|logAnalyticsReaderRoleId)'\)"
        ($script:DevRead.variables.Keys | Sort-Object) | Should -Be @("logAnalyticsReaderRoleId", "readerRoleId")
    }

    It "never names <Role> or any data, Key Vault or secret role" -ForEach $script:WriteCapableRoleCases {
        $text = $script:DevRead | ConvertTo-Json -Depth 50
        $text | Should -Not -Match $Id
        foreach ($other in @(
            "4633458b-17de-408a-b874-0445c86b69e6",  # Key Vault Secrets User
            "b86a8fe4-44ce-4948-aee5-eccb2c155cd7",  # Key Vault Secrets Officer
            "00482a5a-887f-4fb3-b363-3b7fe8e74483",  # Key Vault Administrator
            "ba92f5b4-2d11-453d-a403-e96b0029c9fe",  # Storage Blob Data Contributor
            "2a2b9908-6ea1-4ae2-8e65-a410df84e7d1",  # Storage Blob Data Reader
            "92aaf0da-9dab-42b6-94a3-d43ce8d16293"   # Log Analytics Contributor
        )) { $text | Should -Not -Match $other }
    }

    It "assigns to a group only" {
        foreach ($a in $script:DevAssignments) { $a.properties.principalType | Should -Be "Group" }
    }

    It "puts Reader on the resource group and Log Analytics Reader on the workspace resource itself" {
        $rg = $script:DevAssignments | Where-Object { $_.properties.roleDefinitionId -match "readerRoleId'\)" -and $_.properties.roleDefinitionId -notmatch "logAnalytics" }
        $rg.condition | Should -Match "empty\(parameters\('workspaceName'\)\)"
        $rg.ContainsKey("scope") | Should -BeFalse
        $ws = $script:DevAssignments | Where-Object { $_.properties.roleDefinitionId -match "logAnalyticsReaderRoleId" }
        $ws.scope | Should -Match "Microsoft.OperationalInsights/workspaces"
        $ws.condition | Should -Match "not\(empty\(parameters\('workspaceName'\)\)\)"
    }

    It "names each assignment guid(scope, group, role), so a re-deploy is a no-op" {
        foreach ($a in $script:DevAssignments) { $a.name | Should -Match "^\[guid\(.*parameters\('principalId'\), variables\('(readerRoleId|logAnalyticsReaderRoleId)'\)\)\]$" }
    }

    It "main.bicep grants it only when a group is given, passing the group and the workspace and nothing else" {
        $script:Grant.parameters.developerGroupPrincipalId.defaultValue | Should -Be ""
        $script:Grant.parameters.developerWorkspaceId.defaultValue | Should -Be ""
        foreach ($k in "developerResourceGroupRead", "developerWorkspaceRead") {
            $m = $script:Grant.resources[$k]
            $m.condition | Should -Match "not\(empty\(parameters\('developerGroupPrincipalId'\)\)\)"
            $m.properties.parameters.principalId.value | Should -Be "[parameters('developerGroupPrincipalId')]"
            ($m.properties.parameters.Keys | Where-Object { $_ -notin "principalId", "workspaceName" }).Count | Should -Be 0
        }
        $script:Grant.resources.developerResourceGroupRead.properties.parameters.ContainsKey("workspaceName") | Should -BeFalse
        $script:Grant.resources.developerResourceGroupRead.resourceGroup | Should -Match "parameters\('appResourceGroupName'\)"
    }

    It "is a non-prod grant only: the prod grant has no developer read" {
        $prod = Get-Arm "iac-deploy-workloads-prod-rg-grant/main.bicep"
        ($prod | ConvertTo-Json -Depth 50) | Should -Not -Match "developer"
        Test-Path (Join-Path $PSScriptRoot "iac-deploy-workloads-prod-rg-grant/developer-read.bicep") | Should -BeFalse
    }

    It "no grant instance, prod or non-prod, grants developer read to anything but the tier's own workspace" {
        foreach ($f in Get-ChildItem (Join-Path $PSScriptRoot "iac-deploy-workloads-prod-rg-grant/instances") -Filter *.bicepparam) {
            # Parameters, not prose: a rendered prod instance says "No developer read".
            Get-Content $f.FullName -Raw | Should -Not -Match "param developer" -Because $f.Name
        }
        $domain = Get-Content (Join-Path $PSScriptRoot "../domains/field-services.json") -Raw | ConvertFrom-Json -AsHashtable
        foreach ($f in Get-ChildItem (Join-Path $PSScriptRoot "iac-deploy-workloads-nonprod-rg-grant/instances") -Filter *.bicepparam) {
            $json = & az bicep build-params --file $f.FullName --stdout 2>$null
            $LASTEXITCODE | Should -Be 0 -Because "$($f.Name) must compile"
            $p = ((($json -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
            if (-not $p.ContainsKey("developerGroupPrincipalId")) { continue }
            $tier = $p.appResourceGroupName.value -replace '^.*-', ''
            $p.developerWorkspaceId.value | Should -Be $domain.tiers[$tier].logAnalyticsWorkspaceId -Because $f.Name
        }
    }
}

# Granted units and grant instances must match one to one (2026-11-03,
# storage self-service WP D). #293's deploy was blocked because a unit had
# been granted by hand, with its plan identity grants missed, and nothing in
# the repo said what it should have had.
Describe "modules/iac-plan-read-grants (plan identity read access on the adopted estate)" {
    BeforeAll {
        $script:ReadMain = Get-Arm "iac-plan-read-grants/main.bicep"
        $script:ReadGrantModules = @{
            mg  = Get-Arm "iac-plan-read-grants/grant-mg.bicep"
            sub = Get-Arm "iac-plan-read-grants/grant-sub.bicep"
        }
        $json = & az bicep build-params --file (Join-Path $PSScriptRoot "iac-plan-read-grants/instances/iac-plan-main.bicepparam") --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "iac-plan-main.bicepparam must compile" }
        $script:PlanMain = ((($json -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
    }

    It "deploys at management-group scope and assigns nothing itself (only through its grant modules)" {
        $script:ReadMain['$schema'] | Should -Match "managementGroupDeploymentTemplate"
        (Get-Resources $script:ReadMain "Microsoft.Authorization/roleAssignments").Count | Should -Be 0
    }

    It "requires both What-If Operator role GUIDs (no default to fall back on)" {
        foreach ($n in "whatIfOperatorRoleGuid", "whatIfOperatorTenantRootRoleGuid") {
            $script:ReadMain.parameters[$n].ContainsKey("defaultValue") | Should -Be $false -Because $n
        }
    }

    It "grants exactly Reader and the What-If Operator role at each <_> scope" -ForEach @("mg", "sub") {
        $arm = $script:ReadGrantModules[$_]
        $a = Get-Resources $arm "Microsoft.Authorization/roleAssignments"
        $a.Count | Should -Be 2
        $arm.variables.readerRoleId | Should -Be $script:ReaderRoleId
        $defs = ($a | ForEach-Object { $_.properties.roleDefinitionId }) -join " "
        $defs | Should -Match "variables\('readerRoleId'\)"
        $defs | Should -Match "parameters\('whatIfRoleGuid'\)"
    }

    It "never assigns <Role> in a grant module" -ForEach $script:WriteCapableRoleCases {
        foreach ($arm in $script:ReadGrantModules.Values) {
            ($arm | ConvertTo-Json -Depth 20) | Should -Not -Match $Id
        }
    }

    It "grants id-iac-plan-main, not the PR identity (whose token any repo writer can reach)" {
        $script:PlanMain.principalId.value | Should -Be "90656269-0397-4a88-96a2-84d8db15fe8c"
    }

    It "never grants at mg-pikeroot or the tenant root (management groups only once fully adopted)" {
        $names = $script:PlanMain.managementGroups.value | ForEach-Object { $_.name }
        $names | Should -Not -Contain "mg-pikeroot"
        $names | Should -Not -Contain "9fbce44f-d64c-4f7e-bbe0-19479c36278b"
    }

    It "lists each scope once" {
        $names = @($script:PlanMain.managementGroups.value | ForEach-Object { $_.name })
        $ids = @($script:PlanMain.subscriptions.value | ForEach-Object { $_.id })
        ($names | Select-Object -Unique).Count | Should -Be $names.Count
        ($ids | Select-Object -Unique).Count | Should -Be $ids.Count
    }

    It "uses the tenant-root role variant only for scopes outside mg-pikeroot" {
        $outside = @($script:PlanMain.managementGroups.value + $script:PlanMain.subscriptions.value |
            Where-Object { $_.outsidePikeRoot } | ForEach-Object { if ($_.name) { $_.name } else { $_.id } })
        $outside | Sort-Object | Should -Be (@(
            "196c414f-5ca3-4acf-8161-f81d55500a89" # Azure DevTest subscription 1 (tenant root)
            "51d269a4-7274-4e65-8229-91b4e11a3d40" # RW - Sandbox (tenant root)
            "mg-electriccode"
        ) | Sort-Object)
    }
}

Describe "every granted unit has a grant instance" {
    BeforeAll {
        $root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
        # Granted by the identity modules themselves (their home RG), not an instance.
        $script:IdentityHomeUnits = @("field-services-nonprod-rg-pike-dev-sandbox")
        $script:Granted = @(Get-Content (Join-Path $root "ci/units/granted-nonprod-units.txt") |
            ForEach-Object { $_.Trim() } | Where-Object { $_ -and -not $_.StartsWith("#") })
        $script:Units = @{}
        foreach ($f in Get-ChildItem (Join-Path $root "workloads") -Recurse -Filter unit.json) {
            $u = Get-Content $f.FullName -Raw | ConvertFrom-Json -AsHashtable
            $script:Units[$u.name] = $u
        }
        $script:InstanceParams = @{}
        foreach ($f in Get-ChildItem (Join-Path $PSScriptRoot "iac-deploy-workloads-nonprod-rg-grant/instances") -Filter *.bicepparam) {
            $json = & az bicep build-params --file $f.FullName --stdout 2>$null
            if ($LASTEXITCODE -ne 0) { throw "$($f.Name) must compile" }
            $script:InstanceParams[$f.BaseName] = ((($json -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
        }
    }

    It "has an instance named after each granted unit" {
        foreach ($u in $script:Granted) {
            if ($script:IdentityHomeUnits -contains $u) { continue }
            $script:InstanceParams.Keys | Should -Contain $u -Because "$u is in granted-nonprod-units.txt"
        }
    }

    It "lists every instance's unit in granted-nonprod-units.txt" {
        foreach ($n in $script:InstanceParams.Keys) { $script:Granted | Should -Contain $n }
    }

    It "grants the unit's own resource group" {
        foreach ($n in $script:InstanceParams.Keys) {
            $script:Units.Keys | Should -Contain $n -Because "an instance must name a real unit"
            $script:InstanceParams[$n].appResourceGroupName.value | Should -Be $script:Units[$n].resourceGroup -Because $n
        }
    }

    It "gives every instance the plan identity, so the pre-deploy what-if can read the unit" {
        foreach ($n in $script:InstanceParams.Keys) {
            $script:InstanceParams[$n].planPrincipalId.value | Should -Not -BeNullOrEmpty -Because $n
        }
    }
}

# Prod stage (docs/plans/prod-stage.md PS-1/PS-2, 2026-11-11): the prod
# deploy identity trusts only the `prod` environment and assigns itself
# nothing; each prod app RG's grant is a reviewed instance a cloud team lead
# applies (D2), with the same conditioned Grantor as non-prod.
Describe "modules/iac-deploy-workloads-prod-identity (plan PS-1)" {
    BeforeAll {
        $script:ProdIdentity = Get-Arm "iac-deploy-workloads-prod-identity/main.bicep"
        $script:ProdAvm = @(Get-Resources $script:ProdIdentity "Microsoft.Resources/deployments")
    }

    It "assigns no roles, not even on its own resource group (grants come from the prod grant instances)" {
        (Get-Resources $script:ProdIdentity "Microsoft.Authorization/roleAssignments").Count | Should -Be 0
        $script:ProdAvm.Count | Should -Be 1
        $script:ProdAvm[0].properties.parameters.Keys | Should -Not -Contain "roleAssignments"
        $script:ProdIdentity.variables.Keys | Should -Not -Contain "contributorRoleId"
    }

    It "has exactly one federated credential, whose subject is exactly environment:prod with immutable IDs" {
        $fics = @($script:ProdAvm[0].properties.parameters.federatedIdentityCredentials.value)
        $fics.Count | Should -Be 1
        $fics[0].name | Should -Be "github-oidc-environment-prod"
        $fics[0].issuer | Should -Be "https://token.actions.githubusercontent.com"
        @($fics[0].audiences) | Should -Be @("api://AzureADTokenExchange")
        $fics[0].subject | Should -BeExactly "[format('repo:{0}@{1}/{2}@{3}:environment:prod', parameters('githubOrg'), parameters('githubOrgId'), parameters('githubRepo'), parameters('githubRepoId'))]"
    }

    It "trusts PikeElectric/pike-platform by default and requires the numeric IDs (GAPS.md #53)" {
        $script:ProdIdentity.parameters.githubOrg.defaultValue | Should -Be "PikeElectric"
        $script:ProdIdentity.parameters.githubRepo.defaultValue | Should -Be "pike-platform"
        foreach ($n in "githubOrgId", "githubRepoId") {
            $script:ProdIdentity.parameters[$n].ContainsKey("defaultValue") | Should -Be $false -Because $n
        }
    }

    It "is named id-iac-deploy-workloads-prod-*, distinct from the non-prod identity" {
        $script:ProdIdentity.parameters.workloadName.defaultValue | Should -Be "iac-deploy-workloads-prod"
        $script:ProdIdentity.parameters.environment.defaultValue | Should -Be "prod"
    }
}

# docs/plans/app-session-share.md D3 (SS-1): the prod deploy identity
# registers a unit's NFS session share on the domain's shared environment,
# whose RG is a cloud-team deploy. The role reaches storage registrations
# and nothing else on the environment, so it can't change the environment
# or any app in it, as Container Apps Contributor could.
Describe "modules/iac-deploy-environment-storage-role (#349 SS-1)" {
    BeforeAll {
        $script:EnvStorageRes = Get-Resources $script:EnvStorage "Microsoft.Authorization/roleDefinitions"
    }

    It "deploys one CustomRole at management-group scope, assignable at its own management group by default" {
        $script:EnvStorage['$schema'] | Should -Match "managementGroupDeploymentTemplate"
        $script:EnvStorageRes.Count | Should -Be 1
        $script:EnvStorageRes[0].properties.type | Should -Be "CustomRole"
        $script:EnvStorage.parameters.assignableScopes.defaultValue | Should -Match "managementGroup\(\)\.id"
        $script:EnvStorage.parameters.roleName.defaultValue | Should -Be "Pike IaC Deploy Environment Storage"
    }

    It "grants exactly environment read and storage registration read, write and delete" {
        ($script:EnvStorage.variables.actions | Sort-Object) | Should -Be @(
            "Microsoft.App/managedEnvironments/read",
            "Microsoft.App/managedEnvironments/storages/delete",
            "Microsoft.App/managedEnvironments/storages/read",
            "Microsoft.App/managedEnvironments/storages/write"
        )
        $script:EnvStorageRes[0].properties.permissions[0].actions | Should -Match "variables\('actions'\)"
        @($script:EnvStorageRes[0].properties.permissions[0].notActions).Count | Should -Be 0
    }

    It "has no wildcards, no environment or app write, no actions and no data-plane access" {
        $text = $script:EnvStorage.variables.actions -join " "
        $text | Should -Not -Match "\*|/action|containerApps|Microsoft.Authorization|managedEnvironments/write|managedEnvironments/delete"
        $script:EnvStorageRes[0].properties.permissions[0].ContainsKey("dataActions") | Should -Be $false
    }

    It "is assigned at the environment resource, not its resource group, with only the role passed in" {
        $a = @(Get-Resources $script:EnvStorageGrant "Microsoft.Authorization/roleAssignments")
        $a.Count | Should -Be 1
        $a[0].scope | Should -Match "Microsoft.App/managedEnvironments"
        $a[0].properties.roleDefinitionId | Should -Match "parameters\('environmentStorageRoleGuid'\)"
        $a[0].properties.principalId | Should -Match "parameters\('principalId'\)"
        $a[0].properties.principalType | Should -Be "ServicePrincipal"
    }
}

Describe "environment-reader.bicep (job run alerts; Joel, 2026-11-20)" {
    It "assigns Reader, and only Reader, at the environment resource, not its resource group" {
        $a = Get-Resources $script:EnvReaderGrant "Microsoft.Authorization/roleAssignments"
        $a.Count | Should -Be 2
        foreach ($r in $a) {
            $r.scope | Should -Match "Microsoft.App/managedEnvironments"
            $r.properties.roleDefinitionId | Should -Match "variables\('readerRoleId'\)"
            $r.properties.principalType | Should -Be "ServicePrincipal"
        }
        ($a | ForEach-Object { $_.properties.principalId }) -join " " | Should -Match "deployPrincipalId.*planPrincipalId"
        $script:EnvReaderGrant.variables.readerRoleId | Should -Be "acdd72a7-3385-48ef-bd42-f606fba81ae7"
    }

    It "gives the plan identity Reader only when one is passed" {
        $plan = @((Get-Resources $script:EnvReaderGrant "Microsoft.Authorization/roleAssignments") | Where-Object { "$($_.properties.principalId)" -match "planPrincipalId" })
        $plan[0].condition | Should -Match "planPrincipalId"
    }
}

Describe "modules/iac-deploy-workloads-prod-rg-grant (plan PS-2)" {
    BeforeAll {
        $script:ProdGrant = Get-Arm "iac-deploy-workloads-prod-rg-grant/main.bicep"
        $script:ProdInstanceDir = Join-Path $PSScriptRoot "iac-deploy-workloads-prod-rg-grant/instances"
        $script:ProdInstances = @{}
        $script:ProdInstanceFirstLine = @{}
        foreach ($f in Get-ChildItem $script:ProdInstanceDir -Filter *.bicepparam) {
            $json = & az bicep build-params --file $f.FullName --stdout 2>$null
            if ($LASTEXITCODE -ne 0) { throw "$($f.Name) must compile" }
            $script:ProdInstances[$f.BaseName] = ((($json -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
            $script:ProdInstanceFirstLine[$f.BaseName] = Get-Content $f.FullName -TotalCount 1
        }
        $root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
        $script:GrantedProd = @(Get-Content (Join-Path $root "ci/units/granted-prod-units.txt") |
            ForEach-Object { $_.Trim() } | Where-Object { $_ -and -not $_.StartsWith("#") })
        $script:ProdUnits = @{}
        foreach ($f in Get-ChildItem (Join-Path $root "workloads") -Recurse -Filter unit.json) {
            $u = Get-Content $f.FullName -Raw | ConvertFrom-Json -AsHashtable
            $script:ProdUnits[$u.name] = $u
        }
        $script:ZeroGuid = "00000000-0000-0000-0000-000000000000"
        $script:Forbidden = @(
            "8e3af657-a8ff-443c-a75c-2fe8c4bcb635",  # Owner
            "18d7d88d-d35e-4fb5-a5c3-7773c20a72d9",  # User Access Administrator
            "f58310d9-a9f6-439a-9e8d-f62e7b41a168",  # Role Based Access Control Administrator
            "1511c028-8911-562d-b6cd-cf3249619afe"   # Pike IaC Deploy RBAC Grantor itself
        )
    }

    It "deploys at subscription scope: the app RG and the grant modules, nothing else" {
        $script:ProdGrant['$schema'] | Should -Match "subscriptionDeploymentTemplate"
        ($script:ProdGrant.resources.Keys | Sort-Object) | Should -Be @("appGrants", "appResourceGroup", "environmentReaders", "environmentStorageGrants", "sharedGrants", "zoneGrants")
        $rg = $script:ProdGrant.resources.appResourceGroup
        $rg.type | Should -Be "Microsoft.Resources/resourceGroups"
        $rg.condition | Should -Match "parameters\('createAppResourceGroup'\)"
        ($script:ProdGrant.resources.appGrants.dependsOn -join " ") | Should -Match "appResourceGroup"
    }

    It "has no Service Bus or storage grants" {
        foreach ($n in "serviceBusNamespaces", "storageAccounts", "deploymentRecordsRoleGuid", "blobContainersRoleGuid") {
            $script:ProdGrant.parameters.Keys | Should -Not -Contain $n
        }
    }

    It "uses the non-prod module's rg-grants.bicep and zone-join.bicep unchanged, so both stages make the same pinned assignments (<_>)" -ForEach @("appGrants", "sharedGrants", "zoneGrants") {
        $prod = $script:ProdGrant.resources[$_].properties.template | ConvertTo-Json -Depth 30
        $nonprod = $script:Grant.resources[$_].properties.template | ConvertTo-Json -Depth 30
        $prod | Should -Be $nonprod
    }

    It "grants Contributor on the app RG only: the shared RG calls pass no Contributor, and the app RG call no VNet" {
        $script:ProdGrant.resources.appGrants.properties.parameters.contributorRoleId.value | Should -Match "variables\('contributorRoleId'\)"
        $script:ProdGrant.variables.contributorRoleId | Should -Be "b24988ac-6180-42a0-ab88-20f7382dd24c"
        $sg = $script:ProdGrant.resources.sharedGrants.properties.parameters
        $sg.contributorRoleId.value | Should -Be ""
        $script:ProdGrant.resources.appGrants.properties.parameters.Keys | Should -Not -Contain "vnetName"
    }

    # PV-1 (docs/plans/prod-vault-private-endpoint.md): a prod unit's private
    # endpoints join a shared RG's subnet and register in a private DNS zone.
    # The only role either join uses is the Network Joiner, which reads and
    # joins and can't write a VNet, subnet, zone or record.
    It "joins VNets and zones only with the Network Joiner role passed in, never a hard-coded role" {
        $script:ProdGrant.resources.sharedGrants.properties.parameters.networkJoinerRoleGuid.value | Should -Match "parameters\('networkJoinerRoleGuid'\)"
        $script:ProdGrant.resources.zoneGrants.properties.parameters.networkJoinerRoleGuid.value | Should -Match "parameters\('networkJoinerRoleGuid'\)"
        $script:ProdGrant.resources.zoneGrants.copy.count | Should -Match "parameters\('privateDnsZoneIds'\)"
    }

    It "an instance that joins a VNet or zone names the Network Joiner role and nothing else" {
        foreach ($n in $script:ProdInstances.Keys) {
            $p = $script:ProdInstances[$n]
            $joins = @($p.sharedResourceGroups.value | Where-Object { $_.ContainsKey("vnetName") }).Count + @($p.privateDnsZoneIds.value).Count
            if ($joins -eq 0) { continue }
            $p.networkJoinerRoleGuid.value | Should -Be "c633f96c-2bfc-5e9d-b624-624da7fa3026" -Because "${n}: Pike IaC Deploy Network Joiner"
            foreach ($z in @($p.privateDnsZoneIds.value)) {
                $z | Should -Match "^/subscriptions/[0-9a-f-]{36}/resourceGroups/[^/]+/providers/Microsoft\.Network/privateDnsZones/privatelink\.[^/]+$" -Because "${n}: a full privatelink zone ID"
            }
        }
    }

    It "gives Reader on an environment only for a shared RG that names one to read (job run alerts)" {
        $e = $script:ProdGrant.resources.environmentReaders
        $e.condition | Should -Match "readEnvironmentName"
        $e.properties.parameters.deployPrincipalId.value | Should -Match "parameters\('deployPrincipalId'\)"
    }

    It "registers environment storage only with the role passed in, only for a shared RG that names an environment" {
        $e = $script:ProdGrant.resources.environmentStorageGrants
        $e.properties.parameters.environmentStorageRoleGuid.value | Should -Match "parameters\('environmentStorageRoleGuid'\)"
        $e.properties.parameters.principalId.value | Should -Match "parameters\('deployPrincipalId'\)"
        $e.condition | Should -Match "managedEnvironmentName"
        $e.copy.count | Should -Match "parameters\('sharedResourceGroups'\)"
    }

    It "an instance that names an environment uses the Environment Storage role and nothing else" {
        foreach ($n in $script:ProdInstances.Keys) {
            $p = $script:ProdInstances[$n]
            if (@($p.sharedResourceGroups.value | Where-Object { $_.ContainsKey("managedEnvironmentName") }).Count -eq 0) { continue }
            $p.environmentStorageRoleGuid.value | Should -Be "93ca469d-0dec-553a-9d4b-e185fefef202" -Because "${n}: Pike IaC Deploy Environment Storage, guid(mg-pikeroot, roleName)"
        }
    }

    It "requires a non-empty app allowlist and the deploy principal, with no defaults" {
        $script:ProdGrant.parameters.appGrantableRoleIds.minLength | Should -Be 1
        foreach ($n in "appGrantableRoleIds", "deployPrincipalId", "grantorRoleGuid") {
            $script:ProdGrant.parameters[$n].ContainsKey("defaultValue") | Should -Be $false -Because $n
        }
    }

    It "never assigns <Role> through a variable" -ForEach $script:WriteCapableRoleCases {
        if ($Role -eq "Contributor") { return }  # the app RG grant, pinned above
        ($script:ProdGrant.variables | ConvertTo-Json -Depth 10) | Should -Not -Match $Id
    }

    # ADR-0008 decision C: prod RBAC is a human step. Every prod instance,
    # hand-written or rendered by the request engine (F4), says so in its
    # header and points at the runbook section, and nothing in CI or a
    # workflow deploys one.
    It "every instance says it's applied by hand, and points at the runbook" {
        foreach ($f in Get-ChildItem $script:ProdInstanceDir -Filter *.bicepparam) {
            $text = Get-Content $f.FullName -Raw
            $text | Should -Match 'Grant a prod workload RG' -Because "$($f.Name) must name docs/runbooks/pipeline-identities.md's section"
            if ((Get-Content $f.FullName -TotalCount 1) -like "// GENERATED by ci/units/generate-from-request.sh*") {
                $text | Should -Match '(?m)^// APPLIED BY HAND, NEVER BY A PIPELINE:$' -Because "$($f.Name) is rendered"
                $text | Should -Not -Match 'param developer' -Because "$($f.Name): no developer read in prod"
            }
        }
    }

    It "no workflow or CI script deploys a prod grant instance" {
        $root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
        $files = @(Get-ChildItem (Join-Path $root ".github/workflows") -Filter *.yml) + @(Get-ChildItem (Join-Path $root "ci") -Recurse -Include *.sh, *.py)
        foreach ($f in $files) {
            $text = Get-Content $f.FullName -Raw
            if ($text -notmatch 'iac-deploy-workloads-prod-rg-grant') { continue }
            $text | Should -Not -Match 'az deployment|deployment (sub|group|mg) create' -Because "$($f.Name) names the prod grant module"
        }
        (Get-Content (Join-Path $root "ci/units/onboard-units.sh") -Raw) | Should -Not -Match 'workloads-prod-rg-grant'
    }

    It "lists every instance's unit in granted-prod-units.txt, and has an instance for each listed unit" {
        $script:ProdInstances.Count | Should -BeGreaterThan 0
        ($script:ProdInstances.Keys | Sort-Object) | Should -Be ($script:GrantedProd | Sort-Object)
    }

    It "no instance lets the deploy identity assign Owner, User Access Administrator, RBAC Administrator or the Grantor, or Contributor outside its RG" {
        foreach ($n in $script:ProdInstances.Keys) {
            $p = $script:ProdInstances[$n]
            $sharedAllowed = @($p.sharedResourceGroups.value | ForEach-Object { $_.grantableRoleIds })
            $allowed = @($p.appGrantableRoleIds.value) + $sharedAllowed
            $allowed.Count | Should -BeGreaterThan 0 -Because "$n must have been read"
            foreach ($id in $script:Forbidden + @($p.grantorRoleGuid.value)) { $allowed | Should -Not -Contain $id -Because $n }
            $sharedAllowed | Should -Not -Contain "b24988ac-6180-42a0-ab88-20f7382dd24c" -Because "${n}: Contributor in a shared prod RG would make it a pipeline deploy"
        }
    }

    It "never grants the non-prod deploy identity or the plan identity as the prod deploy identity" {
        foreach ($n in $script:ProdInstances.Keys) {
            $d = $script:ProdInstances[$n].deployPrincipalId.value
            $d | Should -Not -Be "ad0f642c-9314-4de3-a409-c43085552016" -Because "${n}: that's id-iac-deploy-workloads-nonprod"
            $d | Should -Not -Be $script:ProdInstances[$n].planPrincipalId.value -Because $n
        }
    }

    # The prod identity's principal ID exists only once PS-1 is applied.
    # Until then the instance carries the zero GUID and a PENDING-IDENTITY
    # first line; dropping the line marks it ready to apply.
    It "a ready instance (no PENDING-IDENTITY line) names a real deploy principal, not the placeholder" {
        foreach ($n in $script:ProdInstances.Keys) {
            $d = $script:ProdInstances[$n].deployPrincipalId.value
            if ($script:ProdInstanceFirstLine[$n] -like "// PENDING-IDENTITY:*") {
                $d | Should -Be $script:ZeroGuid -Because "$n is marked pending, so it must still carry the obvious placeholder"
                continue
            }
            $d | Should -Match "^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$" -Because $n
            $d | Should -Not -Be $script:ZeroGuid -Because "$n is marked ready but still has the placeholder deploy principal"
        }
    }

    It "grants the unit's own resource group, when the unit is on this branch" {
        foreach ($n in $script:ProdInstances.Keys) {
            if (-not $script:ProdUnits.ContainsKey($n)) { continue }  # #351 adds pdf-extractor's unit
            $script:ProdUnits[$n].stage | Should -Be "prod" -Because $n
            $script:ProdInstances[$n].appResourceGroupName.value | Should -Be $script:ProdUnits[$n].resourceGroup -Because $n
        }
    }

    Context "field-services-prod-rg-pdf-extractor-prod" {
        BeforeAll { $script:Pdf = $script:ProdInstances["field-services-prod-rg-pdf-extractor-prod"] }

        It "creates rg-pdf-extractor-prod in eastus2 with the unit's tags" {
            $script:Pdf.appResourceGroupName.value | Should -Be "rg-pdf-extractor-prod"
            $script:Pdf.createAppResourceGroup.value | Should -BeTrue
            $script:Pdf.appResourceGroupLocation.value | Should -Be "eastus2"
            $t = $script:Pdf.appResourceGroupTags.value
            ($t.Keys | Sort-Object) | Should -Be @("Application", "CostCenter", "Environment", "ManagedBy", "Owner")
            $t.Environment | Should -Be "prod"
            $t.CostCenter | Should -Be "CC-FIELDSERVICES"
            $t.Owner | Should -Be "field-services-team"
            $t.Application | Should -Be "AEP Oncor PDF Extractor"
            $t.ManagedBy | Should -Be "pike-platform"
        }

        It "lets the app RG's Grantor assign exactly the Key Vault roles and Contributor, which app-platform-stack assigns" {
            ($script:Pdf.appGrantableRoleIds.value | Sort-Object) | Should -Be @(
                "4633458b-17de-408a-b874-0445c86b69e6",  # Key Vault Secrets User
                "b24988ac-6180-42a0-ab88-20f7382dd24c",  # Contributor
                "b86a8fe4-44ce-4948-aee5-eccb2c155cd7"   # Key Vault Secrets Officer
            )
            $stack = Get-Content (Join-Path $PSScriptRoot "app-platform-stack/main.bicep") -Raw
            foreach ($id in $script:Pdf.appGrantableRoleIds.value) { $stack | Should -Match $id }
        }

        It "grants on exactly the Field Services prod registry and environment groups, with their exact allowlists" {
            $shared = @($script:Pdf.sharedResourceGroups.value)
            ($shared.name | Sort-Object) | Should -Be @("rg-fieldservices-prod", "rg-fieldservices-shared-prod")
            $byName = @{}; foreach ($s in $shared) { $byName[$s.name] = $s }
            ($byName["rg-fieldservices-shared-prod"].grantableRoleIds | Sort-Object) | Should -Be @(
                "7f951dda-4ed3-4680-a7ca-43fe172d538d",  # AcrPull
                "8311e382-0749-4cb8-b61a-304f252e45ec"   # AcrPush
            )
            @($byName["rg-fieldservices-prod"].grantableRoleIds) | Should -Be @("358470bc-b998-42bd-ab17-a7e34c199c0f")  # Container Apps Contributor
            foreach ($s in $shared) { $s.ContainsKey("assignmentNames") | Should -BeFalse -Because "nothing was assigned on $($s.name) live (2026-11-11)" }
        }

        It "joins only the apps' VNet (for the vault's private endpoint), in rg-fieldservices-prod" {
            $byName = @{}; foreach ($s in @($script:Pdf.sharedResourceGroups.value)) { $byName[$s.name] = $s }
            $byName["rg-fieldservices-prod"].vnetName | Should -Be "vnet-fieldservices-prod-eastus2-001"
            $byName["rg-fieldservices-shared-prod"].ContainsKey("vnetName") | Should -BeFalse
        }

        It "joins exactly the hub-resolved vault zone (PV D1) and core-shared's file zone (#349 D1), not Field Services' duplicates" {
            @($script:Pdf.privateDnsZoneIds.value) | Should -Be @(
                "/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/Microsoft.Network/privateDnsZones/privatelink.vaultcore.azure.net",
                "/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/core-shared/providers/Microsoft.Network/privateDnsZones/privatelink.file.core.windows.net"
            )
        }

        It "registers storage only on the Field Services prod environment, in rg-fieldservices-prod (#349 D3)" {
            $byName = @{}; foreach ($s in @($script:Pdf.sharedResourceGroups.value)) { $byName[$s.name] = $s }
            $byName["rg-fieldservices-prod"].managedEnvironmentName | Should -Be "cae-fieldservices-prod-eastus2-001"
            $byName["rg-fieldservices-shared-prod"].ContainsKey("managedEnvironmentName") | Should -BeFalse
            $script:Pdf.environmentStorageRoleGuid.value | Should -Be "93ca469d-0dec-553a-9d4b-e185fefef202"
        }

        It "gives id-iac-plan-main Reader and What-If Operator on the app RG, with the live role GUIDs" {
            $script:Pdf.planPrincipalId.value | Should -Be "90656269-0397-4a88-96a2-84d8db15fe8c"
            $script:Pdf.whatIfOperatorRoleGuid.value | Should -Be "bd618c3b-cec0-59dc-949d-0f4f5eb32452"
            $script:Pdf.grantorRoleGuid.value | Should -Be "1511c028-8911-562d-b6cd-cf3249619afe"
        }
    }
}

# New-app onboarding (D1-D7, 2026-11-06): id-iac-onboard-nonprod creates a
# new unit's resource group and applies its rendered, cloud-team-approved
# grant. These pin that it can never delete, never assign a role outside
# the four a grant instance uses, and never to anyone but the deploy and
# plan identities.
Describe "new-app onboarding identity (modules/iac-onboard-nonprod-*)" {
    BeforeAll {
        $script:OnbRoles = Get-Arm "iac-onboard-nonprod-roles/main.bicep"
        $script:OnbIdentity = Get-Arm "iac-onboard-nonprod-identity/main.bicep"
        $script:OnbGrant = Get-Arm "iac-onboard-nonprod-grant/main.bicep"
        $script:OnbAlert = Get-Arm "iac-onboard-nonprod-grant/alert.bicep"
        $json = & az bicep build-params --file (Join-Path $PSScriptRoot "iac-onboard-nonprod-grant/instances/field-services-nonprod.bicepparam") --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "field-services-nonprod.bicepparam must compile" }
        $script:OnbInstance = ((($json -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
        $script:OnbAssignments = Get-Resources $script:OnbGrant "Microsoft.Authorization/roleAssignments"
    }

    It "defines the Resource Group Creator with create and read, never delete" {
        ($script:OnbRoles.variables.creatorActions | Sort-Object) | Should -Be @(
            "Microsoft.Resources/deployments/operationstatuses/read"
            "Microsoft.Resources/deployments/read"
            "Microsoft.Resources/deployments/validate/action"
            "Microsoft.Resources/deployments/whatIf/action"
            "Microsoft.Resources/deployments/write"
            "Microsoft.Resources/subscriptions/resourceGroups/read"
            "Microsoft.Resources/subscriptions/resourceGroups/write"
        )
    }

    It "defines the Onboarding Grantor with role assignment write and read, never delete" {
        ($script:OnbRoles.variables.grantorActions | Sort-Object) | Should -Be @(
            "Microsoft.Authorization/roleAssignments/read"
            "Microsoft.Authorization/roleAssignments/write"
        )
    }

    It "gives neither role a wildcard, a delete, notActions or data-plane access" {
        foreach ($r in (Get-Resources $script:OnbRoles "Microsoft.Authorization/roleDefinitions")) {
            $p = $r.properties.permissions[0]
            $p.ContainsKey("dataActions") | Should -BeFalse
            @($p.notActions).Count | Should -Be 0
        }
        ($script:OnbRoles.variables.creatorActions + $script:OnbRoles.variables.grantorActions) -join " " | Should -Not -Match "\*|/delete"
    }

    It "makes both roles assignable only in Field Services and MDM Non-Prod, with no tenant-wide default" {
        # Joel, 2026-11-09: widening to another domain is a deliberate edit
        # of instances/roles.bicepparam, and of this list.
        $script:OnbRoles.parameters.assignableScopes.ContainsKey("defaultValue") | Should -BeFalse
        $json = & az bicep build-params --file (Join-Path $PSScriptRoot "iac-onboard-nonprod-roles/instances/roles.bicepparam") --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "roles.bicepparam must compile" }
        $scopes = ((($json -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters.assignableScopes.value
        $scopes | Should -BeExactly @(
            "/subscriptions/03614ca2-2e7d-4eb7-b2ec-293e243f9dc3"
            "/subscriptions/ad482d17-e1b7-496f-9d97-f56b905c6530"
        )
        foreach ($r in (Get-Resources $script:OnbRoles "Microsoft.Authorization/roleDefinitions")) {
            $r.properties.assignableScopes | Should -Be "[parameters('assignableScopes')]"
        }
    }

    It "deploys the roles at subscription scope, so subscription assignable scopes are accepted" {
        # A management-group deployment rejects subscription-only assignable
        # scopes (AssignableScopeMismatch, 2026-11-10).
        $script:OnbRoles.'$schema' | Should -Match "subscriptionDeploymentTemplate"
        foreach ($r in (Get-Resources $script:OnbRoles "Microsoft.Authorization/roleDefinitions")) {
            $r.name | Should -Match "^\[guid\(variables\('guidSeed'\)"
        }
        $script:OnbRoles.variables.guidSeed | Should -Be "/providers/Microsoft.Management/managementGroups/mg-pikeroot"
    }

    It "the instance's role GUIDs are what the roles module deploys (guid(mg-pikeroot id, roleName))" {
        $guid = {
            param($name)
            & python3 -c "import uuid,sys; print(uuid.uuid5(uuid.UUID('11fb06fb-712d-4ddd-98c7-e71bbd588830'), '/providers/Microsoft.Management/managementGroups/mg-pikeroot-' + sys.argv[1]))" $name
        }
        # Proves the formula against a role that's live.
        & $guid "Pike IaC Deploy RBAC Grantor" | Should -Be $script:OnbInstance.deployGrantorRoleGuid.value
        & $guid $script:OnbRoles.variables.creatorName | Should -Be $script:OnbInstance.creatorRoleGuid.value
        & $guid $script:OnbRoles.variables.grantorName | Should -Be $script:OnbInstance.onboardingGrantorRoleGuid.value
    }

    It "the identity assigns itself nothing and trusts only the nonprod-onboarding environment" {
        (Get-Resources $script:OnbIdentity "Microsoft.Authorization/roleAssignments").Count | Should -Be 0
        $text = $script:OnbIdentity | ConvertTo-Json -Depth 50
        $text | Should -Match "environment:nonprod-onboarding"
        $text | Should -Not -Match "pull_request|ref:refs"
    }

    It "assigns exactly the two roles at the subscription, the Grantor always with its condition" {
        $script:OnbGrant['$schema'] | Should -Match "subscriptionDeploymentTemplate"
        $script:OnbAssignments.Count | Should -Be 2
        $g = $script:OnbGrant.resources.grantor
        $g.properties.roleDefinitionId | Should -Match "parameters\('onboardingGrantorRoleGuid'\)"
        $g.properties.conditionVersion | Should -Be "2.0"
        $g.properties.condition | Should -Match "variables\('grantorCondition'\)"
        $script:OnbGrant.resources.creator.properties.ContainsKey("condition") | Should -BeFalse
    }

    It "conditions every role assignment write on an allowlisted role AND an allowlisted principal" {
        $script:OnbGrant.variables.grantorCondition | Should -Match "ActionMatches\{+''Microsoft.Authorization/roleAssignments/write''\}+"
        # The four-role clause (plan S-2 split it out of grantorCondition).
        $c = $script:OnbGrant.variables.sharedClause
        $c | Should -Match "roleAssignments:RoleDefinitionId\] ForAnyOfAnyValues:GuidEquals .*variables\('assignableRoleIds'\)"
        $c | Should -Match " AND @Request\[Microsoft.Authorization/roleAssignments:PrincipalId\] ForAnyOfAnyValues:GuidEquals .*parameters\('assignablePrincipalIds'\)"
        $script:OnbGrant.variables.assignableRoleIds | Should -Be @(
            "[variables('contributorRoleId')]"
            "[parameters('deployGrantorRoleGuid')]"
            "[variables('readerRoleId')]"
            "[parameters('whatIfOperatorRoleGuid')]"
        )
        $script:OnbGrant.variables.contributorRoleId | Should -Be "b24988ac-6180-42a0-ab88-20f7382dd24c"
        $script:OnbGrant.variables.readerRoleId | Should -Be $script:ReaderRoleId
    }

    It "the instance allows only the live Grantor and What-If Operator, for the deploy and plan identities" {
        $script:OnbInstance.deployGrantorRoleGuid.value | Should -Be "1511c028-8911-562d-b6cd-cf3249619afe"
        $script:OnbInstance.whatIfOperatorRoleGuid.value | Should -Be "bd618c3b-cec0-59dc-949d-0f4f5eb32452"
        ($script:OnbInstance.assignablePrincipalIds.value | Sort-Object) | Should -Be @(
            "90656269-0397-4a88-96a2-84d8db15fe8c"  # id-iac-plan-main
            "ad0f642c-9314-4de3-a409-c43085552016"  # id-iac-deploy-workloads-nonprod
        )
        $domain = Get-Content (Join-Path $PSScriptRoot "../domains/field-services.json") -Raw | ConvertFrom-Json -AsHashtable
        ($script:OnbInstance.assignablePrincipalIds.value | Sort-Object) | Should -Be (@($domain.onboarding.deployPrincipalId, $domain.onboarding.planPrincipalId) | Sort-Object)
    }

    It "never names Owner, User Access Administrator, RBAC Administrator or the Onboarding Grantor as assignable" {
        $text = ($script:OnbGrant.variables | ConvertTo-Json -Depth 10) + ($script:OnbInstance | ConvertTo-Json -Depth 10)
        foreach ($id in "8e3af657-a8ff-443c-a75c-2fe8c4bcb635", "18d7d88d-d35e-4fb5-a5c3-7773c20a72d9", "f58310d9-a9f6-439a-9e8d-f62e7b41a168") {
            $text | Should -Not -Match $id
        }
        $script:OnbInstance.deployGrantorRoleGuid.value | Should -Not -Be $script:OnbInstance.onboardingGrantorRoleGuid.value
    }

    It "lets a VNet entry assign only Network Joiner, only to the deploy identity, only on that VNet" {
        $vg = Get-Arm "iac-onboard-nonprod-grant/vnet-grantor.bicep"
        $a = Get-Resources $vg "Microsoft.Authorization/roleAssignments"
        $a.Count | Should -Be 1
        $a[0].scope | Should -Match "Microsoft.Network/virtualNetworks"
        $a[0].properties.roleDefinitionId | Should -Match "parameters\('onboardingGrantorRoleGuid'\)"
        $a[0].properties.conditionVersion | Should -Be "2.0"
        $c = $vg.variables.condition
        $c | Should -Match "ActionMatches\{+''Microsoft.Authorization/roleAssignments/write''\}+"
        $c | Should -Match "RoleDefinitionId\] ForAnyOfAnyValues:GuidEquals \{+0\}+ AND @Request\[Microsoft.Authorization/roleAssignments:PrincipalId\] ForAnyOfAnyValues:GuidEquals \{+1\}+"
        $c | Should -Match "parameters\('networkJoinerRoleGuid'\), parameters\('deployPrincipalId'\)\)\]$"
        $c | Should -Not -Match "assignableRoleIds|assignablePrincipalIds"
        $script:OnbGrant.parameters.vnetJoins.defaultValue.Count | Should -Be 0
        $script:OnbGrant.resources.vnetGrantors.properties.parameters.deployPrincipalId.value | Should -Match "parameters\('networkJoinPrincipalId'\)"
    }

    It "adds a deploy-only clause for extra roles, and leaves the condition as it was without them (plan S-2)" {
        $v = $script:OnbGrant.variables
        $v.grantorCondition | Should -Match "variables\('sharedClause'\)"
        $v.grantorCondition | Should -Match "variables\('deployOnlyClause'\)"
        # Empty list: no second clause, so MDM's live condition string is unchanged.
        $v.deployOnlyClause | Should -Match "^\[if\(empty\(parameters\('deployOnlyRoleGuids'\)\), '',"
        $v.deployOnlyClause | Should -Match "parameters\('deployOnlyPrincipalId'\)"
        $v.deployOnlyClause | Should -Not -Match "assignablePrincipalIds"
        $script:OnbGrant.parameters.deployOnlyRoleGuids.defaultValue.Count | Should -Be 0
    }

    It "Field Services gives Deployment Records and Blob Containers to the deploy identity only (plan S-2)" {
        # guid(mg-pikeroot, roleName), as modules/iac-deploy-*-role deploy them.
        ($script:OnbInstance.deployOnlyRoleGuids.value | Sort-Object) | Should -Be @("8d34d6d8-46d2-5144-b576-37e7194756e3", "cbc35794-581f-5391-9f5d-7a1341b5c1e8")
        $script:OnbInstance.deployOnlyPrincipalId.value | Should -Be "ad0f642c-9314-4de3-a409-c43085552016"
        $script:OnbInstance.assignablePrincipalIds.value | Should -Contain $script:OnbInstance.deployOnlyPrincipalId.value
    }

    It "MDM's instance has no deploy-only roles (its storage isn't request-driven yet)" {
        $json = & az bicep build-params --file (Join-Path $PSScriptRoot "iac-onboard-nonprod-grant/instances/mdm-nonprod.bicepparam") --stdout 2>$null
        $mdm = ((($json -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
        $mdm.ContainsKey("deployOnlyRoleGuids") | Should -BeFalse
    }

    It "Field Services' instance has vnet-fieldservices-nonprod only, for the deploy identity only (P3-1)" {
        @($script:OnbInstance.vnetJoins.value).Count | Should -Be 1
        $script:OnbInstance.vnetJoins.value[0].resourceGroupName | Should -Be "rg-fieldservices-shared"
        $script:OnbInstance.vnetJoins.value[0].vnetName | Should -Be "vnet-fieldservices-nonprod-eastus2-001"
        $script:OnbInstance.networkJoinPrincipalId.value | Should -Be "ad0f642c-9314-4de3-a409-c43085552016"
        $script:OnbInstance.networkJoinerRoleGuid.value | Should -Be "c633f96c-2bfc-5e9d-b624-624da7fa3026"
        # The VNet holds every Postgres subnet domains/field-services.json names.
        $domain = Get-Content (Join-Path $PSScriptRoot "../domains/field-services.json") -Raw | ConvertFrom-Json -AsHashtable
        # Prod's (snet-db) is joined through the prod grant instances instead.
        foreach ($t in $domain.tiers.Values | Where-Object { $_.postgres -and $_.stage -eq "nonprod" }) {
            $t.postgres.delegatedSubnetId | Should -Match "/resourceGroups/rg-fieldservices-shared/providers/Microsoft.Network/virtualNetworks/vnet-fieldservices-nonprod-eastus2-001/subnets/"
        }
    }

    # D4 (2026-11-10): ops-request-assistant's units declare their live Postgres
    # servers, whose PUT re-checks subnets/join on snet-postgres-<tier>. The
    # onboard job applies these grants, so each VNet they join must be one
    # this onboarding grant lets it assign Network Joiner on.
    It "ops-request-assistant's grants are pipeline-applied and join only vnet-fieldservices-nonprod, which the onboarding identity may grant (D4)" {
        foreach ($t in "dev", "qa", "uat") {
            $f = Join-Path $PSScriptRoot "iac-deploy-workloads-nonprod-rg-grant/instances/field-services-nonprod-rg-ops-request-assistant-$t.bicepparam"
            Get-Content $f -TotalCount 1 | Should -BeLike "// PIPELINE-APPLIED by deploy-units' onboard job*" -Because $t
            $g = & az bicep build-params --file $f --stdout 2>$null
            $LASTEXITCODE | Should -Be 0
            $gp = ((($g -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
            $joins = @($gp.sharedResourceGroups.value | Where-Object { $_.vnetName })
            $joins.Count | Should -Be 1 -Because $t
            $joins[0].name | Should -Be "rg-fieldservices-shared"
            $joins[0].vnetName | Should -Be "vnet-fieldservices-nonprod-eastus2-001"
            $gp.networkJoinerRoleGuid.value | Should -Be $script:OnbInstance.networkJoinerRoleGuid.value
            $gp.deployPrincipalId.value | Should -Be $script:OnbInstance.networkJoinPrincipalId.value
            @($script:OnbInstance.vnetJoins.value | Where-Object { $_.resourceGroupName -eq $joins[0].name -and $_.vnetName -eq $joins[0].vnetName }).Count | Should -Be 1
        }
    }

    It "MDM's instance has vnet-mdm-dev only, for the deploy identity only" {
        $json = & az bicep build-params --file (Join-Path $PSScriptRoot "iac-onboard-nonprod-grant/instances/mdm-nonprod.bicepparam") --stdout 2>$null
        $LASTEXITCODE | Should -Be 0
        $mdm = ((($json -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
        @($mdm.vnetJoins.value).Count | Should -Be 1
        $mdm.vnetJoins.value[0].resourceGroupName | Should -Be "rg-mdm-shared"
        $mdm.vnetJoins.value[0].vnetName | Should -Be "vnet-mdm-dev-eastus2-001"
        $mdm.networkJoinPrincipalId.value | Should -Be "ad0f642c-9314-4de3-a409-c43085552016"
        $mdm.networkJoinerRoleGuid.value | Should -Be "c633f96c-2bfc-5e9d-b624-624da7fa3026"
        foreach ($k in "onboardIdentitySubscriptionId", "onboardIdentityResourceGroupName", "onboardIdentityName", "creatorRoleGuid", "onboardingGrantorRoleGuid", "deployGrantorRoleGuid", "whatIfOperatorRoleGuid") {
            $mdm[$k].value | Should -Be $script:OnbInstance[$k].value -Because $k
        }
        ($mdm.assignablePrincipalIds.value | Sort-Object) | Should -Be ($script:OnbInstance.assignablePrincipalIds.value | Sort-Object)
        # Every VNet rg-mdm-dev's pipeline-applied grant joins is allowed here.
        $g = & az bicep build-params --file (Join-Path $PSScriptRoot "iac-deploy-workloads-nonprod-rg-grant/instances/mdm-nonprod-rg-mdm-dev.bicepparam") --stdout 2>$null
        $gp = ((($g -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
        foreach ($sh in @($gp.sharedResourceGroups.value | Where-Object { $_.vnetName })) {
            @($mdm.vnetJoins.value | Where-Object { $_.resourceGroupName -eq $sh.name -and $_.vnetName -eq $sh.vnetName }).Count | Should -Be 1
        }
    }

    It "lets developer read add only Reader to a GROUP at the subscription, and nothing without workspaces (2026-11-16)" {
        $v = $script:OnbGrant.variables
        $v.grantorCondition | Should -Match "variables\('developerReadClause'\)"
        $c = $v.developerReadClause
        $c | Should -Match "^\[if\(empty\(parameters\('developerWorkspaces'\)\), '',"
        $c | Should -Match "roleAssignments:RoleDefinitionId\] ForAnyOfAnyValues:GuidEquals \{+0\}+ AND @Request\[Microsoft.Authorization/roleAssignments:PrincipalType\] ForAnyOfAnyValues:StringEqualsIgnoreCase \{+''Group''\}+"
        $c | Should -Match "variables\('readerRoleId'\)\)\)\]$"
        $c | Should -Not -Match "assignablePrincipalIds|PrincipalId\]|contributorRoleId|deployGrantorRoleGuid"
        $script:OnbGrant.parameters.developerWorkspaces.defaultValue.Count | Should -Be 0
    }

    It "lets a workspace entry assign only Log Analytics Reader, only to a group, only on that workspace" {
        $wg = Get-Arm "iac-onboard-nonprod-grant/workspace-grantor.bicep"
        $a = Get-Resources $wg "Microsoft.Authorization/roleAssignments"
        $a.Count | Should -Be 1
        $a[0].scope | Should -Match "Microsoft.OperationalInsights/workspaces"
        $a[0].properties.roleDefinitionId | Should -Match "parameters\('onboardingGrantorRoleGuid'\)"
        $a[0].properties.conditionVersion | Should -Be "2.0"
        $wg.variables.logAnalyticsReaderRoleId | Should -Be $script:LogAnalyticsReaderRoleId
        $c = $wg.variables.condition
        $c | Should -Match "ActionMatches\{+''Microsoft.Authorization/roleAssignments/write''\}+"
        $c | Should -Match "RoleDefinitionId\] ForAnyOfAnyValues:GuidEquals \{+0\}+ AND @Request\[Microsoft.Authorization/roleAssignments:PrincipalType\] ForAnyOfAnyValues:StringEqualsIgnoreCase \{+''Group''\}+"
        $c | Should -Match "variables\('logAnalyticsReaderRoleId'\)\)\]$"
        ($wg.parameters.Keys | Sort-Object) | Should -Be @("onboardingGrantorRoleGuid", "onboardPrincipalId", "workspaceName")
    }

    It "Field Services lists exactly its non-prod tiers' workspaces, and its domain file turns developer read on" {
        $domain = Get-Content (Join-Path $PSScriptRoot "../domains/field-services.json") -Raw | ConvertFrom-Json -AsHashtable
        $domain.onboarding.developerRead | Should -BeTrue
        $want = @($domain.tiers.Values | Where-Object { $_.stage -eq "nonprod" } | ForEach-Object {
            $parts = $_.logAnalyticsWorkspaceId -split "/"
            $parts[2] | Should -Be "03614ca2-2e7d-4eb7-b2ec-293e243f9dc3"
            "$($parts[4])/$($parts[8])"
        } | Sort-Object)
        $have = @($script:OnbInstance.developerWorkspaces.value | ForEach-Object { "$($_.resourceGroupName)/$($_.workspaceName)" } | Sort-Object)
        $have | Should -Be $want
    }

    It "MDM's instance has no developer read (its grants aren't rendered from requests)" {
        $json = & az bicep build-params --file (Join-Path $PSScriptRoot "iac-onboard-nonprod-grant/instances/mdm-nonprod.bicepparam") --stdout 2>$null
        $mdm = ((($json -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
        $mdm.ContainsKey("developerWorkspaces") | Should -BeFalse
    }

    It "alerts on every role assignment the identity writes" {
        $a = (Get-Resources $script:OnbAlert "Microsoft.Insights/activityLogAlerts")[0]
        $conds = $a.properties.condition.allOf
        ($conds | Where-Object { $_.field -eq "operationName" }).equals | Should -Be "Microsoft.Authorization/roleAssignments/write"
        ($conds | Where-Object { $_.field -eq "caller" }).equals | Should -Match "parameters\('callerPrincipalId'\)"
        $a.properties.enabled | Should -BeTrue
        $script:OnbGrant.resources.alert.properties.parameters.callerPrincipalId.value | Should -Match "principalId"
    }
}

# ADR-0014 (2026-11-18): app units send their diagnostics and Application
# Insights to the band's central workspace in Shared Services. The deploy
# identities reach it through one narrow custom role on the one workspace,
# applied by hand, never by a pipeline.
Describe "modules/iac-deploy-log-destination-role and -grant (ADR-0014)" {
    BeforeAll {
        $script:LogRole = Get-Arm "iac-deploy-log-destination-role/main.bicep"
        $script:LogRoleRes = Get-Resources $script:LogRole "Microsoft.Authorization/roleDefinitions"
        $script:LogGrant = Get-Arm "iac-deploy-log-destination-grant/main.bicep"
        $script:LogInstances = @{}
        foreach ($f in Get-ChildItem (Join-Path $PSScriptRoot "iac-deploy-log-destination-grant/instances") -Filter *.bicepparam) {
            $json = & az bicep build-params --file $f.FullName --stdout 2>$null
            if ($LASTEXITCODE -ne 0) { throw "$($f.Name) must compile" }
            $script:LogInstances[$f.BaseName] = ((($json -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
        }
    }

    It "deploys one CustomRole at management-group scope, assignable at its own management group by default" {
        $script:LogRole['$schema'] | Should -Match "managementGroupDeploymentTemplate"
        $script:LogRoleRes.Count | Should -Be 1
        $script:LogRoleRes[0].properties.type | Should -Be "CustomRole"
        $script:LogRole.parameters.roleName.defaultValue | Should -Be "Pike IaC Deploy Log Destination"
        $script:LogRole.parameters.assignableScopes.defaultValue | Should -Match "managementGroup\(\)\.id"
    }

    It "grants exactly workspace read and the shared-keys linked check: no write, delete, wildcard, query or data plane" {
        ($script:LogRole.variables.actions | Sort-Object) | Should -Be @(
            "Microsoft.OperationalInsights/workspaces/read",
            "Microsoft.OperationalInsights/workspaces/sharedKeys/action"
        )
        $text = $script:LogRole.variables.actions -join " "
        $text | Should -Not -Match "/write|/delete|\*|query|search"
        @($script:LogRoleRes[0].properties.permissions[0].notActions).Count | Should -Be 0
        $script:LogRoleRes[0].properties.permissions[0].ContainsKey("dataActions") | Should -Be $false
    }

    It "assigns the role at the one workspace resource, not its resource group, and nothing else" {
        $a = @(Get-Resources $script:LogGrant "Microsoft.Authorization/roleAssignments")
        $a.Count | Should -Be 1
        $a[0].scope | Should -Match "Microsoft.OperationalInsights/workspaces"
        $a[0].properties.roleDefinitionId | Should -Match "parameters\('logDestinationRoleGuid'\)"
        $a[0].properties.principalType | Should -Be "ServicePrincipal"
        $script:LogGrant.parameters.workspaceName.allowedValues | Should -Be @("law-platform-nonprod", "law-platform-prod")
    }

    It "has one instance per band, each giving its own band's deploy identity the role's fixed GUID" {
        ($script:LogInstances.Keys | Sort-Object) | Should -Be @("law-platform-nonprod", "law-platform-nonprod-prod-deploy", "law-platform-prod")
        $script:LogInstances["law-platform-nonprod"].deployPrincipalId.value | Should -Be "ad0f642c-9314-4de3-a409-c43085552016" -Because "id-iac-deploy-workloads-nonprod"
        $script:LogInstances["law-platform-prod"].deployPrincipalId.value | Should -Be "62e0b60d-3c59-4dbb-a13e-2bd0fe73a1d2" -Because "id-iac-deploy-workloads-prod"
        foreach ($n in $script:LogInstances.Keys) {
            $script:LogInstances[$n].workspaceName.value | Should -Be ($n -replace '-prod-deploy$', '')
            $script:LogInstances[$n].logDestinationRoleGuid.value | Should -Be "3305a24d-dc79-527b-8507-5043e8b661fa" -Because "guid(mg-pikeroot, 'Pike IaC Deploy Log Destination')"
        }
    }

    It "gives the prod identity the non-prod workspace only for the prod-stage units that log there (the non-prod Airflow)" {
        $i = $script:LogInstances["law-platform-nonprod-prod-deploy"]
        $i.workspaceName.value | Should -Be "law-platform-nonprod"
        $i.deployPrincipalId.value | Should -Be "62e0b60d-3c59-4dbb-a13e-2bd0fe73a1d2" -Because "id-iac-deploy-workloads-prod deploys rg-platform-airflow-nonprod"
        (Get-Content (Join-Path $PSScriptRoot "iac-deploy-log-destination-grant/instances/law-platform-nonprod-prod-deploy.bicepparam") -Raw) | Should -Match "rg-platform-airflow-nonprod"
    }

    It "every instance says it's applied by hand, and no workflow or CI script deploys one" {
        foreach ($f in Get-ChildItem (Join-Path $PSScriptRoot "iac-deploy-log-destination-grant/instances") -Filter *.bicepparam) {
            (Get-Content $f.FullName -Raw) | Should -Match "APPLIED BY HAND, NEVER BY A PIPELINE"
        }
        $root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
        $files = @(Get-ChildItem (Join-Path $root ".github/workflows") -Filter *.yml) + @(Get-ChildItem (Join-Path $root "ci") -Recurse -Include *.sh, *.py)
        foreach ($f in $files) {
            $text = Get-Content $f.FullName -Raw
            if ($text -notmatch 'iac-deploy-log-destination') { continue }
            $text | Should -Not -Match 'az deployment|deployment (sub|group|mg) create' -Because "$($f.Name) names the log destination modules"
        }
    }
}

# PIM (2026-11-20): id-iac-pim applies ci/pim/ access files through
# ci/pim/reconcile.py. The role reaches only PIM eligibility and activation
# policy, never standing role assignments; the identity trusts only the
# `pim` environment; each subscription gets one hand-applied grant.
Describe "modules/iac-pim-operator-role" {
    BeforeAll {
        $script:PimRole = Get-Arm "iac-pim-operator-role/main.bicep"
        $script:PimRoleRes = Get-Resources $script:PimRole "Microsoft.Authorization/roleDefinitions"
    }

    It "deploys one CustomRole at management-group scope, assignable at its own management group by default" {
        $script:PimRole['$schema'] | Should -Match "managementGroupDeploymentTemplate"
        $script:PimRoleRes.Count | Should -Be 1
        $script:PimRoleRes[0].properties.type | Should -Be "CustomRole"
        $script:PimRole.parameters.assignableScopes.defaultValue | Should -Match "managementGroup\(\)\.id"
        $script:PimRole.parameters.roleName.defaultValue | Should -Be "Pike IaC PIM Operator"
    }

    It "grants exactly PIM eligibility, activation policy and the reads they need, nothing else" {
        ($script:PimRole.variables.actions | Sort-Object) | Should -Be @(
            "Microsoft.Authorization/roleDefinitions/read",
            "Microsoft.Authorization/roleEligibilityScheduleInstances/read",
            "Microsoft.Authorization/roleEligibilityScheduleRequests/cancel/action",
            "Microsoft.Authorization/roleEligibilityScheduleRequests/read",
            "Microsoft.Authorization/roleEligibilityScheduleRequests/write",
            "Microsoft.Authorization/roleEligibilitySchedules/read",
            "Microsoft.Authorization/roleManagementPolicies/approvalRule/action",
            "Microsoft.Authorization/roleManagementPolicies/read",
            "Microsoft.Authorization/roleManagementPolicies/write",
            "Microsoft.Authorization/roleManagementPolicyAssignments/read"
        )
        $script:PimRoleRes[0].properties.permissions[0].actions | Should -Match "variables\('actions'\)"
        @($script:PimRoleRes[0].properties.permissions[0].notActions).Count | Should -Be 0
    }

    It "can't make standing role assignments, has no wildcards, no delete and no data-plane access" {
        $text = $script:PimRole.variables.actions -join " "
        $text | Should -Not -Match "\*|/delete|roleAssignments/|roleAssignmentSchedule|Microsoft.Resources|sharedkeys"
        $script:PimRoleRes[0].properties.permissions[0].ContainsKey("dataActions") | Should -Be $false
    }
}

Describe "modules/iac-pim-identity" {
    BeforeAll {
        $script:PimIdentity = Get-Arm "iac-pim-identity/main.bicep"
        $script:PimAvm = @(Get-Resources $script:PimIdentity "Microsoft.Resources/deployments")
    }

    It "assigns no roles (its grants come from modules/iac-pim-operator-grant)" {
        (Get-Resources $script:PimIdentity "Microsoft.Authorization/roleAssignments").Count | Should -Be 0
        $script:PimAvm.Count | Should -Be 1
        $script:PimAvm[0].properties.parameters.Keys | Should -Not -Contain "roleAssignments"
    }

    It "has exactly one federated credential, whose subject is exactly environment:pim with immutable IDs" {
        $fics = @($script:PimAvm[0].properties.parameters.federatedIdentityCredentials.value)
        $fics.Count | Should -Be 1
        $fics[0].name | Should -Be "github-oidc-environment-pim"
        $fics[0].issuer | Should -Be "https://token.actions.githubusercontent.com"
        @($fics[0].audiences) | Should -Be @("api://AzureADTokenExchange")
        $fics[0].subject | Should -BeExactly "[format('repo:{0}@{1}/{2}@{3}:environment:pim', parameters('githubOrg'), parameters('githubOrgId'), parameters('githubRepo'), parameters('githubRepoId'))]"
    }

    It "trusts PikeElectric/pike-platform by default and requires the numeric IDs (GAPS.md #53)" {
        $script:PimIdentity.parameters.githubOrg.defaultValue | Should -Be "PikeElectric"
        $script:PimIdentity.parameters.githubRepo.defaultValue | Should -Be "pike-platform"
        foreach ($n in "githubOrgId", "githubRepoId") {
            $script:PimIdentity.parameters[$n].ContainsKey("defaultValue") | Should -Be $false -Because $n
        }
    }

    It "is named id-iac-pim-*, distinct from every deploy identity" {
        $script:PimIdentity.parameters.workloadName.defaultValue | Should -Be "iac-pim"
    }
}

Describe "modules/iac-pim-operator-grant" {
    BeforeAll {
        $script:PimGrant = Get-Arm "iac-pim-operator-grant/main.bicep"
        $script:PimGrantRes = Get-Resources $script:PimGrant "Microsoft.Authorization/roleAssignments"
        $script:PimGrantText = $script:PimGrant | ConvertTo-Json -Depth 50
        $script:PimInstances = @{}
        $script:PimInstanceFirstLine = @{}
        foreach ($f in Get-ChildItem (Join-Path $PSScriptRoot "iac-pim-operator-grant/instances") -Filter *.bicepparam) {
            $json = & az bicep build-params --file $f.FullName --stdout 2>$null
            if ($LASTEXITCODE -ne 0) { throw "$($f.Name) must compile" }
            $script:PimInstances[$f.BaseName] = ((($json -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
            $script:PimInstanceFirstLine[$f.BaseName] = Get-Content $f.FullName -TotalCount 1
        }
        $script:PimZeroGuid = "00000000-0000-0000-0000-000000000000"
    }

    It "makes exactly one assignment, at subscription scope, of the role GUID it's given" {
        $script:PimGrant['$schema'] | Should -Match "subscriptionDeploymentTemplate"
        $script:PimGrantRes.Count | Should -Be 1
        $script:PimGrantRes[0].properties.roleDefinitionId | Should -Be "[variables('roleDefinitionId')]"
        $script:PimGrant.variables.roleDefinitionId | Should -Match "parameters\('pimOperatorRoleGuid'\)"
        $script:PimGrantRes[0].properties.principalType | Should -Be "ServicePrincipal"
        $script:PimGrant.parameters.pimOperatorRoleGuid.ContainsKey("defaultValue") | Should -Be $false
    }

    It "never assigns <Role>" -ForEach $script:WriteCapableRoleCases {
        $script:PimGrantText | Should -Not -Match $Id
    }

    It "has at least one instance, and a ready instance (no PENDING-IDENTITY line) names a real principal and role" {
        $script:PimInstances.Count | Should -BeGreaterThan 0
        foreach ($n in $script:PimInstances.Keys) {
            $p = $script:PimInstances[$n]
            if ($script:PimInstanceFirstLine[$n] -like "// PENDING-IDENTITY:*") {
                $p.pimPrincipalId.value | Should -Be $script:PimZeroGuid -Because "$n is marked pending"
                continue
            }
            foreach ($k in "pimPrincipalId", "pimOperatorRoleGuid") {
                $p[$k].value | Should -Match "^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$" -Because "$n $k"
                $p[$k].value | Should -Not -Be $script:PimZeroGuid -Because "$n is marked ready but $k is still the placeholder"
            }
            $p.pimPrincipalId.value | Should -Not -Be "ad0f642c-9314-4de3-a409-c43085552016" -Because "${n}: that's id-iac-deploy-workloads-nonprod"
        }
    }
}
