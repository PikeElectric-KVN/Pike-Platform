#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for modules/platform-bindings. No Azure access needed; runs in CI.

.DESCRIPTION
Plan item B0d spike (decision D-BIND). The secret's value never shows in
a what-if, so its content is tested here instead: bindings.shape.bicepparam
calls platformBindings() on literal inputs and `bicep build-params`
evaluates it. Also pins the secret's fixed name and content type, that the
value is never an output and the module grants nothing, that the name and
schema version match what build-deploy's runtime-config action reads, and
how rg-mdm-dev opts concur-connector in (and no other component).

Run: Invoke-Pester modules/platform-bindings/platform-bindings.tests.ps1 -Output Detailed
#>

BeforeAll {
    function Get-Resources($arm) {
        if ($arm.resources -is [System.Collections.IDictionary]) { $arm.resources.Values } else { $arm.resources }
    }
    function Build-Params($path) {
        $out = & az bicep build-params --file $path --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build-params failed for $path" }
        ((($out -join "`n") | ConvertFrom-Json -AsHashtable).parametersJson | ConvertFrom-Json -AsHashtable).parameters
    }

    $shape = Build-Params (Join-Path $PSScriptRoot "bindings.shape.bicepparam")
    $script:Full = $shape.full.value
    $script:IdentityOnly = $shape.identityOnly.value

    $json = & az bicep build --file (Join-Path $PSScriptRoot "main.bicep") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for modules/platform-bindings/main.bicep" }
    $script:Arm = ($json -join "`n") | ConvertFrom-Json -AsHashtable
    $script:All = @(Get-Resources $script:Arm)
    $script:Secret = @($script:All | Where-Object { $_.type -eq "Microsoft.KeyVault/vaults/secrets" })

    $unitDir = Join-Path $PSScriptRoot "../../workloads/mdm/nonprod/rg-mdm-dev"
    $unit = & az bicep build --file (Join-Path $unitDir "main.bicep") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for rg-mdm-dev" }
    $unitAll = @(Get-Resources (($unit -join "`n") | ConvertFrom-Json -AsHashtable))
    $script:UnitBindings = @($unitAll | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.copy.name -eq "platformBindings" })
    # The namespace comes from modules/domain-platform tier-services.bicep
    # (new-domain plan A-3); the unit passes its topics as serviceBusTopics.
    $script:UnitTopics = @(@($unitAll | Where-Object { $_.type -eq "Microsoft.Resources/deployments" -and $_.name -eq "domain-platform-services" })[0].properties.parameters.serviceBusTopics.value)
    $script:Components = @((Build-Params (Join-Path $unitDir "main.bicepparam")).components.value)

    $script:ActionScript = Get-Content -Raw (Join-Path $PSScriptRoot "../../.github/actions/runtime-config/apply-runtime-config.sh")
}

Describe "the platform-bindings document (version 1)" {
    It "carries the schema version, component, tier and identity" {
        $script:Full.schemaVersion | Should -Be 1
        $script:Full.component | Should -Be "concur-connector"
        $script:Full.tier | Should -Be "dev"
        $script:Full.identity.clientId | Should -Be "00000000-0000-0000-0000-000000000001"
    }

    It "carries the namespace and the entities passed in, as given" {
        $script:Full.serviceBus.namespace | Should -Be "sb-mdm-dev-eastus2-001.servicebus.windows.net"
        $e = @($script:Full.serviceBus.entities)
        $e.Count | Should -Be 1
        $e[0].topic | Should -Be "employee-changes"
        $e[0].subscription | Should -Be "concur-connector"
        $e[0].access | Should -Be "receive"
    }

    It "carries the App Insights connection string" {
        $script:Full.appInsights.connectionString | Should -Be "InstrumentationKey=00000000-0000-0000-0000-000000000002"
    }

    It "has exactly these top-level keys, so a new one is a deliberate change" {
        @($script:Full.Keys | Sort-Object) | Should -Be @("appInsights", "component", "identity", "schemaVersion", "serviceBus", "tier")
    }

    It "leaves out serviceBus and appInsights when they're empty" {
        @($script:IdentityOnly.Keys | Sort-Object) | Should -Be @("component", "identity", "schemaVersion", "tier")
    }
}

