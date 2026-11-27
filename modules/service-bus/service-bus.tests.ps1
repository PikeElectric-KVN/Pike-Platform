#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for modules/service-bus: the namespace entry point
(main.bicep), the child-only entry point (entities.bicep) and that MDM
dev declares its namespace through the module. No Azure access
needed; runs in CI.

.DESCRIPTION
Plan item A3 (2026-11-06). These pin what no caller can change (Entra
only, no SAS rules, TLS 1.2, diagnostics, Pike tags, Data Sender and Data
Receiver only, to managed identities), the SKU branches, and how grants are
routed: namespace, queue and topic grants through AVM, subscription grants
and grants on entities declared elsewhere through entities.bicep.

entities.bicep creates entities natively (AVM has no child-only module), so
it must create them the way AVM does. Its defaults are compared with the
AVM template main.bicep compiles, and its role assignment names with AVM's
formula, so an entity or grant can move between the entry points without
being recreated.

How grants resolve per scope is ARM lambda logic that can't run offline
here. It was checked with PSRule's template expansion of each fixture (PR
description); the compiled expressions are pinned here.

The last block reads rg-mdm-dev, whose inline namespace plan A5 moved onto
this module with a zero-change what-if. It pins what that unit sends.

Run: Invoke-Pester modules/service-bus/service-bus.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
    $script:SenderRole = "69a216fc-b8fb-44d8-bc22-1f3c2cd27a39"
    $script:ReceiverRole = "4f6d3b9b-027b-4f4c-9142-0e5a2a2247e0"

    function Get-Arm([string]$File) {
        $json = & az bicep build --file $File --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for $File" }
        ($json -join "`n") | ConvertFrom-Json -AsHashtable
    }

    function Get-Resources($Arm) {
        if ($Arm.resources -is [System.Collections.IDictionary]) { $Arm.resources.Values } else { $Arm.resources }
    }

    # A nested template's deployment, found by its metadata name.
    function Find-Nested($Template, [string]$MetadataName) {
        foreach ($r in Get-Resources $Template) {
            if ($r.type -ne "Microsoft.Resources/deployments" -or -not $r.properties.template) { continue }
            if ($r.properties.template.metadata.name -eq $MetadataName) { return $r }
            $found = Find-Nested $r.properties.template $MetadataName
            if ($found) { return $found }
        }
    }

    # What AVM sends for a setting the caller leaves out: the parent's
    # coalesce(tryGet(..., 'x'), <value>) override if there is one, else
    # the child module's default.
    function Get-AvmDefaults($Deployment) {
        $defaults = @{}
        foreach ($p in $Deployment.properties.template.parameters.GetEnumerator()) {
            if ($p.Value.ContainsKey("defaultValue")) { $defaults[$p.Key] = $p.Value.defaultValue }
        }
        foreach ($p in $Deployment.properties.parameters.GetEnumerator()) {
            if ([string]$p.Value.value -match "^\[coalesce\(tryGet\(.*, '$($p.Key)'\), (.+)\)\]$") {
                $v = $Matches[1]
                $defaults[$p.Key] = switch -Regex ($v) {
                    "^true\(\)$" { $true }
                    "^false\(\)$" { $false }
                    "^'(.*)'$" { $Matches[1] }
                    default { $v }
                }
            }
        }
        $defaults
    }

    $script:Main = Get-Arm (Join-Path $PSScriptRoot "main.bicep")
    $script:Avm = @(Get-Resources $script:Main | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.properties.template.metadata.name -eq "Service Bus Namespaces" })[0]
    $script:AvmParams = $script:Avm.properties.parameters
    $script:EntityGrants = @(Get-Resources $script:Main | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_ -ne $script:Avm })[0]
    $script:MainSource = Get-Content (Join-Path $PSScriptRoot "main.bicep") -Raw

    $script:EntitiesFile = Join-Path $PSScriptRoot "entities.bicep"
    $script:Entities = Get-Arm $script:EntitiesFile
    $script:EntitiesJson = (& az bicep build --file $script:EntitiesFile --stdout 2>$null) -join "`n"
    $script:EntityResources = @(Get-Resources $script:Entities)

    $script:MdmDev = "workloads/mdm/nonprod/rg-mdm-dev"
    $script:MdmSource = Get-Content (Join-Path $script:RepoRoot "$script:MdmDev/main.bicep") -Raw
    $script:MdmArm = Get-Arm (Join-Path $script:RepoRoot "$script:MdmDev/main.bicep")
    # The namespace comes from modules/domain-platform tier-services.bicep
    # (new-domain plan A-3), deployed as 'domain-platform-services'.
    $script:MdmServices = @(Get-Resources $script:MdmArm | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.name -eq "domain-platform-services" })[0]
    $script:MdmSb = @(Get-Resources $script:MdmServices.properties.template | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.name -eq "service-bus" })[0]
}

