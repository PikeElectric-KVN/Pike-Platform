// pike-platform :: modules/container-apps-env-diagnostics
// The diagnostic setting that sends a Container Apps environment's console
// and system logs, and its metrics, to a Log Analytics workspace. It's for
// an environment whose logs destination is 'azure-monitor': there the
// diagnostic setting, not the environment, decides where the logs go.
// The rows land in the resource-specific tables ContainerAppConsoleLogs and
// ContainerAppSystemLogs (columns ContainerAppName, Log, ...), with
// _ResourceId set to the environment, so a workspace's resource-context
// access works for them. The 'log-analytics' destination's
// ContainerApp*_CL rows have no _ResourceId (read live in log-mdm-dev,
// 2026-11-19).
//
// The shape is Field Services' live setting, diag-<environment>, read from
// all four environments on 2026-11-19: the two log categories and
// AllMetrics on, every other category listed and off, and the legacy
// retentionPolicy echoed as Azure returns it. Declaring the off categories
// and the retention policy keeps the what-if of an adopted environment at
// zero diff.
//
// A module, not a resource in each unit, so a cloud team lead can apply
// one environment's setting by hand with the unit's exact values when the
// unit itself never deploys (Field Services' environments are adopted
// drafts, previewed by the what-if gate but deployed by nothing).
// No AVM module manages a diagnostic setting on an existing resource on
// its own; the AVM resource modules only take one at create time.

targetScope = 'resourceGroup'

@description('The Container Apps environment, in this resource group.')
param environmentName string

@description('Resource ID of the Log Analytics workspace the environment\'s logs and metrics go to.')
param workspaceId string

@description('Name of the diagnostic setting. Field Services\' live settings are diag-<environment>.')
param settingName string = 'diag-${environmentName}'

var enabledLogCategories = [
  'ContainerAppConsoleLogs'
  'ContainerAppSystemLogs'
]

// Listed off because Azure returns every category the type supports;
// leaving them out reads as a change on an adopted environment.
var disabledLogCategories = [
  'ContainerAppHTTPLogs'
  'AppEnvSpringAppConsoleLogs'
  'AppEnvSessionConsoleLogs'
  'AppEnvSessionPoolEventLogs'
  'AppEnvSessionLifeCycleLogs'
]

var noRetention = {
  days: 0
  enabled: false
}

resource environment 'Microsoft.App/managedEnvironments@2026-01-01' existing = {
  name: environmentName
}

resource diagnosticSetting 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: settingName
  scope: environment
  properties: {
    workspaceId: workspaceId
    logs: concat(
      map(enabledLogCategories, c => {
        category: c
        enabled: true
        retentionPolicy: noRetention
      }),
      map(disabledLogCategories, c => {
        category: c
        enabled: false
        retentionPolicy: noRetention
      })
    )
    metrics: [
      {
        category: 'AllMetrics'
        enabled: true
        retentionPolicy: noRetention
      }
    ]
  }
}

@description('Resource ID of the diagnostic setting.')
output diagnosticSettingId string = diagnosticSetting.id
