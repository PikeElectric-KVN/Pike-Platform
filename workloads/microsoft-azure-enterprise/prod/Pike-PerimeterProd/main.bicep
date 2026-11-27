// workloads/microsoft-azure-enterprise/prod/Pike-PerimeterProd/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'Pike-PerimeterProd' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (1); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   1  Microsoft.Compute/availabilitySets properties.virtualMachines
//
// Curated out of the export (2 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   2  inline-duplicate: also declared inline in its parent; the inline form is kept
//
// Manually excluded (1 resource, not by export-curation.jq): the
// 'Microsoft.Resources/templateSpecs/versions' child 'PikeStorm01/v1'. Its
// mainTemplate embeds two literal, non-parameterized SAS-signed blob URLs
// (logsBlobUri/statusBlobUri on a VMSnapshot extension targeting
// DCV-PikeStorm01) -- real credential material in a live resource's own
// settings, not export noise. Both SAS tokens expired 2022-07-08 (four
// years before this adoption), same confirmed-expired shape as the SCCM
// VMSS DSC-extension SAS in GAPS #79 / credential-in-code-remediation.md,
// and held back the same way: the templateSpec version is user-created
// (az resource show: createdBy KPatel-adm@pike.com, 2022-07-08, never
// modified since) so it is real, live, as-is config, not an
// Azure-managed artifact -- but stripping the embedded SAS and
// redeploying would be a genuine content change to a live resource, which
// adoption must never make. The parent 'Microsoft.Resources/templateSpecs'
// container ('PikeStorm01', no properties of its own) is adopted normally.
// See GAPS.md #86.

resource ilb_pikestorm 'Microsoft.Network/loadBalancers@2025-07-01' = {
  location: 'eastus'
  name: 'ilb-pikestorm'
  properties: {
    backendAddressPools: [
      {
        id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'ilb-pikestorm', 'PikeStorm_AV_INT')
        name: 'PikeStorm_AV_INT'
        properties: {
          loadBalancerBackendAddresses: [
            {
              name: 'Pike-PerimeterProd_dcv-pikestorm01906ipconfig1'
              properties: {}
            }
            {
              name: 'Pike-PerimeterProd_dcv-pikestorm02459ipconfig1'
              properties: {}
            }
            {
              name: 'Pike-PerimeterProd_dcv-pikestorm03288ipconfig1'
              properties: {}
            }
          ]
        }
      }
    ]
    frontendIPConfigurations: [
      {
        id: resourceId(
          'Microsoft.Network/loadBalancers/frontendIPConfigurations',
          'ilb-pikestorm',
          'LoadBalancerFrontEnd_INR'
        )
        name: 'LoadBalancerFrontEnd_INR'
        properties: {
          privateIPAddress: '10.40.1.7'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/PerimeterProd'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    inboundNatPools: []
    inboundNatRules: []
    loadBalancingRules: [
      {
        id: resourceId('Microsoft.Network/loadBalancers/loadBalancingRules', 'ilb-pikestorm', 'Port_80_INT')
        name: 'Port_80_INT'
        properties: {
          backendAddressPool: {
            id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'ilb-pikestorm', 'PikeStorm_AV_INT')
          }
          backendAddressPools: [
            {
              id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'ilb-pikestorm', 'PikeStorm_AV_INT')
            }
          ]
          backendPort: 80
          disableOutboundSnat: true
          enableConnectionTracking: false
          enableFloatingIP: false
          enableTcpReset: false
          frontendIPConfiguration: {
            id: resourceId(
              'Microsoft.Network/loadBalancers/frontendIPConfigurations',
              'ilb-pikestorm',
              'LoadBalancerFrontEnd_INR'
            )
          }
          frontendPort: 80
          idleTimeoutInMinutes: 30
          loadDistribution: 'SourceIP'
          probe: {
            id: resourceId('Microsoft.Network/loadBalancers/probes', 'ilb-pikestorm', '80')
          }
          protocol: 'Tcp'
        }
      }
      {
        id: resourceId('Microsoft.Network/loadBalancers/loadBalancingRules', 'ilb-pikestorm', 'Port_443_INT')
        name: 'Port_443_INT'
        properties: {
          backendAddressPool: {
            id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'ilb-pikestorm', 'PikeStorm_AV_INT')
          }
          backendAddressPools: [
            {
              id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'ilb-pikestorm', 'PikeStorm_AV_INT')
            }
          ]
          backendPort: 443
          disableOutboundSnat: true
          enableConnectionTracking: false
          enableFloatingIP: false
          enableTcpReset: false
          frontendIPConfiguration: {
            id: resourceId(
              'Microsoft.Network/loadBalancers/frontendIPConfigurations',
              'ilb-pikestorm',
              'LoadBalancerFrontEnd_INR'
            )
          }
          frontendPort: 443
          idleTimeoutInMinutes: 30
          loadDistribution: 'SourceIP'
          probe: {
            id: resourceId('Microsoft.Network/loadBalancers/probes', 'ilb-pikestorm', '443')
          }
          protocol: 'Tcp'
        }
      }
    ]
    outboundRules: []
    probes: [
      {
        id: resourceId('Microsoft.Network/loadBalancers/probes', 'ilb-pikestorm', '80')
        name: '80'
        properties: {
          intervalInSeconds: 5
          noHealthyBackendsBehavior: 'AllProbedDown'
          numberOfProbes: 2
          port: 80
          probeThreshold: 1
          protocol: 'Tcp'
        }
      }
      {
        id: resourceId('Microsoft.Network/loadBalancers/probes', 'ilb-pikestorm', '443')
        name: '443'
        properties: {
          intervalInSeconds: 5
          noHealthyBackendsBehavior: 'AllProbedDown'
          numberOfProbes: 2
          port: 443
          probeThreshold: 1
          protocol: 'Tcp'
        }
      }
    ]
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
}

