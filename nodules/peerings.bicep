param hubVnetId string
param avdVnetId string
param appVnetId string

resource hubVnet 'Microsoft.Network/virtualNetworks@2023-11-01' existing = {
  id: hubVnetId
}

resource avdVnet 'Microsoft.Network/virtualNetworks@2023-11-01' existing = {
  id: avdVnetId
}

resource appVnet 'Microsoft.Network/virtualNetworks@2023-11-01' existing = {
  id: appVnetId
}

resource hubToAvd 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-11-01' = {
  parent: hubVnet
  name: 'hub-to-avd'

  properties: {
    remoteVirtualNetwork: {
      id: avdVnetId
    }

    allowVirtualNetworkAccess: true
  }
}

resource avdToHub 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-11-01' = {
  parent: avdVnet
  name: 'avd-to-hub'

  properties: {
    remoteVirtualNetwork: {
      id: hubVnetId
    }

    allowVirtualNetworkAccess: true
  }
}

resource hubToApp 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-11-01' = {
  parent: hubVnet
  name: 'hub-to-app'

  properties: {
    remoteVirtualNetwork: {
      id: appVnetId
    }

    allowVirtualNetworkAccess: true
  }
}

resource appToHub 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-11-01' = {
  parent: appVnet
  name: 'app-to-hub'

  properties: {
    remoteVirtualNetwork: {
      id: hubVnetId
    }

    allowVirtualNetworkAccess: true
  }
}
