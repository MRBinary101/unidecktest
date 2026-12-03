param location string

resource workspace 'Microsoft.DesktopVirtualization/workspaces@2024-04-03' = {
  name: 'ws-production'

  location: location
}

output workspaceId string = workspace.id