resource PikeStorm 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  location: 'eastus'
  name: 'PikeStorm'
  properties: {
    ddosSettings: {
      protectionMode: 'VirtualNetworkInherited'
    }
    idleTimeoutInMinutes: 4
    ipAddress: '13.82.238.253'
    ipTags: []
    publicIPAddressVersion: 'IPv4'
    publicIPAllocationMethod: 'Static'
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
}

resource PikeStorm01 'Microsoft.Resources/templateSpecs@2022-02-01' = {
  location: 'eastus'
  name: 'PikeStorm01'
  properties: {}
}

resource DCV_PikeStorm01_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_PikeStorm01
  location: 'eastus'
  name: 'IaaSDiagnostics'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {
      storageAccountEndPoint: null
      storageAccountKey: null
      storageAccountName: null
    }
    publisher: 'Microsoft.Azure.Diagnostics'
    settings: {
      StorageAccount: 'pikedevserversdiag'
      xmlCfg: null
    }
    type: 'IaaSDiagnostics'
    typeHandlerVersion: '1.5'
  }
}

resource DCV_PikeStorm01_VMSnapshot 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_PikeStorm01
  location: 'eastus'
  name: 'VMSnapshot'
  properties: {
    autoUpgradeMinorVersion: true
    publisher: 'Microsoft.Azure.RecoveryServices'
    settings: {
      commandStartTimeUTCTicks: '639268488137002533'
      commandToExecute: 'Snapshot'
      locale: 'en-us'
      logsBlobUri: null
      objectStr: 'eyJiYWNrdXBNZXRhZGF0YSI6W3siS2V5IjoiT3BlcmF0aW9uSWQiLCJWYWx1ZSI6ImJjYTJhNTQxLTI3NjYtNGQyZC05MDA3LTM4NDg2NzNhZTM0ZSJ9LHsiS2V5Ijoidm1JZCIsIlZhbHVlIjoiNWI4MmM3ZDEtNTk3MS00YjhlLWEzMGItM2IzMjc0ZGVhMmU5In0seyJLZXkiOiJDcmVhdGVkQnkiLCJWYWx1ZSI6IkNSUCJ9LHsiS2V5IjoiUGFyZW50UmVzb3VyY2VJZCIsIlZhbHVlIjoiJTJGU3Vic2NyaXB0aW9ucyUyRmIwNTgxYTIxLTZlNDYtNDAxNy1iMGYxLTM1MzBkMTFiMzViMyUyRlJlc291cmNlR3JvdXBzJTJGQVpVUkVCQUNLVVBSR19FQVNUVVNfMSUyRlZNUmVzdG9yZVBvaW50Q29sbGVjdGlvbnMlMkZBWlVSRUJBQ0tVUF9EQ1YtUElLRVNUT1JNMDFfMjI4Njk4NTM2OTY5MzIwJTJGVk1SZXN0b3JlUG9pbnRzJTJGQVpVUkVCQUNLVVBfMjAyNjEwMDZfMDIwMDA4In1dLCJkeW5hbWljQ29uZmlnc0Zyb21DUlAiOlt7IktleSI6IklzU25hcHNob3RUdGxFbmFibGVkIiwiVmFsdWUiOmZhbHNlfSx7IktleSI6IlVzZU1jY2ZUb0ZldGNoRHNhc0ZvckFsbERpc2tzIiwiVmFsdWUiOnRydWV9LHsiS2V5IjoiVXNlTWNjZkZvckxhZCIsIlZhbHVlIjp0cnVlfSx7IktleSI6IkVuYWJsZVZNU25hcHNob3RFeHRlbnNpb25Qb2xsaW5nIiwiVmFsdWUiOmZhbHNlfV0sImluY2x1ZGVkRGlza3MiOnsiZGF0YURpc2tMdW5MaXN0IjpbMF0sImluc3RhbnRBY2Nlc3NEdXJhdGlvbk1pbnV0ZXMiOm51bGwsImlzQW55RGlyZWN0RHJpdmVEaXNrSW5jbHVkZWQiOm51bGwsImlzQW55RGlza0V4Y2x1ZGVkIjpmYWxzZSwiaXNBbnlXQURpc2tJbmNsdWRlZCI6bnVsbCwiaXNPU0Rpc2tJbmNsdWRlZCI6dHJ1ZSwiaXNWTUFERUVuYWJsZWQiOm51bGwsImlzVm1nc0Jsb2JJbmNsdWRlZCI6bnVsbCwiaXNWbW1kQmxvYkluY2x1ZGVkIjpudWxsfSwic25hcHNob3RUYXNrVG9rZW4iOm51bGx9'
      statusBlobUri: null
      taskId: '3b04eef1-1cc3-4f32-8c01-986cb017a536'
      vmType: 'Microsoft.Compute/virtualMachines'
    }
    type: 'VMSnapshot'
    typeHandlerVersion: '1.0'
  }
}

