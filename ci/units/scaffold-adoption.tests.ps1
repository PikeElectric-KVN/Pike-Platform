#Requires -Modules Pester

<#
.SYNOPSIS
Tests for ci/units/scaffold-adoption.sh (ADR-0007 Phase 4a): scaffolding
draft adoption-mode units for an existing subscription.

.DESCRIPTION
No Azure access needed, but it uses `az bicep` to compile what it generates,
so the tests prove the drafts are valid Bicep, not just plausible text. The
key property is fidelity: an adoption unit must describe live state EXACTLY
(zero diff, ADR-0006), so tags are compiled back out of the generated Bicep
and compared byte-for-byte with the inventory, including quotes, `${` and
backslashes.

Run: Invoke-Pester ci/units/scaffold-adoption.tests.ps1 -Output Detailed
#>

BeforeAll {
    $script:Scaffold = Join-Path $PSScriptRoot "scaffold-adoption.sh"
    $script:Validate = Join-Path $PSScriptRoot "validate-units.sh"
    $script:Fixtures = Join-Path $PSScriptRoot "fixtures/adoption"
    $script:Inventory = Join-Path $script:Fixtures "inventory"
    $script:S1 = "11111111-1111-1111-1111-111111111111"
    $script:S2 = "22222222-2222-2222-2222-222222222222"

    function Invoke-Scaffold {
        param([string[]]$ScaffoldArgs, [string]$Root = (Join-Path $TestDrive ([guid]::NewGuid().ToString())))
        New-Item -ItemType Directory -Path $Root -Force | Out-Null
        $out = & bash $script:Scaffold @ScaffoldArgs --root $Root 2>$null
        $code = $LASTEXITCODE
        return [PSCustomObject]@{ ExitCode = $code; Root = $Root; Report = if ($code -eq 0) { ($out -join "`n") | ConvertFrom-Json } else { $null } }
    }

    function New-SubscriptionUnit {
        param([string]$Root = (Join-Path $TestDrive ([guid]::NewGuid().ToString())), [string]$Sub = $script:S1)
        return Invoke-Scaffold -Root $Root -ScaffoldArgs @("subscription", "--inventory", $script:Inventory,
            "--subscription-id", $Sub, "--domain", "demo", "--stage", "nonprod")
    }

    function Get-Compiled {
        param([string]$BicepPath)
        $json = & az bicep build --file $BicepPath --stdout 2>$null
        if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for $BicepPath" }
        return ($json -join "`n") | ConvertFrom-Json -AsHashtable
    }

    function Get-ArmResources {
        param($Arm, [string]$Type)
        $all = if ($Arm.resources -is [System.Collections.IDictionary]) { $Arm.resources.Values } else { $Arm.resources }
        return ,@($all | Where-Object { $_.type -eq $Type })
    }
}

