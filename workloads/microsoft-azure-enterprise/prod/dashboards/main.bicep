// workloads/microsoft-azure-enterprise/prod/dashboards/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'dashboards' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource _6a6e8122_f62c_48f6_b16b_53f340216e25 'Microsoft.Portal/dashboards@2025-04-01-preview' = {
  location: 'eastus'
  name: '6a6e8122-f62c-48f6-b16b-53f340216e25'
  properties: {
    lenses: [
      {
        order: 0
        parts: [
          {
            metadata: {
              inputs: [
                {
                  name: 'queryParams'
                  value: {
                    chartPartQueryParamsType: 0
                    metricQueryId: 'top-n-cpu'
                    timeRange: {
                      options: {}
                      relative: {
                        duration: 3600000
                      }
                    }
                  }
                }
                {
                  name: 'bladeName'
                  value: 'AtScaleVmInsightsBladeViewModel'
                }
                {
                  name: 'bladeParams'
                  value: {
                    perfViewSelectedTab: 0
                    scopeSelections: {
                      scopes: {
                        azure: {
                          resource: null
                          resourceGroup: null
                          resourceType: null
                          subscription: {
                            authorizationSource: 'RoleBased'
                            displayName: 'Microsoft Azure Enterprise'
                            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3'
                            state: 'Enabled'
                            subscriptionId: 'b0581a21-6e46-4017-b0f1-3530d11b35b3'
                            subscriptionPolicies: {
                              locationPlacementId: 'Public_2014-09-01'
                              quotaId: 'EnterpriseAgreement_2014-09-01'
                              spendingLimit: 'Off'
                            }
                          }
                        }
                        hybrid: {
                          computer: null
                          computerGroup: null
                          workspace: {
                            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourcegroups/aadlogs/providers/microsoft.operationalinsights/workspaces/4signonlogs'
                            location: 'eastus'
                            name: '4signonlogs'
                            properties: {
                              createdDate: 'Wed, 23 Feb 2022 13:26:43 GMT'
                              customerId: '0df05c7a-95c9-4f6c-9689-a196a0a3680c'
                              features: {
                                enableLogAccessUsingOnlyResourcePermissions: true
                                legacy: 2
                                searchVersion: 1
                              }
                              modifiedDate: 'Mon, 14 Nov 2022 16:38:14 GMT'
                              provisioningState: 'Succeeded'
                              publicNetworkAccessForIngestion: 'Enabled'
                              publicNetworkAccessForQuery: 'Enabled'
                              retentionInDays: 30
                              sku: {
                                lastSkuUpdate: 'Wed, 23 Feb 2022 13:26:43 GMT'
                                name: 'pergb2018'
                              }
                              source: 'Azure'
                              workspaceCapping: {
                                dailyQuotaGb: -1
                                dataIngestionStatus: 'RespectQuota'
                                quotaNextResetTime: 'Mon, 12 Dec 2022 16:00:00 GMT'
                              }
                            }
                            resourceGroup: 'aadlogs'
                            type: 'microsoft.operationalinsights/workspaces'
                          }
                        }
                      }
                      solutionType: 'azure'
                      timeRange: {
                        performanceTab: {
                          options: {}
                          relative: {
                            duration: 3600000
                          }
                        }
                      }
                    }
                    selectedTab: 1
                  }
                }
                {
                  name: 'defaultOptionPicks'
                  value: [
                    {
                      displayName: 'Avg'
                      id: 'Avg'
                      isSelected: false
                    }
                    {
                      displayName: 'Min'
                      id: 'Min'
                      isSelected: false
                    }
                    {
                      displayName: '50th'
                      id: 'P50'
                      isSelected: false
                    }
                    {
                      displayName: '90th'
                      id: 'P90'
                      isSelected: false
                    }
                    {
                      displayName: '95th'
                      id: 'P95'
                      isSelected: true
                    }
                    {
                      displayName: 'Max'
                      id: 'Max'
                      isSelected: false
                    }
                  ]
                }
                {
                  name: 'showOptionPicker'
                  value: false
                }
              ]
              type: 'Extension/Microsoft_Azure_WorkloadInsights/PartType/ChartPart'
            }
            position: {
              colSpan: 7
              rowSpan: 3
              x: 0
              y: 0
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'queryParams'
                  value: {
                    chartPartQueryParamsType: 0
                    metricQueryId: 'top-n-disk'
                    timeRange: {
                      options: {
                        appliedISOGrain: 'Auto'
                      }
                      relative: {
                        duration: 2592000000
                      }
                    }
                  }
                }
                {
                  name: 'bladeName'
                  value: 'AtScaleVmInsightsBladeViewModel'
                }
                {
                  name: 'bladeParams'
                  value: {
                    perfViewSelectedTab: 0
                    scopeSelections: {
                      scopes: {
                        azure: {
                          resource: null
                          resourceGroup: null
                          resourceType: 'VirtualMachine'
                          subscription: {
                            authorizationSource: 'RoleBased'
                            displayName: 'Microsoft Azure Enterprise'
                            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3'
                            state: 'Enabled'
                            subscriptionId: 'b0581a21-6e46-4017-b0f1-3530d11b35b3'
                            subscriptionPolicies: {
                              locationPlacementId: 'Public_2014-09-01'
                              quotaId: 'EnterpriseAgreement_2014-09-01'
                              spendingLimit: 'Off'
                            }
                          }
                        }
                        hybrid: {
                          computer: null
                          computerGroup: null
                          workspace: {
                            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourcegroups/aadlogs/providers/microsoft.operationalinsights/workspaces/4signonlogs'
                            location: 'eastus'
                            name: '4signonlogs'
                            properties: {
                              createdDate: 'Wed, 23 Feb 2022 13:26:43 GMT'
                              customerId: '0df05c7a-95c9-4f6c-9689-a196a0a3680c'
                              features: {
                                enableLogAccessUsingOnlyResourcePermissions: true
                                legacy: 2
                                searchVersion: 1
                              }
                              modifiedDate: 'Mon, 14 Nov 2022 16:38:14 GMT'
                              provisioningState: 'Succeeded'
                              publicNetworkAccessForIngestion: 'Enabled'
                              publicNetworkAccessForQuery: 'Enabled'
                              retentionInDays: 30
                              sku: {
                                lastSkuUpdate: 'Wed, 23 Feb 2022 13:26:43 GMT'
                                name: 'pergb2018'
                              }
                              source: 'Azure'
                              workspaceCapping: {
                                dailyQuotaGb: -1
                                dataIngestionStatus: 'RespectQuota'
                                quotaNextResetTime: 'Mon, 12 Dec 2022 16:00:00 GMT'
                              }
                            }
                            resourceGroup: 'aadlogs'
                            type: 'microsoft.operationalinsights/workspaces'
                          }
                        }
                      }
                      solutionType: 'azure'
                      timeRange: {
                        performanceTab: {
                          options: {
                            appliedISOGrain: 'Auto'
                          }
                          relative: {
                            duration: 2592000000
                          }
                        }
                      }
                    }
                    selectedTab: 1
                  }
                }
                {
                  name: 'defaultOptionPicks'
                  value: [
                    {
                      displayName: 'Avg'
                      id: 'Avg'
                      isSelected: false
                    }
                    {
                      displayName: 'Min'
                      id: 'Min'
                      isSelected: false
                    }
                    {
                      displayName: '50th'
                      id: 'P50'
                      isSelected: false
                    }
                    {
                      displayName: '90th'
                      id: 'P90'
                      isSelected: false
                    }
                    {
                      displayName: '95th'
                      id: 'P95'
                      isSelected: true
                    }
                    {
                      displayName: 'Max'
                      id: 'Max'
                      isSelected: false
                    }
                  ]
                }
                {
                  name: 'showOptionPicker'
                  value: false
                }
              ]
              type: 'Extension/Microsoft_Azure_WorkloadInsights/PartType/ChartPart'
            }
            position: {
              colSpan: 7
              rowSpan: 3
              x: 7
              y: 0
            }
          }
          {
            metadata: {
              inputs: [
                {
                  isOptional: true
                  name: 'subscriptionIds'
                  value: [
                    '2fa45aec-148d-4cf7-b03e-5447c5a84162'
                    '47e828b0-eef6-4f8d-a8df-1078c92062ec'
                    '7e8ce1e2-5b16-4b88-b2b4-b81f7712ee5f'
                    '92131074-5bf6-47e5-bd01-73b0ec091748'
                    'b0581a21-6e46-4017-b0f1-3530d11b35b3'
                  ]
                }
                {
                  isOptional: true
                  name: 'locations'
                }
                {
                  isOptional: true
                  name: 'resourceType'
                  value: [
                    'microsoft.network/virtualnetworks'
                    'microsoft.network/virtualnetworkgateways'
                    'microsoft.network/connections'
                    'microsoft.network/networkinterfaces'
                    'microsoft.network/publicipaddresses'
                    'microsoft.network/networksecuritygroups'
                    'microsoft.network/applicationgateways'
                    'microsoft.network/loadbalancers'
                    'microsoft.network/localnetworkgateways'
                    'microsoft.network/expressroutecircuits'
                    'microsoft.network/routetables'
                    'microsoft.network/azurefirewalls'
                    'microsoft.network/frontdoors'
                    'microsoft.network/virtualhubs'
                    'microsoft.network/virtualwans'
                    'microsoft.network/trafficmanagerprofiles'
                    'microsoft.network/privatelinkservices'
                    'microsoft.network/privateendpoints'
                    'microsoft.network/applicationgatewaywebapplicationfirewallpolicies'
                    'microsoft.network/frontdoorwebapplicationfirewallpolicies'
                    'microsoft.network/networkvirtualappliances'
                    'microsoft.network/publicipprefixes'
                    'microsoft.network/natgateways'
                  ]
                }
                {
                  isOptional: true
                  name: 'resourceGroup'
                  value: null
                }
                {
                  isOptional: true
                  name: 'healthStatusFilter'
                  value: {
                    availableResources: true
                    degradedResources: true
                    notSupportedResources: true
                    unavailableResources: true
                    unknownResources: true
                  }
                }
                {
                  isOptional: true
                  name: 'isNetworkResourceTab'
                  value: true
                }
                {
                  isOptional: true
                  name: 'sourceType'
                }
                {
                  isOptional: true
                  name: 'destinationType'
                }
                {
                  isOptional: true
                  name: 'rttValue'
                }
                {
                  isOptional: true
                  name: 'checksFailedPercent'
                }
                {
                  isOptional: true
                  name: 'filteredSourceTypes'
                }
                {
                  isOptional: true
                  name: 'filteredDestinationTypes'
                }
                {
                  isOptional: true
                  name: 'isConnectionMonitorTab'
                }
                {
                  isOptional: true
                  name: 'isTrafficTab'
                }
                {
                  isOptional: true
                  name: 'trafficStatusFilter'
                }
              ]
              type: 'Extension/Microsoft_Azure_FlowLog/PartType/HealthTilePinnedPart'
            }
            position: {
              colSpan: 6
              rowSpan: 6
              x: 14
              y: 0
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'queryParams'
                  value: {
                    chartPartQueryParamsType: 0
                    metricQueryId: 'top-n-cpu'
                    timeRange: {
                      options: {}
                      relative: {
                        duration: 3600000
                      }
                    }
                  }
                }
                {
                  name: 'bladeName'
                  value: 'AtScaleVmInsightsBladeViewModel'
                }
                {
                  name: 'bladeParams'
                  value: {
                    perfViewSelectedTab: 0
                    scopeSelections: {
                      scopes: {
                        azure: {
                          resource: null
                          resourceGroup: null
                          resourceType: null
                          subscription: {
                            authorizationSource: 'RoleBased'
                            displayName: 'Pike Enterprises Data Warehouse - Prod'
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec'
                            state: 'Enabled'
                            subscriptionId: '47e828b0-eef6-4f8d-a8df-1078c92062ec'
                            subscriptionPolicies: {
                              locationPlacementId: 'Public_2014-09-01'
                              quotaId: 'EnterpriseAgreement_2014-09-01'
                              spendingLimit: 'Off'
                            }
                          }
                        }
                        hybrid: {
                          computer: null
                          computerGroup: null
                          workspace: {
                            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourcegroups/aadlogs/providers/microsoft.operationalinsights/workspaces/4signonlogs'
                            location: 'eastus'
                            name: '4signonlogs'
                            properties: {
                              createdDate: 'Wed, 23 Feb 2022 13:26:43 GMT'
                              customerId: '0df05c7a-95c9-4f6c-9689-a196a0a3680c'
                              features: {
                                enableLogAccessUsingOnlyResourcePermissions: true
                                legacy: 2
                                searchVersion: 1
                              }
                              modifiedDate: 'Mon, 14 Nov 2022 16:38:14 GMT'
                              provisioningState: 'Succeeded'
                              publicNetworkAccessForIngestion: 'Enabled'
                              publicNetworkAccessForQuery: 'Enabled'
                              retentionInDays: 30
                              sku: {
                                lastSkuUpdate: 'Wed, 23 Feb 2022 13:26:43 GMT'
                                name: 'pergb2018'
                              }
                              source: 'Azure'
                              workspaceCapping: {
                                dailyQuotaGb: -1
                                dataIngestionStatus: 'RespectQuota'
                                quotaNextResetTime: 'Mon, 12 Dec 2022 16:00:00 GMT'
                              }
                            }
                            resourceGroup: 'aadlogs'
                            type: 'microsoft.operationalinsights/workspaces'
                          }
                        }
                      }
                      solutionType: 'azure'
                      timeRange: {
                        performanceTab: {
                          options: {}
                          relative: {
                            duration: 3600000
                          }
                        }
                      }
                    }
                    selectedTab: 1
                  }
                }
                {
                  name: 'defaultOptionPicks'
                  value: [
                    {
                      displayName: 'Avg'
                      id: 'Avg'
                      isSelected: false
                    }
                    {
                      displayName: 'Min'
                      id: 'Min'
                      isSelected: false
                    }
                    {
                      displayName: '50th'
                      id: 'P50'
                      isSelected: false
                    }
                    {
                      displayName: '90th'
                      id: 'P90'
                      isSelected: false
                    }
                    {
                      displayName: '95th'
                      id: 'P95'
                      isSelected: false
                    }
                    {
                      displayName: 'Max'
                      id: 'Max'
                      isSelected: true
                    }
                  ]
                }
                {
                  name: 'showOptionPicker'
                  value: false
                }
              ]
              type: 'Extension/Microsoft_Azure_WorkloadInsights/PartType/ChartPart'
            }
            position: {
              colSpan: 7
              rowSpan: 3
              x: 0
              y: 3
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'queryParams'
                  value: {
                    chartPartQueryParamsType: 0
                    metricQueryId: 'top-n-memory'
                    timeRange: {
                      options: {}
                      relative: {
                        duration: 3600000
                      }
                    }
                  }
                }
                {
                  name: 'bladeName'
                  value: 'AtScaleVmInsightsBladeViewModel'
                }
                {
                  name: 'bladeParams'
                  value: {
                    perfViewSelectedTab: 0
                    scopeSelections: {
                      scopes: {
                        azure: {
                          resource: null
                          resourceGroup: null
                          resourceType: null
                          subscription: {
                            authorizationSource: 'RoleBased'
                            displayName: 'Pike Enterprises Data Warehouse - Prod'
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec'
                            state: 'Enabled'
                            subscriptionId: '47e828b0-eef6-4f8d-a8df-1078c92062ec'
                            subscriptionPolicies: {
                              locationPlacementId: 'Public_2014-09-01'
                              quotaId: 'EnterpriseAgreement_2014-09-01'
                              spendingLimit: 'Off'
                            }
                          }
                        }
                        hybrid: {
                          computer: null
                          computerGroup: null
                          workspace: {
                            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourcegroups/aadlogs/providers/microsoft.operationalinsights/workspaces/4signonlogs'
                            location: 'eastus'
                            name: '4signonlogs'
                            properties: {
                              createdDate: 'Wed, 23 Feb 2022 13:26:43 GMT'
                              customerId: '0df05c7a-95c9-4f6c-9689-a196a0a3680c'
                              features: {
                                enableLogAccessUsingOnlyResourcePermissions: true
                                legacy: 2
                                searchVersion: 1
                              }
                              modifiedDate: 'Mon, 14 Nov 2022 16:38:14 GMT'
                              provisioningState: 'Succeeded'
                              publicNetworkAccessForIngestion: 'Enabled'
                              publicNetworkAccessForQuery: 'Enabled'
                              retentionInDays: 30
                              sku: {
                                lastSkuUpdate: 'Wed, 23 Feb 2022 13:26:43 GMT'
                                name: 'pergb2018'
                              }
                              source: 'Azure'
                              workspaceCapping: {
                                dailyQuotaGb: -1
                                dataIngestionStatus: 'RespectQuota'
                                quotaNextResetTime: 'Mon, 12 Dec 2022 16:00:00 GMT'
                              }
                            }
                            resourceGroup: 'aadlogs'
                            type: 'microsoft.operationalinsights/workspaces'
                          }
                        }
                      }
                      solutionType: 'azure'
                      timeRange: {
                        performanceTab: {
                          options: {}
                          relative: {
                            duration: 3600000
                          }
                        }
                      }
                    }
                    selectedTab: 1
                  }
                }
                {
                  name: 'defaultOptionPicks'
                  value: [
                    {
                      displayName: 'Avg'
                      id: 'Avg'
                      isSelected: false
                    }
                    {
                      displayName: 'Max'
                      id: 'Max'
                      isSelected: false
                    }
                    {
                      displayName: '50th'
                      id: 'P50'
                      isSelected: false
                    }
                    {
                      displayName: '10th'
                      id: 'P10'
                      isSelected: false
                    }
                    {
                      displayName: '5th'
                      id: 'P05'
                      isSelected: true
                    }
                    {
                      displayName: 'Min'
                      id: 'Min'
                      isSelected: false
                    }
                  ]
                }
                {
                  name: 'showOptionPicker'
                  value: false
                }
              ]
              type: 'Extension/Microsoft_Azure_WorkloadInsights/PartType/ChartPart'
            }
            position: {
              colSpan: 7
              rowSpan: 3
              x: 7
              y: 3
            }
          }
          {
            metadata: {
              inputs: []
              settings: {
                content: {
                  settings: {
                    content: '<div style=\'line-height:50px;\'>\n<span style=\'font-size:16px;font-weight:bold\'>AZURE RESOURCE INVENTORY - </span>\n<span>This section gives you an overview of all your Azure resources across all subscriptions that you can access.</span>\n</div>'
                    markdownUri: null
                    subtitle: ''
                    title: ''
                  }
                }
              }
              type: 'Extension/HubsExtension/PartType/MarkdownPart'
            }
            position: {
              colSpan: 20
              rowSpan: 1
              x: 0
              y: 6
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'partTitle'
                  value: 'Top 10 resource counts by type'
                }
                {
                  name: 'query'
                  value: 'summarize ResourceCount=count() by type\r\n| order by ResourceCount\r\n| extend [\'Resource count\']=ResourceCount, [\'Resource type\']=type\r\n| project [\'Resource type\'], [\'Resource count\']\r\n| take 10'
                }
                {
                  name: 'chartType'
                  value: 1
                }
                {
                  isOptional: true
                  name: 'isShared'
                }
                {
                  isOptional: true
                  name: 'queryId'
                }
                {
                  isOptional: true
                  name: 'formatResults'
                }
                {
                  isOptional: true
                  name: 'queryScope'
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQueryChartTile'
            }
            position: {
              colSpan: 8
              rowSpan: 4
              x: 0
              y: 7
            }
          }
          {
            metadata: {
              inputs: [
                {
                  isOptional: true
                  name: 'options'
                  value: {
                    chart: {
                      metrics: [
                        {
                          aggregationType: 7
                          metricVisualization: {
                            color: '#0078D4'
                            resourceDisplayName: 'xmltojsonpikeprod'
                          }
                          name: 'requests/count'
                          namespace: 'microsoft.insights/components'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/RG-EDW_Prod/providers/microsoft.insights/components/xmltojsonpikeprod'
                            resourceGroup: 'RG-EDW_Prod'
                          }
                        }
                      ]
                      openBladeOnClick: {
                        destinationBlade: {
                          bladeName: 'ResourceMenuBlade'
                          extensionName: 'HubsExtension'
                          options: {
                            parameters: {
                              id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/RG-EDW_Prod/providers/microsoft.insights/components/xmltojsonpikeprod'
                              menuid: 'performance'
                              resourceGroup: 'RG-EDW_Prod'
                            }
                          }
                          parameters: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/RG-EDW_Prod/providers/microsoft.insights/components/xmltojsonpikeprod'
                            menuid: 'performance'
                            resourceGroup: 'RG-EDW_Prod'
                          }
                        }
                        openBlade: true
                      }
                      title: 'Server requests'
                      titleKind: 2
                      visualization: {
                        chartType: 3
                      }
                    }
                  }
                }
                {
                  isOptional: true
                  name: 'sharedTimeRange'
                }
              ]
              settings: {
                content: {
                  options: {
                    chart: {
                      metrics: [
                        {
                          aggregationType: 7
                          metricVisualization: {
                            color: '#0078D4'
                            resourceDisplayName: 'xmltojsonpikeprod'
                          }
                          name: 'requests/count'
                          namespace: 'microsoft.insights/components'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/RG-EDW_Prod/providers/microsoft.insights/components/xmltojsonpikeprod'
                            resourceGroup: 'RG-EDW_Prod'
                          }
                        }
                      ]
                      openBladeOnClick: {
                        destinationBlade: {
                          bladeName: 'ResourceMenuBlade'
                          extensionName: 'HubsExtension'
                          options: {
                            parameters: {
                              id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/RG-EDW_Prod/providers/microsoft.insights/components/xmltojsonpikeprod'
                              menuid: 'performance'
                              resourceGroup: 'RG-EDW_Prod'
                            }
                          }
                          parameters: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/RG-EDW_Prod/providers/microsoft.insights/components/xmltojsonpikeprod'
                            menuid: 'performance'
                            resourceGroup: 'RG-EDW_Prod'
                          }
                        }
                        openBlade: true
                      }
                      title: 'Server requests'
                      titleKind: 2
                      visualization: {
                        chartType: 3
                        disablePinning: true
                      }
                    }
                  }
                }
              }
              type: 'Extension/HubsExtension/PartType/MonitorChartPart'
            }
            position: {
              colSpan: 4
              rowSpan: 4
              x: 8
              y: 7
            }
          }
          {
            metadata: {
              inputs: [
                {
                  isOptional: true
                  name: 'options'
                  value: {
                    chart: {
                      metrics: [
                        {
                          aggregationType: 4
                          metricVisualization: {
                            color: '#0078D4'
                            resourceDisplayName: 'xmltojsonpikeprod'
                          }
                          name: 'requests/duration'
                          namespace: 'microsoft.insights/components'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/RG-EDW_Prod/providers/microsoft.insights/components/xmltojsonpikeprod'
                            resourceGroup: 'RG-EDW_Prod'
                          }
                        }
                      ]
                      openBladeOnClick: {
                        destinationBlade: {
                          bladeName: 'ResourceMenuBlade'
                          extensionName: 'HubsExtension'
                          options: {
                            parameters: {
                              id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/RG-EDW_Prod/providers/microsoft.insights/components/xmltojsonpikeprod'
                              menuid: 'performance'
                              resourceGroup: 'RG-EDW_Prod'
                            }
                          }
                          parameters: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/RG-EDW_Prod/providers/microsoft.insights/components/xmltojsonpikeprod'
                            menuid: 'performance'
                            resourceGroup: 'RG-EDW_Prod'
                          }
                        }
                        openBlade: true
                      }
                      title: 'Server response time'
                      titleKind: 2
                      visualization: {
                        chartType: 2
                      }
                    }
                  }
                }
                {
                  isOptional: true
                  name: 'sharedTimeRange'
                }
              ]
              settings: {
                content: {
                  options: {
                    chart: {
                      metrics: [
                        {
                          aggregationType: 4
                          metricVisualization: {
                            color: '#0078D4'
                            resourceDisplayName: 'xmltojsonpikeprod'
                          }
                          name: 'requests/duration'
                          namespace: 'microsoft.insights/components'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/RG-EDW_Prod/providers/microsoft.insights/components/xmltojsonpikeprod'
                            resourceGroup: 'RG-EDW_Prod'
                          }
                        }
                      ]
                      openBladeOnClick: {
                        destinationBlade: {
                          bladeName: 'ResourceMenuBlade'
                          extensionName: 'HubsExtension'
                          options: {
                            parameters: {
                              id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/RG-EDW_Prod/providers/microsoft.insights/components/xmltojsonpikeprod'
                              menuid: 'performance'
                              resourceGroup: 'RG-EDW_Prod'
                            }
                          }
                          parameters: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/RG-EDW_Prod/providers/microsoft.insights/components/xmltojsonpikeprod'
                            menuid: 'performance'
                            resourceGroup: 'RG-EDW_Prod'
                          }
                        }
                        openBlade: true
                      }
                      title: 'Server response time'
                      titleKind: 2
                      visualization: {
                        chartType: 2
                        disablePinning: true
                      }
                    }
                  }
                }
              }
              type: 'Extension/HubsExtension/PartType/MonitorChartPart'
            }
            position: {
              colSpan: 4
              rowSpan: 4
              x: 12
              y: 7
            }
          }
          {
            metadata: {
              inputs: [
                {
                  isOptional: true
                  name: 'userObjectId'
                }
                {
                  isOptional: true
                  name: 'startDate'
                }
                {
                  isOptional: true
                  name: 'endDate'
                }
                {
                  isOptional: true
                  name: 'fromAppsTile'
                }
              ]
              type: 'Extension/Microsoft_AAD_IAM/PartType/UsersActivitySummaryReportPart'
            }
            position: {
              colSpan: 4
              rowSpan: 2
              x: 16
              y: 7
            }
          }
          {
            metadata: {
              inputs: []
              settings: {
                content: {
                  timeFormat: 'h:mma'
                  timezoneId: 'UTC'
                  version: 1
                }
              }
              type: 'Extension/HubsExtension/PartType/ClockPart'
            }
            position: {
              colSpan: 2
              rowSpan: 2
              x: 16
              y: 9
            }
          }
          {
            metadata: {
              inputs: []
              settings: {
                content: {
                  timeFormat: 'h:mma'
                  timezoneId: 'Eastern Standard Time'
                  version: 1
                }
              }
              type: 'Extension/HubsExtension/PartType/ClockPart'
            }
            position: {
              colSpan: 2
              rowSpan: 2
              x: 18
              y: 9
            }
          }
        ]
      }
    ]
    metadata: {
      model: {
        filterLocale: {
          value: 'en-us'
        }
        filters: {
          value: {
            MsPortalFx_TimeRange: {
              displayCache: {
                name: 'UTC Time'
                value: 'Past 24 hours'
              }
              filteredPartIds: [
                'StartboardPart-MonitorChartPart-7a84fabd-ae42-4545-b5f0-f7f5c4b028df'
                'StartboardPart-MonitorChartPart-7a84fabd-ae42-4545-b5f0-f7f5c4b028e1'
              ]
              model: {
                format: 'utc'
                granularity: 'auto'
                relative: '24h'
              }
            }
          }
        }
        timeRange: {
          type: 'MsPortalFx.Composition.Configuration.ValueTypes.TimeRange'
          value: {
            relative: {
              duration: 24
              timeUnit: 1
            }
          }
        }
      }
    }
  }
  tags: {
    'hidden-title': 'Azure Dashboard'
  }
}