resource DCV_PikeStorm02_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_PikeStorm02
  location: 'eastus'
  name: 'IaaSDiagnostics'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {
      storageAccountEndPoint: null
      storageAccountKey: null
      storageAccountName: null
    }
    publisher: 'Microsoft.Azure.Diagnostics'
    settings: {
      StorageAccount: 'pikeperimeter'
      xmlCfg: null
    }
    type: 'IaaSDiagnostics'
    typeHandlerVersion: '1.5'
  }
}

resource DCV_PikeStorm02_VMSnapshot 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_PikeStorm02
  location: 'eastus'
  name: 'VMSnapshot'
  properties: {
    autoUpgradeMinorVersion: true
    publisher: 'Microsoft.Azure.RecoveryServices'
    settings: {
      commandStartTimeUTCTicks: '639268482762867967'
      commandToExecute: 'Snapshot'
      locale: 'en-us'
      logsBlobUri: null
      objectStr: 'eyJiYWNrdXBNZXRhZGF0YSI6W3siS2V5IjoiT3BlcmF0aW9uSWQiLCJWYWx1ZSI6ImY1MDhjYWFjLTllOTYtNDY3MC1iYTM2LWE4MDY3OGZmYzRmMCJ9LHsiS2V5Ijoidm1JZCIsIlZhbHVlIjoiNWIxODY2MmUtY2YyZi00ZTAwLThmZDItZjRiOThjMDQ0MmQ1In0seyJLZXkiOiJDcmVhdGVkQnkiLCJWYWx1ZSI6IkNSUCJ9LHsiS2V5IjoiUGFyZW50UmVzb3VyY2VJZCIsIlZhbHVlIjoiJTJGU3Vic2NyaXB0aW9ucyUyRmIwNTgxYTIxLTZlNDYtNDAxNy1iMGYxLTM1MzBkMTFiMzViMyUyRlJlc291cmNlR3JvdXBzJTJGQVpVUkVCQUNLVVBSR19FQVNUVVNfMSUyRlZNUmVzdG9yZVBvaW50Q29sbGVjdGlvbnMlMkZBWlVSRUJBQ0tVUF9EQ1YtUElLRVNUT1JNMDJfMjI4Njk5OTMyNzE2NjI3JTJGVk1SZXN0b3JlUG9pbnRzJTJGQVpVUkVCQUNLVVBfMjAyNjEwMDZfMDE1MTEwIn1dLCJkeW5hbWljQ29uZmlnc0Zyb21DUlAiOlt7IktleSI6IklzU25hcHNob3RUdGxFbmFibGVkIiwiVmFsdWUiOmZhbHNlfSx7IktleSI6IlVzZU1jY2ZUb0ZldGNoRHNhc0ZvckFsbERpc2tzIiwiVmFsdWUiOnRydWV9LHsiS2V5IjoiVXNlTWNjZkZvckxhZCIsIlZhbHVlIjp0cnVlfSx7IktleSI6IkVuYWJsZVZNU25hcHNob3RFeHRlbnNpb25Qb2xsaW5nIiwiVmFsdWUiOmZhbHNlfV0sImluY2x1ZGVkRGlza3MiOnsiZGF0YURpc2tMdW5MaXN0IjpbMF0sImluc3RhbnRBY2Nlc3NEdXJhdGlvbk1pbnV0ZXMiOm51bGwsImlzQW55RGlyZWN0RHJpdmVEaXNrSW5jbHVkZWQiOm51bGwsImlzQW55RGlza0V4Y2x1ZGVkIjpmYWxzZSwiaXNBbnlXQURpc2tJbmNsdWRlZCI6bnVsbCwiaXNPU0Rpc2tJbmNsdWRlZCI6dHJ1ZSwiaXNWTUFERUVuYWJsZWQiOm51bGwsImlzVm1nc0Jsb2JJbmNsdWRlZCI6bnVsbCwiaXNWbW1kQmxvYkluY2x1ZGVkIjpudWxsfSwic25hcHNob3RUYXNrVG9rZW4iOm51bGx9'
      statusBlobUri: null
      taskId: '217a1cd9-4bfb-47c7-bed0-9dc14bd2e613'
      vmType: 'Microsoft.Compute/virtualMachines'
    }
    type: 'VMSnapshot'
    typeHandlerVersion: '1.0'
  }
}