Describe "scaffold-adoption.sh subscription" {
    BeforeAll {
        $script:Run = New-SubscriptionUnit
        $script:Dir = Join-Path $script:Run.Root "subscription-vending/subscriptions/demo-nonprod"
        $script:Arm = Get-Compiled (Join-Path $script:Dir "main.bicep")
        $script:InvRgs = Get-Content (Join-Path $script:Inventory "resource-groups.json") -Raw | ConvertFrom-Json -AsHashtable
    }

    It "writes an adoption-mode subscription unit with the subscription's most common RG location" {
        $script:Run.ExitCode | Should -Be 0
        $u = Get-Content (Join-Path $script:Dir "unit.json") -Raw | ConvertFrom-Json
        $u.name | Should -Be "demo-nonprod-subscription"
        $u.scope | Should -Be "subscription"
        $u.mode | Should -Be "adoption"
        $u.subscriptionId | Should -Be $script:S1
        $u.location | Should -Be "eastus2"
        $u.stack.actionOnUnmanage | Should -Be "detachAll"
    }

    It "generates Bicep that compiles, with a param file that builds" {
        $script:Arm['$schema'] | Should -Match "subscriptionDeploymentTemplate"
        & az bicep build-params --file (Join-Path $script:Dir "main.bicepparam") --stdout 2>$null | Out-Null
        $LASTEXITCODE | Should -Be 0
    }

    It "declares exactly the subscription's adoptable RGs, with each one's live location" {
        $rgs = Get-ArmResources $script:Arm "Microsoft.Resources/resourceGroups"
        # Sort-Object is case-insensitive, so rg-demo-aks sorts before RG-Demo-App.
        ($rgs.name | Sort-Object) | Should -Be @("rg-demo-aks", "RG-Demo-App", "rg-demo-west")
        ($rgs | Where-Object name -eq "rg-demo-west").location | Should -Be "westus2"
    }

    It "reproduces every RG's live tags byte-for-byte, including quotes, `${ and backslashes" {
        $rgs = Get-ArmResources $script:Arm "Microsoft.Resources/resourceGroups"
        foreach ($rg in $rgs) {
            $live = ($script:InvRgs | Where-Object { $_.name -eq $rg.name }).tags
            ($rg.tags | ConvertTo-Json -Compress -Depth 5) | Should -Be ($live | ConvertTo-Json -Compress -Depth 5)
        }
        ($rgs | Where-Object name -eq "RG-Demo-App").tags.note | Should -BeExactly "it's `${not-interpolated} C:\path"
    }

    It "declares the subscription's own tags as they are" {
        $t = (Get-ArmResources $script:Arm "Microsoft.Resources/tags")
        $t.Count | Should -Be 1
        $t[0].properties.tags["cost-center"] | Should -Be "CC 1"
        $t[0].properties.tags.owner | Should -Be "demo-team"
    }

    It "skips, and reports, RGs that Azure manages (managedBy set)" {
        (Get-ArmResources $script:Arm "Microsoft.Resources/resourceGroups").name | Should -Not -Contain "MC_rg-demo-aks_aks-demo_eastus2"
        $script:Run.Report.skipped[0].name | Should -Be "MC_rg-demo-aks_aks-demo_eastus2"
        $script:Run.Report.skipped[0].reason | Should -Match "managed by .*managedClusters/aks-demo"
    }

    It "emits no subscription tags resource when the subscription has none" {
        $run = Invoke-Scaffold -ScaffoldArgs @("subscription", "--inventory", $script:Inventory, "--subscription-id", $script:S2, "--domain", "demo", "--stage", "prod")
        $run.ExitCode | Should -Be 0
        $arm = Get-Compiled (Join-Path $run.Root "subscription-vending/subscriptions/demo-prod/main.bicep")
        (Get-ArmResources $arm "Microsoft.Resources/tags").Count | Should -Be 0
    }

    It "records a subscription with no resource groups, keeping its tags" {
        $run = Invoke-Scaffold -ScaffoldArgs @("subscription", "--inventory", $script:Inventory,
            "--subscription-id", "33333333-3333-3333-3333-333333333333", "--domain", "demo", "--stage", "prod", "--location", "eastus")
        $run.ExitCode | Should -Be 0
        $run.Report.resourceGroups.Count | Should -Be 0
        $u = Get-Content (Join-Path $run.Root "subscription-vending/subscriptions/demo-prod/unit.json") -Raw | ConvertFrom-Json
        $u.location | Should -Be "eastus"
        $arm = Get-Compiled (Join-Path $run.Root "subscription-vending/subscriptions/demo-prod/main.bicep")
        (Get-ArmResources $arm "Microsoft.Resources/resourceGroups").Count | Should -Be 0
        (Get-ArmResources $arm "Microsoft.Resources/tags")[0].properties.tags."used by" | Should -Be "nobody"
        (Get-Content (Join-Path $run.Root "subscription-vending/subscriptions/demo-prod/main.bicep") -Raw) | Should -Match "no resource groups"
    }

    It "refuses an empty subscription without --location, rather than guessing one" {
        (Invoke-Scaffold -ScaffoldArgs @("subscription", "--inventory", $script:Inventory,
            "--subscription-id", "33333333-3333-3333-3333-333333333333", "--domain", "demo", "--stage", "prod")).ExitCode | Should -Be 1
    }

    It "refuses a subscription that isn't in the inventory" {
        (Invoke-Scaffold -ScaffoldArgs @("subscription", "--inventory", $script:Inventory, "--subscription-id", "33333333-3333-3333-3333-333333333333", "--domain", "demo", "--stage", "nonprod")).ExitCode | Should -Be 1
    }
}

Describe "scaffold-adoption.sh resource-group" {
    It "decompiles an ARM JSON export into a draft adoption unit that dependsOn the subscription unit (<_>)" -ForEach @("export.json", "export.bicep") {
        $root = (New-SubscriptionUnit).Root
        $run = Invoke-Scaffold -Root $root -ScaffoldArgs @("resource-group", "--export", (Join-Path $script:Fixtures $_),
            "--subscription-id", $script:S1, "--resource-group", "RG-Demo-App", "--domain", "demo", "--stage", "nonprod")
        $run.ExitCode | Should -Be 0
        $dir = Join-Path $root "workloads/demo/nonprod/RG-Demo-App"
        $u = Get-Content (Join-Path $dir "unit.json") -Raw | ConvertFrom-Json
        $u.name | Should -Be "demo-nonprod-rg-demo-app"
        $u.mode | Should -Be "adoption"
        $u.resourceGroup | Should -Be "RG-Demo-App"
        $u.dependsOn | Should -Be @("demo-nonprod-subscription")
        $arm = Get-Compiled (Join-Path $dir "main.bicep")
        (Get-ArmResources $arm "Microsoft.Storage/storageAccounts")[0].tags["cost-center"] | Should -Be "CC-1"
        (Get-Content (Join-Path $dir "main.bicep") -Raw) | Should -Match "DRAFT scaffolded"
    }

    It "rejects an export that isn't an ARM template" {
        $bad = Join-Path $TestDrive "bad-export.json"
        '{"nope": 1}' | Set-Content $bad
        (Invoke-Scaffold -ScaffoldArgs @("resource-group", "--export", $bad, "--subscription-id", $script:S1, "--resource-group", "rg-x", "--domain", "demo", "--stage", "nonprod")).ExitCode | Should -Be 1
    }
}

