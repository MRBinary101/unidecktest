#!/usr/bin/env bash
set -euo pipefail
# Unideck Enterprise: direct Azure CLI commands (no Bash functions).
# Run in Azure Cloud Shell Bash. Review existing resources before running.

az group create --name RG-Unideck-Network --location uksouth --output none

# 1. Virtual networks
az network vnet create --resource-group RG-Unideck-Network --name VNET-Hub --location uksouth --address-prefixes 10.0.0.0/16 --output none
az network vnet create --resource-group RG-Unideck-Network --name VNET-AVD --location uksouth --address-prefixes 10.1.0.0/16 --output none
az network vnet create --resource-group RG-Unideck-Network --name VNET-Management --location uksouth --address-prefixes 10.2.0.0/16 --output none
az network vnet create --resource-group RG-Unideck-Network --name VNET-DevTest --location uksouth --address-prefixes 10.3.0.0/16 --output none

# 2. Subnets
az network vnet subnet create --resource-group RG-Unideck-Network --vnet-name VNET-Hub --name AzureFirewallSubnet --address-prefixes 10.0.0.0/26 --output none
az network vnet subnet create --resource-group RG-Unideck-Network --vnet-name VNET-Hub --name AzureBastionSubnet --address-prefixes 10.0.0.64/26 --output none
az network vnet subnet create --resource-group RG-Unideck-Network --vnet-name VNET-Hub --name GatewaySubnet --address-prefixes 10.0.0.128/27 --output none
az network vnet subnet create --resource-group RG-Unideck-Network --vnet-name VNET-Hub --name SharedServicesSubnet --address-prefixes 10.0.1.0/24 --output none
az network vnet subnet create --resource-group RG-Unideck-Network --vnet-name VNET-AVD --name AVD-Machines-Subnet --address-prefixes 10.1.0.0/24 --output none
az network vnet subnet create --resource-group RG-Unideck-Network --vnet-name VNET-Management --name Identity-Subnet --address-prefixes 10.2.0.0/24 --output none
az network vnet subnet create --resource-group RG-Unideck-Network --vnet-name VNET-DevTest --name Test-Subnet --address-prefixes 10.3.0.0/24 --output none

# 3. Network security groups
az network nsg create --resource-group RG-Unideck-Network --name NSG-Bastion --location uksouth --output none
az network nsg create --resource-group RG-Unideck-Network --name NSG-SharedServices --location uksouth --output none
az network nsg create --resource-group RG-Unideck-Network --name NSG-AVD --location uksouth --output none
az network nsg create --resource-group RG-Unideck-Network --name NSG-Identity --location uksouth --output none
az network nsg create --resource-group RG-Unideck-Network --name NSG-Test --location uksouth --output none

# 4. Application security groups (associate with VM NICs separately)
az network asg create --resource-group RG-Unideck-Network --name ASG-AVD --location uksouth --output none
az network asg create --resource-group RG-Unideck-Network --name ASG-Management --location uksouth --output none

# 5. Azure Bastion NSG rules
az network nsg rule create --resource-group RG-Unideck-Network --nsg-name NSG-Bastion --name AllowHttpsInbound --priority 100 --direction Inbound --access Allow --protocol 'Tcp' --source-address-prefixes 'Internet' --destination-address-prefixes '*' --destination-port-ranges 443 --output none
az network nsg rule create --resource-group RG-Unideck-Network --nsg-name NSG-Bastion --name AllowGatewayManagerInbound --priority 110 --direction Inbound --access Allow --protocol 'Tcp' --source-address-prefixes 'GatewayManager' --destination-address-prefixes '*' --destination-port-ranges 443 --output none
az network nsg rule create --resource-group RG-Unideck-Network --nsg-name NSG-Bastion --name AllowAzureLoadBalancerInbound --priority 120 --direction Inbound --access Allow --protocol 'Tcp' --source-address-prefixes 'AzureLoadBalancer' --destination-address-prefixes '*' --destination-port-ranges 443 --output none
az network nsg rule create --resource-group RG-Unideck-Network --nsg-name NSG-Bastion --name AllowBastionCommunicationInbound --priority 130 --direction Inbound --access Allow --protocol '*' --source-address-prefixes 'VirtualNetwork' --destination-address-prefixes 'VirtualNetwork' --destination-port-ranges 8080 5701 --output none
az network nsg rule create --resource-group RG-Unideck-Network --nsg-name NSG-Bastion --name AllowSshRdpOutbound --priority 100 --direction Outbound --access Allow --protocol '*' --source-address-prefixes '*' --destination-address-prefixes 'VirtualNetwork' --destination-port-ranges 22 3389 --output none
az network nsg rule create --resource-group RG-Unideck-Network --nsg-name NSG-Bastion --name AllowAzureCloudOutbound --priority 110 --direction Outbound --access Allow --protocol 'Tcp' --source-address-prefixes '*' --destination-address-prefixes 'AzureCloud' --destination-port-ranges 443 --output none
az network nsg rule create --resource-group RG-Unideck-Network --nsg-name NSG-Bastion --name AllowBastionCommunicationOutbound --priority 120 --direction Outbound --access Allow --protocol '*' --source-address-prefixes 'VirtualNetwork' --destination-address-prefixes 'VirtualNetwork' --destination-port-ranges 8080 5701 --output none
az network nsg rule create --resource-group RG-Unideck-Network --nsg-name NSG-Bastion --name AllowGetSessionInformation --priority 130 --direction Outbound --access Allow --protocol '*' --source-address-prefixes '*' --destination-address-prefixes 'Internet' --destination-port-ranges 80 --output none