resource beaaee87_62ee_4172_a4f5_3e8ab56648b9 'Microsoft.Portal/dashboards@2025-04-01-preview' = {
  location: 'eastus'
  name: 'beaaee87-62ee-4172-a4f5-3e8ab56648b9'
  properties: {
    lenses: [
      {
        order: 0
        parts: [
          {
            metadata: {
              inputs: [
                {
                  isOptional: true
                  name: 'chartType'
                }
                {
                  isOptional: true
                  name: 'isShared'
                }
                {
                  isOptional: true
                  name: 'queryId'
                }
                {
                  isOptional: true
                  name: 'formatResults'
                }
                {
                  isOptional: true
                  name: 'partTitle'
                  value: 'Query 1'
                }
                {
                  isOptional: true
                  name: 'queryScope'
                  value: {
                    scope: 0
                    values: []
                  }
                }
                {
                  isOptional: true
                  name: 'query'
                  value: '// Count of all resources\nresources\n| where  type == "microsoft.sql/managedinstances" or \n  type == "microsoft.azurearcdata/sqlserverinstances" or \n  type == "microsoft.sql/servers"\n| summarize Servers=count()\n'
                }
              ]
              partHeader: {
                subtitle: ''
                title: 'Number of Servers'
              }
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQuerySingleValueTile'
            }
            position: {
              colSpan: 3
              rowSpan: 5
              x: 0
              y: 0
            }
          }
          {
            metadata: {
              inputs: [
                {
                  isOptional: true
                  name: 'isShared'
                }
                {
                  isOptional: true
                  name: 'queryId'
                }
                {
                  isOptional: true
                  name: 'formatResults'
                }
                {
                  isOptional: true
                  name: 'partTitle'
                  value: 'Query 1'
                }
                {
                  isOptional: true
                  name: 'query'
                  value: 'resources\n| where  type == "microsoft.sql/managedinstances" or \n  type == "microsoft.azurearcdata/sqlserverinstances" or \n  type == "microsoft.sql/servers"\n| summarize ResourceCount=count() by iff( type=="microsoft.sql/managedinstances","Azure SQL Manage Instance"\n,iif(type=="microsoft.azurearcdata/sqlserverinstances","Arc Enable SQL Server",iif(type=="microsoft.sql/servers","Azure SQL Server On VM","Azure SQL DB")))\n'
                }
                {
                  isOptional: true
                  name: 'chartType'
                  value: 2
                }
                {
                  isOptional: true
                  name: 'queryScope'
                  value: {
                    scope: 0
                    values: []
                  }
                }
              ]
              partHeader: {
                subtitle: ''
                title: 'Sql Server Type Distributions'
              }
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQueryChartTile'
            }
            position: {
              colSpan: 6
              rowSpan: 5
              x: 3
              y: 0
            }
          }
          {
            metadata: {
              inputs: [
                {
                  isOptional: true
                  name: 'chartType'
                }
                {
                  isOptional: true
                  name: 'isShared'
                }
                {
                  isOptional: true
                  name: 'queryId'
                }
                {
                  isOptional: true
                  name: 'formatResults'
                }
                {
                  isOptional: true
                  name: 'partTitle'
                  value: 'Query 1'
                }
                {
                  isOptional: true
                  name: 'queryScope'
                  value: {
                    scope: 0
                    values: []
                  }
                }
                {
                  isOptional: true
                  name: 'query'
                  value: '// Count of all resources\nresources\n| where  type == "microsoft.sql/managedinstances/databases" or \n  type == "microsoft.azurearcdata/sqlserverinstances/databases" or \n  type == "microsoft.sql/servers/databases"\n| count '
                }
              ]
              partHeader: {
                subtitle: ''
                title: 'Number of Databases'
              }
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQuerySingleValueTile'
            }
            position: {
              colSpan: 3
              rowSpan: 5
              x: 9
              y: 0
            }
          }
          {
            metadata: {
              inputs: [
                {
                  isOptional: true
                  name: 'isShared'
                }
                {
                  isOptional: true
                  name: 'queryId'
                }
                {
                  isOptional: true
                  name: 'formatResults'
                }
                {
                  isOptional: true
                  name: 'partTitle'
                  value: 'Query 1'
                }
                {
                  isOptional: true
                  name: 'chartType'
                  value: 2
                }
                {
                  isOptional: true
                  name: 'queryScope'
                  value: {
                    scope: 0
                    values: []
                  }
                }
                {
                  isOptional: true
                  name: 'query'
                  value: '// top ten resource types by number of resources\n// Count of all resources\nresources\n| where  type == "microsoft.sql/managedinstances/databases" or \n  type == "microsoft.azurearcdata/sqlserverinstances/databases" or \n  type == "microsoft.sql/servers/databases"\n| summarize ResourceCount=count() by iff( type=="microsoft.sql/managedinstances/databases","Azure SQL Manage Instance/databases"\n,iif(type=="microsoft.azurearcdata/sqlserverinstances/databases","Arc Enable SQL Server",iif(type=="microsoft.sql/servers","Azure SQL Server On VM","Azure SQL DB")))'
                }
              ]
              partHeader: {
                subtitle: ''
                title: 'Databases per Type'
              }
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQueryChartTile'
            }
            position: {
              colSpan: 7
              rowSpan: 5
              x: 12
              y: 0
            }
          }
          {
            metadata: {
              inputs: [
                {
                  isOptional: true
                  name: 'chartType'
                }
                {
                  isOptional: true
                  name: 'isShared'
                }
                {
                  isOptional: true
                  name: 'queryId'
                }
                {
                  isOptional: true
                  name: 'formatResults'
                }
                {
                  isOptional: true
                  name: 'partTitle'
                  value: 'Query 1'
                }
                {
                  isOptional: true
                  name: 'queryScope'
                  value: {
                    scope: 0
                    values: []
                  }
                }
                {
                  isOptional: true
                  name: 'query'
                  value: 'resources\r\n| where  type == "microsoft.sql/managedinstances/databases" or \r\n  type == "microsoft.azurearcdata/sqlserverinstances/databases" or \r\n  type == "microsoft.sql/servers/databases"\r\n| summarize Dbs=count(),Offline=sum(toint(iif(tostring(properties["state"])!="Online",1,0)))\r\n,SizeMB=sum(toint(iif(tostring(properties["sizeMB"])!="",properties["sizeMB"],0)))\r\n,Type=max(iff( type=="microsoft.sql/managedinstances/databases","Azure SQL Manage Instance"\r\n,iif(type=="microsoft.azurearcdata/sqlserverinstances/databases","Arc Enable SQL Server",iif(type=="microsoft.sql/servers/databases","Azure SQL Server On VM","Azure SQL DB")))) by Instances = tostring(split(tostring(id),"/")[8])\r\n| order by Offline'
                }
              ]
              partHeader: {
                subtitle: ''
                title: 'Dbs per Servers'
              }
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQueryGridTile'
            }
            position: {
              colSpan: 19
              rowSpan: 4
              x: 0
              y: 5
            }
          }
          {
            metadata: {
              inputs: [
                {
                  isOptional: true
                  name: 'isShared'
                }
                {
                  isOptional: true
                  name: 'queryId'
                }
                {
                  isOptional: true
                  name: 'formatResults'
                }
                {
                  isOptional: true
                  name: 'partTitle'
                  value: 'Query 2'
                }
                {
                  isOptional: true
                  name: 'chartType'
                  value: 1
                }
                {
                  isOptional: true
                  name: 'queryScope'
                  value: {
                    scope: 0
                    values: []
                  }
                }
                {
                  isOptional: true
                  name: 'query'
                  value: '// If distinct count is small (e.g. < 1000)\n// run next query to get count of each value\nresources\n| where  type == "microsoft.sql/managedinstances" or \n  type == "microsoft.azurearcdata/sqlserverinstances" or \n  type == "microsoft.sqlvirtualmachine/sqlvirtualmachines"\n| summarize Count=count() by iif(type=="microsoft.azurearcdata/sqlserverinstances"\n,tostring(properties[\'edition\'])\n, iif(type=="microsoft.sql/managedinstances", tostring(sku[\'tier\'])\n,tostring(properties[\'sqlImageSku\'])))\n| order by Count desc'
                }
              ]
              partHeader: {
                subtitle: ''
                title: 'Servers per SQL Server Editions'
              }
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQueryChartTile'
            }
            position: {
              colSpan: 6
              rowSpan: 6
              x: 0
              y: 9
            }
          }
          {
            metadata: {
              inputs: [
                {
                  isOptional: true
                  name: 'isShared'
                }
                {
                  isOptional: true
                  name: 'queryId'
                }
                {
                  isOptional: true
                  name: 'formatResults'
                }
                {
                  isOptional: true
                  name: 'chartType'
                  value: 1
                }
                {
                  isOptional: true
                  name: 'queryScope'
                  value: {
                    scope: 0
                    values: []
                  }
                }
                {
                  isOptional: true
                  name: 'partTitle'
                  value: 'Query 1'
                }
                {
                  isOptional: true
                  name: 'query'
                  value: 'resources\r\n| where type == "microsoft.azurearcdata/sqlserverinstances"\r\n| summarize Count=sum(toint(properties[\'vCore\'])) by  tostring(properties[\'edition\'])\r\n| order by Count desc'
                }
              ]
              partHeader: {
                subtitle: ''
                title: 'Cores Per Editions'
              }
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQueryChartTile'
            }
            position: {
              colSpan: 7
              rowSpan: 6
              x: 6
              y: 9
            }
          }
          {
            metadata: {
              inputs: [
                {
                  isOptional: true
                  name: 'isShared'
                }
                {
                  isOptional: true
                  name: 'queryId'
                }
                {
                  isOptional: true
                  name: 'formatResults'
                }
                {
                  isOptional: true
                  name: 'partTitle'
                  value: 'Query 2'
                }
                {
                  isOptional: true
                  name: 'chartType'
                  value: 1
                }
                {
                  isOptional: true
                  name: 'queryScope'
                  value: {
                    scope: 0
                    values: []
                  }
                }
                {
                  isOptional: true
                  name: 'query'
                  value: '// If distinct count is small (e.g. < 1000)\n// run next query to get count of each value\nresources\n| where type == "microsoft.azurearcdata/sqlserverinstances/databases"\n|summarize Count=count() by tostring(properties[\'compatibilityLevel\'])\n| order by Count desc'
                }
              ]
              partHeader: {
                subtitle: ''
                title: 'Compatibility Mode'
              }
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQueryChartTile'
            }
            position: {
              colSpan: 6
              rowSpan: 6
              x: 13
              y: 9
            }
          }
          {
            metadata: {
              inputs: [
                {
                  isOptional: true
                  name: 'isShared'
                }
                {
                  isOptional: true
                  name: 'queryId'
                }
                {
                  isOptional: true
                  name: 'formatResults'
                }
                {
                  isOptional: true
                  name: 'partTitle'
                  value: 'Query 2'
                }
                {
                  isOptional: true
                  name: 'chartType'
                  value: 1
                }
                {
                  isOptional: true
                  name: 'queryScope'
                  value: {
                    scope: 0
                    values: []
                  }
                }
                {
                  isOptional: true
                  name: 'query'
                  value: 'resources\n| where  type == "microsoft.azurearcdata/sqlserverinstances"\n| summarize Count=count() by iff(tostring(properties[\'azureDefenderStatus\'])=="Unknown", "Not Protected",tostring(properties[\'azureDefenderStatus\']))\n| order by Count desc'
                }
              ]
              partHeader: {
                subtitle: ''
                title: 'Defender for SQL'
              }
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQueryChartTile'
            }
            position: {
              colSpan: 6
              rowSpan: 6
              x: 0
              y: 15
            }
          }
          {
            metadata: {
              inputs: [
                {
                  isOptional: true
                  name: 'isShared'
                }
                {
                  isOptional: true
                  name: 'queryId'
                }
                {
                  isOptional: true
                  name: 'formatResults'
                }
                {
                  isOptional: true
                  name: 'partTitle'
                  value: 'Query 1'
                }
                {
                  isOptional: true
                  name: 'chartType'
                  value: 1
                }
                {
                  isOptional: true
                  name: 'queryScope'
                  value: {
                    scope: 0
                    values: []
                  }
                }
                {
                  isOptional: true
                  name: 'query'
                  value: 'resources\n| where [\'type\']  =="microsoft.azurearcdata/sqlserverinstances/databases"\n| summarize Count=count() by Encrypte=iif(tostring(properties[\'databaseOptions\'].isEncrypted)=="false","No", "Yes")'
                }
              ]
              partHeader: {
                subtitle: ''
                title: 'Encrypted'
              }
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQueryChartTile'
            }
            position: {
              colSpan: 6
              rowSpan: 6
              x: 6
              y: 15
            }
          }
          {
            metadata: {
              inputs: [
                {
                  isOptional: true
                  name: 'isShared'
                }
                {
                  isOptional: true
                  name: 'queryId'
                }
                {
                  isOptional: true
                  name: 'formatResults'
                }
                {
                  isOptional: true
                  name: 'partTitle'
                  value: 'Query 1'
                }
                {
                  isOptional: true
                  name: 'query'
                  value: 'resources\n| where type == "microsoft.azurearcdata/sqlserverinstances"\n| summarize Count=count() by tostring(properties[\'version\'])'
                }
                {
                  isOptional: true
                  name: 'chartType'
                  value: 1
                }
                {
                  isOptional: true
                  name: 'queryScope'
                  value: {
                    scope: 0
                    values: []
                  }
                }
              ]
              partHeader: {
                subtitle: ''
                title: 'SQL Server Versions'
              }
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQueryChartTile'
            }
            position: {
              colSpan: 7
              rowSpan: 6
              x: 12
              y: 15
            }
          }
          {
            metadata: {
              inputs: [
                {
                  isOptional: true
                  name: 'isShared'
                }
                {
                  isOptional: true
                  name: 'queryId'
                }
                {
                  isOptional: true
                  name: 'formatResults'
                }
                {
                  isOptional: true
                  name: 'partTitle'
                  value: 'Query 1'
                }
                {
                  isOptional: true
                  name: 'query'
                  value: 'resources\n| where type == "microsoft.azurearcdata/sqlserverinstances/databases"\n| where name != "tempdb"\n| extend prop_db=parse_xml(properties) \n| extend prop_db_recoveryMode = prop_db.recoveryMode\n| extend prop_db_databaseCreationDate = todatetime(prop_db.databaseCreationDate)\n| extend prop_db_backupInformation = prop_db.backupInformation\n| extend prop_db_backupInformation_lastFullBackup = todatetime(prop_db.backupInformation.lastFullBackup)\n| extend calc_lastBackupAgeDays = iff(isnull(prop_db_backupInformation_lastFullBackup),\n                                        datetime_diff(\'Day\',now(),prop_db_databaseCreationDate),\n                                        datetime_diff(\'Day\',now(),prop_db_backupInformation_lastFullBackup)\n                                    )\n| extend Backup_1day = iif( calc_lastBackupAgeDays <=1 , 1 , 0)\n| extend Backup_7day = iif( calc_lastBackupAgeDays >1  and calc_lastBackupAgeDays <=7 , 1 , 0)\n| extend Backup_over7day = iif( calc_lastBackupAgeDays >7 , 1 , 0)\n| extend Backup_desc = case(\n                            isnull(prop_db_backupInformation_lastFullBackup), "no backups at all", \n                            datetime_diff(\'Day\',now(),prop_db_backupInformation_lastFullBackup) <= 1, "1 day", \n                            datetime_diff(\'Day\',now(),prop_db_backupInformation_lastFullBackup) <= 7, "7 days", \n                            datetime_diff(\'Day\',now(),prop_db_backupInformation_lastFullBackup) <= 30, "1 Month", \n                            "older than a month")\n| project database_name = name, RecoveryModel = prop_db_recoveryMode, Last_Full_Backup = prop_db_backupInformation_lastFullBackup , Backup_Age_Days = calc_lastBackupAgeDays  ,Backup_1day  ,Backup_7day  ,Backup_over7day, Backup_desc\n| summarize Count=count() by Backup_desc'
                }
                {
                  isOptional: true
                  name: 'queryScope'
                  value: {
                    scope: 0
                    values: []
                  }
                }
                {
                  isOptional: true
                  name: 'chartType'
                  value: 2
                }
              ]
              partHeader: {
                subtitle: ''
                title: 'SQL Server Backups Intervals'
              }
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQueryChartTile'
            }
            position: {
              colSpan: 6
              rowSpan: 5
              x: 0
              y: 21
            }
          }
          {
            metadata: {
              inputs: [
                {
                  isOptional: true
                  name: 'isShared'
                }
                {
                  isOptional: true
                  name: 'queryId'
                }
                {
                  isOptional: true
                  name: 'formatResults'
                }
                {
                  isOptional: true
                  name: 'partTitle'
                  value: 'Query 1'
                }
                {
                  isOptional: true
                  name: 'query'
                  value: 'resources\n| where type == "microsoft.azurearcdata/sqlserverinstances/databases"\n| where name != "tempdb"\n| where name != "model"\n| where name != "master"\n| where name != "msdb"\n| extend prop_db=parse_xml(properties) \n| extend Recovery_Model = prop_db.recoveryMode\n| summarize Count = count() by tostring(Recovery_Model)'
                }
                {
                  isOptional: true
                  name: 'chartType'
                  value: 2
                }
                {
                  isOptional: true
                  name: 'queryScope'
                  value: {
                    scope: 0
                    values: []
                  }
                }
              ]
              partHeader: {
                subtitle: ''
                title: 'SQL Server Recovery Mode'
              }
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQueryChartTile'
            }
            position: {
              colSpan: 6
              rowSpan: 5
              x: 6
              y: 21
            }
          }
        ]
      }
    ]
    metadata: {
      model: {
        timeRange: {
          type: 'MsPortalFx.Composition.Configuration.ValueTypes.TimeRange'
          value: {
            relative: {
              duration: 24
              timeUnit: 1
            }
          }
        }
      }
    }
  }
  tags: {
    'hidden-title': 'SQL Server Instances'
  }
}
