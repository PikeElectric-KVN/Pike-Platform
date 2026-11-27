// workloads/shared-services/prod/rg-hub-network/fw-rcg-mdm.bicep
// MDM's rules on the hub firewall policy, in their own rule collection group
// like rpa, jha and the AVD groups. Joel approved 2026-11-04.
//
// Why: MDM's Container Apps send all internet traffic through fw-hub
// (rt-vnet-mdm-dev-eastus2-001, 0.0.0.0/0 to 10.240.255.4). Service Bus
// Standard has no private endpoints, so its AMQP traffic (TCP 5671) leaves
// through the firewall, which had no rule for it: fw-hub logged ~350 Deny
// "Default Action" from snet-cae-dev to sb-mdm-dev-eastus2-001
// (20.62.63.31:5671) on 2026-11-04, and concur-connector couldn't poll.
//
// The source is the whole snet-cae-dev subnet, not one app: Container Apps
// get no fixed addresses, and change-publisher sends to the same namespace.
// The destination is the namespace's FQDN (fw-hub's DNS proxy is on), which
// resolves to a Service Bus gateway IP shared across namespaces, the same
// trade-off as rpa's and the AVD groups' 5671 rules.
//
// Included by main.bicep. Prod units don't deploy through the pipeline, so
// this file is applied on its own, not with the whole unit, to keep the
// live change to this one group:
//   az deployment group create -g rg-hub-network \
//     --subscription dd3b0df5-64b5-4957-91d9-460799751de0 \
//     --name fw-rcg-mdm --template-file workloads/shared-services/prod/rg-hub-network/fw-rcg-mdm.bicep

@description('The hub firewall policy that holds this rule collection group.')
param firewallPolicyName string = 'pol-fw-hub'

resource policy 'Microsoft.Network/firewallPolicies@2025-07-01' existing = {
  name: firewallPolicyName
}

resource mdm 'Microsoft.Network/firewallPolicies/ruleCollectionGroups@2025-07-01' = {
  parent: policy
  name: 'mdm'
  properties: {
    priority: 450
    ruleCollections: [
      {
        name: 'mdm-servicebus'
        priority: 100
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
        action: {
          type: 'Allow'
        }
        rules: [
          {
            name: 'mdm-dev-servicebus-amqp'
            ruleType: 'NetworkRule'
            ipProtocols: [
              'TCP'
            ]
            sourceAddresses: [
              '10.240.44.0/24' // snet-cae-dev in vnet-mdm-dev-eastus2-001
            ]
            destinationFqdns: [
              'sb-mdm-dev-eastus2-001.servicebus.windows.net'
            ]
            destinationPorts: [
              '5671'
            ]
          }
        ]
      }
    ]
  }
}