resource DCV_PikeStorm03_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_PikeStorm03
  location: 'eastus'
  name: 'IaaSDiagnostics'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {
      storageAccountEndPoint: null
      storageAccountKey: null
      storageAccountName: null
    }
    publisher: 'Microsoft.Azure.Diagnostics'
    settings: {
      StorageAccount: 'pikeperimeter'
      xmlCfg: null
    }
    type: 'IaaSDiagnostics'
    typeHandlerVersion: '1.5'
  }
}

resource DCV_PikeStorm03_VMSnapshot 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_PikeStorm03
  location: 'eastus'
  name: 'VMSnapshot'
  properties: {
    autoUpgradeMinorVersion: true
    publisher: 'Microsoft.Azure.RecoveryServices'
    settings: {
      commandStartTimeUTCTicks: '639268462896951183'
      commandToExecute: 'Snapshot'
      locale: 'en-us'
      logsBlobUri: null
      objectStr: 'eyJiYWNrdXBNZXRhZGF0YSI6W3siS2V5IjoiT3BlcmF0aW9uSWQiLCJWYWx1ZSI6IjNlY2FmNmNhLTQ3ZTYtNDc4OC05OGZlLWE4ODEzOTBiMjdiNiJ9LHsiS2V5Ijoidm1JZCIsIlZhbHVlIjoiOGZmOWQxYjMtZGMwYi00NzdkLTllM2YtZDI4MjZhMjNhNjBlIn0seyJLZXkiOiJDcmVhdGVkQnkiLCJWYWx1ZSI6IkNSUCJ9LHsiS2V5IjoiUGFyZW50UmVzb3VyY2VJZCIsIlZhbHVlIjoiJTJGU3Vic2NyaXB0aW9ucyUyRmIwNTgxYTIxLTZlNDYtNDAxNy1iMGYxLTM1MzBkMTFiMzViMyUyRlJlc291cmNlR3JvdXBzJTJGQVpVUkVCQUNLVVBSR19FQVNUVVNfMSUyRlZNUmVzdG9yZVBvaW50Q29sbGVjdGlvbnMlMkZBWlVSRUJBQ0tVUF9EQ1YtUElLRVNUT1JNMDNfMjI4NzAwMDAyMTg0MzM1JTJGVk1SZXN0b3JlUG9pbnRzJTJGQVpVUkVCQUNLVVBfMjAyNjEwMDZfMDExODAzIn1dLCJkeW5hbWljQ29uZmlnc0Zyb21DUlAiOlt7IktleSI6IklzU25hcHNob3RUdGxFbmFibGVkIiwiVmFsdWUiOmZhbHNlfSx7IktleSI6IlVzZU1jY2ZUb0ZldGNoRHNhc0ZvckFsbERpc2tzIiwiVmFsdWUiOnRydWV9LHsiS2V5IjoiVXNlTWNjZkZvckxhZCIsIlZhbHVlIjp0cnVlfSx7IktleSI6IkVuYWJsZVZNU25hcHNob3RFeHRlbnNpb25Qb2xsaW5nIiwiVmFsdWUiOmZhbHNlfV0sImluY2x1ZGVkRGlza3MiOnsiZGF0YURpc2tMdW5MaXN0IjpbMF0sImluc3RhbnRBY2Nlc3NEdXJhdGlvbk1pbnV0ZXMiOm51bGwsImlzQW55RGlyZWN0RHJpdmVEaXNrSW5jbHVkZWQiOm51bGwsImlzQW55RGlza0V4Y2x1ZGVkIjpmYWxzZSwiaXNBbnlXQURpc2tJbmNsdWRlZCI6bnVsbCwiaXNPU0Rpc2tJbmNsdWRlZCI6dHJ1ZSwiaXNWTUFERUVuYWJsZWQiOm51bGwsImlzVm1nc0Jsb2JJbmNsdWRlZCI6bnVsbCwiaXNWbW1kQmxvYkluY2x1ZGVkIjpudWxsfSwic25hcHNob3RUYXNrVG9rZW4iOm51bGx9'
      statusBlobUri: null
      taskId: '6649bbbc-1c12-4f40-9e71-959f4dbae6ed'
      vmType: 'Microsoft.Compute/virtualMachines'
    }
    type: 'VMSnapshot'
    typeHandlerVersion: '1.0'
  }
}

