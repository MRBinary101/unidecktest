@description('Location')
param location string = 'uksouth'

@description('Virtual WAN Name')
param virtualWanName string = 'vwan-prod'

@description('Virtual Hub Name')
param virtualHubName string = 'hub-uksouth'

@description('VPN Gateway Name')
param vpnGatewayName string = 'vpn-gateway-uks'

resource virtualWan 'Microsoft.Network/virtualWans@2023-11-01' = {
  name: virtualWanName
  location: location
  properties: {
    type: 'Standard'
    disableVpnEncryption: false
    allowBranchToBranchTraffic: true
  }
}

resource virtualHub 'Microsoft.Network/virtualHubs@2023-11-01' = {
  name: virtualHubName
  location: location

  properties: {
    addressPrefix: '10.10.0.0/24'

    virtualWan: {
      id: virtualWan.id
    }
  }
}

resource productionVnet 'Microsoft.Network/virtualNetworks@2023-11-01' = {
  name: 'vnet-prod'
  location: location

  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.1.0.0/16'
      ]
    }

    subnets: [
      {
        name: 'app-subnet'

        properties: {
          addressPrefix: '10.1.1.0/24'
        }
      }
    ]
  }
}

resource avdVnet 'Microsoft.Network/virtualNetworks@2023-11-01' = {
  name: 'vnet-avd'
  location: location

  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.2.0.0/16'
      ]
    }

    subnets: [
      {
        name: 'sessionhosts'

        properties: {
          addressPrefix: '10.2.1.0/24'
        }
      }
    ]
  }
}

resource managementVnet 'Microsoft.Network/virtualNetworks@2023-11-01' = {
  name: 'vnet-mgmt'
  location: location

  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.3.0.0/16'
      ]
    }

    subnets: [
      {
        name: 'management'

        properties: {
          addressPrefix: '10.3.1.0/24'
        }
      }
    ]
  }
}

resource prodConnection 'Microsoft.Network/virtualHubs/hubVirtualNetworkConnections@2023-11-01' = {
  name: 'prod-connection'
  parent: virtualHub

  properties: {
    remoteVirtualNetwork: {
      id: productionVnet.id
    }

    enableInternetSecurity: false
  }
}

resource avdConnection 'Microsoft.Network/virtualHubs/hubVirtualNetworkConnections@2023-11-01' = {
  name: 'avd-connection'
  parent: virtualHub

  properties: {
    remoteVirtualNetwork: {
      id: avdVnet.id
    }

    enableInternetSecurity: false
  }
}

resource managementConnection 'Microsoft.Network/virtualHubs/hubVirtualNetworkConnections@2023-11-01' = {
  name: 'management-connection'
  parent: virtualHub

  properties: {
    remoteVirtualNetwork: {
      id: managementVnet.id
    }

    enableInternetSecurity: false
  }
}

resource vpnGateway 'Microsoft.Network/vpnGateways@2023-11-01' = {
  name: vpnGatewayName
  location: location

  properties: {
    virtualHub: {
      id: virtualHub.id
    }

    vpnGatewayScaleUnit: 2
  }
}

output virtualWanId string = virtualWan.id
output virtualHubId string = virtualHub.id
output vpnGatewayId string = vpnGateway.id