Describe "modules/service-bus (namespace)" {
    It "pins AVM service-bus/namespace 0.17.1, the version rg-mdm-dev's namespace was created with" {
        $script:MainSource | Should -Match "'br/public:avm/res/service-bus/namespace:0\.17\.1'"
    }

    It "is Entra ID only: local auth off, no SAS authorization rules, TLS 1.2, none of them parameters" {
        $script:AvmParams.disableLocalAuth.value | Should -BeTrue
        @($script:AvmParams.authorizationRules.value).Count | Should -Be 0
        # Stated, even though empty: left out, AVM creates RootManageSharedAccessKey.
        $script:AvmParams.ContainsKey("authorizationRules") | Should -BeTrue
        $script:AvmParams.minimumTlsVersion.value | Should -Be "1.2"
        foreach ($p in "disableLocalAuth", "authorizationRules", "minimumTlsVersion") {
            $script:Main.parameters.ContainsKey($p) | Should -BeFalse -Because $p
        }
    }

    It "names the namespace sb-{workload}-{tier}-{region}-{instance}" {
        $script:Main.variables.namespaceName | Should -Be "[format('sb-{0}-{1}-{2}-{3}', parameters('workloadName'), parameters('environment'), parameters('regionCode'), parameters('instance'))]"
        $script:Main.parameters.regionCode.defaultValue | Should -Be "eastus2"
        $script:Main.parameters.instance.defaultValue | Should -Be "001"
    }

    It "tags with the Pike mandatory set" {
        @($script:Main.variables.mandatoryTags.Keys | Sort-Object) | Should -Be @("Application", "CostCenter", "Environment", "ManagedBy", "Owner")
        $script:Main.variables.mandatoryTags.ManagedBy | Should -Be "pike-platform"
        $script:AvmParams.tags.value | Should -Be "[variables('mandatoryTags')]"
    }

    It "sends diagnostics to the caller's workspace" {
        $diag = @($script:AvmParams.diagnosticSettings.value)
        $diag.Count | Should -Be 1
        $diag[0].workspaceResourceId | Should -Be "[parameters('logAnalyticsWorkspaceId')]"
    }

    It "accepts dev, qa, uat and prod only (no stg)" {
        $script:Main.parameters.environment.allowedValues | Should -Be @("dev", "qa", "uat", "prod")
    }

    It "offers Standard (default) and Premium; Premium alone takes messaging units" {
        $script:Main.parameters.skuName.defaultValue | Should -Be "Standard"
        $script:Main.parameters.skuName.allowedValues | Should -Be @("Standard", "Premium")
        $script:AvmParams.skuObject | Should -Be "[if(equals(parameters('skuName'), 'Premium'), createObject('value', createObject('name', 'Premium', 'capacity', parameters('capacity'))), createObject('value', createObject('name', parameters('skuName'))))]"
        $script:Main.parameters.zoneRedundant.defaultValue | Should -BeFalse
    }

    It "creates a namespace private endpoint only when privateEndpointSubnetId is set" {
        $pe = [string]$script:AvmParams.privateEndpoints
        $pe | Should -Match "^\[if\(empty\(parameters\('privateEndpointSubnetId'\)\), createObject\('value', createArray\(\)\)"
        $pe | Should -Match "'service', 'namespace'"
        $pe | Should -Match "parameters\('privateDnsZoneId'\)"
    }

    It "turns public access off by default only when there is a private endpoint" {
        $script:Main.parameters.publicNetworkAccess.defaultValue | Should -Be ""
        $script:Main.variables.effectivePublicNetworkAccess | Should -Be "[if(empty(parameters('publicNetworkAccess')), if(empty(parameters('privateEndpointSubnetId')), 'Enabled', 'Disabled'), if(equals(parameters('publicNetworkAccess'), 'Disabled'), 'Disabled', 'Enabled'))]"
        $script:AvmParams.publicNetworkAccess.value | Should -Be "[variables('effectivePublicNetworkAccess')]"
    }

    It "maps send and receive to Data Sender and Data Receiver, and grants nothing else" {
        $script:Main.variables.roleIds.send | Should -Be $script:SenderRole
        $script:Main.variables.roleIds.receive | Should -Be $script:ReceiverRole
        @($script:Main.variables.roleIds.Keys | Sort-Object) | Should -Be @("receive", "send")
        foreach ($v in "namespaceRoleAssignments", "avmQueues", "avmTopics") {
            $script:Main.variables[$v] | Should -Match "'principalType', 'ServicePrincipal', 'roleDefinitionIdOrName', variables\('roleIds'\)\[lambdaVariables\('g'\)\.access\]" -Because $v
        }
    }

    It "grants on the namespace, and on queues and topics declared here, through AVM" {
        $script:AvmParams.roleAssignments.value | Should -Be "[variables('namespaceRoleAssignments')]"
        $script:Main.variables.namespaceRoleAssignments | Should -Match "equals\(lambdaVariables\('g'\)\.scope, 'namespace'\)"
        $script:Main.variables.avmQueues | Should -Match "equals\(lambdaVariables\('g'\)\.scope, 'queue'\), equals\(tryGet\(lambdaVariables\('g'\), 'queue'\), lambdaVariables\('q'\)\.name\)"
        $script:Main.variables.avmTopics | Should -Match "equals\(lambdaVariables\('g'\)\.scope, 'topic'\), equals\(tryGet\(lambdaVariables\('g'\), 'topic'\), lambdaVariables\('t'\)\.name\)"
    }

    It "sends subscription grants, and grants on entities not declared here, to entities.bicep, only when there are any" {
        $script:Main.variables.otherGrants | Should -Be "[concat(variables('subscriptionGrants'), variables('undeclaredQueueGrants'), variables('undeclaredTopicGrants'))]"
        $script:EntityGrants.condition | Should -Be "[not(empty(variables('otherGrants')))]"
        $script:EntityGrants.properties.parameters.grants.value | Should -Be "[variables('otherGrants')]"
        # The namespace's own output, so the grants wait for the namespace.
        $script:EntityGrants.properties.parameters.namespaceName.value | Should -Be "[reference('namespace').outputs.name.value]"
        $script:MainSource | Should -Match "module entityGrants 'entities\.bicep'"
    }
}

