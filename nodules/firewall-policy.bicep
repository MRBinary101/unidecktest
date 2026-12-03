param location string

resource firewallPolicy 'Microsoft.Network/firewallPolicies@2023-11-01' = {
  name: 'azfw-policy'

  location: location

  sku: {
    tier: 'Premium'
  }
}

output policyId string = firewallPolicy.id
