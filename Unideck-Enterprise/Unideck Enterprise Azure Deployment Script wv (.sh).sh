#!/usr/bin/env bash
set -euo pipefail

# Unideck Enterprise networking foundation
# Run in Azure Cloud Shell (Bash) or a local Bash shell with Azure CLI.
# Does not deploy Bastion, Firewall, VPN Gateway, VMs, route tables or ASG NIC memberships.

RESOURCE_GROUP="RG-Unideck-Network"
LOCATION="uksouth"
HUB="VNET-Hub"
AVD="VNET-AVD"
MGMT="VNET-Management"
DEVTEST="VNET-DevTest"
BASTION_NSG="NSG-Bastion"
SHARED_NSG="NSG-SharedServices"
AVD_NSG="NSG-AVD"
IDENTITY_NSG="NSG-Identity"
TEST_NSG="NSG-Test"
AVD_ASG="ASG-AVD"
MGMT_ASG="ASG-Management"

trap 'echo "ERROR at line $LINENO: deployment stopped." >&2' ERR
command -v az >/dev/null || { echo 'Azure CLI is required.' >&2; exit 1; }
az account show --output none || { echo 'Sign in using az login.' >&2; exit 1; }
echo "Subscription: $(az account show --query name -o tsv)"
echo "Deploying Unideck Enterprise networking in $LOCATION"

az group create -n "$RESOURCE_GROUP" -l "$LOCATION" -o none

ensure_vnet() {
  local name="$1" prefix="$2" existing
  if az network vnet show -g "$RESOURCE_GROUP" -n "$name" -o none 2>/dev/null; then
    existing=$(az network vnet show -g "$RESOURCE_GROUP" -n "$name" --query 'addressSpace.addressPrefixes[0]' -o tsv)
    [[ "$existing" == "$prefix" ]] || { echo "VNet $name already exists with prefix $existing; expected $prefix. Resolve manually." >&2; exit 1; }
  else
    az network vnet create -g "$RESOURCE_GROUP" -n "$name" -l "$LOCATION" --address-prefixes "$prefix" -o none
  fi
}

ensure_subnet() {
  local vnet="$1" subnet="$2" prefix="$3" existing
  if az network vnet subnet show -g "$RESOURCE_GROUP" --vnet-name "$vnet" -n "$subnet" -o none 2>/dev/null; then
    existing=$(az network vnet subnet show -g "$RESOURCE_GROUP" --vnet-name "$vnet" -n "$subnet" --query 'addressPrefix' -o tsv)
    [[ "$existing" == "$prefix" ]] || { echo "Subnet $vnet/$subnet has prefix $existing; expected $prefix. Resolve manually." >&2; exit 1; }
  else
    az network vnet subnet create -g "$RESOURCE_GROUP" --vnet-name "$vnet" -n "$subnet" --address-prefixes "$prefix" -o none
  fi
}

ensure_nsg() {
  local name="$1"
  az network nsg show -g "$RESOURCE_GROUP" -n "$name" -o none 2>/dev/null || az network nsg create -g "$RESOURCE_GROUP" -n "$name" -l "$LOCATION" -o none
}

ensure_asg() {
  local name="$1"
  az network asg show -g "$RESOURCE_GROUP" -n "$name" -o none 2>/dev/null || az network asg create -g "$RESOURCE_GROUP" -n "$name" -l "$LOCATION" -o none
}

# Managed rules are reconciled on each run. Do not manually customize these rule names.
ensure_rule() {
  local nsg="$1" name="$2"
  shift 2
  az network nsg rule create -g "$RESOURCE_GROUP" --nsg-name "$nsg" -n "$name" "$@" -o none
}

associate_nsg() {
  local vnet="$1" subnet="$2" nsg="$3" current expected
  current=$(az network vnet subnet show -g "$RESOURCE_GROUP" --vnet-name "$vnet" -n "$subnet" --query 'networkSecurityGroup.id' -o tsv)
  expected=$(az network nsg show -g "$RESOURCE_GROUP" -n "$nsg" --query id -o tsv)
  if [[ "${current,,}" != "${expected,,}" ]]; then
    az network vnet subnet update -g "$RESOURCE_GROUP" --vnet-name "$vnet" -n "$subnet" --network-security-group "$expected" -o none
  fi
}

