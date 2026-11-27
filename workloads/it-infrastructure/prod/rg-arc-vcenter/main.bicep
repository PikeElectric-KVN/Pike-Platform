// workloads/it-infrastructure/prod/rg-arc-vcenter/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-arc-vcenter' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (555 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   555  vcenter-inventory-item: a VM, datastore, host or network discovered in vCenter by the Arc resource bridge, not created by ARM. These do not appear in az resource list but the export emits every one (rg-arc-vcenter reports 3 resources and exports 558, 555 of them inventory items), so without this rule a three-resource group scaffolds into an unreviewable unit that drifts on every vCenter change

resource clt_vcenter 'Microsoft.ConnectedVMwarevSphere/vcenters@2023-12-01' = {
  extendedLocation: {
    name: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-arc-vcenter/providers/Microsoft.ExtendedLocation/customLocations/pike-clt'
    type: 'CustomLocation'
  }
  kind: 'VMware'
  location: 'eastus'
  name: 'clt-vcenter'
  properties: {
    credentials: {
      username: 'az_arc@vsphere.local'
    }
    fqdn: 'dcv-vcntr.pike.com'
    port: 443
  }
  tags: {
    City: 'Charlotte'
    CountryOrRegion: 'US'
    Datacenter: 'CLT'
    StateOrDistrict: 'NC'
  }
}

resource clt_resourcebridge 'Microsoft.ResourceConnector/appliances@2025-03-01-preview' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'clt-resourcebridge'
  properties: {
    distro: 'AKSEdge'
    infrastructureConfig: {
      provider: 'VMWare'
    }
    networkProfile: {
      dnsConfiguration: {
        version: '1771380812'
      }
      gatewayConfiguration: {
        version: '1771380812'
      }
      proxyConfiguration: {
        version: '1771380812'
      }
    }
    publicKey: 'MIICCgKCAgEAs5FC6PxLJfnpH3vBG1mVCZdeKONiH0TpySsrYi8uV09sNi3H2szHYf5fIx98KtupUp3sj2vcCG8FvbIbqogYLynBDwetZaEh+C/YybjnBj8aDOuaUMSBtRnAKhJLOUq/PO1ILACVPFvbIH35rNel1YpYadaNMONA2zc8+34AIYFnFBqHwHdsKqnrCtSst+bGTGFFmqcbgIr23EbVSbC/HfE52SZF+E+LvDUkghLpxX2Cq4ZxSJBzia7L+At7L2JccmeHXKXhJQOwXK/KEBHMrN5hNvTQ1WbxOyiIv8LnjLCctnqREJD3fb29iLVig1+H28dhfxYsA7QqTTI53+i3/cGm3buuKIjDh2AknqnzsP4vJOa0tHfpUXllLVs3iKz9b6QBBx79/m4ZvEnD0gOvq0N8q7A6UGG4sTHZUaV/D88Potzmp1V8R+kM+0egkMWGPlollPtl6Ub/ldd8CPDabSE2i7X0h+MpLN3ZqqZojvp2cGsfhHWjtYzyUEAjQ1vxhUDquti4rYFwXj0UDpZ+yelhy+veny3BqSzu4hoKSOKLeyLtE7BC6U3y0yK/nXdHZK8Pt4A4Boe7C3O2zzGCc7z3P0IyRo7lGogCUt1mcORJTahgbrh8ULlRwNjGj7XECe5x4G5Vo7masgAF7MOJLwwQFwZiMVyj4t+gRdad6GUCAwEAAQ=='
    version: '1.7.0'
  }
  tags: {
    City: 'Charlotte'
    CountryOrRegion: 'US'
    Datacenter: 'CLT'
    StateOrDistrict: 'NC'
  }
}

resource pike_clt 'Microsoft.ExtendedLocation/customLocations@2024-09-15-preview' = {
  location: 'eastus'
  name: 'pike-clt'
  properties: {
    // The export wrote this as resourceId('Microsoft.ResourceConnector/appliances/providers',
    // 'clt-resourcebridge', 'Microsoft.KubernetesConfiguration/extensions/azure-vmwareoperator'),
    // which does not resolve to a complete ARM resource id, and ARM rejects the
    // whole deployment at preflight: "Host Resource of Cluster Extension IDs ...
    // do not match HostResourceID ... Please specify the complete ARM resource ID
    // of each cluster extension." Built from the appliance symbol so it stays
    // correct if the appliance is renamed. Matches live exactly. GAPS #74.
    clusterExtensionIds: [
      '${clt_resourcebridge.id}/providers/Microsoft.KubernetesConfiguration/extensions/azure-vmwareoperator'
    ]
    displayName: 'pike-clt'
    hostResourceId: clt_resourcebridge.id
    hostType: 'Kubernetes'
    namespace: 'pike-clt'
  }
  tags: {
    City: 'Charlotte'
    CountryOrRegion: 'US'
    Datacenter: 'CLT'
    StateOrDistrict: 'NC'
  }
}
