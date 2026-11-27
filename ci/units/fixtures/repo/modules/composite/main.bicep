param prefix string
var sizes = loadJsonContent('../../catalogs/sizes.json')
module net '../net/main.bicep' = {
  name: 'net'
  params: {
    vnetName: 'vnet-${prefix}-${sizes.small.sku}'
  }
}