ensure_peering() {
  local source="$1" name="$2" remote="$3" remote_id existing_id
  remote_id=$(az network vnet show -g "$RESOURCE_GROUP" -n "$remote" --query id -o tsv)
  if az network vnet peering show -g "$RESOURCE_GROUP" --vnet-name "$source" -n "$name" -o none 2>/dev/null; then
    existing_id=$(az network vnet peering show -g "$RESOURCE_GROUP" --vnet-name "$source" -n "$name" --query remoteVirtualNetwork.id -o tsv)
    [[ "${existing_id,,}" == "${remote_id,,}" ]] || { echo "Peering $name points to a different VNet. Resolve manually." >&2; exit 1; }
    az network vnet peering update -g "$RESOURCE_GROUP" --vnet-name "$source" -n "$name" --set allowVirtualNetworkAccess=true allowForwardedTraffic=true -o none
  else
    az network vnet peering create -g "$RESOURCE_GROUP" --vnet-name "$source" -n "$name" --remote-vnet "$remote_id" --allow-vnet-access --allow-forwarded-traffic -o none
  fi
}

# 1. VNets and subnets
ensure_vnet "$HUB" 10.0.0.0/16
ensure_vnet "$AVD" 10.1.0.0/16
ensure_vnet "$MGMT" 10.2.0.0/16
ensure_vnet "$DEVTEST" 10.3.0.0/16
ensure_subnet "$HUB" AzureFirewallSubnet 10.0.0.0/26
ensure_subnet "$HUB" AzureBastionSubnet 10.0.0.64/26
ensure_subnet "$HUB" GatewaySubnet 10.0.0.128/27
ensure_subnet "$HUB" SharedServicesSubnet 10.0.1.0/24
ensure_subnet "$AVD" AVD-Machines-Subnet 10.1.0.0/24
ensure_subnet "$MGMT" Identity-Subnet 10.2.0.0/24
ensure_subnet "$DEVTEST" Test-Subnet 10.3.0.0/24

# 2. NSGs and ASGs
for nsg in "$BASTION_NSG" "$SHARED_NSG" "$AVD_NSG" "$IDENTITY_NSG" "$TEST_NSG"; do ensure_nsg "$nsg"; done
ensure_asg "$AVD_ASG"
ensure_asg "$MGMT_ASG"

# 3. Azure Bastion NSG: Microsoft-required platform flows.
# Source ports default to *; destination port lists are space separated.
ensure_rule "$BASTION_NSG" AllowHttpsInbound --priority 100 --direction Inbound --access Allow --protocol Tcp --source-address-prefixes Internet --destination-address-prefixes '*' --destination-port-ranges 443
ensure_rule "$BASTION_NSG" AllowGatewayManagerInbound --priority 110 --direction Inbound --access Allow --protocol Tcp --source-address-prefixes GatewayManager --destination-address-prefixes '*' --destination-port-ranges 443
ensure_rule "$BASTION_NSG" AllowAzureLoadBalancerInbound --priority 120 --direction Inbound --access Allow --protocol Tcp --source-address-prefixes AzureLoadBalancer --destination-address-prefixes '*' --destination-port-ranges 443
ensure_rule "$BASTION_NSG" AllowBastionCommunicationInbound --priority 130 --direction Inbound --access Allow --protocol '*' --source-address-prefixes VirtualNetwork --destination-address-prefixes VirtualNetwork --destination-port-ranges 8080 5701
ensure_rule "$BASTION_NSG" AllowSshRdpOutbound --priority 100 --direction Outbound --access Allow --protocol '*' --source-address-prefixes '*' --destination-address-prefixes VirtualNetwork --destination-port-ranges 22 3389
ensure_rule "$BASTION_NSG" AllowAzureCloudOutbound --priority 110 --direction Outbound --access Allow --protocol Tcp --source-address-prefixes '*' --destination-address-prefixes AzureCloud --destination-port-ranges 443
ensure_rule "$BASTION_NSG" AllowBastionCommunicationOutbound --priority 120 --direction Outbound --access Allow --protocol '*' --source-address-prefixes VirtualNetwork --destination-address-prefixes VirtualNetwork --destination-port-ranges 8080 5701
ensure_rule "$BASTION_NSG" AllowGetSessionInformation --priority 130 --direction Outbound --access Allow --protocol '*' --source-address-prefixes '*' --destination-address-prefixes Internet --destination-port-ranges 80

