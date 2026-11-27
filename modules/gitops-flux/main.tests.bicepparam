// PSRule validation fixture — not a real environment deployment config.
using 'main.bicep'

param aksClusterName = 'aks-psrule-test'
param gitRepositoryUrl = 'https://github.com/pike-org/psrule-test-manifests'
param gitBranch = 'main'
param gitPath = './clusters/dev'
