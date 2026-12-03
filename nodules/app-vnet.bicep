param location string

resource appVnet 'Microsoft.Network/virtualNetworks@2023-11-01' = {
  name: 'vnet-app'

  location: location

  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.2.0.0/16'
      ]
    }
  }
}

resource appSubnet 'Microsoft.Network/virtualNetworks/subnets@2023-11-01' = {
  parent: appVnet
  name: 'app-subnet'

  properties: {
    addressPrefix: '10.2.1.0/24'
  }
}

output vnetId string = appVnet.id
output subnetId string = appSubnet.id
