// pike-platform :: modules/gitops-flux
// Bootstraps GitOps (Flux v2) reconciliation onto an existing AKS
// cluster — the mandatory deploy mechanism for the AKS escalation path
// per AGENTS.md §2.2 and docs/adr/0003-gitops-tool-selection.md.
// Hand-rolled, not an AVM wrapper: no AVM module exists for
// Microsoft.KubernetesConfiguration (checked against the MCR bicep
// registry directly before writing this — none found), which is the
// documented-deviation case CONTRIBUTING.md calls for, not a silent
// workaround.
//
// This is separate from modules/aks on purpose: not every AKS cluster
// necessarily wants Flux at cluster-creation time (e.g. before any app
// team has a manifest repo ready), and the two have independent
// lifecycles — a cluster doesn't need to be redeployed to add or change
// a Flux configuration.

@description('Name of the existing AKS cluster to bootstrap Flux onto (from modules/aks).')
param aksClusterName string

@description('Git repository URL Flux reconciles from, e.g. https://github.com/pike-org/my-service-manifests.')
param gitRepositoryUrl string

param gitBranch string = 'main'

@description('Path within the repo containing the manifests to apply.')
param gitPath string = './'

@description('How often Flux re-checks the Git repository for changes.')
param syncIntervalInSeconds int = 60

resource aks 'Microsoft.ContainerService/managedClusters@2024-01-01' existing = {
  name: aksClusterName
}

// Must exist before a fluxConfiguration can be created — see
// docs/adr/0003-gitops-tool-selection.md for why Flux, not ArgoCD.
resource fluxExtension 'Microsoft.KubernetesConfiguration/extensions@2023-05-01' = {
  name: 'flux'
  scope: aks
  properties: {
    extensionType: 'microsoft.flux'
    autoUpgradeMinorVersion: true
  }
}

resource fluxConfig 'Microsoft.KubernetesConfiguration/fluxConfigurations@2023-05-01' = {
  name: '${aksClusterName}-flux-config'
  scope: aks
  properties: {
    scope: 'cluster'
    namespace: 'flux-system'
    sourceKind: 'GitRepository'
    gitRepository: {
      url: gitRepositoryUrl
      repositoryRef: {
        branch: gitBranch
      }
    }
    kustomizations: {
      apps: {
        path: gitPath
        syncIntervalInSeconds: syncIntervalInSeconds
        prune: true
      }
    }
  }
  dependsOn: [
    fluxExtension
  ]
}

output fluxConfigurationId string = fluxConfig.id
output fluxExtensionId string = fluxExtension.id