# 4. DevTest segmentation from AVD and Management
ensure_rule "$TEST_NSG" Deny-AVD-Inbound --priority 100 --direction Inbound --access Deny --protocol '*' --source-address-prefixes 10.1.0.0/16 --destination-address-prefixes '*' --destination-port-ranges '*'
ensure_rule "$TEST_NSG" Deny-Management-Inbound --priority 110 --direction Inbound --access Deny --protocol '*' --source-address-prefixes 10.2.0.0/16 --destination-address-prefixes '*' --destination-port-ranges '*'
ensure_rule "$TEST_NSG" Deny-AVD-Outbound --priority 120 --direction Outbound --access Deny --protocol '*' --source-address-prefixes '*' --destination-address-prefixes 10.1.0.0/16 --destination-port-ranges '*'
ensure_rule "$TEST_NSG" Deny-Management-Outbound --priority 130 --direction Outbound --access Deny --protocol '*' --source-address-prefixes '*' --destination-address-prefixes 10.2.0.0/16 --destination-port-ranges '*'

# 5. Subnet NSG associations
associate_nsg "$HUB" AzureBastionSubnet "$BASTION_NSG"
associate_nsg "$HUB" SharedServicesSubnet "$SHARED_NSG"
associate_nsg "$AVD" AVD-Machines-Subnet "$AVD_NSG"
associate_nsg "$MGMT" Identity-Subnet "$IDENTITY_NSG"
associate_nsg "$DEVTEST" Test-Subnet "$TEST_NSG"

# 6. Bidirectional hub/spoke peerings
ensure_peering "$HUB" Hub-to-AVD "$AVD"
ensure_peering "$AVD" AVD-to-Hub "$HUB"
ensure_peering "$HUB" Hub-to-Management "$MGMT"
ensure_peering "$MGMT" Management-to-Hub "$HUB"
ensure_peering "$HUB" Hub-to-DevTest "$DEVTEST"
ensure_peering "$DEVTEST" DevTest-to-Hub "$HUB"

# 7. Verification
printf '\n=== VNETS ===\n'
az network vnet list -g "$RESOURCE_GROUP" --query '[].{Name:name,Prefixes:addressSpace.addressPrefixes}' -o table
printf '\n=== NSGS ===\n'
az network nsg list -g "$RESOURCE_GROUP" --query '[].name' -o table
printf '\n=== ASGS ===\n'
az network asg list -g "$RESOURCE_GROUP" --query '[].name' -o table
printf '\n=== SUBNETS AND NSG IDS ===\n'
az network vnet list -g "$RESOURCE_GROUP" --query '[].{VNet:name,Subnets:subnets[].{Name:name,Prefix:addressPrefix,NSG:networkSecurityGroup.id}}' -o json
printf '\n=== DEVTEST ISOLATION RULES ===\n'
az network nsg rule list -g "$RESOURCE_GROUP" --nsg-name "$TEST_NSG" --query '[].{Name:name,Priority:priority,Direction:direction,Access:access}' -o table
printf '\n=== HUB PEERINGS ===\n'
az network vnet peering list -g "$RESOURCE_GROUP" --vnet-name "$HUB" --query '[].{Name:name,State:peeringState,Remote:remoteVirtualNetwork.id}' -o table
printf '\nUnideck Enterprise networking deployment completed.\n'
