param location string

resource law 'Microsoft.OperationalInsights/workspaces@2023-09-01' = {
  name: 'law-avd-monitor'

  location: location

  properties: {
    sku: {
      name: 'PerGB2018'
    }

    retentionInDays: 30
  }
}

output workspaceId string = law.id