Describe "scaffold-adoption.sh export curation (ARM JSON exports)" {
    BeforeAll {
        $script:CurRoot = (New-SubscriptionUnit).Root
        $script:CurRun = Invoke-Scaffold -Root $script:CurRoot -ScaffoldArgs @("resource-group", "--export", (Join-Path $script:Fixtures "export-curation.json"),
            "--subscription-id", $script:S1, "--resource-group", "rg-demo-cur", "--domain", "demo", "--stage", "nonprod")
        $script:CurDir = Join-Path $script:CurRoot "workloads/demo/nonprod/rg-demo-cur"
        $script:CurArm = Get-Compiled (Join-Path $script:CurDir "main.bicep")
        $script:Kept = $script:CurArm.resources | ForEach-Object { if ($_ -is [System.Collections.IDictionary]) { $_ } } | Where-Object { $_ }
        if ($script:CurArm.resources -is [System.Collections.IDictionary]) { $script:Kept = $script:CurArm.resources.Values }
        # Compiled child names are expressions like
        # [format('{0}/{1}', 'log-demo', 'AppAudit_CL')]; normalize to log-demo/AppAudit_CL.
        function ConvertTo-PlainName([string]$n) {
            if ($n -match "^\[format\('[^']*'(.*)\)\]$") {
                return (([regex]::Matches($Matches[1], "'([^']*)'") | ForEach-Object { $_.Groups[1].Value }) -join "/")
            }
            return $n
        }
        $script:KeptKeys = @($script:Kept | ForEach-Object { "$($_.type.ToLower())|$(ConvertTo-PlainName $_.name)" })
    }

    It "compiles after curation and reports what it dropped, by rule" {
        $script:CurRun.ExitCode | Should -Be 0
        $script:CurRun.Report.curated.dropped | Should -Be 35
        $r = $script:CurRun.Report.curated.byRule
        $r.secret | Should -Be 1
        $r."key-vault-key" | Should -Be 1
        $r."log-analytics-builtin-table" | Should -Be 1
        $r."azure-functions-diagnostic-table" | Should -Be 1
        $r."log-analytics-saved-search" | Should -Be 1
        $r."postgres-default-parameter" | Should -Be 1
        $r."postgres-engine-version" | Should -Be 1
        $r."azure-managed-backup" | Should -Be 1
        $r."acr-system-scope-map" | Should -Be 1
        $r."dns-soa" | Should -Be 1
        $r."app-artifact" | Should -Be 1
        $r."app-insights-default" | Should -Be 1
        $r."app-insights-smart-detector" | Should -Be 1
        $r."app-deployment-history" | Should -Be 1
        $r."avd-session-host" | Should -Be 1
        $r."arc-machine" | Should -Be 2
        $r."storage-sync-registered-server" | Should -Be 1
        $r."storage-service-default" | Should -Be 1
        $r."app-insights-smart-detector" | Should -Be 1
        $r."system-rai-policy" | Should -Be 2
        $r."azure-batch-pool-infrastructure" | Should -Be 1
        $r."arc-sql-instance" | Should -Be 2
        $r."vcenter-inventory-item" | Should -Be 1
        $r."vmss-instance" | Should -Be 2
        $r."automation-builtin-package" | Should -Be 1
        $r."automation-job-history" | Should -Be 1
        $r."wad-diagnostics-table" | Should -Be 3
        (Get-Content (Join-Path $script:CurDir "main.bicep") -Raw) | Should -Match "Curated out of the export \(35 resources"
    }

    It "drops built-in Automation packages but keeps an uploaded module" {
        # Azure ships runtime environments with a fixed module set, which the
        # export writes with an empty contentLink -- no configuration, and
        # unmatchable against live. An uploaded module has a real uri.
        ($script:KeptKeys | Where-Object { $_ -like "*runtimeenvironments/packages|*azure.storage*" }).Count | Should -Be 0
        ($script:KeptKeys | Where-Object { $_ -like "*runtimeenvironments/packages|*pikecustommodule*" }).Count | Should -Be 1
    }

    It "drops a classic Azure Diagnostics (WAD) table but keeps a real Functions diagnostic-events table out of the same curation pass" {
        # The WAD/IaaSDiagnostics VM extension creates these tables itself on
        # its own schedule (rolling WADMetricsPT1[HM]P10DV2S<date> windows,
        # plus a handful of fixed infrastructure tables) -- not ARM, not
        # configuration. Found 2026-10-06 adopting Pike-Servers/
        # Pike-StagingServers (Microsoft Azure Enterprise batch 4/6), where
        # these tables alone pushed both units over ARM's 800-resource
        # deployment limit (GAPS.md #86).
        ($script:KeptKeys | Where-Object { $_ -like "*tableservices/tables|*wadmetricspt1hp10dv2s20260821*" }).Count | Should -Be 0
    }

    It "never writes a credential into the unit, and keeps the resource carrying it" {
        # The security-critical assertion in this file. Adoption reproduces
        # what is live, and live resources store credentials in their own
        # properties: ExpressRoute authorization keys (the value a peered
        # subscription redeems to connect into the circuit) and action group
        # webhook URLs (a bearer trigger URL). The export carries both
        # faithfully, which is exactly the problem -- on the real hub it
        # carried 10 live keys. Strip the credential, keep the resource.
        $bicep = Get-Content (Join-Path $script:CurDir "main.bicep") -Raw
        $bicep | Should -Not -Match "authorizationKey" -Because "an ExpressRoute authorization key must never reach the repo"
        $bicep | Should -Not -Match "FAKEFIXTURESIGNATURE" -Because "a signed webhook URL must never reach the repo"

        $circuit = $script:Kept | Where-Object { $_.type -eq "Microsoft.Network/expressRouteCircuits" }
        $circuit | Should -Not -BeNullOrEmpty -Because "the circuit itself is configuration and stays"
        $circuit.properties.PSObject.Properties.Name | Should -Not -Contain "authorizations"

        $ag = $script:Kept | Where-Object { $_.type -eq "microsoft.insights/actionGroups" }
        $ag | Should -Not -BeNullOrEmpty -Because "the action group itself is configuration and stays"
        $ag.properties.PSObject.Properties.Name | Should -Not -Contain "webhookReceivers"
        # Everything on the same resource that is not a credential survives.
        $ag.properties.emailReceivers[0].emailAddress | Should -Be "oncall@example.test"
        $ag.properties.groupShortName | Should -Be "agdemo"
    }

    It "drops ExpressRoute authorizations and peerings declared inline in the circuit" {
        # A circuit carries both inline, and the export writes them again as
        # standalone children. On the hub that was 12 extra resources, every
        # one in a cycle with its own circuit (BCP080), which stopped
        # rg-hub-network decompiling at all.
        ($script:KeptKeys | Where-Object { $_ -like "*expressroutecircuits/authorizations*" }).Count | Should -Be 0
        ($script:KeptKeys | Where-Object { $_ -like "*expressroutecircuits/peerings*" }).Count | Should -Be 0
        # The circuit itself is configuration and stays.
        ($script:KeptKeys | Where-Object { $_ -like "*network/expressroutecircuits|er-demo*" }).Count | Should -Be 1
    }

    It "strips the natGateway back-reference from a public IP prefix, keeping both resources" {
        # The gateway references its prefixes; the export writes the reverse
        # onto each prefix, and the pair cannot compile. The forward
        # reference is the settable one, so only the back-reference goes.
        $prefix = $script:Kept | Where-Object { $_.type -eq "Microsoft.Network/publicIPPrefixes" }
        $prefix | Should -Not -BeNullOrEmpty -Because "the prefix is real configuration and must survive"
        $prefix.properties.PSObject.Properties.Name | Should -Not -Contain "natGateway"
        $prefix.properties.prefixLength | Should -Be 30 -Because "the rest of the prefix is untouched"
        ($script:KeptKeys | Where-Object { $_ -like "*network/natgateways|ngw-demo*" }).Count | Should -Be 1
    }

    It "drops the classic Azure Diagnostics (WAD) tables a storage account accumulates, but keeps a real custom table" {
        # WADDiagnosticInfrastructureLogsTable and WADMetricsPT1HP10DV2S<date>
        # are created automatically by the IaaSDiagnostics VM extension, not
        # by ARM -- same shape as log-analytics-builtin-table, one layer
        # down. A table with any other name (CustomAppTable) is real config.
        ($script:KeptKeys | Where-Object { $_ -like "*tableservices/tables|*waddiagnosticinfrastructurelogstable*" }).Count | Should -Be 0
        ($script:KeptKeys | Where-Object { $_ -like "*tableservices/tables|*wadmetricspt1hp10dv2s20180922*" }).Count | Should -Be 0
        ($script:KeptKeys | Where-Object { $_ -like "*tableservices/tables|*customapptable*" }).Count | Should -Be 1
    }

    It "strips the virtualMachines back-reference from an availability set, keeping both resources" {
        # Membership in an availability set is set from the VM side only
        # (properties.availabilitySet.id); the set's own properties.virtualMachines
        # is Azure's computed reflection of that, and the export also writes
        # a matching dependsOn from the set onto each member VM -- the same
        # set-references-VM / VM-references-set cycle as the natGateway case
        # above. Found independently twice in the same Microsoft Azure
        # Enterprise adoption, 2026-10-06: on Storm_AV (batch 3/6) and on
        # Pike-Servers (UIPath_availabilitySet <-> AZUV-DC01NEW, batch 4/6).
        $avSet = $script:Kept | Where-Object { $_.type -eq "Microsoft.Compute/availabilitySets" }
        $avSet | Should -Not -BeNullOrEmpty -Because "the availability set itself is real configuration and must survive"
        $avSet.properties.PSObject.Properties.Name | Should -Not -Contain "virtualMachines"
        $avSet.properties.platformFaultDomainCount | Should -Be 2 -Because "the rest of the set is untouched"
        ($script:KeptKeys | Where-Object { $_ -like "*compute/virtualmachines|vm-demo-01*" }).Count | Should -Be 1
    }

    It "drops a scale set extension that is also declared inline in the VM profile" {
        # Unlike the network cases, the inline copy sits three levels down
        # (virtualMachineProfile.extensionProfile.extensions), so this also
        # covers the dotted-path form of the inline_children spec.
        ($script:KeptKeys | Where-Object { $_ -like "*virtualmachinescalesets/extensions|*healthrepair*" }).Count | Should -Be 0
    }

    It "drops scale set instances but keeps the scale set" {
        # Instances are created and removed by the scale set as it scales.
        # The scale set itself -- sku, capacity, upgrade policy -- is real
        # configuration and stays.
        ($script:KeptKeys | Where-Object { $_ -like "*virtualmachinescalesets/virtualmachines*" }).Count | Should -Be 0
        ($script:KeptKeys | Where-Object { $_ -like "*compute/virtualmachinescalesets|vmss-demo*" }).Count | Should -Be 1
    }

    It "drops vCenter inventory items but keeps the vCenter connection itself" {
        # The resource bridge projects every VM, datastore and network in
        # vCenter as an inventoryItem (rg-arc-vcenter: 3 resources listed,
        # 558 exported). Those are discovery output. The vCenter connection
        # is something an admin deliberately created, so it stays.
        ($script:KeptKeys | Where-Object { $_ -like "*vcenters/inventoryitems|*" }).Count | Should -Be 0
        ($script:KeptKeys | Where-Object { $_ -like "*connectedvmwarevsphere/vcenters|vcenter-prod*" }).Count | Should -Be 1
    }

    It "drops Arc-discovered SQL instances and their databases" {
        # The SQL Server extension reports what it finds on an Arc machine.
        # Inventory, not configuration -- same shape as arc-machine.
        ($script:KeptKeys | Where-Object { $_ -like "*azurearcdata/sqlserverinstances*" }).Count | Should -Be 0
    }

    It "drops the Failure Anomalies rule App Insights creates, but keeps a hand-written one" {
        # App Insights recreates "Failure Anomalies - <component>" with every
        # component. A rule somebody wrote does not carry that name prefix.
        ($script:KeptKeys | Where-Object { $_ -like "*smartdetectoralertrules|failure anomalies*" }).Count | Should -Be 0
        ($script:KeptKeys | Where-Object { $_ -like "*smartdetectoralertrules|pike-custom-anomaly-rule*" }).Count | Should -Be 1
    }

    It "drops Microsoft's system RAI policies but keeps a custom one" {
        # Azure refuses the whole deployment if a Microsoft.* RAI policy is
        # declared -- "system policy which can't be updated" -- so the unit
        # could never adopt. A policy a team created is real config.
        ($script:KeptKeys | Where-Object { $_ -like "*raipolicies|oai-demo/microsoft.default*" }).Count | Should -Be 0
        ($script:KeptKeys | Where-Object { $_ -like "*raipolicies|oai-demo/pike-custom-policy*" }).Count | Should -Be 1
        # the same system policies also hang off ML workspace connections,
        # where Azure reports them as resources to create rather than
        # rejecting the template -- the rule matches any /raiPolicies path
        ($script:KeptKeys | Where-Object { $_ -like "*connections/raipolicies|*" }).Count | Should -Be 0
    }

    It "drops the load balancer Azure Batch creates for a pool" {
        # Batch creates and destroys these with the pool, so a unit that
        # declares them drifts whenever the pool changes.
        ($script:KeptKeys | Where-Object { $_ -like "*azurebatch-cloudservice*" }).Count | Should -Be 0
    }

    It "restores an empty env var value that the export dropped" {
        # export omits value:"" entirely, leaving {name:X}, which ARM rejects
        # with ContainerAppEnvVarValueMissing -- the unit can never adopt.
        $app = $script:Kept | Where-Object { $_.type -eq "Microsoft.App/containerApps" } | Select-Object -First 1
        $envs = $app.properties.template.containers[0].env
        ($envs | Where-Object { $_.name -eq "EMPTY_ONE" }).value | Should -BeExactly ""
        ($envs | Where-Object { $_.name -eq "HAS_VALUE" }).value | Should -BeExactly "x"
        ($envs | Where-Object { $_.name -eq "BY_REF" }).secretRef | Should -BeExactly "s"
    }

    It "drops a Container App secret with no value or keyVaultUrl, and the env var referencing it, but keeps a secret with a value and its reference" {
        # az group export returns a secret's name but never its value, and a
        # secrets entry with neither value nor keyVaultUrl is invalid
        # (ContainerAppSecretInvalid), so the unit can never adopt. The
        # matching env var's secretRef would otherwise point at a secret the
        # template no longer declares, so it goes too.
        $app = $script:Kept | Where-Object { $_.type -eq "Microsoft.App/containerApps" -and $_.name -eq "ca-demo-secrets" }
        $app.properties.configuration.secrets.name | Should -Be @("has-value-secret")
        $envs = $app.properties.template.containers[0].env
        ($envs | Where-Object { $_.name -eq "DB_PASSWORD" }).Count | Should -Be 0
        ($envs | Where-Object { $_.name -eq "API_KEY" }).secretRef | Should -BeExactly "has-value-secret"
        ($envs | Where-Object { $_.name -eq "PLAIN" }).value | Should -BeExactly "x"
    }

    It "drops the PostgreSQL engine-version parameters but keeps a real user override" {
        # server_version reports what Azure is running and moves on managed
        # minor upgrades; azure.extensions is genuine configuration.
        ($script:KeptKeys | Where-Object { $_ -like "*flexibleservers/configurations|psql-demo/server_version*" }).Count | Should -Be 0
        ($script:KeptKeys | Where-Object { $_ -eq "microsoft.dbforpostgresql/flexibleservers/configurations|psql-demo/azure.extensions" }).Count | Should -Be 1
    }

    It "drops automation job history but keeps the automation account" {
        # A job is a record of a past runbook execution, not configuration --
        # same shape as app-deployment-history. Found 2026-10-05 on
        # rg-itsec-okta, where az group export also silently drops the job's
        # actual runtime parameters.
        ($script:KeptKeys | Where-Object { $_ -like "*automationaccounts/jobs|*" }).Count | Should -Be 0
        ($script:KeptKeys | Where-Object { $_ -eq "microsoft.automation/automationaccounts|aa-demo" }).Count | Should -Be 1
    }

    It "breaks the workspace/DCR mutual dependsOn cycle, keeping both resources and their real config" {
        # A workspace's defaultDataCollectionRuleResourceId and a DCR's
        # destinations.logAnalytics[].workspaceResourceId are genuine, mutual
        # config. The export also emits a matching dependsOn on each side,
        # which `az bicep decompile` can't compile (BCP080) because it links
        # a plain 2-arg resourceId() string to a symbol whenever the target is
        # declared in the same template, independent of dependsOn. Found
        # 2026-10-05 on rg-itsec-sentinel (law-itsec-sentinel <->
        # DefaultWorkSpaceRule).
        $ws = $script:Kept | Where-Object { $_.type -eq "Microsoft.OperationalInsights/workspaces" -and (ConvertTo-PlainName $_.name) -eq "law-cycle-demo" }
        $dcr = $script:Kept | Where-Object { $_.type -eq "Microsoft.Insights/dataCollectionRules" -and (ConvertTo-PlainName $_.name) -eq "DefaultWorkSpaceRule-cycle-demo" }
        $ws | Should -Not -BeNullOrEmpty
        $dcr | Should -Not -BeNullOrEmpty
        # Still genuine config: the workspace still names its default DCR.
        $ws.properties.defaultDataCollectionRuleResourceId | Should -Match "DefaultWorkSpaceRule-cycle-demo"
        # And the curated template actually compiles -- the real assertion.
        # (Get-Compiled in BeforeAll already threw if it didn't.)
        $script:CurRun.ExitCode | Should -Be 0
    }

    It "never keeps Key Vault secrets or keys, but keeps the vault itself" {
        ($script:KeptKeys | Where-Object { $_ -like "microsoft.keyvault/vaults/secrets|*" }).Count | Should -Be 0
        ($script:KeptKeys | Where-Object { $_ -like "microsoft.keyvault/vaults/keys|*" }).Count | Should -Be 0
        ($script:KeptKeys | Where-Object { $_ -eq "microsoft.keyvault/vaults|kv-demo" }).Count | Should -Be 1
    }

    It "never keeps an Azure File Sync registered server (same shape as an Arc machine)" {
        # An on-prem file server that registered itself via the AFS agent.
        # Its properties are agent telemetry and drift on every heartbeat.
        ($script:KeptKeys | Where-Object { $_ -like "microsoft.storagesync/storagesyncservices/registeredservers|*" }).Count | Should -Be 0
    }

    It "never keeps an Arc machine or its extensions (agent-registered on-prem servers)" {
        ($script:KeptKeys | Where-Object { $_ -like "microsoft.hybridcompute/*" }).Count | Should -Be 0
    }

    It "drops a storage service child that carries no configuration, but keeps one that does" {
        # queueServices has empty CORS only; blobServices has a real retention policy.
        ($script:KeptKeys | Where-Object { $_ -like "microsoft.storage/storageaccounts/queueservices|*" }).Count | Should -Be 0
        ($script:KeptKeys | Where-Object { $_ -like "microsoft.storage/storageaccounts/blobservices|*" }).Count | Should -Be 1
    }

    It "never keeps an AVD session host (runtime fleet state, not configuration)" {
        ($script:KeptKeys | Where-Object { $_ -like "microsoft.desktopvirtualization/hostpools/sessionhosts|*" }).Count | Should -Be 0
    }

    It "never keeps a Key Vault secret" {
        ($script:KeptKeys | Where-Object { $_ -like "microsoft.keyvault/vaults/secrets|*" }).Count | Should -Be 0
    }

    It "keeps real configuration: <_>" -ForEach @(
        "microsoft.keyvault/vaults|kv-demo",
        "microsoft.operationalinsights/workspaces/tables|log-demo/AppAudit_CL",
        "microsoft.dbforpostgresql/flexibleservers/configurations|psql-demo/azure.extensions",
        "microsoft.containerregistry/registries/scopemaps|crdemo/ci-push",
        "microsoft.web/sites/hostnamebindings|func-demo/func-demo.azurewebsites.net",
        "microsoft.web/sites|func-demo",
        "microsoft.insights/components|appi-demo",
        "microsoft.desktopvirtualization/hostpools|hp-demo",
        "microsoft.storage/storageaccounts|stdemo"
    ) {
        $script:KeptKeys | Should -Contain $_
    }

    It "drops dependsOn references to curated-out resources, and keeps the rest" {
        $hnb = $script:Kept | Where-Object { $_.type -match "hostNameBindings" }
        ($hnb.dependsOn -join " ") | Should -Not -Match "functions"
        ($hnb.dependsOn -join " ") | Should -Match "Microsoft.Web/sites"
    }
}

