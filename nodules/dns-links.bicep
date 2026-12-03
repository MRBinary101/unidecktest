param fileDnsZoneId string
param internalDnsZoneId string

param hubVnetId string
param avdVnetId string
param appVnetId string

resource fileDnsZone 'Microsoft.Network/privateDnsZones@2020-06-01' existing = {
  id: fileDnsZoneId
}

resource internalDnsZone 'Microsoft.Network/privateDnsZones@2020-06-01' existing = {
  id: internalDnsZoneId
}

//
// Existing VNets
//

resource hubVnet 'Microsoft.Network/virtualNetworks@2023-11-01' existing = {
  id: hubVnetId
}

resource avdVnet 'Microsoft.Network/virtualNetworks@2023-11-01' existing = {
  id: avdVnetId
}

resource appVnet 'Microsoft.Network/virtualNetworks@2023-11-01' existing = {
  id: appVnetId
}

//
// Storage Private DNS Zone Links
//

resource fileDnsHubLink 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2020-06-01' = {
  parent: fileDnsZone
  name: 'hub-link'

  properties: {
    virtualNetwork: {
      id: hubVnet.id
    }
    registrationEnabled: false
  }
}

resource fileDnsAvdLink 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2020-06-01' = {
  parent: fileDnsZone
  name: 'avd-link'

  properties: {
    virtualNetwork: {
      id: avdVnet.id
    }
    registrationEnabled: false
  }
}

resource fileDnsAppLink 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2020-06-01' = {
  parent: fileDnsZone
  name: 'app-link'

  properties: {
    virtualNetwork: {
      id: appVnet.id
    }
    registrationEnabled: false
  }
}

//
// easiedan.com Links
//

resource internalDnsHubLink 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2020-06-01' = {
  parent: internalDnsZone
  name: 'hub-internal-link'

  properties: {
    virtualNetwork: {
      id: hubVnet.id
    }
    registrationEnabled: true
  }
}

resource internalDnsAvdLink 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2020-06-01' = {
  parent: internalDnsZone
  name: 'avd-internal-link'

  properties: {
    virtualNetwork: {
      id: avdVnet.id
    }
    registrationEnabled: true
  }
}

resource internalDnsAppLink 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2020-06-01' = {
  parent: internalDnsZone
  name: 'app-internal-link'

  properties: {
    virtualNetwork: {
      id: appVnet.id
    }
    registrationEnabled: true
  }
}