resource elb_pikestorm 'Microsoft.Network/loadBalancers@2025-07-01' = {
  location: 'eastus'
  name: 'elb-pikestorm'
  properties: {
    backendAddressPools: [
      {
        id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'elb-pikestorm', 'Storm_AV')
        name: 'Storm_AV'
        properties: {
          loadBalancerBackendAddresses: [
            {
              name: 'Pike-PerimeterProd_dcv-pikestorm01906ipconfig1'
              properties: {}
            }
            {
              name: 'Pike-PerimeterProd_dcv-pikestorm02459ipconfig1'
              properties: {}
            }
            {
              name: 'Pike-PerimeterProd_dcv-pikestorm03288ipconfig1'
              properties: {}
            }
          ]
        }
      }
    ]
    frontendIPConfigurations: [
      {
        id: resourceId(
          'Microsoft.Network/loadBalancers/frontendIPConfigurations',
          'elb-pikestorm',
          'LoadBalancerFrontEnd'
        )
        name: 'LoadBalancerFrontEnd'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          publicIPAddress: {
            id: PikeStorm.id
          }
        }
      }
    ]
    inboundNatPools: []
    inboundNatRules: []
    loadBalancingRules: [
      {
        id: resourceId('Microsoft.Network/loadBalancers/loadBalancingRules', 'elb-pikestorm', 'Port_80')
        name: 'Port_80'
        properties: {
          backendAddressPool: {
            id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'elb-pikestorm', 'Storm_AV')
          }
          backendAddressPools: [
            {
              id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'elb-pikestorm', 'Storm_AV')
            }
          ]
          backendPort: 80
          disableOutboundSnat: true
          enableConnectionTracking: false
          enableFloatingIP: false
          enableTcpReset: false
          frontendIPConfiguration: {
            id: resourceId(
              'Microsoft.Network/loadBalancers/frontendIPConfigurations',
              'elb-pikestorm',
              'LoadBalancerFrontEnd'
            )
          }
          frontendPort: 80
          idleTimeoutInMinutes: 30
          loadDistribution: 'SourceIP'
          probe: {
            id: resourceId('Microsoft.Network/loadBalancers/probes', 'elb-pikestorm', '80')
          }
          protocol: 'Tcp'
        }
      }
      {
        id: resourceId('Microsoft.Network/loadBalancers/loadBalancingRules', 'elb-pikestorm', 'Port_443')
        name: 'Port_443'
        properties: {
          backendAddressPool: {
            id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'elb-pikestorm', 'Storm_AV')
          }
          backendAddressPools: [
            {
              id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'elb-pikestorm', 'Storm_AV')
            }
          ]
          backendPort: 443
          disableOutboundSnat: true
          enableConnectionTracking: false
          enableFloatingIP: false
          enableTcpReset: false
          frontendIPConfiguration: {
            id: resourceId(
              'Microsoft.Network/loadBalancers/frontendIPConfigurations',
              'elb-pikestorm',
              'LoadBalancerFrontEnd'
            )
          }
          frontendPort: 443
          idleTimeoutInMinutes: 30
          loadDistribution: 'SourceIP'
          probe: {
            id: resourceId('Microsoft.Network/loadBalancers/probes', 'elb-pikestorm', '443')
          }
          protocol: 'Tcp'
        }
      }
    ]
    outboundRules: [
      {
        id: resourceId('Microsoft.Network/loadBalancers/outboundRules', 'elb-pikestorm', 'Storm_AV')
        name: 'Storm_AV'
        properties: {
          allocatedOutboundPorts: 0
          backendAddressPool: {
            id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'elb-pikestorm', 'Storm_AV')
          }
          enableTcpReset: true
          frontendIPConfigurations: [
            {
              id: resourceId(
                'Microsoft.Network/loadBalancers/frontendIPConfigurations',
                'elb-pikestorm',
                'LoadBalancerFrontEnd'
              )
            }
          ]
          idleTimeoutInMinutes: 4
          protocol: 'All'
        }
      }
    ]
    probes: [
      {
        id: resourceId('Microsoft.Network/loadBalancers/probes', 'elb-pikestorm', '80')
        name: '80'
        properties: {
          intervalInSeconds: 5
          noHealthyBackendsBehavior: 'AllProbedDown'
          numberOfProbes: 2
          port: 80
          probeThreshold: 1
          protocol: 'Tcp'
        }
      }
      {
        id: resourceId('Microsoft.Network/loadBalancers/probes', 'elb-pikestorm', '443')
        name: '443'
        properties: {
          intervalInSeconds: 5
          noHealthyBackendsBehavior: 'AllProbedDown'
          numberOfProbes: 2
          port: 443
          probeThreshold: 1
          protocol: 'Tcp'
        }
      }
    ]
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
}

