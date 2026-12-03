param location string
param firewallSubnetId string
param firewallPolicyId string

resource pip 'Microsoft.Network/publicIPAddresses@2023-11-01' = {
  name: 'pip-azfw'

  location: location

  sku: {
    name: 'Standard'
  }

  properties: {
    publicIPAllocationMethod: 'Static'
  }
}

resource firewall 'Microsoft.Network/azureFirewalls@2023-11-01' = {
  name: 'azfw-hub'

  location: location

  properties: {
    sku: {
      name: 'AZFW_VNet'
      tier: 'Premium'
    }

    firewallPolicy: {
      id: firewallPolicyId
    }

    ipConfigurations: [
      {
        name: 'fwconfig'

        properties: {
          subnet: {
            id: firewallSubnetId
          }

          publicIPAddress: {
            id: pip.id
          }
        }
      }
    ]
  }
}

output firewallId string = firewall.id
