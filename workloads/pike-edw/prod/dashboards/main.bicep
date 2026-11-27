// workloads/pike-edw/prod/dashboards/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'dashboards' (47e828b0-eef6-4f8d-a8df-1078c92062ec), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource c1c9c837_2e8e_4beb_854d_86f249af9a57 'Microsoft.Portal/dashboards@2025-04-01-preview' = {
  location: 'eastus'
  name: 'c1c9c837-2e8e-4beb-854d-86f249af9a57'
  properties: {
    lenses: [
      {
        order: 0
        parts: [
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
              colSpan: 18
              rowSpan: 1
              x: 0
              y: 0
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'partTitle'
                  value: 'Count of all my Azure resources'
                }
                {
                  name: 'query'
                  value: 'summarize Resources=count()'
                }
                {
                  isOptional: true
                  name: 'chartType'
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQuerySingleValueTile'
            }
            position: {
              colSpan: 3
              rowSpan: 4
              x: 0
              y: 1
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
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQueryChartTile'
            }
            position: {
              colSpan: 15
              rowSpan: 4
              x: 3
              y: 1
            }
          }
          {
            metadata: {
              inputs: []
              settings: {
                content: {
                  settings: {
                    content: '<div style=\'line-height:50px\'>\r\n<span style=\'font-size:16px;font-weight:bold\'>AZURE COMPUTE INVENTORY - </span>\r\n<span>This section gives you an overview of your Azure Compute usage.</span>\r\n</div>'
                    markdownUri: null
                    subtitle: ''
                    title: ''
                  }
                }
              }
              type: 'Extension/HubsExtension/PartType/MarkdownPart'
            }
            position: {
              colSpan: 18
              rowSpan: 1
              x: 0
              y: 5
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'partTitle'
                  value: 'Virtual machines count (includes classic)'
                }
                {
                  name: 'query'
                  value: 'where type == "microsoft.compute/virtualmachines" or type=="microsoft.classiccompute/virtualmachines"\r\n| summarize VMCount=count()\r\n| extend [\'Count (Virtual Machines)\']=VMCount\r\n| project [\'Count (Virtual Machines)\']'
                }
                {
                  isOptional: true
                  name: 'chartType'
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQuerySingleValueTile'
            }
            position: {
              colSpan: 4
              rowSpan: 3
              x: 0
              y: 6
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'partTitle'
                  value: 'Virtual machines by operating system'
                }
                {
                  name: 'query'
                  value: 'where type == "microsoft.compute/virtualmachines" or type == "microsoft.classiccompute/virtualmachines"\r\n| extend OSType = iff(type == "microsoft.compute/virtualmachines", tostring(properties.storageProfile.osDisk.osType),tostring(properties.storageProfile.operatingSystemDisk.operatingSystem)) \r\n| summarize VMCount=count() by OSType\r\n| order by VMCount desc\r\n|extend [\'Count (Virtual Machines)\']=VMCount\r\n| project OSType, [\'Count (Virtual Machines)\']'
                }
                {
                  name: 'chartType'
                  value: 1
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQueryChartTile'
            }
            position: {
              colSpan: 4
              rowSpan: 3
              x: 4
              y: 6
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'partTitle'
                  value: 'Virtual machines by family'
                }
                {
                  name: 'query'
                  value: 'where type == "microsoft.compute/virtualmachines" or type == "microsoft.classiccompute/virtualmachines"\r\n| extend Size = iff(type == "microsoft.compute/virtualmachines", tostring(properties.hardwareProfile.vmSize),  tostring(properties.hardwareProfile.size))\r\n| extend Family = extract(\'([^_]+)_\', 1, Size, typeof(string))\r\n| extend Family = iff(strlen(Family) == 0, Size, Family)\r\n| summarize VMCount=count() by Family\r\n| order by VMCount desc\r\n|extend [\'Count (Virtual Machines)\']=VMCount\r\n| project Family, [\'Count (Virtual Machines)\']'
                }
                {
                  name: 'chartType'
                  value: 1
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQueryChartTile'
            }
            position: {
              colSpan: 6
              rowSpan: 3
              x: 8
              y: 6
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'partTitle'
                  value: 'Count of virtual machines by type'
                }
                {
                  name: 'query'
                  value: 'where type == "microsoft.compute/virtualmachines" or type=="microsoft.classiccompute/virtualmachines"\r\n| summarize VMCount=count() by type\r\n| extend [\'Count (Virtual Machines)\']=VMCount\r\n| extend Type = iff(type == "microsoft.compute/virtualmachines", "Resource Manager", "Classic")\r\n| project Type,[\'Count (Virtual Machines)\']'
                }
                {
                  name: 'chartType'
                  value: 1
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQueryChartTile'
            }
            position: {
              colSpan: 4
              rowSpan: 3
              x: 14
              y: 6
            }
          }
          {
            metadata: {
              inputs: []
              settings: {
                content: {
                  settings: {
                    content: '<div style=\'line-height:50px\'>\n<span style=\'font-size:16px;font-weight:bold\'>AZURE STORAGE INVENTORY - </span>\n<span>This section gives you an overview of your Azure Storage usage.</span>\n</div>'
                    markdownUri: null
                    subtitle: ''
                    title: ''
                  }
                }
              }
              type: 'Extension/HubsExtension/PartType/MarkdownPart'
            }
            position: {
              colSpan: 18
              rowSpan: 1
              x: 0
              y: 9
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'partTitle'
                  value: 'Count of storage accounts by status'
                }
                {
                  name: 'query'
                  value: ' where type == "microsoft.storage/storageaccounts"\r\n | summarize StorageCount=count() by PrimaryStatus=tostring(properties.statusOfPrimary), SecondaryStatus=tostring(properties.statusOfSecondary)\r\n | extend SecondaryStatus= iff(strlen(SecondaryStatus) == 0, "No secondary", SecondaryStatus)\r\n | extend [\'Count (Storage accounts)\']=StorageCount\r\n | project-away StorageCount'
                }
                {
                  isOptional: true
                  name: 'chartType'
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQueryGridTile'
            }
            position: {
              colSpan: 6
              rowSpan: 3
              x: 0
              y: 10
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'partTitle'
                  value: 'Sum of all disk sizes (GB)'
                }
                {
                  name: 'query'
                  value: 'where type == "microsoft.compute/disks"\r\n| extend SizeGB = tolong(properties.diskSizeGB)\r\n| summarize [\'Total Disk Size (GB)\']=sum(SizeGB)'
                }
                {
                  isOptional: true
                  name: 'chartType'
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQuerySingleValueTile'
            }
            position: {
              colSpan: 3
              rowSpan: 3
              x: 6
              y: 10
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'partTitle'
                  value: 'Disks (count) by disk state'
                }
                {
                  name: 'query'
                  value: 'where type == "microsoft.compute/disks"\r\n| summarize DiskCount=count() by State=tostring(properties.diskState)\r\n| order by DiskCount desc\r\n| extend ["Count (Disks)"]=DiskCount\r\n| project State, ["Count (Disks)"]'
                }
                {
                  name: 'chartType'
                  value: 1
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQueryChartTile'
            }
            position: {
              colSpan: 5
              rowSpan: 3
              x: 9
              y: 10
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'partTitle'
                  value: 'Count of storage accounts by type'
                }
                {
                  name: 'query'
                  value: 'where type == "microsoft.storage/storageaccounts" or type=="microsoft.classicstorage/storageaccounts"\r\n| summarize StorageCount=count() by type\r\n| extend [\'Count (Storage Accounts)\']=StorageCount\r\n| extend Type = iff(type == "microsoft.storage/storageaccounts", "Resource Manager", "Classic")\r\n| project Type,[\'Count (Storage Accounts)\']'
                }
                {
                  name: 'chartType'
                  value: 1
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQueryChartTile'
            }
            position: {
              colSpan: 4
              rowSpan: 3
              x: 14
              y: 10
            }
          }
          {
            metadata: {
              inputs: []
              settings: {
                content: {
                  settings: {
                    content: '<div style=\'line-height:50px\'>\r\n<span style=\'font-size:16px;font-weight:bold\'>AZURE NETWORKING INVENTORY - </span>\r\n<span>This section gives you an overview of your Azure networking usage.</span>\r\n</div>'
                    markdownUri: null
                    subtitle: ''
                    title: ''
                  }
                }
              }
              type: 'Extension/HubsExtension/PartType/MarkdownPart'
            }
            position: {
              colSpan: 18
              rowSpan: 1
              x: 0
              y: 13
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'partTitle'
                  value: 'Count of virtual networks (includes classic)'
                }
                {
                  name: 'query'
                  value: 'where type == "microsoft.network/virtualnetworks"or type == "microsoft.classicnetwork/virtualnetworks"\r\n| summarize [\'Virtual networks\']=count()'
                }
                {
                  isOptional: true
                  name: 'chartType'
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQuerySingleValueTile'
            }
            position: {
              colSpan: 4
              rowSpan: 3
              x: 0
              y: 14
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'partTitle'
                  value: 'Count of network interfaces'
                }
                {
                  name: 'query'
                  value: 'where type == "microsoft.network/networkinterfaces"\r\n| summarize [\'Network interfaces\']=count()'
                }
                {
                  isOptional: true
                  name: 'chartType'
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQuerySingleValueTile'
            }
            position: {
              colSpan: 3
              rowSpan: 3
              x: 4
              y: 14
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'partTitle'
                  value: 'Total public IPs'
                }
                {
                  name: 'query'
                  value: 'where type == "microsoft.network/publicipaddresses"\r\n| summarize [\'Number of public IP addresses\']=count()'
                }
                {
                  isOptional: true
                  name: 'chartType'
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQuerySingleValueTile'
            }
            position: {
              colSpan: 3
              rowSpan: 3
              x: 7
              y: 14
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'partTitle'
                  value: 'Virtual networks by type'
                }
                {
                  name: 'query'
                  value: 'where type == "microsoft.network/virtualnetworks" or type=="microsoft.classicnetwork/virtualnetworks"\r\n| summarize VNetCount=count() by type\r\n| extend [\'Count (Virtual Networks)\']=VNetCount\r\n| extend Type = iff(type == "microsoft.network/virtualnetworks", "Resource Manager", "Classic")\r\n| project Type,[\'Count (Virtual Networks)\']'
                }
                {
                  name: 'chartType'
                  value: 1
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQueryChartTile'
            }
            position: {
              colSpan: 8
              rowSpan: 3
              x: 10
              y: 14
            }
          }
          {
            metadata: {
              inputs: []
              settings: {
                content: {
                  settings: {
                    content: '<div style=\'line-height:50px\'>\r\n<span style=\'font-size:16px;font-weight:bold\'>AZURE SQL DATABASES INVENTORY - </span>\r\n<span>This section gives you an overview of your Azure SQL database usage.</span>\r\n</div>'
                    markdownUri: null
                    subtitle: ''
                    title: ''
                  }
                }
              }
              type: 'Extension/HubsExtension/PartType/MarkdownPart'
            }
            position: {
              colSpan: 18
              rowSpan: 1
              x: 0
              y: 17
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'partTitle'
                  value: 'Count of SQL databases'
                }
                {
                  name: 'query'
                  value: 'where type == "microsoft.sql/servers/databases"\r\n| summarize DBCount=count()'
                }
                {
                  isOptional: true
                  name: 'chartType'
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQuerySingleValueTile'
            }
            position: {
              colSpan: 3
              rowSpan: 3
              x: 0
              y: 18
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'partTitle'
                  value: 'SQL databases (count) by tier'
                }
                {
                  name: 'query'
                  value: 'where type == "microsoft.sql/servers/databases"\r\n| summarize DBCount=count() by Tier=tostring(properties.currentSku.tier)\r\n| order by DBCount desc\r\n|extend [\'Count (SQL Databases)\']=DBCount\r\n| project Tier, [\'Count (SQL Databases)\']'
                }
                {
                  name: 'chartType'
                  value: 1
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQueryChartTile'
            }
            position: {
              colSpan: 6
              rowSpan: 3
              x: 3
              y: 18
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'partTitle'
                  value: 'SQL databases (count) by max size (GB)'
                }
                {
                  name: 'query'
                  value: 'where type == "microsoft.sql/servers/databases"\r\n| extend GB = todouble(properties.maxSizeBytes) / (1024 * 1024 * 1024)\r\n| summarize DBCount=count() by GB\r\n| order by GB desc\r\n|extend [\'Count (SQL Databases)\']=DBCount\r\n| project GB=strcat(tostring(GB), " GB"), [\'Count (SQL Databases)\']'
                }
                {
                  name: 'chartType'
                  value: 1
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQueryChartTile'
            }
            position: {
              colSpan: 9
              rowSpan: 3
              x: 9
              y: 18
            }
          }
          {
            metadata: {
              inputs: []
              settings: {
                content: {
                  settings: {
                    content: '<div style=\'line-height:50px\'>\r\n<span style=\'font-size:16px;font-weight:bold\'>APP SERVICE INVENTORY - </span>\r\n<span>This section gives you an overview of your Azure App Service usage.</span>\r\n</div>'
                    markdownUri: null
                    subtitle: ''
                    title: ''
                  }
                }
              }
              type: 'Extension/HubsExtension/PartType/MarkdownPart'
            }
            position: {
              colSpan: 18
              rowSpan: 1
              x: 0
              y: 21
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'partTitle'
                  value: 'Count of AppService apps'
                }
                {
                  name: 'query'
                  value: 'where type == "microsoft.web/sites"\r\n| summarize SiteCount=count() \r\n|extend [\'Count (AppService Apps)\']=SiteCount\r\n| project [\'Count (AppService Apps)\']'
                }
                {
                  isOptional: true
                  name: 'chartType'
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQuerySingleValueTile'
            }
            position: {
              colSpan: 3
              rowSpan: 3
              x: 0
              y: 22
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'partTitle'
                  value: 'Count of AppService plans'
                }
                {
                  name: 'query'
                  value: 'where type == "microsoft.web/serverfarms"\r\n| summarize serverFarmCount=count() \r\n|extend [\'Count (AppService plans)\']=serverFarmCount\r\n| project [\'Count (AppService plans)\']'
                }
                {
                  isOptional: true
                  name: 'chartType'
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQuerySingleValueTile'
            }
            position: {
              colSpan: 3
              rowSpan: 3
              x: 3
              y: 22
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'partTitle'
                  value: 'AppService Apps by status'
                }
                {
                  name: 'query'
                  value: 'where type == "microsoft.web/sites"\r\n| summarize SiteCount=count() by Status=tostring(properties.state) \r\n| order by SiteCount desc\r\n|extend [\'Count (AppService Apps)\']=SiteCount\r\n| project Status, [\'Count (AppService Apps)\']'
                }
                {
                  name: 'chartType'
                  value: 1
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQueryChartTile'
            }
            position: {
              colSpan: 4
              rowSpan: 3
              x: 6
              y: 22
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'partTitle'
                  value: 'AppService apps by kind'
                }
                {
                  name: 'query'
                  value: 'where type == "microsoft.web/sites"\r\n| summarize SiteCount=count() by kind \r\n| order by SiteCount desc\r\n|extend [\'Count (AppService Apps)\']=SiteCount\r\n| project Kind=kind, [\'Count (AppService Apps)\']'
                }
                {
                  name: 'chartType'
                  value: 1
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/ArgQueryChartTile'
            }
            position: {
              colSpan: 8
              rowSpan: 3
              x: 10
              y: 22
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
              x: 0
              y: 25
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
              colSpan: 8
              rowSpan: 4
              x: 6
              y: 25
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
    'hidden-title': 'Inventory'
  }
}
