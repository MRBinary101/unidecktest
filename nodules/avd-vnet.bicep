param location string

resource avdVnet 'Microsoft.Network/virtualNetworks@2023-11-01' = {
  name: 'vnet-avd'

  location: location

  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.1.0.0/16'
      ]
    }
  }
}

resource avdSubnet 'Microsoft.Network/virtualNetworks/subnets@2023-11-01' = {
  parent: avdVnet
  name: 'avd-subnet'

  properties: {
    addressPrefix: '10.1.1.0/24'
  }
}
