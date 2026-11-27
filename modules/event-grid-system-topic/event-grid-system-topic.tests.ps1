#Requires -Modules Pester

<#
.SYNOPSIS
Static tests: modules/event-grid-system-topic (plan C3). No Azure access;
runs in CI.

.DESCRIPTION
Pins what strategy §3.4 decided: delivery to Service Bus queues and
dead-lettering to Blob both as the topic's own identity (no keys, no
webhooks), that identity granted Data Sender on its queues only and write
on its dead-letter container only, and subscriptions created after those
grants.

Run: Invoke-Pester modules/event-grid-system-topic/event-grid-system-topic.tests.ps1 -Output Detailed
#>

BeforeAll {
    $json = & az bicep build --file (Join-Path $PSScriptRoot "main.bicep") --stdout 2>$null
    if ($LASTEXITCODE -ne 0) { throw "az bicep build failed for modules/event-grid-system-topic/main.bicep" }
    $script:Arm = ($json -join "`n") | ConvertFrom-Json -AsHashtable
    # languageVersion 2.0: resources are keyed by symbolic name.
    $script:Topic = $script:Arm.resources.topic
    $script:Subs = $script:Arm.resources.eventSubscriptions
    $script:QueueGrants = $script:Arm.resources.queueGrants
    $script:DeadLetterGrant = $script:Arm.resources.deadLetterGrant
}

Describe "modules/event-grid-system-topic" {
    It "wraps AVM's system topic with a system-assigned identity and workspace diagnostics" {
        $script:Topic | Should -Not -BeNullOrEmpty
        $p = $script:Topic.properties.parameters
        $p.managedIdentities.value.systemAssigned | Should -BeTrue
        $p.diagnosticSettings.value[0].workspaceResourceId | Should -Be "[parameters('logAnalyticsWorkspaceId')]"
        $p.ContainsKey("eventSubscriptions") | Should -BeFalse -Because "subscriptions are created after the grants, outside AVM"
    }

    It "delivers to a Service Bus queue as the topic's identity, never by key or webhook" {
        $d = $script:Subs.properties.deliveryWithResourceIdentity
        $d.identity.type | Should -Be "SystemAssigned"
        $d.destination.endpointType | Should -Be "ServiceBusQueue"
        $d.destination.properties.resourceId | Should -Match "Microsoft.ServiceBus/namespaces/queues"
        $script:Subs.properties.ContainsKey("destination") | Should -BeFalse -Because "a plain destination would use keys"
    }

    It "dead-letters to the Blob container as the topic's identity" {
        $dl = $script:Subs.properties.deadLetterWithResourceIdentity
        $dl.identity.type | Should -Be "SystemAssigned"
        $dl.deadLetterDestination.endpointType | Should -Be "StorageBlob"
        $dl.deadLetterDestination.properties.blobContainerName | Should -Be "[parameters('deadLetter').container]"
    }

    It "filters by event type and optional subject, with bounded retries" {
        $f = $script:Subs.properties.filter
        $f.includedEventTypes | Should -Match "includedEventTypes"
        $f.subjectBeginsWith | Should -Match "subjectBeginsWith"
        $r = $script:Subs.properties.retryPolicy
        $r.maxDeliveryAttempts | Should -Match "maxDeliveryAttempts.*10"
        $r.eventTimeToLiveInMinutes | Should -Match "eventTimeToLiveMinutes.*1440"
    }

    It "grants Data Sender on each subscription's queue only, in the namespace's resource group" {
        $g = $script:QueueGrants.properties.parameters.grants.copy[0].input
        $g | Should -Match "createObject\('scope', 'queue', 'queue', union\(map\(parameters\('subscriptions'\)"
        $g | Should -Match "'principalId', reference\('topic'\)\.outputs\.systemAssignedMIPrincipalId\.value, 'access', 'send'\)"
        $script:QueueGrants.resourceGroup | Should -Be "[parameters('serviceBus').resourceGroupName]"
        $script:QueueGrants.subscriptionId | Should -Be "[parameters('serviceBus').subscriptionId]"
    }

    It "grants write on the dead-letter container only" {
        $g = $script:DeadLetterGrant.properties.parameters.grants.value[0]
        $g.access | Should -Be "readwrite"
        $g.container | Should -Be "[parameters('deadLetter').container]"
    }

    It "creates the subscriptions only after both grants" {
        $deps = @($script:Subs.dependsOn) -join " "
        foreach ($n in "topic", "queueGrants", "deadLetterGrant") { $deps | Should -Match $n }
    }
}