resource DCV_PikeStorm01 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-PikeStorm01'
  properties: {
    availabilitySet: {
      id: Storm_AV.id
    }
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikedevserversdiag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D4s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_pikestorm01906.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-PikeStorm01'
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
          patchMode: 'AutomaticByPlatform'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: [
        {
          caching: 'ReadOnly'
          createOption: 'Empty'
          diskSizeGB: 900
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-PikeStorm01_Data_0f076cd673644aedbcf5c07e2543096b')
            storageAccountType: 'Premium_LRS'
          }
          name: 'DCV-PikeStorm01_Data_0f076cd673644aedbcf5c07e2543096b'
          toBeDetached: false
          writeAcceleratorEnabled: false
        }
      ]
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2016-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-PikeStorm01_bde5d3f265f943e8a5a403a861389cff')
          storageAccountType: 'Standard_LRS'
        }
        name: 'DCV-PikeStorm01_bde5d3f265f943e8a5a403a861389cff'
        osType: 'Windows'
        writeAcceleratorEnabled: false
      }
    }
  }
  tags: {
    application: 'Storm'
    aum: 'prod'
  }
}

resource DCV_PikeStorm02 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-PikeStorm02'
  properties: {
    availabilitySet: {
      id: Storm_AV.id
    }
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikeperimeter.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D4s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_pikestorm02459.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-PikeStorm02'
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
          patchMode: 'AutomaticByPlatform'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: [
        {
          caching: 'ReadOnly'
          createOption: 'Empty'
          diskSizeGB: 900
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-PikeStorm02_Data_e6e2b6e6a443420181233e137bc03d6b')
            storageAccountType: 'Premium_LRS'
          }
          name: 'DCV-PikeStorm02_Data_e6e2b6e6a443420181233e137bc03d6b'
          toBeDetached: false
          writeAcceleratorEnabled: false
        }
      ]
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2016-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-PikeStorm02_9878ba0255f4438c926d626dd85336e2')
          storageAccountType: 'Standard_LRS'
        }
        name: 'DCV-PikeStorm02_9878ba0255f4438c926d626dd85336e2'
        osType: 'Windows'
        writeAcceleratorEnabled: false
      }
    }
  }
  tags: {
    application: 'Storm'
    aum: 'prod'
  }
}