Describe "modules/service-bus/entities.bicep (children of an existing namespace, plan G1)" {
    It "never deploys the namespace itself" {
        $ns = @($script:EntityResources | Where-Object { $_.type -eq "Microsoft.ServiceBus/namespaces" })
        $ns.Count | Should -Be 1
        $ns[0].existing | Should -BeTrue
    }

    It "creates only queues, topics, subscriptions, rules and role assignments" {
        $created = @($script:EntityResources | Where-Object { -not $_.existing } | ForEach-Object { $_.type } | Sort-Object -Unique)
        $created | Should -Be @(
            "Microsoft.Authorization/roleAssignments",
            "Microsoft.ServiceBus/namespaces/queues",
            "Microsoft.ServiceBus/namespaces/topics",
            "Microsoft.ServiceBus/namespaces/topics/subscriptions",
            "Microsoft.ServiceBus/namespaces/topics/subscriptions/rules"
        )
    }

    It "grants Data Sender or Data Receiver only, to managed identities" {
        $script:Entities.variables.roleIds.send | Should -Be $script:SenderRole
        $script:Entities.variables.roleIds.receive | Should -Be $script:ReceiverRole
        foreach ($ra in $script:EntityResources | Where-Object { $_.type -eq "Microsoft.Authorization/roleAssignments" }) {
            $ra.properties.principalType | Should -Be "ServicePrincipal"
            $ra.properties.roleDefinitionId | Should -Match "^\[__bicep\.roleDefinitionId\(variables\('\w+Grants'\)\[copyIndex\(\)\]\.access, variables\('roleIds'\)\)\]$"
        }
        $script:Entities.functions[0].members.roleDefinitionId.output.value | Should -Be "[subscriptionResourceId('Microsoft.Authorization/roleDefinitions', parameters('ids')[parameters('access')])]"
    }

    It "names role assignments as AVM does: guid(entity ID, principal ID, role definition ID)" {
        $names = @{}
        foreach ($ra in $script:EntityResources | Where-Object { $_.type -eq "Microsoft.Authorization/roleAssignments" }) { $names[$ra.scope] = $ra.name }
        $names.Count | Should -Be 4
        foreach ($n in $names.Values) {
            $n | Should -Match "^\[guid\(resourceId\('Microsoft\.ServiceBus/namespaces[^']*', parameters\('namespaceName'\).*\), variables\('\w+Grants'\)\[copyIndex\(\)\]\.principalId, __bicep\.roleDefinitionId\("
        }
        # AVM's own formula, from the topic module main.bicep compiles.
        $topic = Find-Nested $script:Avm.properties.template "Service Bus Namespace Topic"
        $avmRa = @(Get-Resources $topic.properties.template | Where-Object { $_.type -eq "Microsoft.Authorization/roleAssignments" })[0]
        $avmRa.name | Should -Match "guid\(resourceId\('Microsoft\.ServiceBus/namespaces/topics', parameters\('namespaceName'\), parameters\('name'\)\), .*\.principalId, .*\.roleDefinitionId\)\)\]$"
    }

    It "fills unset queue settings with AVM's defaults" {
        $avm = Get-AvmDefaults (Find-Nested $script:Avm.properties.template "Service Bus Namespace Queue")
        foreach ($k in $script:Entities.variables.queueDefaults.Keys) {
            $script:Entities.variables.queueDefaults[$k] | Should -Be $avm[$k] -Because $k
        }
        $script:Entities.variables.queueDefaults.Count | Should -Be 12
    }

    It "fills unset topic settings with AVM's defaults" {
        $avm = Get-AvmDefaults (Find-Nested $script:Avm.properties.template "Service Bus Namespace Topic")
        foreach ($k in $script:Entities.variables.topicDefaults.Keys) {
            $script:Entities.variables.topicDefaults[$k] | Should -Be $avm[$k] -Because $k
        }
        $script:Entities.variables.topicDefaults.Count | Should -Be 8
    }

    It "fills unset subscription settings with what AVM sends, the topic module's overrides included" {
        $avm = Get-AvmDefaults (Find-Nested $script:Avm.properties.template "Service Bus Namespace Topic Subscription")
        foreach ($k in $script:Entities.variables.subscriptionDefaults.Keys) {
            $script:Entities.variables.subscriptionDefaults[$k] | Should -Be $avm[$k] -Because $k
        }
        $avm.defaultMessageTimeToLive | Should -Be "P14D"
        $avm.deadLetteringOnFilterEvaluationExceptions | Should -BeTrue
        $script:Entities.variables.subscriptionDefaults.Count | Should -Be 12
    }

    It "writes SQL filters as AVM does (compatibility level 20)" {
        $rule = @($script:EntityResources | Where-Object { $_.type -eq "Microsoft.ServiceBus/namespaces/topics/subscriptions/rules" })[0]
        $rule.properties.sqlFilter | Should -Match "createObject\('compatibilityLevel', 20, 'sqlExpression', "
    }

    It "compiles no any() into the template (ARM has no such function; found 2026-11-06)" {
        $script:EntitiesJson | Should -Not -Match "\bany\("
    }
}