# 6. DevTest isolation rules
az network nsg rule create --resource-group RG-Unideck-Network --nsg-name NSG-Test --name Deny-AVD-Inbound --priority 100 --direction Inbound --access Deny --protocol '*' --source-address-prefixes '10.1.0.0/16' --destination-address-prefixes '*' --destination-port-ranges '*' --output none
az network nsg rule create --resource-group RG-Unideck-Network --nsg-name NSG-Test --name Deny-Management-Inbound --priority 110 --direction Inbound --access Deny --protocol '*' --source-address-prefixes '10.2.0.0/16' --destination-address-prefixes '*' --destination-port-ranges '*' --output none

# 6. DevTest isolation rules
az network nsg rule create --resource-group RG-Unideck-Network --nsg-name NSG-Test --name Deny-AVD-Outbound --priority 120 --direction Outbound --access Deny --protocol '*' --source-address-prefixes '*' --destination-address-prefixes '10.1.0.0/16' --destination-port-ranges '*' --output none
az network nsg rule create --resource-group RG-Unideck-Network --nsg-name NSG-Test --name Deny-Management-Outbound --priority 130 --direction Outbound --access Deny --protocol '*' --source-address-prefixes '*' --destination-address-prefixes '10.2.0.0/16' --destination-port-ranges '*' --output none

# 7. Associate NSGs with subnets
az network vnet subnet update --resource-group RG-Unideck-Network --vnet-name VNET-Hub --name AzureBastionSubnet --network-security-group NSG-Bastion --output none
az network vnet subnet update --resource-group RG-Unideck-Network --vnet-name VNET-Hub --name SharedServicesSubnet --network-security-group NSG-SharedServices --output none
az network vnet subnet update --resource-group RG-Unideck-Network --vnet-name VNET-AVD --name AVD-Machines-Subnet --network-security-group NSG-AVD --output none
az network vnet subnet update --resource-group RG-Unideck-Network --vnet-name VNET-Management --name Identity-Subnet --network-security-group NSG-Identity --output none
az network vnet subnet update --resource-group RG-Unideck-Network --vnet-name VNET-DevTest --name Test-Subnet --network-security-group NSG-Test --output none

# 8. Bidirectional VNet peering (direct resource IDs via Azure CLI query)
az network vnet peering create --resource-group RG-Unideck-Network --vnet-name VNET-Hub --name Hub-to-AVD --remote-vnet "$(az network vnet show --resource-group RG-Unideck-Network --name VNET-AVD --query id --output tsv)" --allow-vnet-access --allow-forwarded-traffic --output none
az network vnet peering create --resource-group RG-Unideck-Network --vnet-name VNET-AVD --name AVD-to-Hub --remote-vnet "$(az network vnet show --resource-group RG-Unideck-Network --name VNET-Hub --query id --output tsv)" --allow-vnet-access --allow-forwarded-traffic --output none
az network vnet peering create --resource-group RG-Unideck-Network --vnet-name VNET-Hub --name Hub-to-Management --remote-vnet "$(az network vnet show --resource-group RG-Unideck-Network --name VNET-Management --query id --output tsv)" --allow-vnet-access --allow-forwarded-traffic --output none
az network vnet peering create --resource-group RG-Unideck-Network --vnet-name VNET-Management --name Management-to-Hub --remote-vnet "$(az network vnet show --resource-group RG-Unideck-Network --name VNET-Hub --query id --output tsv)" --allow-vnet-access --allow-forwarded-traffic --output none
az network vnet peering create --resource-group RG-Unideck-Network --vnet-name VNET-Hub --name Hub-to-DevTest --remote-vnet "$(az network vnet show --resource-group RG-Unideck-Network --name VNET-DevTest --query id --output tsv)" --allow-vnet-access --allow-forwarded-traffic --output none
az network vnet peering create --resource-group RG-Unideck-Network --vnet-name VNET-DevTest --name DevTest-to-Hub --remote-vnet "$(az network vnet show --resource-group RG-Unideck-Network --name VNET-Hub --query id --output tsv)" --allow-vnet-access --allow-forwarded-traffic --output none

# 9. Deployment verification
az network vnet list --resource-group RG-Unideck-Network --output table
az network nsg list --resource-group RG-Unideck-Network --output table
az network asg list --resource-group RG-Unideck-Network --output table
az network nsg rule list --resource-group RG-Unideck-Network --nsg-name NSG-Test --output table
az network vnet peering list --resource-group RG-Unideck-Network --vnet-name VNET-Hub --output table