resource DCV_PikeStorm03 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-PikeStorm03'
  properties: {
    availabilitySet: {
      id: Storm_AV.id
    }
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikeperimeter.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D4s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_pikestorm03288.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-PikeStorm03'
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
          patchMode: 'AutomaticByPlatform'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: [
        {
          caching: 'ReadOnly'
          createOption: 'Empty'
          diskSizeGB: 900
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-PikeStorm03_Data_91aabf1ec3614f29b3b5c2bc17f7d122')
            storageAccountType: 'Premium_LRS'
          }
          name: 'DCV-PikeStorm03_Data_91aabf1ec3614f29b3b5c2bc17f7d122'
          toBeDetached: false
          writeAcceleratorEnabled: false
        }
      ]
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2016-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-PikeStorm03_93810314341d450ba56e8dff3d208e89')
          storageAccountType: 'Standard_LRS'
        }
        name: 'DCV-PikeStorm03_93810314341d450ba56e8dff3d208e89'
        osType: 'Windows'
        writeAcceleratorEnabled: false
      }
    }
  }
  tags: {
    application: 'Storm'
    aum: 'prod'
  }
}

resource dcv_pikestorm01906 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-pikestorm01906'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-pikestorm01906', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          loadBalancerBackendAddressPools: [
            {
              id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'elb-pikestorm', 'Storm_AV')
            }
            {
              id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'ilb-pikestorm', 'PikeStorm_AV_INT')
            }
          ]
          primary: true
          privateIPAddress: '10.40.1.4'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/PerimeterProd'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-PerimeterProd/providers/Microsoft.Network/networkSecurityGroups/NSG-PerimeterProd'
      resourceGroup: 'NSG-PerimeterProd'
    }
    nicType: 'Standard'
  }
  dependsOn: []
}

resource dcv_pikestorm02459 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-pikestorm02459'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-pikestorm02459', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          loadBalancerBackendAddressPools: [
            {
              id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'elb-pikestorm', 'Storm_AV')
            }
            {
              id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'ilb-pikestorm', 'PikeStorm_AV_INT')
            }
          ]
          primary: true
          privateIPAddress: '10.40.1.5'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/PerimeterProd'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-PerimeterProd/providers/Microsoft.Network/networkSecurityGroups/NSG-PerimeterProd'
      resourceGroup: 'NSG-PerimeterProd'
    }
    nicType: 'Standard'
  }
  dependsOn: []
}

resource dcv_pikestorm03288 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-pikestorm03288'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-pikestorm03288', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          loadBalancerBackendAddressPools: [
            {
              id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'elb-pikestorm', 'Storm_AV')
            }
            {
              id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'ilb-pikestorm', 'PikeStorm_AV_INT')
            }
          ]
          primary: true
          privateIPAddress: '10.40.1.6'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/PerimeterProd'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-PerimeterProd/providers/Microsoft.Network/networkSecurityGroups/NSG-PerimeterProd'
      resourceGroup: 'NSG-PerimeterProd'
    }
    nicType: 'Standard'
  }
  dependsOn: []
}

resource Storm_AV 'Microsoft.Compute/availabilitySets@2026-03-01' = {
  location: 'eastus'
  name: 'Storm_AV'
  properties: {
    platformFaultDomainCount: 2
    platformUpdateDomainCount: 5
  }
  sku: {
    name: 'Aligned'
  }
  dependsOn: []
}

