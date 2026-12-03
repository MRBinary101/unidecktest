resource actionGroup 'Microsoft.Insights/actionGroups@2023-01-01' = {
  name: 'avd-alerts'

  location: 'global'

  properties: {
    groupShortName: 'AVD'
  }
}

output actionGroupId string = actionGroup.id
