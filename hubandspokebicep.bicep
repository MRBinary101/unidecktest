//
// ==================================================
// Unideck Enterprise Hub-and-Spoke Network
// ==================================================
//
// Version: 1.0.0
// Author: Azure
// Created: 06-Dec-2026
//
// Purpose:
// Deploy a Hub-and-Spoke Azure Networking Architecture
//
// VNets:
//   - Management VNet : 10.0.0.0/16
//   - AVD VNet        : 10.1.0.0/16
//   - Identity VNet   : 10.2.0.0/16
//   - Dev/Test VNet   : 10.3.0.0/16
//
// Change History
// --------------------------------------------------
// Version | Date        | Description
// --------------------------------------------------
// 1.0.0   | 06-Dec-2026 | Initial deployment
// --------------------------------------------------
//
// Building | Secure | Scalable | Solutions
//
// ==================================================

targetScope = 'resourceGroup'

@description('Azure Region')
param location string = resourceGroup().location

@description('Management VNet Address Space')
param managementAddressSpace string = '10.0.0.0/16'

@description('AVD VNet Address Space')
param avdAddressSpace string = '10.1.0.0/16'

@description('Identity VNet Address Space')
param identityAddressSpace string = '10.2.0.0/16'

@description('Dev/Test VNet Address Space')
param devTestAddressSpace string = '10.3.0.0/16'

var commonTags = {
  Environment: 'Production'
  Platform: 'Unideck'
  ManagedBy: 'Bicep'
  Architecture: 'Hub-Spoke'
}

resource managementVnet 'Microsoft.Network/virtualNetworks@2023-11-01' = {
  name: 'vnet-management'
  location: location
  tags: commonTags
  properties: {
    addressSpace: {
      addressPrefixes: [
        managementAddressSpace
      ]
    }
    subnets: [
      {
        name: 'InfrastructureSubnet'
        properties: {
          addressPrefix: '10.0.1.0/24'
        }
      }
    ]
  }
}

resource avdVnet 'Microsoft.Network/virtualNetworks@2023-11-01' = {
  name: 'vnet-avd'
  location: location
  tags: commonTags
  properties: {
    addressSpace: {
      addressPrefixes: [avdAddressSpace]
    }
    subnets: [
      {
        name: 'AVDSubnet'
        properties: {
          addressPrefix: '10.1.1.0/24'
        }
      }
    ]
  }
}

resource identityVnet 'Microsoft.Network/virtualNetworks@2023-11-01' = {
  name: 'vnet-identity'
  location: location
  tags: commonTags
  properties: {
    addressSpace: {
      addressPrefixes: [identityAddressSpace]
    }
    subnets: [
      {
        name: 'IdentitySubnet'
        properties: {
          addressPrefix: '10.2.1.0/24'
        }
      }
    ]
  }
}

resource devTestVnet 'Microsoft.Network/virtualNetworks@2023-11-01' = {
  name: 'vnet-devtest'
  location: location
  tags: commonTags
  properties: {
    addressSpace: {
      addressPrefixes: [devTestAddressSpace]
    }
    subnets: [
      {
        name: 'DevTestSubnet'
        properties: {
          addressPrefix: '10.3.1.0/24'
        }
      }
    ]
  }
}

resource managementToAvd 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-11-01' = {
  name: 'management-to-avd'
  parent: managementVnet
  properties: {
    remoteVirtualNetwork: {
      id: avdVnet.id
    }
    allowVirtualNetworkAccess: true
  }
}

resource avdToManagement 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-11-01' = {
  name: 'avd-to-management'
  parent: avdVnet
  properties: {
    remoteVirtualNetwork: {
      id: managementVnet.id
    }
    allowVirtualNetworkAccess: true
  }
}

resource managementToIdentity 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-11-01' = {
  name: 'management-to-identity'
  parent: managementVnet
  properties: {
    remoteVirtualNetwork: {
      id: identityVnet.id
    }
    allowVirtualNetworkAccess: true
  }
}

resource identityToManagement 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-11-01' = {
  name: 'identity-to-management'
  parent: identityVnet
  properties: {
    remoteVirtualNetwork: {
      id: managementVnet.id
    }
    allowVirtualNetworkAccess: true
  }
}

resource managementToDevTest 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-11-01' = {
  name: 'management-to-devtest'
  parent: managementVnet
  properties: {
    remoteVirtualNetwork: {
      id: devTestVnet.id
    }
    allowVirtualNetworkAccess: true
  }
}

resource devTestToManagement 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-11-01' = {
  name: 'devtest-to-management'
  parent: devTestVnet
  properties: {
    remoteVirtualNetwork: {
      id: managementVnet.id
    }
    allowVirtualNetworkAccess: true
  }
}

output managementVnetName string = managementVnet.name
output avdVnetName string = avdVnet.name
output identityVnetName string = identityVnet.name
output devTestVnetName string = devTestVnet.name