Describe "modules/platform-bindings" {
    It "writes one secret, named platform-bindings, into the existing vault passed in" {
        $script:Secret.Count | Should -Be 1
        $script:Secret[0].name | Should -Be "[format('{0}/{1}', parameters('keyVaultName'), variables('secretName'))]"
        $script:Arm.variables.secretName | Should -Be "platform-bindings"
        @($script:All | Where-Object { $_.type -eq "Microsoft.KeyVault/vaults" }).existing | Should -BeTrue
    }

    It "stores the document from platformBindings() as JSON" {
        $script:Secret[0].properties.contentType | Should -Be "application/json"
        $script:Secret[0].properties.value | Should -BeLike "*string(__bicep.platformBindings(parameters('component'), parameters('tier'), parameters('identityClientId'), parameters('serviceBusNamespace'), parameters('serviceBusEntities'), parameters('appInsightsConnectionString')))*"
    }

    It "grants nothing: the deploy identity already reads its own vault" {
        @($script:All | Where-Object { $_.type -like "Microsoft.Authorization/*" }).Count | Should -Be 0
    }

    It "never outputs the value" {
        @($script:Arm.outputs.Keys) | Should -Be @("secretName")
    }
}

Describe "the contract with build-deploy's runtime-config action" {
    It "the action reads the same secret name" {
        $script:ActionScript | Should -Match "(?m)^BINDINGS_SECRET=platform-bindings$"
    }

    It "the action reads this schema version" {
        $script:ActionScript -match "(?m)^BINDINGS_SCHEMA_VERSIONS='(\[[0-9, ]+\])'$" | Should -BeTrue
        @($Matches[1] | ConvertFrom-Json) | Should -Contain $script:Full.schemaVersion
    }
}

Describe "rg-mdm-dev (concur-connector, the B2 canary and the telemetry canaries)" {
    BeforeAll {
        # ci/telemetry-canary (plan A8): one per template with telemetry.
        $script:OptedIn = @("concur-connector", "b2-canary", "otel-canary-python", "otel-canary-dotnet", "otel-canary-node", "otel-canary-api-service", "otel-canary-worker")
    }

    It "opts in concur-connector, the B2 canary and the telemetry canaries only" {
        @($script:Components | Where-Object { $_.platformBindings } | ForEach-Object { $_.appName }) | Should -Be $script:OptedIn
    }

    It "every other component leaves platformBindings out, so nothing else is written" {
        @($script:Components | Where-Object { $_.appName -notin $script:OptedIn -and $_.ContainsKey("platformBindings") }).Count | Should -Be 0
    }

    It "writes one bindings module per opted-in component, into that component's vault" {
        $script:UnitBindings.Count | Should -Be 1
        $script:UnitBindings[0].copy.input | Should -BeNullOrEmpty
        $script:UnitBindings[0].copy.count | Should -Match "platformBindings"
        $p = $script:UnitBindings[0].properties.parameters
        $p.keyVaultName.value | Should -Match "componentBatches\[\{0\}\].*\.outputs\.stacks\.value\[.*\]\.keyVaultName"
        $p.identityClientId.value | Should -Match "componentBatches\[\{0\}\].*\.outputs\.stacks\.value\[.*\]\.deployIdentityClientId"
        $p.appInsightsConnectionString.value | Should -Be "[reference('services').outputs.appInsightsConnectionString.value]"
    }

    It "binds a receiver to the employee-changes subscription named after it (concur-connector's exists)" {
        $p = $script:UnitBindings[0].properties.parameters
        # Conditional params compile to one expression string, not { value }.
        $p.serviceBusEntities.value | Should -Match "'receive'\), createArray\(createObject\('topic', 'employee-changes', 'subscription', filter\(.*\)\[copyIndex\(\)\]\.appName, 'access', 'receive'\)\)"
        $p.serviceBusNamespace | Should -Match "reference\('services'\)\.outputs\.serviceBusNamespace\.value"
        $cc = @($script:Components | Where-Object { $_.appName -eq "concur-connector" })[0]
        $cc.serviceBus | Should -Be "receive"
        $topic = @($script:UnitTopics | Where-Object { $_.name -eq "employee-changes" })[0]
        @($topic.subscriptions | ForEach-Object { $_.name }) | Should -Contain "concur-connector"
    }

    It "binds a component's serviceBusQueues too, and sets the namespace for a queue-only component" {
        $p = $script:UnitBindings[0].properties.parameters
        $p.serviceBusEntities.value | Should -Match "map\(coalesce\(tryGet\(.*'serviceBusQueues'\), createArray\(\)\), lambda\('q', createObject\('queue', lambdaVariables\('q'\)\.queue, 'access', lambdaVariables\('q'\)\.access\)\)\)"
        $p.serviceBusNamespace | Should -Match "and\(equals\(.*\.serviceBus, 'none'\), empty\(coalesce\(tryGet\(.*'serviceBusQueues'\)"
        $canary = @($script:Components | Where-Object { $_.appName -eq "b2-canary" })[0]
        $canary.serviceBus | Should -Be "none"
        @($canary.serviceBusQueues | Where-Object { $_.access -eq "receive" }).queue | Should -Be "b2-canary"
    }
}
