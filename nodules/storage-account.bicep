param location string
param storageAccountName string = 'steasiedanfslogix001'

resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: storageAccountName
  location: location

  kind: 'FileStorage'

  sku: {
    name: 'Premium_LRS'
  }

  properties: {
    publicNetworkAccess: 'Disabled'

    networkAcls: {
      defaultAction: 'Deny'
      bypass: 'AzureServices'
    }
  }
}

output storageId string = storage.id
output storageName string = storage.name
