param location string
param storageId string
param subnetId string
param privateDnsZoneId string

resource pe 'Microsoft.Network/privateEndpoints@2023-11-01' = {
  name: 'pe-fslogix'
  location: location

  properties: {
    subnet: {
      id: subnetId
    }

    privateLinkServiceConnections: [
      {
        name: 'storage'

        properties: {
          privateLinkServiceId: storageId

          groupIds: [
            'file'
          ]
        }
      }
    ]
  }
}

resource zoneGroup 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2023-11-01' = {
  parent: pe
  name: 'default'

  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'file'

        properties: {
          privateDnsZoneId: privateDnsZoneId
        }
      }
    ]
  }
}
