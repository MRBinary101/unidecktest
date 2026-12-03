param location string
param avdSubnetId string
param firewallPrivateIp string

resource routeTable 'Microsoft.Network/routeTables@2023-11-01' = {
  name: 'rt-avd'
  location: location
}

resource defaultRoute 'Microsoft.Network/routeTables/routes@2023-11-01' = {
  parent: routeTable

  name: 'default-to-firewall'

  properties: {
    addressPrefix: '0.0.0.0/0'
    nextHopType: 'VirtualAppliance'
    nextHopIpAddress: firewallPrivateIp
  }
}
