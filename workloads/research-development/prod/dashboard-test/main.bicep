// workloads/research-development/prod/dashboard-test/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'dashboard-test' (2fa45aec-148d-4cf7-b03e-5447c5a84162), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource c1c9c837_2e8e_4beb_854d_86f249af976e 'Microsoft.Portal/dashboards@2025-04-01-preview' = {
  location: 'eastus'
  name: 'c1c9c837-2e8e-4beb-854d-86f249af976e'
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
                    content: '### Bandwidth'
                    markdownSource: 1
                    markdownUri: null
                    subtitle: ''
                    title: ''
                  }
                }
              }
              type: 'Extension/HubsExtension/PartType/MarkdownPart'
            }
            position: {
              colSpan: 3
              rowSpan: 3
              x: 0
              y: 0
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
                            displayName: 'Data Out'
                          }
                          name: 'BytesSent'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                      ]
                      timespan: {
                        grain: 1
                        relative: {
                          duration: 2592000000
                        }
                        showUTCTime: false
                      }
                      title: 'Outgoing bandwidth'
                      titleKind: 2
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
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
                            displayName: 'Data Out'
                          }
                          name: 'BytesSent'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                      ]
                      title: 'Outgoing bandwidth'
                      titleKind: 2
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        disablePinning: true
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
                      }
                    }
                  }
                }
              }
              type: 'Extension/HubsExtension/PartType/MonitorChartPart'
            }
            position: {
              colSpan: 6
              rowSpan: 3
              x: 3
              y: 0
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
                            displayName: 'Data In'
                          }
                          name: 'BytesReceived'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                      ]
                      timespan: {
                        grain: 1
                        relative: {
                          duration: 2592000000
                        }
                        showUTCTime: false
                      }
                      title: 'Incoming bandwidth'
                      titleKind: 2
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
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
                            displayName: 'Data In'
                          }
                          name: 'BytesReceived'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                      ]
                      title: 'Incoming bandwidth'
                      titleKind: 2
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        disablePinning: true
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
                      }
                    }
                  }
                }
              }
              type: 'Extension/HubsExtension/PartType/MonitorChartPart'
            }
            position: {
              colSpan: 6
              rowSpan: 3
              x: 9
              y: 0
            }
          }
          {
            metadata: {
              inputs: []
              settings: {
                content: {
                  settings: {
                    content: '### Usage'
                    markdownSource: 1
                    markdownUri: null
                    subtitle: ''
                    title: ''
                  }
                }
              }
              type: 'Extension/HubsExtension/PartType/MarkdownPart'
            }
            position: {
              colSpan: 3
              rowSpan: 3
              x: 0
              y: 3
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
                            displayName: 'Average memory working set'
                          }
                          name: 'AverageMemoryWorkingSet'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                      ]
                      timespan: {
                        grain: 1
                        relative: {
                          duration: 86400000
                        }
                        showUTCTime: false
                      }
                      title: 'Average memory usage over time'
                      titleKind: 2
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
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
                            displayName: 'Average memory working set'
                          }
                          name: 'AverageMemoryWorkingSet'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                      ]
                      title: 'Average memory usage over time'
                      titleKind: 2
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        disablePinning: true
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
                      }
                    }
                  }
                }
              }
              type: 'Extension/HubsExtension/PartType/MonitorChartPart'
            }
            position: {
              colSpan: 4
              rowSpan: 3
              x: 3
              y: 3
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
                            displayName: 'CPU Time'
                          }
                          name: 'CpuTime'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                      ]
                      timespan: {
                        grain: 1
                        relative: {
                          duration: 86400000
                        }
                        showUTCTime: false
                      }
                      title: 'Average memory usage over time'
                      titleKind: 2
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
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
                            displayName: 'CPU Time'
                          }
                          name: 'CpuTime'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                      ]
                      title: 'CPU consumption'
                      titleKind: 2
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        disablePinning: true
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
                      }
                    }
                  }
                }
              }
              type: 'Extension/HubsExtension/PartType/MonitorChartPart'
            }
            position: {
              colSpan: 4
              rowSpan: 3
              x: 7
              y: 3
            }
          }
          {
            metadata: {
              filters: {
                MsPortalFx_TimeRange: {
                  model: {
                    format: 'local'
                    granularity: 'auto'
                    relative: '43200m'
                  }
                }
              }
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
                            displayName: 'Thread Count'
                          }
                          name: 'Threads'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                      ]
                      timespan: {
                        grain: 1
                        relative: {
                          duration: 2592000000
                        }
                        showUTCTime: false
                      }
                      title: 'Thread count'
                      titleKind: 2
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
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
                            displayName: 'Thread Count'
                          }
                          name: 'Threads'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                      ]
                      title: 'Thread count'
                      titleKind: 2
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        disablePinning: true
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
                      }
                    }
                  }
                }
              }
              type: 'Extension/HubsExtension/PartType/MonitorChartPart'
            }
            position: {
              colSpan: 4
              rowSpan: 3
              x: 11
              y: 3
            }
          }
          {
            metadata: {
              inputs: []
              settings: {
                content: {
                  settings: {
                    content: '### App performance'
                    markdownSource: 1
                    markdownUri: null
                    subtitle: ''
                    title: ''
                  }
                }
              }
              type: 'Extension/HubsExtension/PartType/MarkdownPart'
            }
            position: {
              colSpan: 3
              rowSpan: 3
              x: 0
              y: 6
            }
          }
          {
            metadata: {
              filters: {
                MsPortalFx_TimeRange: {
                  model: {
                    format: 'local'
                    granularity: 'auto'
                    relative: '43200m'
                  }
                }
              }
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
                            displayName: 'Requests'
                          }
                          name: 'Requests'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                      ]
                      timespan: {
                        grain: 1
                        relative: {
                          duration: 2592000000
                        }
                        showUTCTime: false
                      }
                      title: 'Total requests'
                      titleKind: 2
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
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
                            displayName: 'Requests'
                          }
                          name: 'Requests'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                      ]
                      title: 'Total requests'
                      titleKind: 2
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        disablePinning: true
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
                      }
                    }
                  }
                }
              }
              type: 'Extension/HubsExtension/PartType/MonitorChartPart'
            }
            position: {
              colSpan: 6
              rowSpan: 3
              x: 3
              y: 6
            }
          }
          {
            metadata: {
              filters: {
                MsPortalFx_TimeRange: {
                  model: {
                    format: 'local'
                    granularity: 'auto'
                    relative: '43200m'
                  }
                }
              }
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
                            displayName: 'Response Time'
                          }
                          name: 'HttpResponseTime'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                      ]
                      timespan: {
                        grain: 1
                        relative: {
                          duration: 2592000000
                        }
                        showUTCTime: false
                      }
                      title: 'Response time'
                      titleKind: 2
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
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
                            displayName: 'Response Time'
                          }
                          name: 'HttpResponseTime'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                      ]
                      title: 'Response time'
                      titleKind: 2
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        disablePinning: true
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
                      }
                    }
                  }
                }
              }
              type: 'Extension/HubsExtension/PartType/MonitorChartPart'
            }
            position: {
              colSpan: 6
              rowSpan: 3
              x: 9
              y: 6
            }
          }
          {
            metadata: {
              inputs: []
              settings: {
                content: {
                  settings: {
                    content: '### Http codes'
                    markdownSource: 1
                    markdownUri: null
                    subtitle: ''
                    title: ''
                  }
                }
              }
              type: 'Extension/HubsExtension/PartType/MarkdownPart'
            }
            position: {
              colSpan: 3
              rowSpan: 3
              x: 0
              y: 9
            }
          }
          {
            metadata: {
              filters: {
                MsPortalFx_TimeRange: {
                  model: {
                    format: 'local'
                    granularity: 'auto'
                    relative: '43200m'
                  }
                }
              }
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
                            displayName: 'Http Server Errors'
                          }
                          name: 'Http5xx'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                      ]
                      timespan: {
                        grain: 1
                        relative: {
                          duration: 2592000000
                        }
                        showUTCTime: false
                      }
                      title: 'Count of Http server errors'
                      titleKind: 2
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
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
                            displayName: 'Http Server Errors'
                          }
                          name: 'Http5xx'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                      ]
                      title: 'Count of Http server errors'
                      titleKind: 2
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        disablePinning: true
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
                      }
                    }
                  }
                }
              }
              type: 'Extension/HubsExtension/PartType/MonitorChartPart'
            }
            position: {
              colSpan: 6
              rowSpan: 3
              x: 3
              y: 9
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
                          aggregationType: 1
                          metricVisualization: {
                            displayName: 'Handle Count'
                          }
                          name: 'Handles'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                      ]
                      timespan: {
                        grain: 1
                        relative: {
                          duration: 86400000
                        }
                        showUTCTime: false
                      }
                      title: 'Sum Handle Count for clna31f8017-2633-4f8f-9fbc-888d15d14c78'
                      titleKind: 1
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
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
                          aggregationType: 1
                          metricVisualization: {
                            displayName: 'Handle Count'
                          }
                          name: 'Handles'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                      ]
                      title: 'Sum Handle Count for clna31f8017-2633-4f8f-9fbc-888d15d14c78'
                      titleKind: 1
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        disablePinning: true
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
                      }
                    }
                  }
                }
              }
              type: 'Extension/HubsExtension/PartType/MonitorChartPart'
            }
            position: {
              colSpan: 4
              rowSpan: 3
              x: 4
              y: 14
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
                            displayName: 'Http 401'
                          }
                          name: 'Http401'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                        {
                          aggregationType: 7
                          metricVisualization: {
                            displayName: 'Http 403'
                          }
                          name: 'Http403'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                        {
                          aggregationType: 7
                          metricVisualization: {
                            displayName: 'Http 404'
                          }
                          name: 'Http404'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                        {
                          aggregationType: 7
                          metricVisualization: {
                            displayName: 'Http 404'
                          }
                          name: 'Http404'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                        {
                          aggregationType: 7
                          metricVisualization: {
                            displayName: 'Http 406'
                          }
                          name: 'Http406'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                        {
                          aggregationType: 7
                          metricVisualization: {
                            displayName: 'Http 2xx'
                          }
                          name: 'Http2xx'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                      ]
                      timespan: {
                        grain: 1
                        relative: {
                          duration: 2592000000
                        }
                        showUTCTime: false
                      }
                      title: 'Count of Http status codes'
                      titleKind: 2
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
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
                            displayName: 'Http 401'
                          }
                          name: 'Http401'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                        {
                          aggregationType: 7
                          metricVisualization: {
                            displayName: 'Http 403'
                          }
                          name: 'Http403'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                        {
                          aggregationType: 7
                          metricVisualization: {
                            displayName: 'Http 404'
                          }
                          name: 'Http404'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                        {
                          aggregationType: 7
                          metricVisualization: {
                            displayName: 'Http 404'
                          }
                          name: 'Http404'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                        {
                          aggregationType: 7
                          metricVisualization: {
                            displayName: 'Http 406'
                          }
                          name: 'Http406'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                        {
                          aggregationType: 7
                          metricVisualization: {
                            displayName: 'Http 2xx'
                          }
                          name: 'Http2xx'
                          namespace: 'microsoft.web/sites'
                          resourceMetadata: {
                            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
                            resourceGroup: 'rg-edw-prod-eastus-001'
                          }
                        }
                      ]
                      title: 'Count of Http status codes'
                      titleKind: 2
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        disablePinning: true
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
                      }
                    }
                  }
                }
              }
              type: 'Extension/HubsExtension/PartType/MonitorChartPart'
            }
            position: {
              colSpan: 6
              rowSpan: 3
              x: 9
              y: 14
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
                'StartboardPart-MonitorChartPart-c1c9c837-2e8e-4beb-854d-86f249af9774'
                'StartboardPart-MonitorChartPart-c1c9c837-2e8e-4beb-854d-86f249af9776'
                'StartboardPart-MonitorChartPart-c1c9c837-2e8e-4beb-854d-86f249af9778'
                'StartboardPart-MonitorChartPart-c1c9c837-2e8e-4beb-854d-86f249af977a'
                'StartboardPart-MonitorChartPart-c1c9c837-2e8e-4beb-854d-86f249af977e'
                'StartboardPart-MonitorChartPart-c1c9c837-2e8e-4beb-854d-86f249af9780'
                'StartboardPart-MonitorChartPart-c1c9c837-2e8e-4beb-854d-86f249af9784'
                'StartboardPart-MonitorChartPart-c1c9c837-2e8e-4beb-854d-86f249af9786'
                'StartboardPart-MonitorChartPart-c1c9c837-2e8e-4beb-854d-86f249af978a'
                'StartboardPart-MonitorChartPart-c1c9c837-2e8e-4beb-854d-86f249af978c'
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
    'hidden-title': 'Prod-synapse-powerbi-refresh'
  }
}
