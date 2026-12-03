param location string

resource hubVnet 'Microsoft.Network/virtualNetworks@2023-11-01' = {
  name: 'vnet-hub'
  location: location

  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.0.0.0/16'
      ]
    }
  }
}

resource firewallSubnet 'Microsoft.Network/virtualNetworks/subnets@2023-11-01' = {
  parent: hubVnet
  name: 'AzureFirewallSubnet'

  properties: {
    addressPrefix: '10.0.1.0/24'
  }
}

output vnetId string = hubVnet.id
output firewallSubnetId string = firewallSubnet.id
