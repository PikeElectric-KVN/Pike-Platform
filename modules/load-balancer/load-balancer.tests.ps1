#Requires -Modules Pester

<#
.SYNOPSIS
Static tests for modules/load-balancer. No Azure access needed; runs in CI.

.DESCRIPTION
Pins the design Joel approved on 2026-11-20 (docs/plans/load-balancer.md,
LB1-LB6), so a later edit can't quietly widen it:
  - internal only: the frontend takes a subnet and there's no public IP
    parameter (LB1);
  - no inbound NAT rules and no outbound rules; every rule disables
    outbound SNAT, so backends leave through the hub firewall;
  - Standard SKU, regional; zone-redundant frontend in prod only;
  - each rule names its protocol and ports, with TCP reset on for TCP,
    floating IP off and a 4-minute idle timeout;
  - default probe: TCP on the backend port, every 5 s, 2 failures;
  - diagnostics on by default (AllMetrics and health events);
  - Pike naming (lbi-) and the five mandatory tags; no stg tier.

Run: Invoke-Pester modules/load-balancer/load-balancer.tests.ps1 -Output Detailed
#>

BeforeAll {
    $json = & az bicep build --file (Join-Path $PSScriptRoot "main.bicep") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for modules/load-balancer" }
    $script:Arm = ($json -join "`n") | ConvertFrom-Json -AsHashtable
    $res = if ($script:Arm.resources -is [System.Collections.IDictionary]) { $script:Arm.resources.Values } else { $script:Arm.resources }
    $script:Avm = @($res | Where-Object { $_.type -eq "Microsoft.Resources/deployments" })
    $script:P = $script:Avm[0].properties.parameters
    $script:Copies = @{}
    foreach ($c in $script:Arm.variables.copy) { $script:Copies[$c.name] = $c.input }
    $script:Source = Get-Content (Join-Path $PSScriptRoot "main.bicep") -Raw
}

Describe "modules/load-balancer" {
    It "wraps exactly one pinned AVM load-balancer module" {
        $script:Avm.Count | Should -Be 1
        $script:Source | Should -Match "br/public:avm/res/network/load-balancer:0\.8\.0"
    }

    It "is internal only: a subnet frontend, no public IP anywhere" {
        $fe = @($script:P.frontendIPConfigurations.value)
        $fe.Count | Should -Be 1
        $fe[0] | Should -Match "'subnetResourceId', parameters\('subnetId'\)"
        $fe[0] | Should -Not -Match "publicIP"
        ($script:Arm.parameters.Keys -join " ") | Should -Not -Match "(?i)public"
    }

    It "passes no inbound NAT rules, outbound rules, role assignments or lock" {
        foreach ($k in "inboundNatRules", "outboundRules", "roleAssignments", "lock") {
            $script:P.Keys | Should -Not -Contain $k -Because "$k is outside the approved design"
        }
    }

    It "only sends privateIPAddress when one is set (AVM makes the IP static if the key exists)" {
        $script:P.frontendIPConfigurations.value[0] | Should -Match "if\(empty\(parameters\('privateIPAddress'\)\), createObject\(\), createObject\('privateIPAddress'"
    }

    It "is Standard and regional" {
        $script:P.skuName.value | Should -Be "Standard"
        $script:P.skuTier.value | Should -Be "Regional"
    }

    It "is zone-redundant in prod only" {
        $script:P.frontendIPConfigurations.value[0] | Should -Match "'availabilityZones', variables\('frontendZones'\)"
        $script:Arm.variables.frontendZones | Should -Match "equals\(parameters\('environment'\), 'prod'\), createArray\(1, 2, 3\), createArray\(\)"
    }

    It "makes every rule explicit: TCP reset for TCP, no floating IP, 4-minute idle, outbound SNAT off" {
        $r = $script:Copies.lbRules
        $r.protocol | Should -Be "[parameters('rules')[copyIndex('lbRules')].protocol]"
        $r.frontendPort | Should -Be "[parameters('rules')[copyIndex('lbRules')].frontendPort]"
        $r.backendPort | Should -Be "[parameters('rules')[copyIndex('lbRules')].backendPort]"
        $r.enableTcpReset | Should -Be "[equals(parameters('rules')[copyIndex('lbRules')].protocol, 'Tcp')]"
        $r.enableFloatingIP | Should -BeFalse
        $r.idleTimeoutInMinutes | Should -Be 4
        $r.disableOutboundSnat | Should -BeTrue
        $script:P.loadBalancingRules.value | Should -Be "[variables('lbRules')]"
    }

    It "requires rules to name their protocol and ports (no defaults that open ports)" {
        $ruleType = $script:Arm.definitions.ruleType.properties
        foreach ($k in "name", "protocol", "frontendPort", "backendPort") {
            $ruleType[$k].ContainsKey("nullable") | Should -Be $false -Because "$k must be required"
        }
        $script:Arm.parameters.rules.minLength | Should -Be 1
    }

    It "defaults each rule's probe to TCP on its backend port, every 5 s, 2 failures" {
        $p = $script:Copies.probes
        $p.protocol | Should -Match "'Tcp'\)\]$"
        $p.port | Should -Match "\.backendPort\)\]$"
        $p.intervalInSeconds | Should -Be 5
        $p.probeThreshold | Should -Be 2
        $script:P.probes.value | Should -Be "[variables('probes')]"
    }

    It "sends AllMetrics and health events to the workspace by default" {
        $script:Arm.parameters.enableDiagnostics.defaultValue | Should -BeTrue
        $script:Arm.parameters.logAnalyticsWorkspaceId.ContainsKey("defaultValue") | Should -Be $false
        $diag = $script:P.diagnosticSettings
        $diag | Should -Match "AllMetrics"
        $diag | Should -Match "LoadBalancerHealthEvent"
        $diag | Should -Match "parameters\('enableDiagnostics'\)"
    }

    It "uses Pike naming and the five mandatory tags, with no stg tier" {
        $script:Arm.variables.lbName | Should -Match "^\[take\(format\('lbi-\{0\}-\{1\}-\{2\}-\{3\}'"
        @($script:Arm.parameters.environment.allowedValues) | Should -Be @("dev", "qa", "uat", "prod")
        foreach ($t in "CostCenter", "Environment", "Owner", "Application", "ManagedBy") {
            $script:Arm.variables.mandatoryTags.Keys | Should -Contain $t
        }
        $script:P.tags.value | Should -Be "[variables('mandatoryTags')]"
    }

    It "outputs the backend pool ID backends join through" {
        $script:Arm.outputs.Keys | Should -Contain "backendPoolId"
    }
}
