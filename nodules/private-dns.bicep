resource fileDns 'Microsoft.Network/privateDnsZones@2020-06-01' = {
  name: 'privatelink.file.core.windows.net'
  location: 'global'
}

resource internalDns 'Microsoft.Network/privateDnsZones@2020-06-01' = {
  name: 'easiedan.com'
  location: 'global'
}

output fileDnsZoneId string = fileDns.id
output internalDnsZoneId string = internalDns.id