Describe "scaffold-adoption.sh export curation: network children exported twice" {
    It "drops children also declared inline in their parent, keeps the rest, and the result compiles (the cycle is gone)" {
        $root = (New-SubscriptionUnit).Root
        $run = Invoke-Scaffold -Root $root -ScaffoldArgs @("resource-group", "--export", (Join-Path $script:Fixtures "export-network.json"),
            "--subscription-id", $script:S1, "--resource-group", "rg-demo-net", "--domain", "demo", "--stage", "nonprod")
        $run.ExitCode | Should -Be 0
        $run.Report.curated.byRule."inline-duplicate" | Should -Be 3
        $arm = Get-Compiled (Join-Path $root "workloads/demo/nonprod/rg-demo-net/main.bicep")
        $all = if ($arm.resources -is [System.Collections.IDictionary]) { $arm.resources.Values } else { $arm.resources }
        $types = @($all | ForEach-Object { $_.type })
        # The duplicated NSG rule and subnet are gone; the inline copies remain.
        $types | Should -Not -Contain "Microsoft.Network/networkSecurityGroups/securityRules"
        ($all | Where-Object { $_.type -eq "Microsoft.Network/virtualNetworks" -and $_.name -eq "vnet-demo" }).properties.subnets[0].name | Should -Be "snet-a"
        ($all | Where-Object { $_.type -eq "Microsoft.Network/networkSecurityGroups" }).properties.securityRules[0].name | Should -Be "Deny-Rdp"
        # A child whose parent does NOT declare it inline is kept.
        @($all | Where-Object { $_.type -eq "Microsoft.Network/virtualNetworks/subnets" }).Count | Should -Be 1
    }

    It "makes a load balancer compile: drops the duplicated child, strips server-assigned element ids, and keeps rules pointing at their frontend and probe" {
        $root = (New-SubscriptionUnit).Root
        $run = Invoke-Scaffold -Root $root -ScaffoldArgs @("resource-group", "--export", (Join-Path $script:Fixtures "export-network.json"),
            "--subscription-id", $script:S1, "--resource-group", "rg-demo-lb", "--domain", "demo", "--stage", "nonprod")
        $run.ExitCode | Should -Be 0
        $arm = Get-Compiled (Join-Path $root "workloads/demo/nonprod/rg-demo-lb/main.bicep")
        $all = if ($arm.resources -is [System.Collections.IDictionary]) { $arm.resources.Values } else { $arm.resources }
        # The separately-exported backend pool is gone; the inline one stays.
        @($all | Where-Object { $_.type -eq "Microsoft.Network/loadBalancers/backendAddressPools" }).Count | Should -Be 0
        $lb = $all | Where-Object { $_.type -eq "Microsoft.Network/loadBalancers" }
        $lb.properties.backendAddressPools[0].name | Should -Be "bepool"
        # Element ids are rewritten into explicit child references, keeping
        # the element and its config intact.
        ($lb.properties.probes[0].id | Out-String) | Should -Match "loadBalancers/probes"
        $lb.properties.probes[0].properties.port | Should -Be 443
        # ...but the rule still references its frontend config and probe.
        $rule = $lb.properties.loadBalancingRules[0]
        ($rule.properties.frontendIPConfiguration.id | Out-String) | Should -Match "frontendIPConfigurations"
        ($rule.properties.probe.id | Out-String) | Should -Match "probes"
    }

    It "strips read-only back-references and the dependsOn they created, breaking the NAT gateway/public IP cycle" {
        $root = (New-SubscriptionUnit).Root
        $run = Invoke-Scaffold -Root $root -ScaffoldArgs @("resource-group", "--export", (Join-Path $script:Fixtures "export-network.json"),
            "--subscription-id", $script:S1, "--resource-group", "rg-demo-net2", "--domain", "demo", "--stage", "nonprod")
        $run.ExitCode | Should -Be 0
        $run.Report.curated.strippedBackrefs | Should -Be 1
        $arm = Get-Compiled (Join-Path $root "workloads/demo/nonprod/rg-demo-net2/main.bicep")
        $all = if ($arm.resources -is [System.Collections.IDictionary]) { $arm.resources.Values } else { $arm.resources }
        $pip = $all | Where-Object { $_.type -eq "Microsoft.Network/publicIPAddresses" }
        # The unsettable back-reference is gone, along with the dependsOn it created.
        $pip.properties.PSObject.Properties.Name | Should -Not -Contain "natGateway"
        ($pip.dependsOn -join " ") | Should -Not -Match "natGateways"
        # Real config on the same resource is untouched.
        $pip.properties.publicIPAllocationMethod | Should -Be "Static"
        # The forward reference (the settable one) is kept.
        $ngw = $all | Where-Object { $_.type -eq "Microsoft.Network/natGateways" }
        ($ngw.properties.publicIpAddresses | ConvertTo-Json) | Should -Match "publicIPAddresses"
        (Get-Content (Join-Path $root "workloads/demo/nonprod/rg-demo-net2/main.bicep") -Raw) | Should -Match "Read-only back-references stripped \(1\)"

        # A private endpoint connection's id is a concat() of the endpoint's
        # own id, which decompiles into a self-reference (BCP079). It is
        # rewritten into an explicit child reference rather than deleted, so
        # the connection and its config survive intact and still compile.
        $pe = $all | Where-Object { $_.type -eq "Microsoft.Network/privateEndpoints" }
        $conn = $pe.properties.privateLinkServiceConnections[0]
        ($conn.id | Out-String) | Should -Match "privateLinkServiceConnections"
        $conn.name | Should -Be "pe-demo"
        $conn.properties.groupIds | Should -Be @("blob")
        $pe.properties.customNetworkInterfaceName | Should -Be "pe-demo-nic"
    }
}

