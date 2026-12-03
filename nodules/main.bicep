targetScope = 'resourceGroup'

@description('Deployment Location')
param location string = resourceGroup().location

@description('FSLogix Storage Account Name')
param storageAccountName string = 'steasiedanfslogix001'

//
// Networking
//

module hub './modules/networking/hub-vnet.bicep' = {
  name: 'hub-network'

  params: {
    location: location
  }
}

module avd './modules/networking/avd-vnet.bicep' = {
  name: 'avd-network'

  params: {
    location: location
  }
}

module app './modules/networking/app-vnet.bicep' = {
  name: 'app-network'

  params: {
    location: location
  }
}

//
// Firewall Policy
//

module firewallPolicy './modules/security/firewall-policy.bicep' = {
  name: 'firewall-policy'

  params: {
    location: location
  }
}

//
// Azure Firewall Premium
//

module firewall './modules/security/firewall.bicep' = {
  name: 'azure-firewall'

  params: {
    location: location
    firewallSubnetId: hub.outputs.firewallSubnetId
    firewallPolicyId: firewallPolicy.outputs.policyId
  }
}

//
// Hub & Spoke Peering
//

module peerings './modules/networking/peerings.bicep' = {
  name: 'hub-spoke-peerings'

  params: {
    hubVnetId: hub.outputs.vnetId
    avdVnetId: avd.outputs.vnetId
    appVnetId: app.outputs.vnetId
  }
}

//
// Private DNS Zones
//

module privateDns './modules/dns/private-dns.bicep' = {
  name: 'private-dns'
}

//
// DNS Links
//

module dnsLinks './modules/dns/dns-links.bicep' = {
  name: 'dns-links'

  params: {
    fileDnsZoneId: privateDns.outputs.fileDnsZoneId
    internalDnsZoneId: privateDns.outputs.internalDnsZoneId

    hubVnetId: hub.outputs.vnetId
    avdVnetId: avd.outputs.vnetId
    appVnetId: app.outputs.vnetId
  }
}

//
// FSLogix Storage Account
//

module storage './modules/storage/storage-account.bicep' = {
  name: 'storage-account'

  params: {
    location: location
    storageAccountName: storageAccountName
  }
}

//
// Azure Files Share
//

module share './modules/storage/file-share.bicep' = {
  name: 'fslogix-share'

  params: {
    storageAccountName: storageAccountName
  }

  dependsOn: [
    storage
  ]
}

//
// Private Endpoint
//

module privateEndpoint './modules/storage/private-endpoint.bicep' = {
  name: 'fslogix-private-endpoint'

  params: {
    location: location
    storageId: storage.outputs.storageId
    subnetId: avd.outputs.privateEndpointSubnetId
    privateDnsZoneId: privateDns.outputs.fileDnsZoneId
  }

  dependsOn: [
    storage
    privateDns
  ]
}

//
// Monitoring
//

module logAnalytics './modules/monitoring/log-analytics.bicep' = {
  name: 'log-analytics'

  params: {
    location: location
  }
}

module actionGroup './modules/monitoring/action-group.bicep' = {
  name: 'action-group'
}

//
// Azure Virtual Desktop
//

module hostPool './modules/avd/hostpool.bicep' = {
  name: 'hostpool'

  params: {
    location: location
  }
}

module workspace './modules/avd/workspace.bicep' = {
  name: 'workspace'

  params: {
    location: location
  }
}

module appGroup './modules/avd/appgroup.bicep' = {
  name: 'appgroup'

  params: {
    location: location
    hostPoolId: hostPool.outputs.hostPoolId
  }
}

module scalingPlan './modules/avd/scaling-plan.bicep' = {
  name: 'scaling-plan'

  params: {
    location: location
  }
}

//
// Route Table
//
// Azure Firewall private IP is generally
// allocated dynamically in AzureFirewallSubnet.
// For production use, expose the IP from the
// firewall module and reference the output.
//

module routing './modules/networking/route-tables.bicep' = {
  name: 'routing'

  params: {
    location: location
    avdSubnetId: avd.outputs.avdSubnetId

    firewallPrivateIp: '10.0.1.4'
  }

  dependsOn: [
    firewall
  ]
}

//
// Outputs
//

output hubVnetId string = hub.outputs.vnetId

output avdVnetId string = avd.outputs.vnetId

output appVnetId string = app.outputs.vnetId

output firewallId string = firewall.outputs.firewallId

output storageId string = storage.outputs.storageId

output storageName string = storage.outputs.storageName

output logAnalyticsWorkspaceId string = logAnalytics.outputs.workspaceId

output hostPoolId string = hostPool.outputs.hostPoolId

output applicationGroupId string = appGroup.outputs.appGroupId

output workspaceId string = workspace.outputs.workspaceId
