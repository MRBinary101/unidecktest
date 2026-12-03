param location string

resource scalingPlan 'Microsoft.DesktopVirtualization/scalingPlans@2024-04-03' = {
  name: 'sp-production'

  location: location

  properties: {
    hostPoolType: 'Pooled'
    friendlyName: 'Production Scaling Plan'
    timeZone: 'GMT Standard Time'
  }
}