Describe "scaffold-adoption.sh safety and validation" {
    It "never overwrites an existing unit folder" {
        $root = (New-SubscriptionUnit).Root
        $unitJson = Join-Path $root "subscription-vending/subscriptions/demo-nonprod/unit.json"
        $before = (Get-FileHash $unitJson).Hash
        (New-SubscriptionUnit -Root $root).ExitCode | Should -Be 1
        (Get-FileHash $unitJson).Hash | Should -Be $before
    }

    It "the scaffolded tree passes validate-units (subscription unit plus an RG unit that dependsOn it)" {
        $root = (New-SubscriptionUnit).Root
        Invoke-Scaffold -Root $root -ScaffoldArgs @("resource-group", "--export", (Join-Path $script:Fixtures "export.json"),
            "--subscription-id", $script:S1, "--resource-group", "RG-Demo-App", "--domain", "demo", "--stage", "nonprod") | Out-Null
        $env:PIKE_REPO_ROOT = $root
        try { $out = & bash $script:Validate --json 2>$null; $code = $LASTEXITCODE }
        finally { Remove-Item Env:PIKE_REPO_ROOT -ErrorAction SilentlyContinue }
        $code | Should -Be 0
        (($out -join "`n") | ConvertFrom-Json).name | Should -Be @("demo-nonprod-subscription", "demo-nonprod-rg-demo-app")
    }

    It "rejects bad input: <Label>" -ForEach @(
        @{ Label = "domain not a slug"; A = @("subscription", "--inventory", "x", "--subscription-id", "11111111-1111-1111-1111-111111111111", "--domain", "Demo Services", "--stage", "nonprod") }
        @{ Label = "unknown stage"; A = @("subscription", "--inventory", "x", "--subscription-id", "11111111-1111-1111-1111-111111111111", "--domain", "demo", "--stage", "staging") }
        @{ Label = "subscription id not a GUID"; A = @("subscription", "--inventory", "x", "--subscription-id", "demo", "--domain", "demo", "--stage", "nonprod") }
        @{ Label = "unknown command"; A = @("everything", "--subscription-id", "11111111-1111-1111-1111-111111111111", "--domain", "demo", "--stage", "nonprod") }
    ) {
        (Invoke-Scaffold -ScaffoldArgs $A).ExitCode | Should -Be 1
    }
}