Describe "modules/service-bus fixtures" {
    It "<_> builds" -ForEach @("main.tests.bicepparam", "premium.tests.bicepparam", "entities.tests.bicepparam") {
        $null = & az bicep build-params --file (Join-Path $PSScriptRoot $_) --stdout 2>$null
        $LASTEXITCODE | Should -Be 0
    }
}

Describe "rg-mdm-dev declares its namespace through this module (plan A5)" {
    # A5 swapped rg-mdm-dev's inline AVM call for this module with a
    # zero-change what-if (PR description). These pin what it sends, so a
    # later edit can't drift the live namespace by accident.
    BeforeAll {
        $script:MdmParams = $script:MdmSb.properties.parameters
        $script:MdmAvm = Find-Nested $script:MdmSb.properties.template "Service Bus Namespaces"
    }

    It "calls modules/service-bus, not AVM directly" {
        $script:MdmSource | Should -Match "module services '\.\./\.\./\.\./\.\./modules/domain-platform/tier-services\.bicep'"
        Get-Content (Join-Path $script:RepoRoot "modules/domain-platform/tier-services.bicep") -Raw | Should -Match "module serviceBus '\.\./service-bus/main\.bicep'"
        $script:MdmServices.properties.parameters.serviceBusEnabled.value | Should -BeTrue
        $script:MdmSource | Should -Not -Match "br/public:avm/res/service-bus/namespace"
        $script:MdmAvm | Should -Not -BeNullOrEmpty
    }

    It "is Standard, not zone redundant and public, as live" {
        $script:MdmParams.skuName.value | Should -Be "Standard"
        $script:MdmParams.zoneRedundant.value | Should -BeFalse
        $script:MdmParams.publicNetworkAccess.value | Should -Be "Enabled"
        $script:MdmParams.ContainsKey("privateEndpointSubnetId") | Should -BeFalse
    }

    It "keeps the name sb-mdm-dev-eastus2-001 (default instance) and the unit's region" {
        $script:MdmParams.ContainsKey("instance") | Should -BeFalse
        $script:MdmParams.regionCode.value | Should -Be "[variables('regionCode')]"
        $script:MdmServices.properties.template.variables.regionCode | Should -Be "eastus2"
    }

    It "declares topic employee-changes with subscription concur-connector as live" {
        $script:MdmParams.topics.value | Should -Be "[parameters('serviceBusTopics')]"
        $topics = @($script:MdmServices.properties.parameters.serviceBusTopics.value)
        $topics.Count | Should -Be 1
        $topics[0].name | Should -Be "employee-changes"
        $subs = @($topics[0].subscriptions)
        $subs.Count | Should -Be 1
        $subs[0].name | Should -Be "concur-connector"
        $subs[0].maxDeliveryCount | Should -Be 10
        $subs[0].deadLetteringOnMessageExpiration | Should -BeTrue
        # Queues come from the unit's serviceBusQueues param (the B2 canary's
        # b2-canary queue, ci/b2-canary), not declared inline.
        $script:MdmParams.queues.value | Should -Be "[parameters('serviceBusQueues')]"
        $script:MdmServices.properties.parameters.serviceBusQueues.value | Should -Be "[parameters('serviceBusQueues')]"
    }

    It "grants each component send or receive on the topic, skipping none" {
        $script:MdmSource | Should -Match "map\(filter\(components, c => c\.serviceBus != 'none'\), c => \{\s+appName: c\.appName\s+scope: 'topic'\s+entity: 'employee-changes'\s+access: c\.serviceBus == 'send' \? 'send' : 'receive'"
        $script:MdmSource | Should -Match "serviceBusGrants: \[for g in serviceBusGrantRequests:"
        $script:MdmParams.grants.value | Should -Be "[parameters('serviceBusGrants')]"
    }

    It "grants a component's serviceBusQueues per queue, never the namespace" {
        $script:MdmSource | Should -Match "flatten\(map\(components, c => map\(c\.\?serviceBusQueues \?\? \[\], q => \{\s+appName: c\.appName\s+scope: 'queue'\s+entity: q\.queue"
        $script:MdmSource | Should -Match "scope: 'queue'\s+queue: g\.entity"
        $script:MdmSource | Should -Not -Match "scope: 'namespace'"
    }

    It "still passes the unit's own workspace and tags" {
        $script:MdmParams.logAnalyticsWorkspaceId.value | Should -Be "[parameters('logAnalyticsWorkspaceId')]"
        $script:MdmServices.properties.parameters.logAnalyticsWorkspaceId.value | Should -Be "[reference('platform').outputs.logAnalyticsWorkspaceId.value]"
        foreach ($k in "costCenter", "owner", "applicationName") {
            $script:MdmParams[$k].value | Should -Be "[parameters('$k')]"
            $script:MdmServices.properties.parameters[$k].value | Should -Be "[parameters('$k')]"
        }
    }
}
